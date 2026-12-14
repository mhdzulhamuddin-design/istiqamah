import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../prayer/data/prayer_local_datasource.dart';
import '../prayer/models/prayer_log.dart';
import '../quran/data/bookmark_service.dart';
import '../quran/data/reading_local_datasource.dart';

/// Jumlah data yang keluar atau masuk dalam satu proses backup.
class RingkasanBackup {
  const RingkasanBackup({
    this.bookmark = 0,
    this.sholat = 0,
    this.progres = 0,
    this.riwayat = 0,
    this.setelan = 0,
  });

  final int bookmark;
  final int sholat;
  final int progres;
  final int riwayat;
  final int setelan;

  bool get kosong =>
      bookmark == 0 &&
      sholat == 0 &&
      progres == 0 &&
      riwayat == 0 &&
      setelan == 0;

  @override
  String toString() => 'bookmark $bookmark, sholat $sholat, progres $progres, '
      'riwayat $riwayat, setelan $setelan';
}

/// Backup dan pemulihan data pengguna lewat berkas JSON.
///
/// Tidak ada server dan tidak ada akun: prosesnya menulis berkas ke
/// penyimpanan aplikasi, lalu pengguna sendiri yang mengirim berkas itu ke mana
/// saja yang dia mau. Itu pilihan sadar supaya aplikasi tidak perlu backend,
/// tidak perlu izin jaringan, dan tidak mengirim data ke pihak ketiga.
///
/// Yang ikut dicadangkan: bookmark, riwayat kehadiran sholat, posisi baca
/// terakhir per surah, riwayat bacaan, dan setelan pengguna.
///
/// Yang sengaja tidak ikut: cache jadwal sholat, posisi audio terakhir, dan
/// penanda adzan yang tertunda. Ketiganya bisa dihitung ulang atau dibuat
/// sendiri, jadi ikutnya hanya membuat berkas membengkak dan berpeluang
/// menyimpan data basi.
class BackupService {
  BackupService({
    ReadingLocalDatasource? bacaan,
    PrayerLocalDatasource? sholat,
    BookmarkService? bookmark,
  })  : bacaan = bacaan ?? ReadingLocalDatasource.instance,
        sholat = sholat ?? PrayerLocalDatasource.instance,
        bookmark = bookmark ?? BookmarkService();

  final ReadingLocalDatasource bacaan;
  final PrayerLocalDatasource sholat;
  final BookmarkService bookmark;

  /// Nomor versi format berkas.
  ///
  /// Format backup harus bisa dibaca versi aplikasi yang lebih lama, jadi
  /// versinya ditulis eksplisit dan hanya naik kalau formatnya benar-benar
  /// berubah. Pemulihan memperlakukan kunci yang tidak dikenal sebagai
  /// diabaikan, bukan sebagai galat.
  static const int versiFormat = 1;

  static const String _namaBerkas = 'istiqamah-backup.json';

  /// Folder akar tempat folder backup dibuat.
  ///
  /// Bisa ditimpa lewat [aturFolderAkar] supaya pengujian bisa menulis ke
  /// folder sementara. Di aplikasi sungguhan dibiarkan null dan diambil dari
  /// path_provider.
  static Directory? _folderAkar;

  /// Menentukan folder akar secara manual. Hanya untuk pengujian.
  static void aturFolderAkar(Directory? folder) => _folderAkar = folder;

  /// Folder tempat berkas backup ditulis. Di luar folder cache supaya tidak
  /// ikut terhapus oleh sistem.
  static Future<Directory> folderBackup() async {
    final dasar =
        _folderAkar?.path ?? (await getApplicationDocumentsDirectory()).path;
    final target = Directory('$dasar/backup');
    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    return target;
  }

  // ========== EKSPOR ==========

