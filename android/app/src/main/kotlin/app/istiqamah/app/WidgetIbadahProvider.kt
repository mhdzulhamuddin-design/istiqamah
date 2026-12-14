package app.istiqamah.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class WidgetIbadahProvider : HomeWidgetProvider() {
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
    val selesai = widgetData.getInt("shalat_selesai", 0)
    val total = widgetData.getInt("shalat_total", 5).coerceAtLeast(1)
    val persen = (selesai * 100) / total

    appWidgetIds.forEach { id ->
      val views = RemoteViews(context.packageName, R.layout.widget_ibadah)
      views.setOnClickPendingIntent(R.id.widget_ibadah_container, aktivitas)

      views.setTextViewText(
        R.id.ibadah_shalat,
        "$selesai/$total shalat",
      )
      views.setTextViewText(
        R.id.ibadah_quran,
        "${widgetData.getInt("quran_ayat", 0)} ayat",
      )
      views.setTextViewText(
        R.id.ibadah_dzikir,
        "${widgetData.getInt("dzikir", 0)} kali",
      )
      views.setTextViewText(
        R.id.ibadah_murottal,
        widgetData.getString("murottal", null) ?: "0 menit",
      )
      views.setTextViewText(R.id.ibadah_persen, "$persen%")
      views.setProgressBar(R.id.ibadah_progress, 100, persen, false)

      appWidgetManager.updateAppWidget(id, views)
    }
  }
}
