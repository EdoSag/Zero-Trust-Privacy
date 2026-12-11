package dev.sagron.zerotrustprivacy

import android.content.Context
import android.content.pm.PackageManager
import android.net.Uri

/**
 * Asks another Zero-Trust app how it is protected on this phone, through the
 * content provider every ZT app gets from Zero-Trust Core
 * (`bz.zerotrust.core.ZtStatusProvider`, authority `<package>.ztstatus`).
 * The app answers only apps signed with its own key. Read by
 * lib/account/app_protection.dart.
 */
object SuiteStatus {
    fun read(context: Context, packageName: String): Map<String, Any> {
        val pm = context.packageManager
        try {
            pm.getPackageInfo(packageName, 0)
        } catch (e: PackageManager.NameNotFoundException) {
            return mapOf("state" to "missing")
        }
        val same = try {
            pm.checkSignatures(context.packageName, packageName) == PackageManager.SIGNATURE_MATCH
        } catch (e: RuntimeException) {
            false
        }
        if (!same) return mapOf("state" to "other_signer")
        val authority = "$packageName.ztstatus"
        // The hook must be the app's own, not another app's that took its name.
        val provider = pm.resolveContentProvider(authority, 0)
        if (provider == null || provider.packageName != packageName) return mapOf("state" to "no_hook")
        val values = HashMap<String, String>()
        try {
            context.contentResolver.query(
                Uri.parse("content://$authority/status"), null, null, null, null,
            ).use { cursor ->
                if (cursor == null) return mapOf("state" to "no_answer")
                while (cursor.moveToNext()) {
                    val key = cursor.getString(0) ?: continue
                    val value = cursor.getString(1) ?: continue
                    values[key] = value
                }
            }
        } catch (e: RuntimeException) {
            return mapOf("state" to "no_answer")
        }
        return mapOf("state" to "ok", "values" to values)
    }
}