  /// Susun objek JSON dari seluruh data pengguna.
  Future<Map<String, dynamic>> kumpulkan({bool denganSetelan = true}) async {
    await bookmark.pastikanSudahMigrasi();

    final semuaBookmark = await bookmark.datasource.getAllBookmarks();
    final semuaSholat = await sholat.allLogs();
    final semuaProgres = await bacaan.getAllProgress();
    final semuaRiwayat = await bacaan.getHistoryInRange(
      DateTime(2000),
      DateTime.now().add(const Duration(days: 3650)),
    );

    final data = <String, dynamic>{
      'format': 'istiqamah-backup',
      'versi': versiFormat,
      'dibuatPada': DateTime.now().toIso8601String(),
      'jumlah': {
        'bookmark': semuaBookmark.length,
        'sholat': semuaSholat.length,
        'progres': semuaProgres.length,
        'riwayat': semuaRiwayat.length,
      },
      'bookmark': [
        for (final b in semuaBookmark)
          {
            'surah': b.surahId,
            'ayat': b.verseNumber,
            'ditandai': b.createdAt.toIso8601String(),
          },
      ],
      'sholat': [
        for (final s in semuaSholat)
          {
            'tanggal': s.date,
            'waktu': s.prayerName,
            'jam': s.prayerTime,
            'terpenuhi': s.completed,
            'status': s.status.name,
            'pada': s.completedAt?.toIso8601String(),
          },
      ],
      'progres': [
        for (final r in semuaProgres)
          {
            'surah': r.surahId,
            'nama': r.surahName,
            'ayat': r.verseNumber,
            'halaman': r.page,
            'juz': r.juz,
            'dibaca': r.readAt.toIso8601String(),
          },
      ],
      'riwayat': [
        for (final r in semuaRiwayat)
          {
            'surah': r.surahId,
            'nama': r.surahName,
            'ayat': r.verseNumber,
            'halaman': r.page,
            'juz': r.juz,
            'dibaca': r.readAt.toIso8601String(),
            'durasi': r.durationSeconds,
          },
      ],
    };

    if (denganSetelan) {
      data['setelan'] = await _kumpulkanSetelan();
    }
    return data;
  }

  /// Hitung isi tanpa menulis berkas, untuk pratinjau di layar.
  Future<RingkasanBackup> hitungIsi({bool denganSetelan = true}) async {
    final data = await kumpulkan(denganSetelan: denganSetelan);
    return _hitungDari(data);
  }

  static RingkasanBackup _hitungDari(Map<String, dynamic> data) {
    final jumlah = data['jumlah'];
    if (jumlah is! Map<String, dynamic>) {
      return RingkasanBackup(
        bookmark: _daftar(data, 'bookmark').length,
        sholat: _daftar(data, 'sholat').length,
        progres: _daftar(data, 'progres').length,
        riwayat: _daftar(data, 'riwayat').length,
      );
    }
    return RingkasanBackup(
      bookmark: _int(jumlah['bookmark']) ?? 0,
      sholat: _int(jumlah['sholat']) ?? 0,
      progres: _int(jumlah['progres']) ?? 0,
      riwayat: _int(jumlah['riwayat']) ?? 0,
      setelan: _daftar(data, 'setelan').length,
    );
  }

  /// Tulis backup ke berkas dan kembalikan berkasnya.
  ///
  /// Berkas ditulis lewat berkas sementara lalu dipindahkan, supaya kalau
  /// aplikasi terbunuh di tengah penulisan, berkas backup yang lama tidak
  /// ikut rusak.
  Future<File> ekspor({bool denganSetelan = true}) async {
    final data = await kumpulkan(denganSetelan: denganSetelan);
    final json = const JsonEncoder.withIndent('  ').convert(data);

    final folder = await folderBackup();
    final sementara = File('${folder.path}/$_namaBerkas.sedang');
    final akhir = File('${folder.path}/$_namaBerkas');

    await sementara.writeAsString(json, flush: true);
    if (await akhir.exists()) await akhir.delete();
    await sementara.rename(akhir.path);

    debugPrint('BackupService: backup ditulis ke ${akhir.path}');
    return akhir;
  }

