package dev.sagron.zerotrustprivacy

import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.content.pm.SigningInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import java.io.ByteArrayOutputStream
import java.io.File
import java.security.MessageDigest
import java.util.UUID

/**
 * Reads an APK file the user picked or shared, before it is installed: what
 * Android itself says about it (name, version, signing key, permissions, the
 * strong access it can ask for) and, when an app of the same name is
 * installed, the same for that app, so the two can be compared.
 *
 * The file is first copied into the app's own cache folder, because the
 * tracker scan and Android's reader both need a real path. The copy is
 * deleted when the result page closes, and anything left over is deleted
 * the next time the app starts. Nothing is installed and nothing is sent.
 */
class ApkReader(private val context: Context) {
    private val pm: PackageManager get() = context.packageManager
    private val folder: File get() = File(context.cacheDir, "apk-check")

    // ---- The copy ------------------------------------------------------

    fun copy(uri: Uri): Map<String, Any?> {
        val name = displayName(uri)
        folder.mkdirs()
        val target = File(folder, "${UUID.randomUUID()}.apk")
        var size = 0L
        try {
            val input = context.contentResolver.openInputStream(uri)
                ?: return mapOf("ok" to false, "error" to "unreadable")
            input.use { source ->
                target.outputStream().use { sink ->
                    val buffer = ByteArray(1 shl 16)
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        size += read
                        if (size > LARGEST) throw TooLarge()
                        sink.write(buffer, 0, read)
                    }
                }
            }
        } catch (e: TooLarge) {
            target.delete()
            return mapOf("ok" to false, "error" to "tooLarge")
        } catch (e: Exception) {
            target.delete()
            return mapOf("ok" to false, "error" to "${e.javaClass.simpleName}: ${e.message}")
        }
        return mapOf("ok" to true, "path" to target.path, "name" to name, "size" to size)
    }

    /** Deletes one copy, and nothing outside the copies' own folder. */
    fun delete(path: String): Boolean {
        val file = File(path)
        val inside = file.canonicalPath.startsWith(folder.canonicalPath + File.separator)
        return inside && file.delete()
    }

    /** Deletes copies left over from a page that never closed. */
    fun clear() {
        folder.listFiles()?.forEach { it.delete() }
    }

    private fun displayName(uri: Uri): String? {
        val shown = try {
            context.contentResolver
                .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
        } catch (e: Exception) {
            null
        }
        return shown ?: uri.lastPathSegment
    }

    // ---- What Android says about it --------------------------------------

    fun read(path: String): Map<String, Any?> {
        val info = archiveInfo(path, FULL) ?: archiveInfo(path, PackageManager.GET_PERMISSIONS)
            ?: return mapOf("ok" to false)
        val app = info.applicationInfo?.apply {
            // Without these Android cannot find the name and icon inside
            // a file that is not installed.
            sourceDir = path
            publicSourceDir = path
        }
        val label = try {
            app?.loadLabel(pm)?.toString()
        } catch (e: Exception) {
            null
        }
        val icon = try {
            app?.let { iconPng(it.loadIcon(pm)) }
        } catch (e: Exception) {
            null
        }
        return mapOf(
            "ok" to true,
            "package" to info.packageName,
            "label" to label,
            "versionName" to info.versionName,
            "versionCode" to info.longVersionCode,
            "minSdk" to (app?.minSdkVersion ?: 0),
            "targetSdk" to (app?.targetSdkVersion ?: 0),
            "requested" to (info.requestedPermissions?.toList() ?: emptyList()),
            "access" to strongAccess(info),
            "icon" to icon,
        ) + signers(info.signingInfo, "") + installed(info.packageName)
    }

    private fun installed(packageName: String): Map<String, Any?> {
        val info = try {
            if (Build.VERSION.SDK_INT >= 33) {
                pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(FULL.toLong()))
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, FULL)
            }
        } catch (e: PackageManager.NameNotFoundException) {
            return mapOf("installed" to false)
        } catch (e: Exception) {
            return mapOf("installed" to false, "installedError" to e.toString())
        }
        return mapOf(
            "installed" to true,
            "installedLabel" to info.applicationInfo?.loadLabel(pm)?.toString(),
            "installedVersionName" to info.versionName,
            "installedVersionCode" to info.longVersionCode,
            "installedRequested" to (info.requestedPermissions?.toList() ?: emptyList()),
        ) + signers(info.signingInfo, "installed")
    }

    // The keys the file (or the installed app) is signed with now, and every
    // key it has rotated through, as SHA-256 fingerprints. Android lets one
    // replace the other only when these match up.
    private fun signers(signing: SigningInfo?, prefix: String): Map<String, Any?> {
        fun key(name: String) = if (prefix.isEmpty()) name else prefix + name.replaceFirstChar { it.uppercase() }
        if (signing == null) return mapOf(key("signers") to null)
        val multiple = signing.hasMultipleSigners()
        val current = signing.apkContentsSigners?.map(::fingerprint) ?: emptyList()
        val history = if (multiple) {
            current
        } else {
            signing.signingCertificateHistory?.map(::fingerprint) ?: current
        }
        return mapOf(
            key("signers") to current,
            key("signerHistory") to history,
            key("multipleSigners") to multiple,
        )
    }

    private fun fingerprint(signature: Signature): String =
        MessageDigest.getInstance("SHA-256").digest(signature.toByteArray())
            .joinToString("") { "%02X".format(it) }

    // Strong access the app is built to ask for. Android gives none of it
    // unless the user switches it on in Settings.
    private fun strongAccess(info: PackageInfo): List<String> {
        val access = linkedSetOf<String>()
        info.services?.forEach { service ->
            when (service.permission) {
                "android.permission.BIND_ACCESSIBILITY_SERVICE" -> access += "accessibility"
                "android.permission.BIND_NOTIFICATION_LISTENER_SERVICE" -> access += "notificationAccess"
                "android.permission.BIND_INPUT_METHOD" -> access += "keyboard"
                "android.permission.BIND_VPN_SERVICE" -> access += "vpn"
            }
        }
        info.receivers?.forEach { receiver ->
            if (receiver.permission == "android.permission.BIND_DEVICE_ADMIN") access += "deviceAdmin"
        }
        return access.toList()
    }

    private fun archiveInfo(path: String, flags: Int): PackageInfo? = try {
        if (Build.VERSION.SDK_INT >= 33) {
            pm.getPackageArchiveInfo(path, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageArchiveInfo(path, flags)
        }
    } catch (e: Exception) {
        null
    }

    private fun iconPng(drawable: Drawable): ByteArray {
        val bitmap = Bitmap.createBitmap(ICON, ICON, Bitmap.Config.ARGB_8888)
        drawable.setBounds(0, 0, ICON, ICON)
        drawable.draw(Canvas(bitmap))
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        bitmap.recycle()
        return out.toByteArray()
    }

    private class TooLarge : Exception()

    companion object {
        /** No phone app comes near this; a bigger file is not copied. */
        private const val LARGEST = 1L shl 30

        private const val ICON = 144

        private const val FULL = PackageManager.GET_PERMISSIONS or
            PackageManager.GET_SIGNING_CERTIFICATES or
            PackageManager.GET_SERVICES or
            PackageManager.GET_RECEIVERS
    }
}
