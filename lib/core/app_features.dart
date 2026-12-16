import 'package:flutter/material.dart';

/// Aset ikon lokal yang tersedia di `assets/icons/`.
///
/// Ikon-ikon ini memakai ilustrasi berwarna, berbeda dengan Material Icons yang
/// berupa glip monokrom. Daftar ini jadi sumber tunggal supaya jalur aset tidak
/// tersebar di banyak file.
class AppIconAssets {
  const AppIconAssets._();

  static const quran = 'assets/icons/ic_quran.png';
  static const jadwalShalat = 'assets/icons/ic_jadwal_shalat.png';
  static const doa = 'assets/icons/ic_doa.png';
  static const tasbih = 'assets/icons/ic_tasbih.png';
  static const arahKiblat = 'assets/icons/ic_arah_kiblat.png';
  static const kabah = 'assets/icons/ic_kabah.png';
  static const calendar = 'assets/icons/ic_calendar.png';
  static const panduanShalat = 'assets/icons/ic_panduan_shalat.png';
  /// Ikon buku "Tuntunan Shalat Lengkap" (dokumen PDF dari pengguna).
  static const tuntunanShalat = 'assets/icons/ic_tuntunan_shalat.png';
  static const semua = 'assets/icons/ic_semua.png';
  static const bookmark = 'assets/icons/ic_bookmark.png';
  static const istiqamah = 'assets/icons/ic_istiqamah.png';
  static const pengingatSholat = 'assets/icons/ic_pengingat_sholat.png';
  static const riwayatSholat = 'assets/icons/ic_riwayat_sholat.png';
  static const statistikSholat = 'assets/icons/ic_statistik_sholat.png';
  static const ubahLokasi = 'assets/icons/ic_ubah_lokasi.png';
  static const kajian = 'assets/icons/ic_kajian.png';
  static const riwayatBacaan = 'assets/icons/ic_riwayat_bacaan.png';
  static const alarmAdzan = 'assets/icons/ic_alarm_adzan.png';
  static const kabarIslam = 'assets/icons/ic_kabar_islam.png';
  static const posisiBerdiri = 'assets/icons/ic_posisi_berdiri.png';
  static const posisiRuku = 'assets/icons/ic_posisi_ruku.png';
  static const posisiSujud = 'assets/icons/ic_posisi_sujud.png';
  static const posisiDuduk = 'assets/icons/ic_posisi_duduk.png';
  static const murottalPlay = 'assets/icons/play.png';
  static const murottalDownload = 'assets/icons/download.png';
  static const murottalSettings = 'assets/icons/settings.png';
}

/// Kelompok fitur, dipakai untuk mengelompokkan daftar di halaman
/// "Lihat Semua" sekaligus sebagai filter di pencarian global.
enum FeatureGroup {
  quran('Al-Qur\'an', Icons.menu_book_rounded, AppIconAssets.quran),
  ibadah('Sholat & Ibadah', Icons.mosque_rounded, AppIconAssets.jadwalShalat),
  doa('Doa & Dzikir', AppFeatures.doaGroupIcon, AppIconAssets.doa),
  waktu('Waktu & Navigasi', Icons.explore_rounded, AppIconAssets.arahKiblat),
  murottal('Murottal', Icons.headphones_rounded),
  kabar('Kabar', Icons.newspaper_rounded),
  lainnya('Lainnya', Icons.more_horiz_rounded);

  const FeatureGroup(this.label, this.icon, [this.iconAsset]);

  final String label;
  final IconData icon;

  /// Aset ikon berwarna kalau grup punya, kalau tidak memakai [icon].
  final String? iconAsset;
}

/// Satu fitur/halaman di dalam aplikasi.
///
/// Registry ini adalah sumber data tunggal: dipakai oleh halaman
/// "Lihat Semua" di beranda sekaligus oleh pencarian global, sehingga
/// fitur baru cukup ditambah di satu tempat agar muncul di dua-duanya.
class AppFeature {
  const AppFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.group,
    this.iconAsset,
    this.keywords = '',
  });

  final IconData icon;

  /// Aset ikon berwarna kalau fitur punya, kalau tidak memakai [icon].
  final String? iconAsset;
  final String title;
  final String subtitle;
  final String route;
  final FeatureGroup group;

  /// Kata kunci tambahan untuk pencarian, ditulis sebagai spasi
  /// terpisah (mis. "jadwal pengingat adzan").
  final String keywords;

  /// Seluruh teks yang perlu dicocokkan saat pencarian.
  String get _haystack =>
      '$title $subtitle $keywords ${group.label}'.toLowerCase();
}