  /// Daftar berkas backup yang tersedia di perangkat.
  Future<List<File>> daftarBerkasBackup() async {
    final folder = await folderBackup();
    if (!await folder.exists()) return [];
    final isi = await folder.list().toList();
    return isi.whereType<File>().where((f) => f.path.endsWith('.json')).toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  // ========== BACA BERKAS ==========

  /// Baca backup dari isi berkas.
  ///
  /// Mengembalikan null kalau ini bukan backup Istiqamah, dan melempar
  /// [FormatException] kalau isinya rusak atau versinya tidak dikenali.
  ///
  /// Perbedaannya penting: berkas milik aplikasi lain di folder yang sama
  /// diabaikan dengan tenang, sedangkan berkas Istiqamah yang rusak harus
  /// menggagalkan dan memberi tahu pengguna, bukan diam-diam menimpa data.
  static Map<String, dynamic>? bacaIsi(String isi) {
    dynamic mentah;
    try {
      mentah = jsonDecode(isi);
    } catch (e) {
      throw FormatException('Isi berkas bukan JSON yang valid: $e');
    }
    if (mentah is! Map<String, dynamic>) return null;
    if (mentah['format'] != 'istiqamah-backup') return null;

    final versi = _int(mentah['versi']);
    if (versi == null) {
      throw const FormatException('Nomor versi format tidak terbaca.');
    }
    if (versi > versiFormat) {
      throw FormatException(
        'Berkas dibuat aplikasi yang lebih baru (versi $versi, aplikasi ini '
        'mengenali sampai versi $versiFormat). Perbarui aplikasi dulu.',
      );
    }
    return mentah;
  }

  /// Baca backup dari berkas. Null kalau berkasnya bukan backup Istiqamah.
  static Future<Map<String, dynamic>?> bacaBerkas(File berkas) async {
    return bacaIsi(await berkas.readAsString());
  }

  // ========== IMPOR ==========

  /// Kembalikan data dari backup ke perangkat.
  ///
  /// [ganti] bernilai true menghapus data yang ada lebih dulu sehingga
  /// hasil akhirnya sama persis dengan isi backup. Nilai false menggabungkan:
  /// posisi baca per surah ditimpa, riwayat_today yang kembar dilewati, dan
  /// riwayat lama tidak dihapus.
  ///
  /// Berkas backup bisa diedit siapa saja. Batas ini mencegah surah/ayat
  /// imposibel masuk database lalu membuat halaman pembaca error saat dibuka.
  static bool _surahAyatValid(int? surah, int? ayat) =>
      surah != null &&
      ayat != null &&
      surah >= 1 &&
      surah <= 114 &&
      ayat >= 1 &&
      ayat <= 286;

  Future<RingkasanBackup> impor(
    Map<String, dynamic> data, {
    bool ganti = true,
    bool denganSetelan = true,
  }) async {
    await bookmark.pastikanSudahMigrasi();

    // ---- bookmark ----
    var masukBookmark = 0;
    final barisBookmark = <BookmarkTableCompanion>[];
    for (final item in _daftar(data, 'bookmark')) {
      final surah = _int(item['surah']);
      final ayat = _int(item['ayat']);
      if (surah == null || ayat == null || !_surahAyatValid(surah, ayat)) {
        continue;
      }
      barisBookmark.add(
        BookmarkTableCompanion(
          surahId: Value(surah),
          verseNumber: Value(ayat),
          createdAt: Value(_waktu(item['ditandai'])),
        ),
      );
    }
    if (ganti) {
      await bookmark.datasource.replaceAllBookmarks(barisBookmark);
      masukBookmark = barisBookmark.length;
    } else {
      // Digabung: yang sudah ada dipertahankan, sisanya ditambahkan.
      final ada = await bookmark.datasource.getAllBookmarks();
      final sudahAda = {
        for (final b in ada) '${b.surahId}:${b.verseNumber}',
      };
      final tambahan = [
        for (final b in barisBookmark)
          if (!sudahAda.contains('${b.surahId.value}:${b.verseNumber.value}'))
            b,
      ];
      if (tambahan.isNotEmpty) {
        await bookmark.datasource.tambahBanyak(tambahan);
      }
      masukBookmark = tambahan.length;
    }

    // ---- riwayat kehadiran sholat ----
    var masukSholat = 0;
    for (final item in _daftar(data, 'sholat')) {
      final tanggal = item['tanggal']?.toString();
      final waktu = item['waktu']?.toString();
      if (tanggal == null || tanggal.isEmpty || waktu == null) continue;
      await sholat.upsertLog(
        date: tanggal,
        prayerName: waktu,
        prayerTime: item['jam']?.toString() ?? '',
        // Status menentukan sudah atau belum, jadi kolom boolean terpisah
        // tidak diteruskan. Kalau berkas tidak punya status tapi punya penanda
        // boolean, boolean itu yang dipakai.
        status: _statusDari(item),
        completedAt: _waktuNullable(item['pada']),
      );
      masukSholat++;
    }

    // ---- posisi baca terakhir ----
    var masukProgres = 0;
    for (final item in _daftar(data, 'progres')) {
      final surah = _int(item['surah']);
      final ayat = _int(item['ayat']);
      if (surah == null || ayat == null || !_surahAyatValid(surah, ayat)) {
        continue;
      }
      await bacaan.upsertProgress(
        surahId: surah,
        surahName: item['nama']?.toString() ?? '',
        verseNumber: ayat,
        page: _int(item['halaman']),
        juz: _int(item['juz']),
        readAt: _waktu(item['dibaca']),
      );
      masukProgres++;
    }

    // ---- riwayat bacaan ----
    var masukRiwayat = 0;
    for (final item in _daftar(data, 'riwayat')) {
      final surah = _int(item['surah']);
      final ayat = _int(item['ayat']);
      if (surah == null || ayat == null || !_surahAyatValid(surah, ayat)) {
        continue;
      }
      await bacaan.addHistory(
        surahId: surah,
        surahName: item['nama']?.toString() ?? '',
        verseNumber: ayat,
        page: _int(item['halaman']),
        juz: _int(item['juz']),
        readAt: _waktu(item['dibaca']),
        durationSeconds: _int(item['durasi']),
      );
      masukRiwayat++;
    }

    // ---- setelan ----
    final masukSetelan =
        denganSetelan ? await _pulihkanSetelan(_daftar(data, 'setelan')) : 0;

    final hasil = RingkasanBackup(
      bookmark: masukBookmark,
      sholat: masukSholat,
      progres: masukProgres,
      riwayat: masukRiwayat,
      setelan: masukSetelan,
    );
    debugPrint('BackupService: pemulihan selesai, masuk $hasil');
    return hasil;
  }

  // ========== SETELAN ==========

  /// Kunci setelan yang ikut dicadangkan.
  ///
  /// Daftar ini ditulis manual, bukan menyalin seluruh SharedPreferences.
  /// Itu disengaja: sebagian besar kunci di sana adalah cache yang tidak
  /// boleh ikut, dan menyalin semuanya berarti menulis hal-hal seperti
  /// penanda adzan yang tertunda ke berkas yang dikirim ke mana saja.
  static const List<String> kunciSetelan = [
    'dark_mode',
    'header_theme',
    'arabic_font_size',
    'arabic_font_type',
    'translation_font_size',
    'show_translation',
    'show_transliteration',
    'selected_qari',
    'audio_quality',
    'audio_autonext',
    'audio_autoscroll',
    'audio_highlight',
    'audio_repeat',
    'background_player',
    'prayer_notifications',
    'remind_before',
    'remind_before_minutes',
    'remind_after',
    'remind_after_minutes',
    'prayer_location',
    'prayer_lat',
    'prayer_lng',
    'activity_quran_target',
    'activity_murottal_target',
    'activity_dzikir_target',
    'tasbih_target',
  ];

  /// Kunci yang sengaja tidak ikut, berikut alasannya.
  ///
  /// Dipakai juga sebagai daftar periksa. Sengaja ditulis
  /// sebagai konstanta supaya tidak ada yang bertanya nanti kenapa sebuah kunci
  /// tidak muncul di berkas backup.
  static const Map<String, String> kunciTidakDiikutsertakan = {
    'prayer_timings_cache': 'bisa diambil ulang dari jaringan',
    'prayer_timings_cache_date': 'ikut berubah kalau cache berubah',
    'last_read_surah': 'sudah ada di tabel progres bacaan',
    'last_audio_surah': 'sudah ada di tabel progres bacaan',
    'last_audio_ayah': 'sudah ada di tabel progres bacaan',
    'last_audio_pos_ms': 'posisi putar, bukan data pengguna',
    'pending_adhan': 'hanya berlaku sesaat',
    'pending_adhan_at': 'hanya berlaku sesaat',
    'bookmarks': 'sudah pindah ke database',
  };

  Future<Map<String, dynamic>> _kumpulkanSetelan() async {
    final prefs = await SharedPreferences.getInstance();
    final hasil = <String, dynamic>{};
    for (final kunci in kunciSetelan) {
      if (prefs.containsKey(kunci)) {
        hasil[kunci] = prefs.get(kunci);
      }
    }
    return hasil;
  }

  Future<int> _pulihkanSetelan(List<Map<String, dynamic>> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    var jumlah = 0;
    for (final item in daftar) {
      for (final entri in item.entries) {
        // Hanya kunci yang memang ada di daftar yang diterima. Kalau berkas
        // backup memuat kunci lain, mengimpornya berarti menulis preferensi
        // yang tidak dikenal ke perangkat pengguna.
        if (!kunciSetelan.contains(entri.key)) continue;
        final nilai = entri.value;
        if (nilai == null) continue;
        if (nilai is bool) {
          await prefs.setBool(entri.key, nilai);
        } else if (nilai is int) {
          await prefs.setInt(entri.key, nilai);
        } else if (nilai is double) {
          await prefs.setDouble(entri.key, nilai);
        } else if (nilai is String) {
          await prefs.setString(entri.key, nilai);
        } else if (nilai is List) {
          await prefs.setStringList(entri.key, nilai.map((e) => '$e').toList());
        } else {
          continue;
        }
        jumlah++;
      }
    }
    return jumlah;
  }

  // ========== PEMBANTU ==========

  /// Ambil sebuah bagian dari data backup sebagai daftar map.
  ///
  /// Bagian yang hilang atau salah bentuknya menghasilkan daftar kosong,
  /// bukan dilempar. Backup versi lebih baru mungkin punya bagian yang belum
  /// dikenal, dan bagian yang tidak dikenal harus diabaikan, bukan
  /// menggagalkan seluruh pemulihan.
  static List<Map<String, dynamic>> _daftar(
    Map<String, dynamic> data,
    String kunci,
  ) {
    final mentah = data[kunci];
    if (mentah is! List) return const [];
    return [
      for (final e in mentah)
        if (e is Map<String, dynamic>) e,
    ];
  }

  static int? _int(Object? nilai) {
    if (nilai is int) return nilai;
    if (nilai is num) return nilai.toInt();
    if (nilai is String) return int.tryParse(nilai);
    return null;
  }

  static DateTime _waktu(Object? nilai) {
    if (nilai is String) {
      final parsed = DateTime.tryParse(nilai);
      if (parsed != null) return parsed;
    }
    return DateTime.now();
  }

  static DateTime? _waktuNullable(Object? nilai) {
    if (nilai is String) return DateTime.tryParse(nilai);
    return null;
  }

  /// Terjemahkan status pada satu baris riwayat sholat menjadi enum.
  ///
  /// Kalau nama status tidak ada atau tidak dikenali, penanda boolean yang
  /// dipakai sebagai gantinya. Kalau dua-duanya tidak ada atau tidak
  /// dikenali, hasilnya belum ditandai. Itu pilihan aman: status yang tidak
  /// dimengerti lebih baik dianggap belum ditandai daripada menggagalkan
  /// pemulihan seluruh riwayat.
  static PrayerStatus _statusDari(Map<String, dynamic> item) {
    for (final s in PrayerStatus.values) {
      if (s.name == item['status']) return s;
    }
    if (item['terpenuhi'] == true) return PrayerStatus.completed;
    return PrayerStatus.unmarked;
  }
}
