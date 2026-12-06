package dev.sagron.zerotrustprivacy

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

/**
 * The home screen widget: the privacy score and how many things there are
 * to look at, never which ones. Its words come from the app (Dart), in the
 * app's language, and are kept only while a widget is placed.
 */
class ScoreWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    // The last widget was removed: nothing is kept for it.
    override fun onDisabled(context: Context) {
        prefs(context).edit().clear().apply()
    }

    companion object {
        private const val PREFS = "zt_privacy_widget"

        private fun prefs(context: Context) =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        private fun ids(context: Context): IntArray =
            AppWidgetManager.getInstance(context)
                .getAppWidgetIds(ComponentName(context, ScoreWidget::class.java))

        /** Shows the score on every placed widget. False when none is placed. */
        fun show(context: Context, score: Int, title: String, open: String, checked: String): Boolean {
            val ids = ids(context)
            if (ids.isEmpty()) return false
            prefs(context).edit()
                .putInt("score", score)
                .putString("title", title)
                .putString("open", open)
                .putString("checked", checked)
                .apply()
            refresh(context, ids)
            return true
        }

        /** Signed out: back to "open the app to see the score". */
        fun clear(context: Context) {
            prefs(context).edit().clear().apply()
            refresh(context, ids(context))
        }

        private fun refresh(context: Context, ids: IntArray) {
            val manager = AppWidgetManager.getInstance(context)
            for (id in ids) manager.updateAppWidget(id, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val saved = prefs(context)
            val views = RemoteViews(context.packageName, R.layout.score_widget)
            if (saved.contains("score")) {
                views.setTextViewText(R.id.widget_title, saved.getString("title", ""))
                views.setTextViewText(R.id.widget_score, saved.getInt("score", 0).toString())
                views.setTextViewText(R.id.widget_open, saved.getString("open", ""))
                views.setTextViewText(R.id.widget_checked, saved.getString("checked", ""))
                views.setViewVisibility(R.id.widget_checked, View.VISIBLE)
            } else {
                views.setTextViewText(R.id.widget_title, context.getString(R.string.widget_title))
                views.setTextViewText(R.id.widget_score, "–")
                views.setTextViewText(R.id.widget_open, context.getString(R.string.widget_empty))
                views.setViewVisibility(R.id.widget_checked, View.GONE)
            }
            val open = PendingIntent.getActivity(
                context,
                1,
                Intent(context, MainActivity::class.java)
                    .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            return views
        }
    }
}
