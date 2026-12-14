package app.istiqamah.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class WidgetShalatProvider : HomeWidgetProvider() {
  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray,
    widgetData: SharedPreferences,
  ) {
    val aktivitas = HomeWidgetLaunchIntent.getActivity(
      context,
      com.ryanheise.audioservice.AudioServiceActivity::class.java,
    )
    appWidgetIds.forEach { id ->
      val views = RemoteViews(context.packageName, R.layout.widget_shalat)
      views.setOnClickPendingIntent(R.id.widget_container, aktivitas)
      views.setTextViewText(
        R.id.widget_shalat,
        widgetData.getString("shalat", null) ?: "Sholat berikutnya",
      )
      views.setTextViewText(
        R.id.widget_waktu,
        widgetData.getString("waktu", null) ?: "--:--",
      )
      views.setTextViewText(
        R.id.widget_streak,
        widgetData.getString("streak", null) ?: "Streak 0 hari",
      )
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}
