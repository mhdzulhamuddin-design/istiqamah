import 'package:intl/intl.dart';

import 'hijri_date.dart';
import 'l10n/app_strings.dart';
import 'settings_provider.dart';

/// Satu agenda hijriah yang terjadi pada hari tertentu tiap tahun.
class _HijriEvent {
  const _HijriEvent({
    required this.month,
    required this.day,
    required this.title,
  });

  final int month;
  final int day;
  final String title;
}

/// Agenda yang ditampilkan di Beranda.
class AgendaHijriah {
  const AgendaHijriah({
    required this.title,
    required this.hijri,
    required this.gregorian,
    required this.daysUntil,
  });

  final String title;
  final String hijri;
  final String gregorian;

  /// 0 = hari ini, 1 = besok.
  final int daysUntil;

  String get countdownLabel {
    final s = AppStrings(SettingsProvider().bahasa.value);
    if (daysUntil == 0) return s.isEn ? 'Today' : 'Hari ini';
    if (daysUntil == 1) return s.isEn ? 'Tomorrow' : 'Besok';
    return s.isEn ? '$daysUntil days away' : '$daysUntil hari lagi';
  }
}

/// Mencari agenda hijriah yang paling dekat dari hari ini.
///
/// Semuanya dihitung lokal lewat [HijriDate] dan tabel Ummul Qura, jadi tetap
/// jalan tanpa internet dan tidak bergantung pada API kalender eksternal.
class HijriEvents {
  const HijriEvents._();

  static const List<_HijriEvent> _daftar = [
    _HijriEvent(month: 1, day: 1, title: 'Awal Tahun Baru Hijriah'),
    _HijriEvent(month: 1, day: 10, title: 'Asyura'),
    _HijriEvent(month: 3, day: 12, title: 'Maulid Nabi Muhammad ﷺ'),
    _HijriEvent(month: 7, day: 27, title: 'Isra Mi\'raj'),
    _HijriEvent(month: 8, day: 15, title: 'Nisfu Sya\'ban'),
    _HijriEvent(month: 9, day: 1, title: 'Awal Ramadan'),
    _HijriEvent(month: 9, day: 17, title: 'Nuzulul Qur\'an'),
    _HijriEvent(month: 10, day: 1, title: 'Idul Fitri'),
    _HijriEvent(month: 12, day: 8, title: 'Yaumul Tarwiyah'),
    _HijriEvent(month: 12, day: 9, title: 'Wukuf di Arafah'),
    _HijriEvent(month: 12, day: 10, title: 'Idul Adha'),
    _HijriEvent(month: 12, day: 11, title: 'Hari Tasyrik'),
    _HijriEvent(month: 12, day: 12, title: 'Hari Tasyrik'),
    _HijriEvent(month: 12, day: 13, title: 'Hari Tasyrik'),
  ];

  /// Judul agenda yang jatuh tepat pada [tanggal], atau null kalau tidak ada.
  ///
  /// Dipakai kalender untuk memberi keterangan pada tanggal terpilih sekaligus
  /// pada ringkasan "hari ini", supaya keduanya memakai daftar yang sama.
  static String? judulPada(DateTime tanggal) {
    final hijri = HijriDate.fromGregorian(tanggal);
    for (final event in _daftar) {
      if (event.month == hijri.month && event.day == hijri.day) {
        return event.title;
      }
    }
    return null;
  }

  /// Agenda terdekat dalam rentang waktu tertentu, atau null kalau tidak ada.
  static AgendaHijriah? berikutnya({DateTime? now}) {
    final hariIni = now ?? DateTime.now();
    for (var offset = 0; offset < 400; offset++) {
      final tanggal =
          DateTime(hariIni.year, hariIni.month, hariIni.day + offset);
      final hijri = HijriDate.fromGregorian(tanggal);
      for (final event in _daftar) {
        if (event.month == hijri.month && event.day == hijri.day) {
          return AgendaHijriah(
            title: event.title,
            hijri: hijri.label,
            gregorian: DateFormat('d MMM yyyy', 'id_ID').format(tanggal),
            daysUntil: offset,
          );
        }
      }
    }
    return null;
  }
}
