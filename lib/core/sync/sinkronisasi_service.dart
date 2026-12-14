import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/prayer/data/prayer_local_datasource.dart';
import '../../features/prayer/models/prayer_log.dart';
import '../../features/quran/data/reading_local_datasource.dart';

/// Status sinkronisasi terakhir, untuk ditampilkan di Pengaturan.
enum StatusSinkron { belum, berjalan, berhasil, gagal }

/// Sinkronisasi data lokal ke Firestore.
///
/// Prinsip yang dipakai di seluruh kelas ini:
///
///  * **Offline-first.** Tidak ada operasi yang memblokir aplikasi. Semua
///    kegagalan ditangkap dan dicatat, tidak pernah dilempar sampai ke UI.
///  * **Last-write-wins per dokumen.** Setiap dokumen menyimpan `updatedAt`.
///    Saat penggabungan, dokumen dengan `updatedAt` lebih baru yang menang.
///  * **Penghapusan memakai nisan (tombstone).** Kalau tidak, bookmark yang
///    dihapus di satu perangkat akan muncul kembali dari perangkat lain pada
///    sinkron berikutnya. Nisan adalah dokumen dengan `deleted: true` beserta
///    waktu pengahapusan.
///
/// Dokumen di Firestore ditata seperti ini:
///
///     users/{uid}/bookmarks/{surahId}_{verseNumber}
///     users/{uid}/progress/{surahId}
///     users/{uid}/history/{readAt_millis}
///     users/{uid}/prayerLogs/{tanggal}_{sholat}
class SinkronisasiService {
  SinkronisasiService._({
    fs.FirebaseFirestore? firestore,
    ReadingLocalDatasource? bacaan,
    PrayerLocalDatasource? sholat,
  })  : _firestoreKustom = firestore,
        _bacaanKustom = bacaan,
        _sholatKustom = sholat;

  static final SinkronisasiService instance = SinkronisasiService._();

  /// Untuk pengujian: instensi dengan Firestore dan database sendiri.
  @visibleForTesting
  factory SinkronisasiService.forTesting({
    fs.FirebaseFirestore? firestore,
    ReadingLocalDatasource? bacaan,
    PrayerLocalDatasource? sholat,
  }) =>
      SinkronisasiService._(
          firestore: firestore, bacaan: bacaan, sholat: sholat);

  final fs.FirebaseFirestore? _firestoreKustom;
  final ReadingLocalDatasource? _bacaanKustom;
  final PrayerLocalDatasource? _sholatKustom;

  fs.FirebaseFirestore get _fs =>
      _firestoreKustom ?? fs.FirebaseFirestore.instance;
  ReadingLocalDatasource get _bacaan =>
      _bacaanKustom ?? ReadingLocalDatasource.instance;
  PrayerLocalDatasource get _sholat =>
      _sholatKustom ?? PrayerLocalDatasource.instance;

  /// Awalan untuk daftar ID yang terakhir tersinkron, per koleksi.
  ///
  /// Menyimpan ID (bukan isi dokumen) sudah cukup untuk menemukan penghapusan:
  /// ID yang ada di daftar lama tapi tidak ada lagi di perangkat berarti
  /// pengguna menghapusnya, jadi datanya harus dihapus juga di cloud.
  static const _kIdTersinkron = 'sync_ids_tersinkron';

  /// Nama koleksi yang ditulis di bawah `users/{uid}`.
  ///
  /// Diekspos supaya `PenghapusanAkun` bisa memverifikasi bahwa daftar
  /// penghapusannya sama. Kalau sinkronisasi menambah koleksi tanpa
  /// menambahkan nama itu ke sana, data pengguna akan menggantung di server
  /// selamanya tanpa ada tombol untuk menghapusnya — dan tidak ada tes yang
  /// bisa menangkapnya kalau keduanya tidak dibandingkan langsung.
  @visibleForTesting
  static const List<String> koleksiDitulis = <String>[
    'bookmarks',
    'progress',
    'history',
    'prayerLogs',
  ];

  StatusSinkron _status = StatusSinkron.belum;
  String? _pesanGalat;
  DateTime? _terakhirSinkron;

