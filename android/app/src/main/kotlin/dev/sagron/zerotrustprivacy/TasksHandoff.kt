package dev.sagron.zerotrustprivacy

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import bz.zerotrust.core.ZtIntents

/**
 * "Fix later" and letter reminders: a text share sent only to ZT Tasks,
 * whose editor opens filled in and saves nothing until Save. The day the
 * task is due rides along as [EXTRA_DUE] (yyyy-MM-dd).
 */
object TasksHandoff {
    private const val TASKS = "dev.sagron.zerotrusttasks"
    /** The suite's name, from Core's one list. */
    private const val EXTRA_DUE = ZtIntents.EXTRA_DUE

    fun add(activity: Activity, subject: String?, text: String?, due: String?): Boolean {
        if (subject.isNullOrBlank()) return false
        val intent = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .setPackage(TASKS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            .putExtra(Intent.EXTRA_SUBJECT, subject.take(500))
            .putExtra(Intent.EXTRA_TEXT, (text ?: subject).take(10_000))
        if (due != null) intent.putExtra(EXTRA_DUE, due)
        return try {
            activity.startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: SecurityException) {
            false
        }
    }
}
