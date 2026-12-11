package dev.sagron.zerotrustprivacy

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

/**
 * The daily check of What changed: once a day, also while the app is
 * locked, Android starts the app's Dart code without a screen
 * (`dailyCheck` in lib/main.dart). It reads the phone, reads the apps that
 * were installed or updated, and posts a notification that says how many
 * changes there are, never which apps. Whether it is on is kept by the Dart
 * side; this side only schedules it, runs it, and posts the notification.
 */
object DailyCheck {
    private const val WORK = "zt_privacy_daily_check"
    private const val CHANNEL_ID = "daily_check"
    private const val NOTIFICATION_ID = 4301

    // Who has the scan results file open: the app's screen (with the
    // vault open) or the daily check. Never both, since both write it.
    private val lock = Any()
    private var appHolds = false
    private var checkRuns = false

    /** Set when the app asks for the file while the check runs. */
    @Volatile
    private var stopAsked = false

    /**
     * The app's screen asks for the file. False while the daily check
     * runs: it is asked to stop, and the app asks again in a moment.
     */
    fun claimForApp(): Boolean = synchronized(lock) {
        if (checkRuns) {
            stopAsked = true
            false
        } else {
            appHolds = true
            true
        }
    }

    fun releaseForApp() = synchronized(lock) { appHolds = false }

    internal fun claimForCheck(): Boolean = synchronized(lock) {
        if (appHolds || checkRuns) {
            false
        } else {
            checkRuns = true
            stopAsked = false
            true
        }
    }

    internal fun releaseForCheck() = synchronized(lock) {
        checkRuns = false
        stopAsked = false
    }

    internal fun shouldStop() = stopAsked

    fun schedule(context: Context) {
        val request = PeriodicWorkRequestBuilder<DailyCheckWorker>(1, TimeUnit.DAYS)
            .setConstraints(Constraints.Builder().setRequiresBatteryNotLow(true).build())
            .setBackoffCriteria(BackoffPolicy.LINEAR, 1, TimeUnit.HOURS)
            .build()
        // Kept as it is when already scheduled, so opening the app does not
        // push the next check back.
        WorkManager.getInstance(context)
            .enqueueUniquePeriodicWork(WORK, ExistingPeriodicWorkPolicy.KEEP, request)
    }

    fun cancel(context: Context) {
        WorkManager.getInstance(context).cancelUniqueWork(WORK)
        context.getSystemService(NotificationManager::class.java)?.cancel(NOTIFICATION_ID)
    }

    fun notificationsAllowed(context: Context): Boolean {
        val manager = context.getSystemService(NotificationManager::class.java)
            ?: return false
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return manager.areNotificationsEnabled()
    }

    /** One notification, replaced by the next. Its words come from Dart. */
    fun notify(context: Context, channelName: String, title: String, text: String): Boolean {
        if (!notificationsAllowed(context)) return false
        val manager = context.getSystemService(NotificationManager::class.java) ?: return false
        manager.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, channelName, NotificationManager.IMPORTANCE_DEFAULT),
        )
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = android.app.Notification.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(text)
            .setContentIntent(open)
            .setAutoCancel(true)
            // Counts only, but still nothing on a locked screen.
            .setVisibility(android.app.Notification.VISIBILITY_PRIVATE)
            .build()
        manager.notify(NOTIFICATION_ID, notification)
        return true
    }
}

/** Runs the Dart side of the daily check in an engine of its own. */
class DailyCheckWorker(context: Context, params: WorkerParameters) :
    CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        // The app is open with its results: it does the same check itself.
        // Tried again in an hour.
        if (!DailyCheck.claimForCheck()) return Result.retry()
        try {
            run()
        } finally {
            DailyCheck.releaseForCheck()
        }
        return Result.success()
    }

    private suspend fun run() {
        val context = applicationContext
        val finished = CompletableDeferred<Unit>()
        val engine = withContext(Dispatchers.Main) {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(context)
            loader.ensureInitializationComplete(context, null)
            FlutterEngine(context).also { engine ->
                val messenger = engine.dartExecutor.binaryMessenger
                ProbeChannel.register(messenger, context, null)
                MethodChannel(messenger, "zt_privacy/daily").setMethodCallHandler { call, result ->
                    when (call.method) {
                        "notify" -> result.success(
                            DailyCheck.notify(
                                context,
                                call.argument<String>("channel") ?: "",
                                call.argument<String>("title") ?: "",
                                call.argument<String>("text") ?: "",
                            ),
                        )
                        "notificationsAllowed" ->
                            result.success(DailyCheck.notificationsAllowed(context))
                        // The app was opened meanwhile and wants the file.
                        "stopAsked" -> result.success(DailyCheck.shouldStop())
                        "finish" -> {
                            result.success(null)
                            finished.complete(Unit)
                        }
                        // Scheduling is the app screen's business.
                        else -> result.notImplemented()
                    }
                }
                engine.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "dailyCheck"),
                )
            }
        }
        try {
            // A first reading of every app can take minutes; Android gives a
            // job ten.
            withTimeoutOrNull(TimeUnit.MINUTES.toMillis(9)) { finished.await() }
        } finally {
            withContext(Dispatchers.Main) { engine.destroy() }
        }
    }
}
