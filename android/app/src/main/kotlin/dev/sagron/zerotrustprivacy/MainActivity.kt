package dev.sagron.zerotrustprivacy

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.FileProvider
import java.io.File

// FlutterFragmentActivity, not FlutterActivity: the fingerprint prompt that
// unlocks the app needs a fragment activity.
class MainActivity : FlutterFragmentActivity(), ProbeChannel.Screens {
    private lateinit var apk: ApkReader
    private var apkChannel: MethodChannel? = null

    // An APK shared to the app, until the app's screen asks for it (after
    // the app is unlocked).
    private var sharedApk: Uri? = null

    // Photo check, link cleaner and the DNS test (lib/tools/tools_source.dart).
    private lateinit var photos: PhotoTools
    private var toolsChannel: MethodChannel? = null

    // A photo or a text shared to the app, kept the same way as an APK.
    private var sharedPhoto: Uri? = null
    private var sharedText: String? = null

    // The answers owed for the photo picker and the "save a copy" screen,
    // and the clean copy that screen is saving.
    private var photoPickResult: MethodChannel.Result? = null
    private var saveResult: MethodChannel.Result? = null
    private var saving: File? = null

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
        photos = PhotoTools(applicationContext)
        photos.clear()
        noteShared(intent)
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
        // Read by lib/tools/tools_source.dart.
        toolsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/tools").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeShared" -> {
                        val photo = sharedPhoto
                        val text = sharedText
                        sharedPhoto = null
                        sharedText = null
                        when {
                            photo != null -> background(result) {
                                mapOf("kind" to "photo", "copy" to photos.copy(photo))
                            }
                            text != null -> result.success(mapOf("kind" to "text", "text" to text))
                            else -> result.success(null)
                        }
                    }
                    "pickPhoto" -> pickPhoto(result)
                    "readPhoto" -> {
                        val path = call.argument<String>("path") ?: ""
                        background(result) { photos.read(path) }
                    }
                    "cleanPhoto" -> {
                        val path = call.argument<String>("path") ?: ""
                        val name = call.argument<String>("name")
                        background(result) { photos.clean(path, name) }
                    }
                    "sharePhoto" -> result.success(
                        sharePhoto(call.argument<String>("path") ?: "", call.argument<String>("mime")),
                    )
                    "savePhoto" -> savePhoto(
                        call.argument<String>("path") ?: "",
                        call.argument<String>("name") ?: "photo-clean.jpg",
                        call.argument<String>("mime") ?: "image/jpeg",
                        result,
                    )
                    "clearPhotos" -> {
                        val paths = call.argument<List<String>>("paths")
                        background(result) { photos.clear(paths) }
                    }
                    "resolve" -> {
                        val hosts = call.argument<List<String>>("hosts") ?: emptyList()
                        background(result) { DnsTest.resolve(hosts) }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        // Read by lib/probe/device_probe.dart.
        ProbeChannel.register(flutterEngine.dartExecutor.binaryMessenger, applicationContext, this)
        // Read by lib/account/app_protection.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/suite_status")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> {
                        val pkg = call.argument<String>("package")
                        if (pkg == null) {
                            result.success(mapOf("state" to "missing"))
                        } else {
                            Thread {
                                val answer = SuiteStatus.read(applicationContext, pkg)
                                runOnUiThread { result.success(answer) }
                            }.start()
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        // Read by lib/widget/privacy_summary.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/summary")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "publish" -> {
                        PrivacySummary.publish(
                            applicationContext,
                            call.argument<Int>("score") ?: 0,
                            call.argument<Int>("open") ?: 0,
                            (call.argument<Number>("checkedAt") ?: 0).toLong(),
                        )
                        result.success(true)
                    }
                    "clear" -> {
                        PrivacySummary.clear(applicationContext)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        // Read by lib/tasks/tasks_handoff.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/tasks")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "add" -> result.success(
                        TasksHandoff.add(
                            this,
                            call.argument<String>("subject"),
                            call.argument<String>("text"),
                            call.argument<String>("due"),
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
        // Read by lib/widget/score_widget.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/widget")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "show" -> result.success(
                        ScoreWidget.show(
                            applicationContext,
                            call.argument<Int>("score") ?: 0,
                            call.argument<String>("title") ?: "",
                            call.argument<String>("open") ?: "",
                            call.argument<String>("checked") ?: "",
                        ),
                    )
                    "clear" -> {
                        ScoreWidget.clear(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Read by lib/daily/daily_check.dart. The check itself is
        // scheduled through the core (ZtJobs).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_privacy/daily")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "forgetOldWork" -> {
                        DailyCheck.forgetOldWork(applicationContext)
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
        when (noteShared(intent)) {
            Shared.APK -> apkChannel?.invokeMethod("shared", null)
            Shared.TOOL -> toolsChannel?.invokeMethod("shared", null)
            Shared.NONE -> {}
        }
    }

    private enum class Shared { NONE, APK, TOOL }

    // Something shared to the app: an APK from a file manager or a
    // browser's downloads, a photo, or a text with a link. Opened again from
    // the recent apps, the same share is not taken twice.
    private fun noteShared(intent: Intent?): Shared {
        if (intent?.action != Intent.ACTION_SEND) return Shared.NONE
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return Shared.NONE
        val type = intent.type ?: ""
        if (type.startsWith("text/")) {
            val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return Shared.NONE
            sharedText = text
            return Shared.TOOL
        }
        val uri: Uri = (
            if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            }
        ) ?: return Shared.NONE
        if (type.startsWith("image/")) {
            sharedPhoto = uri
            return Shared.TOOL
        }
        sharedApk = uri
        return Shared.APK
    }

    // Android's own photo picker, through the file picker: no permission is
    // needed to read the one photo the user picks.
    private fun pickPhoto(result: MethodChannel.Result) {
        if (photoPickResult != null) {
            result.error("photo", "a picker is already open", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        try {
            photoPickResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, PICK_PHOTO)
        } catch (e: ActivityNotFoundException) {
            photoPickResult = null
            result.success(mapOf("ok" to false, "error" to "noPicker"))
        }
    }

    // Hands the clean copy to another app. Shared through this app's own
    // file provider, which lends that one file and nothing else.
    private fun sharePhoto(path: String, mime: String?): Map<String, Any?> {
        val file = photos.own(path) ?: return mapOf("ok" to false, "error" to "no file")
        return try {
            val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
            val send = Intent(Intent.ACTION_SEND)
                .setType(mime ?: "image/jpeg")
                .putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            send.clipData = ClipData.newRawUri(null, uri)
            startActivity(chooser(send, null))
            mapOf("ok" to true)
        } catch (e: RuntimeException) {
            mapOf("ok" to false, "error" to "${e.javaClass.simpleName}: ${e.message}")
        }
    }

    // Android's "save as" screen; the user picks the folder and the name.
    private fun savePhoto(path: String, name: String, mime: String, result: MethodChannel.Result) {
        val file = photos.own(path)
        if (file == null) {
            result.success(false)
            return
        }
        if (saveResult != null) {
            result.error("photo", "already saving", null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mime)
            .putExtra(Intent.EXTRA_TITLE, name)
        try {
            saveResult = result
            saving = file
            @Suppress("DEPRECATION")
            startActivityForResult(intent, SAVE_PHOTO)
        } catch (e: ActivityNotFoundException) {
            saveResult = null
            saving = null
            result.success(false)
        }
    }

    // A share sheet without this app in it: sharing a cleaned link or photo
    // back to ZT Privacy itself would only go round in a circle.
    private fun chooser(send: Intent, title: String?): Intent =
        Intent.createChooser(send, title).putExtra(
            Intent.EXTRA_EXCLUDE_COMPONENTS,
            arrayOf(ComponentName(this, MainActivity::class.java)),
        )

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
        if (requestCode == PICK_PHOTO) {
            val result = photoPickResult ?: return
            photoPickResult = null
            val uri = data?.data
            if (resultCode != Activity.RESULT_OK || uri == null) {
                result.success(null)
            } else {
                background(result) { photos.copy(uri) }
            }
            return
        }
        if (requestCode == SAVE_PHOTO) {
            val result = saveResult ?: return
            val file = saving
            saveResult = null
            saving = null
            val uri = data?.data
            if (resultCode != Activity.RESULT_OK || uri == null || file == null) {
                result.success(null)
            } else {
                background(result) {
                    contentResolver.openOutputStream(uri, "wt")?.use { out ->
                        file.inputStream().use { it.copyTo(out) }
                        true
                    } ?: false
                }
            }
            return
        }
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
            startActivity(chooser(send, subject))
            mapOf("ok" to true)
        } catch (e: RuntimeException) {
            // Also covers a text too large to hand to another app.
            mapOf("ok" to false, "error" to "${e.javaClass.simpleName}: ${e.message}")
        }
    }

    companion object {
        private const val PICK_APK = 4201
        private const val ASK_NOTIFICATIONS = 4202
        private const val PICK_PHOTO = 4203
        private const val SAVE_PHOTO = 4204
        private const val APK_TYPE = "application/vnd.android.package-archive"
    }
}
