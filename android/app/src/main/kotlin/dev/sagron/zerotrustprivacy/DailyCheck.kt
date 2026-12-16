package dev.sagron.zerotrustprivacy

import android.Manifest
import android.app.NotificationManager
import android.app.job.JobScheduler
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

/**
 * The daily check of What changed: once a day, also while the app is
 * locked, Android starts the app's Dart code without a screen
 * (`dailyCheck` in lib/main.dart). It reads the phone, reads the apps that
 * were installed or updated, and posts a notification that says how many
 * changes there are, never which apps.
 *
 * The core runs it (its background jobs on Android's JobScheduler, and its
 * notification; see ChannelDailyHost.job in lib/daily/daily_check.dart).
 * This side keeps the scan results file to one of the app's screen and the
 * check at a time, and gives the check's engine the app's own channels
 * ([attach], from PrivacyApplication).
 */
object DailyCheck {
    /** The check's notification, as the core posts it (ChannelDailyHost). */
    private const val NOTIFICATION_ID = 4301

    /** What ran the check on WorkManager before this version. */
    private const val OLD_WORK_SERVICE = "androidx.work.impl.background.systemjob.SystemJobService"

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

    /**
     * The engine the core starts for the check, before `dailyCheck` runs:
     * the file is claimed for the check here (the check asks to be tried
     * again later when the app holds it) and let go when the engine ends,
     * also when the core ends a check that ran out of time.
     */
    fun attach(context: Context, engine: FlutterEngine) {
        val claimed = claimForCheck()
        val released = AtomicBoolean(!claimed)
        engine.addEngineLifecycleListener(object : FlutterEngine.EngineLifecycleListener {
            override fun onPreEngineRestart() {}

            override fun onEngineWillDestroy() {
                if (released.compareAndSet(false, true)) releaseForCheck()
            }
        })
        val messenger = engine.dartExecutor.binaryMessenger
        ProbeChannel.register(messenger, context, null)
        MethodChannel(messenger, "zt_privacy/daily").setMethodCallHandler { call, result ->
            when (call.method) {
                "claimed" -> result.success(claimed)
                "notificationsAllowed" -> result.success(notificationsAllowed(context))
                // The app was opened meanwhile and wants the file.
                "stopAsked" -> result.success(shouldStop())
                // Scheduling is the app screen's business.
                else -> result.notImplemented()
            }
        }
    }

    /** The check is switched off: its notification goes too. */
    fun cancel(context: Context) {
        forgetOldWork(context)
        context.getSystemService(NotificationManager::class.java)?.cancel(NOTIFICATION_ID)
    }

    /**
     * Before this version WorkManager ran the check. WorkManager is no
     * longer in the app, so a check it left with Android can't run:
     * Android is told to forget it. Only while WorkManager is gone, so
     * nothing of a library that still uses it is touched.
     */
    fun forgetOldWork(context: Context) {
        try {
            Class.forName(OLD_WORK_SERVICE)
            return
        } catch (e: ClassNotFoundException) {
            // Gone, as expected.
        }
        val scheduler = context.getSystemService(JobScheduler::class.java) ?: return
        try {
            for (job in scheduler.allPendingJobs) {
                if (job.service?.className == OLD_WORK_SERVICE) scheduler.cancel(job.id)
            }
        } catch (e: RuntimeException) {
            // Asked again the next time the check is scheduled.
        }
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
}