/// Daftar lengkap fitur aplikasi, dikelompokkan per kategori.
class AppFeatures {
  const AppFeatures._();

  /// Fitur yang sengaja tidak ditampilkan di Semua Fitur maupun pencarian.
  /// Rutenya tetap ada di registry, jadi tautan langsung tetap berfungsi.
  static const Set<String> tersembunyi = {'Lanjut Baca'};

  /// Fitur yang boleh tampil di Beranda/Semua Fitur/pencarian.
  static List<AppFeature> get tampil =>
      all.where((f) => !tersembunyi.contains(f.title)).toList();

  /// Ikon untuk fitur Doa, dipakai seragam di semua tempat: grid akses cepat
  /// beranda, daftar fitur, baris hasil pencarian, dan halaman Pengaturan.
  ///
  /// Dipisah jadi konstanta supaya ikon tidak lagi tercecer di beberapa file
  /// dan bisa diganti satu kali bila ingin memakai simbol lain.
  static const IconData doaIcon = Icons.clean_hands_rounded;

  /// Ikon grup "Doa & Dzikir".
  static const IconData doaGroupIcon = doaIcon;

  static const List<AppFeature> all = [
    // --- Al-Qur'an -------------------------------------------------------
    AppFeature(
      icon: Icons.menu_book_rounded,
      iconAsset: AppIconAssets.quran,
      title: 'Al-Qur\'an',
      subtitle: '114 surah & 30 juz lengkap dengan terjemahan',
      route: '/quran',
      group: FeatureGroup.quran,
      keywords: 'surah juz baca quran kalam bacaan mushaf',
    ),
    AppFeature(
      icon: Icons.auto_stories_rounded,
      iconAsset: AppIconAssets.quran,
      title: 'Lanjut Baca',
      subtitle: 'Kembali ke ayat terakhir yang dibaca',
      route: '/quran',
      group: FeatureGroup.quran,
      keywords: 'terakhir terakhir dibaca continue terakhir bacaan',
    ),
    AppFeature(
      icon: Icons.bookmark_rounded,
      iconAsset: AppIconAssets.bookmark,
      title: 'Bookmark',
      subtitle: 'Ayat yang sudah kamu tandai',
      route: '/bookmark',
      group: FeatureGroup.quran,
      keywords: 'penanda ditandai simpan tersimpan favorit',
    ),
    AppFeature(
      icon: Icons.history_rounded,
      iconAsset: AppIconAssets.riwayatBacaan,
      title: 'Riwayat Bacaan',
      subtitle: 'Riwayat ayat yang pernah dibaca',
      route: '/reading-history',
      group: FeatureGroup.quran,
      keywords: 'riwayat history baca terakhir progres',
    ),
    // Catatan: entri "Pencarian" sengaja tidak ada di daftar ini.
    // Pencarian sudah punya kolom pencarian sendiri di beranda dan tombol
    // di halaman Al-Qur'an, jadi menampilkannya sebagai fitur hanya
    // menambah satu jalan lagi ke halaman yang sama.

    // --- Sholat & Ibadah -------------------------------------------------
    AppFeature(
      icon: Icons.access_time_rounded,
      iconAsset: AppIconAssets.jadwalShalat,
      title: 'Jadwal Shalat',
      subtitle: 'Waktu shalat lima waktu hari ini',
      route: '/prayer-times',
      group: FeatureGroup.ibadah,
      keywords: 'jadwal waktu solat muslim imam makkah waktu',
    ),
    AppFeature(
      icon: Icons.local_fire_department_rounded,
      iconAsset: AppIconAssets.istiqamah,
      title: 'Istiqamah',
      subtitle: 'Streak dan target ibadah harianmu',
      route: '/istiqamah',
      group: FeatureGroup.ibadah,
      keywords: 'streak target ibadah konsistensi harian sholat quran dzikir '
          'murottal kebiasaan',
    ),
    AppFeature(
      icon: Icons.notifications_active_rounded,
      iconAsset: AppIconAssets.pengingatSholat,
      title: 'Pengingat Sholat',
      subtitle: 'Notifikasi sebelum & sesudah waktu shalat',
      route: '/prayer-reminders',
      group: FeatureGroup.ibadah,
      keywords: 'pengingat notifikasi alarm adzan azan reminder',
    ),
    AppFeature(
      // Sengaja tidak memakai Icons.menu_book_rounded karena ikon itu dipakai
      // juga oleh fitur "Al-Qur'an". Dua ikon identik berdampingan di grid
      // membuat keduanya terlihat seperti fitur yang sama.
      icon: Icons.self_improvement_rounded,
      iconAsset: AppIconAssets.panduanShalat,
      title: 'Panduan Sholat',
      subtitle: 'Cara wudhu, syarat, dan tata cara tiap shalat',
      route: '/panduan-sholat',
      group: FeatureGroup.ibadah,
      keywords: 'panduan tatacara solat wudhu wudu rukun syarat '
          'rakaat takbir sujud ruku tasyahhud sunnah fardhu witir ikhlas',
    ),
    AppFeature(
      icon: Icons.book_rounded,
      iconAsset: AppIconAssets.tuntunanShalat,
      title: 'Tuntunan Shalat Lengkap',
      subtitle: 'Buku panduan shalat lengkap dalam bentuk PDF',
      route: '/tuntunan-shalat',
      group: FeatureGroup.ibadah,
      keywords: 'buku risalah tuntunan shalat lengkap pdf panduan fiqih',
    ),
    AppFeature(
      icon: Icons.history_toggle_off_rounded,
      iconAsset: AppIconAssets.riwayatSholat,
      title: 'Riwayat Sholat',
      subtitle: 'Catatan kehadiran shalat harian, mingguan, bulanan',
      route: '/prayer-history',
      group: FeatureGroup.ibadah,
      keywords: 'riwayat history kehadiran absen catatan statistics',
    ),
    AppFeature(
      icon: Icons.bar_chart_rounded,
      iconAsset: AppIconAssets.statistikSholat,
      title: 'Statistik Sholat',
      subtitle: 'Rekap absen shalat',
      route: '/prayer-statistics',
      group: FeatureGroup.ibadah,
      keywords: 'statistik chart grafik progres persen analysis',
    ),
    AppFeature(
      icon: Icons.location_on_outlined,
      iconAsset: AppIconAssets.ubahLokasi,
      title: 'Ubah Lokasi',
      subtitle: 'Pilih kota untuk jadwal shalat & kiblat',
      route: '/location',
      group: FeatureGroup.ibadah,
      keywords: 'lokasi kota kabupaten wilayah koordinat address',
    ),
    AppFeature(
      icon: Icons.alarm_rounded,
      iconAsset: AppIconAssets.alarmAdzan,
      title: 'Alarm Adzan',
      subtitle: 'Alarm azan untuk waktu shalat',
      route: '/adhan-alarm',
      group: FeatureGroup.ibadah,
      keywords: 'alarm adzan azan pengingat wakeup',
    ),

    // --- Doa & Dzikir ---------------------------------------------------
    AppFeature(
      icon: doaIcon,
      iconAsset: AppIconAssets.doa,
      title: 'Doa',
      subtitle: 'Kumpulan doa harian',
      route: '/doa',
      group: FeatureGroup.doa,
      keywords: 'doa munajat permintaan arab latin artinya',
    ),
    AppFeature(
      icon: Icons.radio_button_checked_rounded,
      iconAsset: AppIconAssets.tasbih,
      title: 'Tasbih',
      subtitle: 'Tasbih digital dengan penghitung',
      route: '/tasbih',
      group: FeatureGroup.doa,
      keywords: 'tasbih dzikir hitung hitungan zikir counter',
    ),

    // --- Waktu & Navigasi -----------------------------------------------
    AppFeature(
      icon: Icons.calendar_month_rounded,
      iconAsset: AppIconAssets.calendar,
      title: 'Kalender Hijriah',
      subtitle: 'Tanggal hijriah & jadwal bulanan',
      route: '/calendar',
      group: FeatureGroup.waktu,
      keywords: 'kalender hijriah hijri date tanggal bulan',
    ),
    AppFeature(
      icon: Icons.explore_rounded,
      iconAsset: AppIconAssets.arahKiblat,
      title: 'Arah Kiblat',
      subtitle: 'Menentukan arah kiblat dengan kompas',
      route: '/qiblat',
      group: FeatureGroup.waktu,
      keywords: 'kiblat qibla arah kompas compass arah kiblat',
    ),
    // --- Murottal --------------------------------------------------------
    AppFeature(
      icon: Icons.play_circle_outline_rounded,
      iconAsset: AppIconAssets.murottalPlay,
      title: 'Pemutar Murottal',
      subtitle: 'Dengarkan murattal ayat Al-Qur\'an',
      route: '/audio-player',
      group: FeatureGroup.murottal,
      keywords: 'murottal murattal audio dengar play pemutar recitation',
    ),
    AppFeature(
      icon: Icons.cloud_download_outlined,
      iconAsset: AppIconAssets.murottalDownload,
      title: 'Unduhan Murottal',
      subtitle: 'Kelola unduhan offline per surah',
      route: '/audio-downloads',
      group: FeatureGroup.murottal,
      keywords: 'unduhan download offline cache storage',
    ),
    AppFeature(
      icon: Icons.tune_rounded,
      iconAsset: AppIconAssets.murottalSettings,
      title: 'Pengaturan Murottal',
      subtitle: 'Sinkronisasi ayat, auto scroll, repeat, smart continue',
      route: '/audio-settings',
      group: FeatureGroup.murottal,
      keywords: 'pengaturan setelan audio sync scroll repeat continue',
    ),

    AppFeature(
      icon: Icons.newspaper_rounded,
      iconAsset: AppIconAssets.kabarIslam,
      title: 'Kabar Islam',
      subtitle: 'Berita terbaru dari Khazanah Republika',
      route: '/kabar-islam',
      group: FeatureGroup.kabar,
      keywords: 'berita kabar news khazanah republika haji zakat ulama islam',
    ),
    AppFeature(
      icon: Icons.video_library_rounded,
      iconAsset: AppIconAssets.kajian,
      title: 'Kajian',
      subtitle: 'Kumpulan ceramah dan video kajian Islami',
      route: '/kajian',
      group: FeatureGroup.kabar,
      keywords: 'ceramah video ustad ustadz tausiyah kajian lecture islam',
    ),
    // Catatan: entri "Pengaturan" sengaja tidak ada di daftar ini.
    // Pengaturan sudah punya tombol sendiri di bar atas beranda, jadi
    // menampilkannya lagi di sini hanya menambah satu cara lain untuk
    // mencapai halaman yang sama. Menghapus barisnya juga membuat kategori
    // "Lainnya" ikut hilang, karena [activeGroups] menyaring grup kosong.
  ];

