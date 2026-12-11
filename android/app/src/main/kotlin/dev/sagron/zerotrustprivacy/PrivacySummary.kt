package dev.sagron.zerotrustprivacy

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri

/**
 * The privacy score and how many things there are to look at, for other
 * Zero-Trust apps on this phone (ZT Quests' privacy quest, ZT Family's
 * circle): never which findings or which apps. Kept on this phone only,
 * written each time the app works out the score, cleared at sign-out.
 * Read by lib/widget/privacy_summary.dart's channel.
 */
object PrivacySummary {
    const val PREFS = "zt_privacy_summary"

    fun publish(context: Context, score: Int, open: Int, checkedAt: Long) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("score", score.toString())
            .putString("open", open.toString())
            .putString("checked_at", checkedAt.toString())
            .apply()
    }

    fun clear(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear().apply()
    }
}

/**
 * Answers [PrivacySummary] at `content://<package>.summary/summary`, as
 * key/value rows, to apps signed with this app's key only; anyone else
 * gets nothing. Rows: score, open, checked_at (ms), summary (the answer's
 * version). Without a summary yet, only the version row.
 */
class PrivacySummaryProvider : ContentProvider() {
    override fun onCreate() = true

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? {
        val context = context ?: return null
        val caller = try {
            callingPackage
        } catch (e: SecurityException) {
            null
        } ?: return null
        val same = try {
            context.packageManager.checkSignatures(context.packageName, caller) ==
                PackageManager.SIGNATURE_MATCH
        } catch (e: RuntimeException) {
            false
        }
        if (!same) return null
        val cursor = MatrixCursor(arrayOf("key", "value"))
        val prefs = context.getSharedPreferences(PrivacySummary.PREFS, Context.MODE_PRIVATE)
        for ((key, value) in prefs.all) cursor.addRow(arrayOf(key, value.toString()))
        cursor.addRow(arrayOf("summary", "1"))
        return cursor
    }

    override fun getType(uri: Uri): String? = null

    override fun insert(uri: Uri, values: ContentValues?): Uri? =
        throw UnsupportedOperationException()

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException()

    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int = throw UnsupportedOperationException()
}
