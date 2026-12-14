import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../activity/activity_service.dart';
import '../home/sholat_berikutnya.dart';
import '../prayer/providers/prayer_provider.dart';

/// Layanan pembaruan widget Android "Shalat & Streak".
///
/// Data dikirim ke SharedPreferences milik home_widget, lalu native
/// [WidgetShalatProvider] menggambar ulang RemoteViews dari data tersebut.
class WidgetShalatService {
  WidgetShalatService._();

  static const String _androidName = 'WidgetShalatProvider';
  static const String _qualifiedName = 'app.istiqamah.app.WidgetShalatProvider';

  static Future<void> perbarui() async {
    try {
      final berikutnya = hitungSholatBerikutnya(
        prayerProvider.times,
        DateTime.now(),
      );
      final streak = await ActivityService.streakDays();

      await HomeWidget.saveWidgetData<String>(
        'shalat',
        berikutnya?.nama ?? 'Jadwal belum tersedia',
      );
      await HomeWidget.saveWidgetData<String>(
        'waktu',
        berikutnya?.jam ?? '--:--',
      );
      await HomeWidget.saveWidgetData<String>(
        'streak',
        'Streak $streak hari',
      );
      await HomeWidget.updateWidget(
        name: _androidName,
        androidName: _androidName,
        qualifiedAndroidName: _qualifiedName,
      );
    } catch (e) {
      // Widget adalah pelengkap; kegagalannya tidak boleh mengganggu aplikasi.
      debugPrint('WidgetShalat gagal diperbarui: $e');
    }
  }
}
