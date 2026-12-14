import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../activity/activity_service.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/providers/prayer_provider.dart';

/// Menulis ringkasan ibadah hari ini ke data widget Android.
///
/// Widget dibaca oleh [WidgetIbadahProvider] di sisi native. Sumber angkanya
/// sama dengan kartu Aktivitas di Beranda, jadi tidak ada hitungan ganda.
class WidgetIbadahService {
  WidgetIbadahService._();

  static const String _androidName = 'WidgetIbadahProvider';
  static const String _qualifiedName = 'app.istiqamah.app.WidgetIbadahProvider';

  static Future<void> perbarui() async {
    try {
      final aktivitas = ActivityService.todaySync();
      final selesai = prayerProvider.completedToday;
      final total = PrayerNames.total;

      await HomeWidget.saveWidgetData<int>('shalat_selesai', selesai);
      await HomeWidget.saveWidgetData<int>('shalat_total', total);
      await HomeWidget.saveWidgetData<int>('quran_ayat', aktivitas.quranAyat);
      await HomeWidget.saveWidgetData<int>('dzikir', aktivitas.dzikir);
      await HomeWidget.saveWidgetData<String>(
        'murottal',
        '${aktivitas.murottalMinutes} menit',
      );

      await HomeWidget.updateWidget(
        name: _androidName,
        androidName: _androidName,
        qualifiedAndroidName: _qualifiedName,
      );
    } catch (e) {
      // Widget adalah pelengkap; kegagalannya tidak boleh mengganggu aplikasi.
      debugPrint('WidgetIbadah gagal diperbarui: $e');
    }
  }
}
