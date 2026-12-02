package dev.sagron.zerotrustprivacy

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

/**
 * The channel lib/probe/device_probe.dart reads the phone through. Set up
 * on the app's own screen, and on the engine the daily check runs in (see
 * DailyCheck.kt), where there is no screen: [screens] is null there, and
 * opening a system screen or the share sheet says so.
 */
object ProbeChannel {
    /** What needs a screen of the app to be done. */
    interface Screens {
        fun openSettings(screen: String, packageName: String?): Map<String, Any?>
        fun shareText(subject: String, text: String): Map<String, Any?>
    }

    fun register(messenger: BinaryMessenger, context: Context, screens: Screens?) {
        val probe = DeviceProbe(context)
        val appOps = AppOpsReader(context)
        val noScreen = mapOf("ok" to false, "error" to "no screen")
        // Everything that walks the app list runs off the main thread, so
        // the screen never waits for it.
        MethodChannel(messenger, "zt_privacy/probe").setMethodCallHandler { call, result ->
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
                    screens?.openSettings(
                        call.argument<String>("screen") ?: "",
                        call.argument<String>("package"),
                    ) ?: noScreen,
                )
                "shareText" -> result.success(
                    screens?.shareText(
                        call.argument<String>("subject") ?: "",
                        call.argument<String>("text") ?: "",
                    ) ?: noScreen,
                )
                else -> result.notImplemented()
            }
        }
    }

    /** Runs [work] on its own thread and answers on the main one. */
    fun background(result: MethodChannel.Result, work: () -> Any?) {
        val main = Handler(Looper.getMainLooper())
        thread {
            val outcome = runCatching(work)
            main.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("probe", it.toString(), null) },
                )
            }
        }
    }
}
