package dev.sagron.zerotrustprivacy

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity, not FlutterActivity: the fingerprint prompt that
// unlocks the app needs a fragment activity.
class MainActivity : FlutterFragmentActivity(), ProbeChannel.Screens {
    private lateinit var apk: ApkReader
    private var apkChannel: MethodChannel? = null

    // An APK shared to the app, until the app's screen asks for it (after
    // the app is unlocked).
    private var sharedApk: Uri? = null

    // The answer owed for the file picker that is open.
    private var pickResult: MethodChannel.Result? = null

    // The answer owed for Android's question about notifications.
    private var notificationsResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        apk = ApkReader(applicationContext)
        // Copies left behind by a page that never closed (the app was
        // stopped while it showed).
        apk.clear()
        noteSharedApk(intent)
        // Read by lib/apk/apk_source.dart.
        apkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/apk").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "pick" -> pickApk(result)
                    "takeShared" -> {
                        val uri = sharedApk
                        sharedApk = null
                        if (uri == null) result.success(null) else background(result) { apk.copy(uri) }
                    }
                    "read" -> {
                        val path = call.argument<String>("path") ?: ""
                        background(result) { apk.read(path) }
                    }
                    "delete" -> {
                        val path = call.argument<String>("path") ?: ""
                        background(result) { apk.delete(path) }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        // Read by lib/probe/device_probe.dart.
        ProbeChannel.register(flutterEngine.dartExecutor.binaryMessenger, applicationContext, this)
        // Read by lib/daily/daily_check.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/daily")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        DailyCheck.schedule(applicationContext)
                        result.success(null)
                    }
                    "cancel" -> {
                        DailyCheck.cancel(applicationContext)
                        result.success(null)
                    }
                    "claim" -> result.success(DailyCheck.claimForApp())
                    "release" -> {
                        DailyCheck.releaseForApp()
                        result.success(null)
                    }
                    "notificationsAllowed" ->
                        result.success(DailyCheck.notificationsAllowed(applicationContext))
                    "askNotifications" -> askNotifications(result)
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        // The screen is gone: its results are no longer held open.
        DailyCheck.releaseForApp()
        super.onDestroy()
    }

    // Android 13 and newer ask the user before an app may notify.
    private fun askNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(DailyCheck.notificationsAllowed(applicationContext))
            return
        }
        if (notificationsResult != null) {
            result.error("daily", "already asking", null)
            return
        }
        notificationsResult = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), ASK_NOTIFICATIONS)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != ASK_NOTIFICATIONS) return
        val result = notificationsResult ?: return
        notificationsResult = null
        result.success(DailyCheck.notificationsAllowed(applicationContext))
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (noteSharedApk(intent)) apkChannel?.invokeMethod("shared", null)
    }

    // An APK shared from a file manager or a browser's downloads. Opened
    // again from the recent apps, the same share is not taken twice.
    private fun noteSharedApk(intent: Intent?): Boolean {
        if (intent?.action != Intent.ACTION_SEND) return false
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
        val uri: Uri = (
            if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            }
        ) ?: return false
        sharedApk = uri
        return true
    }

    // Android's own file picker: no permission is needed to read the one
    // file the user picks there.
    private fun pickApk(result: MethodChannel.Result) {
        if (pickResult != null) {
            result.error("apk", "a file picker is already open", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            // Some folders call an APK just "a file".
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf(APK_TYPE, "application/octet-stream"))
        try {
            pickResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, PICK_APK)
        } catch (e: ActivityNotFoundException) {
            pickResult = null
            result.success(mapOf("ok" to false, "error" to "noPicker"))
        }
    }

    @Deprecated("Android's newer way needs registering before the screen starts")
    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_APK) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pickResult ?: return
        pickResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
        } else {
            background(result) { apk.copy(uri) }
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) =
        ProbeChannel.background(result, work)

    // Opens a system screen. The answer says whether Android let us, which
    // is itself one of the things the phone test records.
    override fun openSettings(screen: String, packageName: String?): Map<String, Any?> {
        val intent = when (screen) {
            "usageAccess" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            "privacy" -> Intent(Settings.ACTION_PRIVACY_SETTINGS)
            // Android's own Privacy dashboard. Not a public action, so it may
            // be refused; the test shows whether it opens.
            "privacyDashboard" -> Intent("android.intent.action.REVIEW_PERMISSION_USAGE")
            "permissionManager" -> Intent("android.intent.action.MANAGE_PERMISSIONS")
            "developer" -> Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
            // This app's own notification switches, for the daily check.
            "appNotifications" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, this.packageName)
            "appDetails" -> Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName ?: this.packageName, null),
            )
            // Any other screen by Android's own name for it
            // (android.settings.SECURITY_SETTINGS and so on, listed in
            // lib/rules/checklist.dart). With an app, the screen opens on
            // that app's own switch where Android has one.
            else -> if (screen.contains('.')) {
                Intent(screen).apply {
                    if (packageName != null) data = Uri.fromParts("package", packageName, null)
                }
            } else {
                return mapOf("ok" to false, "error" to "unknown screen: $screen")
            }
        }
        return try {
            startActivity(intent)
            mapOf("ok" to true)
        } catch (e: ActivityNotFoundException) {
            mapOf("ok" to false, "error" to "ActivityNotFoundException: ${e.message}")
        } catch (e: SecurityException) {
            mapOf("ok" to false, "error" to "SecurityException: ${e.message}")
        }
    }

    override fun shareText(subject: String, text: String): Map<String, Any?> {
        val send = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_SUBJECT, subject)
            .putExtra(Intent.EXTRA_TEXT, text)
        return try {
            startActivity(Intent.createChooser(send, subject))
            mapOf("ok" to true)
        } catch (e: RuntimeException) {
            // Also covers a text too large to hand to another app.
            mapOf("ok" to false, "error" to "${e.javaClass.simpleName}: ${e.message}")
        }
    }

    companion object {
        private const val PICK_APK = 4201
        private const val ASK_NOTIFICATIONS = 4202
        private const val APK_TYPE = "application/vnd.android.package-archive"
    }
}
