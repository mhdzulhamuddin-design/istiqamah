import 'package:flutter/material.dart';

import '../../core/app_features.dart';

/// Akses cepat di beranda: sembilan lingkaran ikon, tiga baris empat kolom.
class QuickAction {
  const QuickAction(
    this.icon,
    this.label,
    this.route, {
    this.iconAsset,
  });

  final IconData icon;

  /// Aset ikon berwarna kalau tersedia, kalau tidak memakai [icon].
  final String? iconAsset;
  final String label;
  final String route;
}

class QuickActions {
  const QuickActions._();

  /// Nama yang dipakai kalau rute-nya ternyata tidak ada di registry.
  ///
  /// Fallback dipakai hanya sebagai jaring pengaman. Kalau sebuah nama
  /// muncul di sini saat aplikasi berjalan, berarti ada fitur yang
  ///CONDITIONAL: ditulis di beranda tapi lupa didaftarkan di [AppFeatures],
  /// dan pengujian [quickActions.memakaiJudulRegistry] akan gagal.
  static const String _cadanganSemua = 'Semua';

  /// Baris 1: yang paling sering dipakai.
  /// Baris 2: pelengkap waktu dan navigasi.
  ///
  /// Label diambil dari [AppFeatures.judulUntukRute], bukan ditulis manual,
  /// supaya nama yang tampil di beranda tidak pernah berbeda dari nama yang
  /// sama di halaman "Semua Fitur".
  ///
  /// Label boleh pecah jadi dua baris. Lebar satu sel hanya muat sekitar 15
  /// karakter, jadi nama seperti "Kalender Hijriah" atau "Panduan Sholat"
  /// akan terpotong ellipsis kalau dipaksa satu baris.
  static final List<QuickAction> all = [
    QuickAction(
      Icons.auto_stories_rounded,
      AppFeatures.judulUntukRute('/quran', fallback: 'Al-Qur\'an'),
      '/quran',
      iconAsset: AppIconAssets.quran,
    ),
    QuickAction(
      Icons.mosque_rounded,
      AppFeatures.judulUntukRute('/prayer-times', fallback: 'Jadwal Shalat'),
      '/prayer-times',
      iconAsset: AppIconAssets.jadwalShalat,
    ),
    QuickAction(
      AppFeatures.doaIcon,
      AppFeatures.judulUntukRute('/doa', fallback: 'Doa'),
      '/doa',
      iconAsset: AppIconAssets.doa,
    ),
    QuickAction(
      Icons.radio_button_checked_rounded,
      AppFeatures.judulUntukRute('/tasbih', fallback: 'Tasbih'),
      '/tasbih',
      iconAsset: AppIconAssets.tasbih,
    ),
    QuickAction(
      Icons.calendar_month_rounded,
      AppFeatures.judulUntukRute('/calendar', fallback: 'Kalender Hijriah'),
      '/calendar',
      iconAsset: AppIconAssets.calendar,
    ),
    QuickAction(
      Icons.explore_rounded,
      AppFeatures.judulUntukRute('/qiblat', fallback: 'Arah Kiblat'),
      '/qiblat',
      iconAsset: AppIconAssets.arahKiblat,
    ),
    QuickAction(
      Icons.self_improvement_rounded,
      AppFeatures.judulUntukRute('/panduan-sholat', fallback: 'Panduan Sholat'),
      '/panduan-sholat',
      iconAsset: AppIconAssets.panduanShalat,
    ),
    QuickAction(
      Icons.book_rounded,
      AppFeatures.judulUntukRute(
        '/tuntunan-shalat',
        fallback: 'Tuntunan Shalat',
      ),
      '/tuntunan-shalat',
      iconAsset: AppIconAssets.tuntunanShalat,
    ),
    const QuickAction(
      Icons.grid_view_rounded,
      _cadanganSemua,
      '/all-features',
      iconAsset: AppIconAssets.semua,
    ),
  ];

  /// Hanya labelnya, untuk dipakai pratinjau dan pengujian.
  static List<String> get labels => all.map((e) => e.label).toList();
}
