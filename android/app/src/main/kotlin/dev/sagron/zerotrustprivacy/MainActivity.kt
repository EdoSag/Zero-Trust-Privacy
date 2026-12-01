package dev.sagron.zerotrustprivacy

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

// FlutterFragmentActivity, not FlutterActivity: the fingerprint prompt that
// unlocks the app needs a fragment activity.
class MainActivity : FlutterFragmentActivity() {
    private lateinit var apk: ApkReader
    private var apkChannel: MethodChannel? = null

    // An APK shared to the app, until the app's screen asks for it (after
    // the app is unlocked).
    private var sharedApk: Uri? = null

    // The answer owed for the file picker that is open.
    private var pickResult: MethodChannel.Result? = null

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
        val probe = DeviceProbe(applicationContext)
        val appOps = AppOpsReader(applicationContext)
        // Read by lib/probe/device_probe.dart. Everything that walks the app
        // list runs off the main thread, so the screen never waits for it.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/probe")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "apps" -> background(result) { probe.apps() }
                    "device" -> background(result) { probe.device() }
                    "specialAccess" -> background(result) { probe.specialAccess() }
                    "specialAccessModes" -> {
                        val requests =
                            call.argument<List<Map<String, Any?>>>("requests") ?: emptyList()
                        background(result) { probe.specialAccessModes(requests) }
                    }
                    "usage" -> background(result) { probe.usage() }
                    "appOps" -> background(result) { appOps.read() }
                    "saveToDownloads" -> {
                        val name = call.argument<String>("name") ?: "zt-privacy.txt"
                        val text = call.argument<String>("text") ?: ""
                        background(result) { probe.saveToDownloads(name, text) }
                    }
                    "openSettings" -> result.success(
                        openSettings(
                            call.argument<String>("screen") ?: "",
                            call.argument<String>("package"),
                        ),
                    )
                    "shareText" -> result.success(
                        shareText(
                            call.argument<String>("subject") ?: "",
                            call.argument<String>("text") ?: "",
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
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

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        thread {
            val outcome = runCatching(work)
            runOnUiThread {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("probe", it.toString(), null) },
                )
            }
        }
    }

    // Opens a system screen. The answer says whether Android let us, which
    // is itself one of the things the phone test records.
    private fun openSettings(screen: String, packageName: String?): Map<String, Any?> {
        val intent = when (screen) {
            "usageAccess" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            "privacy" -> Intent(Settings.ACTION_PRIVACY_SETTINGS)
            // Android's own Privacy dashboard. Not a public action, so it may
            // be refused; the test shows whether it opens.
            "privacyDashboard" -> Intent("android.intent.action.REVIEW_PERMISSION_USAGE")
            "permissionManager" -> Intent("android.intent.action.MANAGE_PERMISSIONS")
            "developer" -> Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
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

    private fun shareText(subject: String, text: String): Map<String, Any?> {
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
        private const val APK_TYPE = "application/vnd.android.package-archive"
    }
}
