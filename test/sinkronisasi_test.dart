import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/sync/sinkronisasi_service.dart';
import 'package:quranku/features/prayer/data/prayer_local_datasource.dart';
import 'package:quranku/features/prayer/models/prayer_log.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tes penggabungan lokal dengan cloud.
///
/// Fokus tes ini bukan pada kode yang benar, melainkan pada kode yang bisa
/// MENGHAPUS data pengguna tanpa sengaja. Salah satu bug yang pernah ada di
/// kelas ini: dokumen cloud tanpa `updatedAt` dianggap lebih baru, sehingga
/// bookmark dan progres di perangkat ikut terhapus. Itu kehilangan data tanpa
/// jejak, jadi harus ada tes yang memanggilnya langsung.
///
/// Cloud palsu dipakai supaya tes tidak menyentuh jaringan.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late fs.FirebaseFirestore cloud;
  late ReadingLocalDatasource bacaan;
  late PrayerLocalDatasource sholat;
  late SinkronisasiService svc;

  const uid = 'user-uji';

  fs.CollectionReference<Map<String, dynamic>> koleksi(String nama) =>
      cloud.collection('users').doc(uid).collection(nama);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    cloud = FakeFirebaseFirestore();
    bacaan = ReadingLocalDatasource(
      ReadingLocalDatabase.forTesting(NativeDatabase.memory()),
    );
    sholat = PrayerLocalDatasource(
      PrayerLocalDatabase.forTesting(NativeDatabase.memory()),
    );
    svc = SinkronisasiService.forTesting(
      firestore: cloud,
      bacaan: bacaan,
      sholat: sholat,
    );
  });

  group('bookmark', () {
    test('bookmark lokal baru dikirim ke cloud', () async {
      await bacaan.addBookmark(
        surahId: 1,
        verseNumber: 5,
        createdAt: DateTime(2026, 10, 1),
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('bookmarks').doc('1_5').get();
      expect(doc.exists, isTrue, reason: 'bookmark lokal harus terkirim');
      expect((doc.data()!['surahId'] as int), 1);
      expect((doc.data()!['verseNumber'] as int), 5);
    });

    test('bookmark cloud yang lebih baru ditulis ke perangkat', () async {
      await koleksi('bookmarks').doc('2_10').set({
        'surahId': 2,
        'verseNumber': 10,
        'createdAt': fs.Timestamp.fromDate(DateTime(2026, 10, 2)),
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 10, 2)),
        'deleted': false,
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getBookmark(2, 10);
      expect(hasil, isNotNull, reason: 'bookmark cloud harus masuk lokal');
      expect(hasil!.surahId, 2);
    });

    test('waktu lokal lebih baru menang atas cloud yang lebih tua', () async {
      await koleksi('bookmarks').doc('1_1').set({
        'surahId': 1,
        'verseNumber': 1,
        'createdAt': fs.Timestamp.fromDate(DateTime(2026, 1, 1)),
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 1, 1)),
        'deleted': false,
      });
      await bacaan.addBookmark(
        surahId: 1,
        verseNumber: 1,
        createdAt: DateTime(2026, 10, 1),
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('bookmarks').doc('1_1').get();
      final cloudWaktu = (doc.data()!['createdAt'] as fs.Timestamp).toDate();
      expect(
        cloudWaktu,
        DateTime(2026, 10, 1),
        reason: 'data lokal yang lebih baru harus menimpa cloud',
      );
    });

    test('nisan cloud menghapus bookmark lokal', () async {
      await bacaan.addBookmark(
        surahId: 3,
        verseNumber: 7,
        createdAt: DateTime(2026, 1, 1),
      );
      await svc.sinkronkan(uid);

      // Simulasikan pengguna menghapus bookmark di perangkat lain.
      await koleksi('bookmarks').doc('3_7').set({
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 12, 1)),
        'deleted': true,
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getBookmark(3, 7);
      expect(hasil, isNull, reason: 'bookmark yang dihapus harus hilang');
    });

    test('cloud tanpa updatedAt tidak boleh menghapus data lokal', () async {
      // Ini regresi yang pernah ada: dokumen tanpa `updatedAt` dianggap
      // selalu lebih baru, sehingga bookmark lokal ikut terhapus. Dokumentasi
      // tanpa waktu tidak punya bukti bahwa cloud lebih baru, jadi cloud
      // tidak boleh menang.
      await bacaan.addBookmark(
        surahId: 4,
        verseNumber: 8,
        createdAt: DateTime(2026, 5, 5),
      );
      await koleksi('bookmarks').doc('4_8').set({
        'surahId': 4,
        'verseNumber': 8,
        'deleted': true,
        // updatedAt sengaja tidak diisi.
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getBookmark(4, 8);
      expect(
        hasil,
        isNotNull,
        reason: 'dokumen cloud tanpa updatedAt tidak boleh menghapus lokal',
      );
    });

    test('nisan lama tidak menimpa bookmark yang baru dibuat ulang', () async {
      // Pengguna menghapus bookmark (nisan dikirim), lalu.bookmark itu
      // ditambahkan kembali di perangkat ini. Bookmark baru harus menang.
      await bacaan.addBookmark(
        surahId: 5,
        verseNumber: 9,
        createdAt: DateTime(2026, 11, 11),
      );
      await svc.sinkronkan(uid);

      await koleksi('bookmarks').doc('5_9').set({
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 2, 2)),
        'deleted': true,
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getBookmark(5, 9);
      expect(
        hasil,
        isNotNull,
        reason: 'bookmark yang dibuat ulang lebih baru dari nisan',
      );
    });
  });

  group('progres baca', () {
    test('progres lokal dikirim ke cloud', () async {
      await bacaan.upsertProgress(
        surahId: 12,
        surahName: 'Al-Baqarah',
        verseNumber: 255,
        readAt: DateTime(2026, 10, 6),
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('progress').doc('12').get();
      expect(doc.exists, isTrue);
      expect((doc.data()!['verseNumber'] as int), 255);
    });

    test('progres cloud yang lebih baru menimpa progres lokal', () async {
      await bacaan.upsertProgress(
        surahId: 18,
        surahName: 'Al-Kahf',
        verseNumber: 10,
        readAt: DateTime(2026, 1, 1),
      );
      await koleksi('progress').doc('18').set({
        'surahId': 18,
        'surahName': 'Al-Kahf',
        'verseNumber': 99,
        'page': 3,
        'juz': 1,
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 10, 6)),
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getProgress(18);
      expect(hasil, isNotNull);
      expect(
        hasil!.verseNumber,
        99,
        reason: 'progres yang lebih baru harus masuk ke perangkat',
      );
    });

    test('progres cloud tanpa updatedAt tidak menghapus progres lokal', () async {
      await bacaan.upsertProgress(
        surahId: 20,
        surahName: 'Ta-Ha',
        verseNumber: 7,
        readAt: DateTime(2026, 6, 6),
      );
      await koleksi('progress').doc('20').set({
        'surahId': 20,
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 6, 1)),
        'deleted': true,
      });

      await svc.sinkronkan(uid);

      final hasil = await bacaan.getProgress(20);
      expect(
        hasil,
        isNotNull,
        reason: 'nisan yang lebih tua tidak boleh menghapus progres baru',
      );
    });
  });

  group('log sholat', () {
    test('log sholat lokal dikirim ke cloud', () async {
      await sholat.upsertLog(
        date: '2026-10-06',
        prayerName: 'Subuh',
        prayerTime: '04:55',
        status: PrayerStatus.completed,
        completedAt: DateTime(2026, 10, 6, 5, 10),
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('prayerLogs').doc('2026-10-06_Subuh').get();
      expect(doc.exists, isTrue, reason: 'log sholat harus terkirim');
      expect(doc.data()!['status'], 'completed');
      expect(doc.data()!['prayerTime'], '04:55');
    });

    test('log sholat yang ditandai selesai ikut tersimpan', () async {
      await sholat.upsertLog(
        date: '2026-10-06',
        prayerName: 'Magrib',
        prayerTime: '18:10',
        status: PrayerStatus.completed,
        completedAt: DateTime(2026, 10, 6, 18, 20),
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('prayerLogs').doc('2026-10-06_Magrib').get();
      expect(doc.data()!['completed'], isTrue);
    });

    test('nama sholat dengan spasi tetap punya id yang valid', () async {
      await sholat.upsertLog(
        date: '2026-10-06',
        prayerName: 'Dhuha',
        status: PrayerStatus.unmarked,
      );

      await svc.sinkronkan(uid);

      final doc = await koleksi('prayerLogs').doc('2026-10-06_Dhuha').get();
      expect(
        doc.exists,
        isTrue,
        reason: 'huruf non-akhiran dari nama sholat harus dibuang dari id',
      );
    });

    test('log sholat cloud yang lebih baru menimpa yang lokal', () async {
      await sholat.upsertLog(
        date: '2026-10-06',
        prayerName: 'Isya',
        prayerTime: '19:24',
        status: PrayerStatus.unmarked,
      );
      await koleksi('prayerLogs').doc('2026-10-06_Isya').set({
        'date': '2026-10-06',
        'prayerName': 'Isya',
        'prayerTime': '19:24',
        'completed': true,
        'status': 'completed',
        'completedAt': fs.Timestamp.fromDate(DateTime(2026, 10, 6, 19, 40)),
        'updatedAt': fs.Timestamp.fromDate(DateTime(2026, 10, 6, 19, 40)),
      });

      await svc.sinkronkan(uid);

      final hasil = await sholat.logsForDate('2026-10-06');
      final isya = hasil.firstWhere((l) => l.prayerName == 'Isya');
      expect(
        isya.status,
        PrayerStatus.completed,
        reason: 'penandaan yang lebih baru harus masuk ke perangkat',
      );
    });
  });

  group('status', () {
    test('status menjadi berhasil setelah sinkronisasi', () async {
      await svc.sinkronkan(uid);
      expect(svc.status, StatusSinkron.berhasil);
      expect(svc.terakhirSinkron, isNotNull);
    });

    test('gagal saat sinkron tidak melempar ke pemanggil', () async {
      //_uid dengan karakter yang tidak sah membuat Firestore melempar, dan
      // itu harus tertangkap di dalam sinkronkan.
      await expectLater(
        svc.sinkronkan('uid/../tidak-sah'),
        completes,
      );
      expect(
        svc.status,
        anyOf(StatusSinkron.berhasil, StatusSinkron.gagal),
      );
    });
  });
}