  StatusSinkron get status => _status;
  String? get pesanGalat => _pesanGalat;
  DateTime? get terakhirSinkron => _terakhirSinkron;

  bool _sedangBerjalan = false;
  bool get sedangBerjalan => _sedangBerjalan;

  /// Jalankan sinkronisasi penuh untuk [uid].
  ///
  /// Aman dipanggil berkali-kali: kalau sedang berjalan, panggilan kedua
  /// diabaikan supaya tidak ada dua proses yang menulis dokumen yang sama.
  Future<void> sinkronkan(String uid) async {
    if (_sedangBerjalan) return;
    _sedangBerjalan = true;
    _status = StatusSinkron.berjalan;
    _pesanGalat = null;

    try {
      await _gabungkanBookmark(uid);
      await _gabungkanProgres(uid);
      await _gabungkanRiwayat(uid);
      await _gabungkanLogSholat(uid);

      _status = StatusSinkron.berhasil;
      _terakhirSinkron = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
          'sync_terakhir', DateTime.now().millisecondsSinceEpoch);
    } catch (e, st) {
      // Kegagalan dicatat, tidak dilempar. Aplikasi harus tetap bisa dipakai
      // sepenuhnya tanpa jaringan.
      debugPrint('Sinkronisasi gagal: $e\n$st');
      _status = StatusSinkron.gagal;
      _pesanGalat = e.toString();
    } finally {
      _sedangBerjalan = false;
    }
  }

  Future<List<fs.QueryDocumentSnapshot<Map<String, dynamic>>>> _dokumen(
    String uid,
    String nama,
  ) async {
    final hasil = await _fs.collection('users').doc(uid).collection(nama).get();
    return hasil.docs;
  }

  // ============ BOOKMARK ============

  Future<void> _gabungkanBookmark(String uid) async {
    final lokal = await _bacaan.getAllBookmarks();
    final lokalIds = lokal.map((b) => '${b.surahId}_${b.verseNumber}').toSet();
    final remote = await _dokumen(uid, 'bookmarks');
    final remoteIds = remote.map((d) => d.id).toSet();

    // Cloud → lokal.
    for (final doc in remote) {
      final data = doc.data();
      final cloud = _waktuDari(data['updatedAt']);
      final dihapus = data['deleted'] == true;
      // Nisan hanya berisi `updatedAt` dan `deleted`, jadi identitasnya
      // diambil dari ID dokumen. Tanpa cadangan ini, dokumen nisan selalu
      // dilewati karena `surahId` dan `verseNumber`-nya kosong.
      var surah = (data['surahId'] as num?)?.toInt();
      var ayat = (data['verseNumber'] as num?)?.toInt();
      if (surah == null || ayat == null) {
        final bagian = doc.id.split('_');
        if (bagian.length < 2) continue;
        surah = int.tryParse(bagian[0]);
        ayat = int.tryParse(bagian[1]);
        if (surah == null || ayat == null) continue;
      }

      final cocok =
          lokal.where((b) => b.surahId == surah && b.verseNumber == ayat);
      if (cocok.isEmpty) {
        // Dokumen ada di cloud tapi tidak di perangkat ini: masukkan lagi,
        // kecuali yang cloud kirim adalah nisan.
        if (!dihapus) {
          await _bacaan.addBookmark(
            surahId: surah,
            verseNumber: ayat,
            createdAt: cloud ?? DateTime.now(),
          );
        }
        continue;
      }

      final lokalWaktu = cocok.first.createdAt;
      // Perbandingan hanya sah kalau kedua sisi punya waktu. Kalau cloud
      // tidak punya `updatedAt`, cloud tidak boleh menang dan dokumen lokal
      // tidak boleh ikut terhapus.
      if (cloud == null) continue;
      if (dihapus) {
        if (cloud.isAfter(lokalWaktu)) {
          await _bacaan.removeBookmark(surahId: surah, verseNumber: ayat);
        }
      }
    }

    // Lokal → cloud.
    for (final b in lokal) {
      final id = '${b.surahId}_${b.verseNumber}';
      final doc = remote.where((d) => d.id == id).toList();
      if (doc.isEmpty) {
        await _tulis(uid, 'bookmarks', id, {
          'surahId': b.surahId,
          'verseNumber': b.verseNumber,
          'createdAt': fs.Timestamp.fromDate(b.createdAt),
          'updatedAt': fs.Timestamp.fromDate(b.createdAt),
          'deleted': false,
        });
      } else {
        final cloud = _waktuDari(doc.first.data()['updatedAt']);
        if (cloud == null || b.createdAt.isAfter(cloud)) {
          await _tulis(uid, 'bookmarks', id, {
            'surahId': b.surahId,
            'verseNumber': b.verseNumber,
            'createdAt': fs.Timestamp.fromDate(b.createdAt),
            'updatedAt': fs.Timestamp.fromDate(b.createdAt),
            'deleted': false,
          });
        }
      }
    }

    await _tulisNisan(uid, 'bookmarks', lokalIds, remoteIds);
    await _simpanIdTersinkron('bookmarks', lokalIds);
  }

  // ============ PROGRES BACA ============

  Future<void> _gabungkanProgres(String uid) async {
    final lokal = await _bacaan.getAllProgress();
    final lokalIds = lokal.map((p) => '${p.surahId}').toSet();
    final remote = await _dokumen(uid, 'progress');
    final remoteIds = remote.map((d) => d.id).toSet();

    for (final doc in remote) {
      final data = doc.data();
      final cloud = _waktuDari(data['updatedAt']);
      final dihapus = data['deleted'] == true;
      // Nisan tidak menyimpan `surahName` dan `verseNumber`, jadi identitasnya
      // diambil dari ID dokumen.
      final surah = (data['surahId'] as num?)?.toInt() ?? int.tryParse(doc.id);
      if (surah == null) continue;

      final cocok = lokal.where((p) => p.surahId == surah).toList();
      if (cocok.isEmpty) {
        if (!dihapus) {
          await _bacaan.upsertProgress(
            surahId: surah,
            surahName: data['surahName'] as String? ?? '',
            verseNumber: (data['verseNumber'] as num?)?.toInt() ?? 1,
            page: (data['page'] as num?)?.toInt(),
            juz: (data['juz'] as num?)?.toInt(),
            readAt: cloud ?? DateTime.now(),
          );
        }
        continue;
      }

      final lokalWaktu = cocok.first.readAt;
      // Tanpa `updatedAt` di cloud, tidak ada bukti bahwa cloud lebih baru,
      // jadi data lokal dibiarkan apa adanya.
      if (cloud == null) continue;
      if (!cloud.isAfter(lokalWaktu)) continue;

      if (dihapus) {
        await _bacaan.deleteProgress(surah);
      } else {
        await _bacaan.upsertProgress(
          surahId: surah,
          surahName: data['surahName'] as String? ?? cocok.first.surahName,
          verseNumber:
              (data['verseNumber'] as num?)?.toInt() ?? cocok.first.verseNumber,
          page: (data['page'] as num?)?.toInt() ?? cocok.first.page,
          juz: (data['juz'] as num?)?.toInt() ?? cocok.first.juz,
          readAt: cloud,
        );
      }
    }

    for (final p in lokal) {
      final id = '${p.surahId}';
      final doc = remote.where((d) => d.id == id).toList();
      if (doc.isEmpty) {
        await _tulis(uid, 'progress', id, {
          'surahId': p.surahId,
          'surahName': p.surahName,
          'verseNumber': p.verseNumber,
          'page': p.page,
          'juz': p.juz,
          'readAt': fs.Timestamp.fromDate(p.readAt),
          'updatedAt': fs.Timestamp.fromDate(p.readAt),
          'deleted': false,
        });
      } else {
        final cloud = _waktuDari(doc.first.data()['updatedAt']);
        if (cloud == null || p.readAt.isAfter(cloud)) {
          await _tulis(uid, 'progress', id, {
            'surahId': p.surahId,
            'surahName': p.surahName,
            'verseNumber': p.verseNumber,
            'page': p.page,
            'juz': p.juz,
            'readAt': fs.Timestamp.fromDate(p.readAt),
            'updatedAt': fs.Timestamp.fromDate(p.readAt),
            'deleted': false,
          });
        }
      }
    }

    await _tulisNisan(uid, 'progress', lokalIds, remoteIds);
    await _simpanIdTersinkron('progress', lokalIds);
  }

  // ============ RIWAYAT BACA (append-only) ============

  Future<void> _gabungkanRiwayat(String uid) async {
    // Hanya 90 hari terakhir, sama seperti batas pembersihan lokal.
    final batas = DateTime.now().subtract(const Duration(days: 90));
    final lokal = await _bacaan.getHistoryInRange(batas, DateTime.now());
    if (lokal.isEmpty) return;

    final remoteIds = <String>{};
    for (final doc in await _dokumen(uid, 'history')) {
      remoteIds.add(doc.id);
    }

    for (final h in lokal) {
      final id = h.readAt.millisecondsSinceEpoch.toString();
      if (remoteIds.contains(id)) continue;
      await _tulis(uid, 'history', id, {
        'surahId': h.surahId,
        'surahName': h.surahName,
        'verseNumber': h.verseNumber,
        'page': h.page,
        'juz': h.juz,
        'readAt': fs.Timestamp.fromDate(h.readAt),
        'durationSeconds': h.durationSeconds,
        'updatedAt': fs.Timestamp.fromDate(h.readAt),
      });
    }
  }

  // ============ LOG SHOLAT ============

  Future<void> _gabungkanLogSholat(String uid) async {
    final lokal = await _sholat.allLogs();
    if (lokal.isEmpty) return;

    final remote = await _dokumen(uid, 'prayerLogs');

    for (final doc in remote) {
      final data = doc.data();
      final cloud = _waktuDari(data['updatedAt']);
      final tanggal = data['date'] as String?;
      final nama = data['prayerName'] as String?;
      if (tanggal == null || nama == null) continue;

      final cocok = lokal
          .where((l) => l.date == tanggal && l.prayerName == nama)
          .toList();
      if (cocok.isEmpty) {
        await _sholat.upsertLog(
          date: tanggal,
          prayerName: nama,
          prayerTime: data['prayerTime'] as String? ?? '',
          status: PrayerStatusLabels.fromDb(data['status'] as String?),
          completedAt: _waktuDari(data['completedAt']),
        );
        continue;
      }

      final lokalIni = cocok.first;
      final cloudSelesai = PrayerStatusLabels.fromDb(data['status'] as String?);
      final lokalSelesai = lokalIni.status == PrayerStatus.completed;

      // Penandaan selalu menangMickupApa pun soal waktu. Kalau cloud menandai
      // sudah sholat dan perangkat ini belum, pengguna jelas sudah sholat di
      // perangkat lain dan penandaannya tidak boleh hilang. Aturan waktu hanya
      // dipakai kalau kedua-duanya sudah sama-sama selesai, atau sama-sama
      // belum, karena saat itu tidak ada yang perlu dibedakan.
      // cloudSelesai bertipe PrayerStatus, bukan bool. Pola lama
      // `(false, true)` tidak pernah cocok, sehingga penandaan lokal yang
      // sudah selesai bisa kalah oleh cloud yang belum selesai.
      final cloudHarusMenang = cloudSelesai == PrayerStatus.completed
          ? (!lokalSelesai || _lebihBaru(cloud, lokalIni.completedAt))
          : (lokalSelesai ? false : _lebihBaru(cloud, lokalIni.completedAt));
      if (!cloudHarusMenang) continue;

      await _sholat.upsertLog(
        date: tanggal,
        prayerName: nama,
        prayerTime: data['prayerTime'] as String? ?? lokalIni.prayerTime,
        status: cloudSelesai,
        completedAt: _waktuDari(data['completedAt']) ?? cloud,
      );
    }

    for (final l in lokal) {
      final id = _idLogSholat(l.date, l.prayerName);
      final doc = remote.where((d) => d.id == id).toList();
      final peta = _petaLogSholat(l);
      if (doc.isEmpty) {
        await _tulis(uid, 'prayerLogs', id, peta);
      } else {
        final cloud = _waktuDari(doc.first.data()['updatedAt']);
        final waktuLokal = _waktuDari(peta['updatedAt']);
        if (waktuLokal != null &&
            (cloud == null || waktuLokal.isAfter(cloud))) {
          await _tulis(uid, 'prayerLogs', id, peta);
        }
      }
    }
  }

  String _idLogSholat(String tanggal, String nama) =>
      '${tanggal}_${nama.replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}';

  // Parameternya bertipe PrayerLog, bukan dynamic, supaya salah ketik seperti
  // `l.status as String?` tertangkap compiler. Dengan dynamic, analyzer lolos
  // dan error baru muncul saat aplikasi berjalan di perangkat.
  Map<String, dynamic> _petaLogSholat(PrayerLog l) {
    final selesai = l.completedAt;
    return {
      'date': l.date,
      'prayerName': l.prayerName,
      'prayerTime': l.prayerTime ?? '',
      'completed': l.completed,
      'status': l.status.dbValue,
      'completedAt': selesai == null ? null : fs.Timestamp.fromDate(selesai),
      // Untuk log yang belum ditandai, waktu sinkron dipakai sebagai penanda
      // perubahan supaya dua perangkat tidak saling menimpa tanpa bukti.
      'updatedAt': fs.Timestamp.fromDate(selesai ?? DateTime.now()),
    };
  }

  // ============ BANTUAN ============

  Future<void> _tulis(
    String uid,
    String koleksi,
    String id,
    Map<String, dynamic> data,
  ) async {
    await _fs
        .collection('users')
        .doc(uid)
        .collection(koleksi)
        .doc(id)
        .set(data);
  }

  /// Tulis nisan untuk ID yang tercatat pada sinkronan sebelumnya tapi sudah
  /// hilang dari perangkat ini.
  ///
  /// Hanya ID yang ada di daftar lama yang diperiksa. Tanpa daftar itu, dokumen
  /// yang memang tidak pernah ada di perangkat akan salah dianggap terhapus.
  Future<void> _tulisNisan(
    String uid,
    String koleksi,
    Set<String> lokalIds,
    Set<String> remoteIds,
  ) async {
    final sebelum = await _bacaIdTersinkron(koleksi);
    if (sebelum.isEmpty) return;

    for (final id in sebelum.difference(lokalIds)) {
      await _tulis(uid, koleksi, id, {
        'updatedAt': fs.Timestamp.fromDate(DateTime.now()),
        'deleted': true,
      });
    }
  }

  /// Apakah [cloud] lebih baru daripada [lokal].
  ///
  /// Kalau salah satu tidak punya waktu, tidak ada bukti perbandingan, jadi
  /// cloud tidak otomatis menang. Kalau keduanya tidak punya waktu (misalnya
  /// dua log sholat yang sama-sama belum ditandai), hasilnya true supaya
  /// penandaan yang ada di cloud tetap bisa masuk ke perangkat ini.
  bool _lebihBaru(DateTime? cloud, DateTime? lokal) {
    if (cloud == null && lokal == null) return true;
    if (cloud == null) return false;
    if (lokal == null) return true;
    return cloud.isAfter(lokal);
  }

  DateTime? _waktuDari(Object? nilai) {
    if (nilai is fs.Timestamp) return nilai.toDate();
    if (nilai is String) return DateTime.tryParse(nilai);
    if (nilai is int) return DateTime.fromMillisecondsSinceEpoch(nilai);
    return null;
  }

  Future<Set<String>> _bacaIdTersinkron(String koleksi) async {
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString('$_kIdTersinkron.$koleksi');
    if (mentah == null) return <String>{};
    try {
      return (jsonDecode(mentah) as List).cast<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _simpanIdTersinkron(String koleksi, Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final daftar = ids.toList()..sort();
    await prefs.setString('$_kIdTersinkron.$koleksi', jsonEncode(daftar));
  }
}