  /// Fitur dalam satu [group] yang boleh tampil, urut sesuai [all].
  static List<AppFeature> inGroup(FeatureGroup group) =>
      tampil.where((f) => f.group == group).toList();

  /// Group yang benar-benar punya isi, supaya halaman "Lihat Semua" tidak
  /// menampilkan header kosong.
  static List<FeatureGroup> get activeGroups {
    final present = tampil.map((f) => f.group).toSet().toList();
    return FeatureGroup.values.where(present.contains).toList();
  }

  /// Judul fitur pada [route] tertentu.
  ///
  /// Dipakai beranda supaya nama yang tampil di sana sama persis dengan
  /// nama di "Semua Fitur". Sebelumnya beranda menuliskan namanya sendiri
  /// ("Jadwal Sholat", "Doa Harian") sementara registry menulis "Jadwal
  /// Shalat" dan "Doa", sehingga satu fitur punya dua nama berbeda.
  ///
  /// Mengembalikan [fallback] kalau rute-nya tidak ada di registry, supaya
  /// beranda tidak ikut gagal kalau ada entri yang belum terdaftar.
  static String judulUntukRute(String route, {required String fallback}) {
    for (final f in all) {
      if (f.route == route) return f.title;
    }
    return fallback;
  }

  /// Cari fitur berdasarkan kata kunci. Semua kata kunci harus ditemukan
  /// (AND) agar hasil relevan, dan urutan mengikuti tingkat kecocokan.
  static List<AppFeature> search(String query) {
    final terms = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (terms.isEmpty) return const [];

    // Skor: judul persis > judul diawali > kata kunci > deskripsi.
    final scored = <(int, AppFeature)>[];
    for (final f in tampil) {
      final hay = f._haystack;
      final title = f.title.toLowerCase();
      var score = 0;
      var matchedAll = true;
      for (final term in terms) {
        if (title == term) {
          score += 100;
        } else if (title.startsWith(term)) {
          score += 60;
        } else if (title.contains(term)) {
          score += 40;
        } else if (f.keywords.toLowerCase().contains(term)) {
          score += 25;
        } else if (hay.contains(term)) {
          score += 10;
        } else {
          matchedAll = false;
          break;
        }
      }
      if (matchedAll) scored.add((score, f));
    }

    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final s in scored) s.$2];
  }
}
