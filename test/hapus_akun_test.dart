import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/auth/hapus_akun.dart';
import 'package:quranku/core/sync/sinkronisasi_service.dart';
import 'package:quranku/features/prayer/data/prayer_local_datasource.dart';
import 'package:quranku/features/prayer/models/prayer_log.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penghapusan akun.
///
/// Fokus tes ini bukan pada kode yang berjalan, melainkan pada kode yang
/// bisa **meninggalkan data pengguna di server**.
///
/// Penghapusan akun adalah fitur yang paling mudah ditulis setengah jadi:
/// tombolnya ada, dialognya muncul, akun Firebase-nya terhapus, tapi satu
/// koleksi yang lupa dimasukkan daftar akan menggantung selamanya di Firestore
/// tanpa ada jalan keluar bagi pemiliknya. Itulah jenis bug yang tidak terlihat
/// saat pengembangan dan tidak bisa diperbaiki setelah pengguna pergi.
///
/// Karena itu daftar koleksi di [PenghapusanAkun] diuji terhadap daftar
/// koleksi yang benar-benar ditulis `SinkronisasiService`. Kalau sinkronisasi
/// nanti menambah koleksi baru, tes ini yang akan gagal — bukan pengguna yang
/// baru menemukan datanya hilang.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late fs.FirebaseFirestore cloud;
  late PenghapusanAkun svc;

  const uid = 'user-uiu';

  fs.CollectionReference<Map<String, dynamic>> koleksi(String nama) =>
      cloud.collection('users').doc(uid).collection(nama);

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    cloud = FakeFirebaseFirestore();
    svc = PenghapusanAkun.forTesting(firestore: cloud);
  });

  group('daftar koleksi', () {
    test('menghapus semua koleksi yang benar-benar ditulis sinkronisasi',
        () async {
      // Dibandingkan ke daftar milik `SinkronisasiService` sendiri, bukan ke
      // salinan yang ditulis di sini.
      //
      // Kalau yang dibandingkan adalah salinan, tes ini tetap lulus walaupun
      // sinkronisasi menambah koleksi baru lalu lupa mendaftarkannya. Itu
      // persis bug yang paling mahal: data pengguna menggantung di server
      // selamanya, dan tidak ada yang pernah mengetahuinya.
      expect(
        PenghapusanAkun.koleksiDiketahui,
        containsAll(SinkronisasiService.koleksiDitulis),
        reason: 'Sinkronisasi menulis ${SinkronisasiService.koleksiDitulis} '
            'tapi penghapusan akun hanya memproses '
            '${PenghapusanAkun.koleksiDiketahui}. Koleksi yang tidak dihapus '
            'akan menggantung di server tanpa ada tombol untuk menghapusnya.',
      );
    });

    test('daftar penghapusan mencakup semua koleksi yang ditulis', () async {
      // `check_in` ditulis CheckInService, bukan SinkronisasiService, jadi
      // daftar penghapusan memang satu entri lebih panjang.
      expect(
        PenghapusanAkun.koleksiDiketahui.toSet(),
        {...SinkronisasiService.koleksiDitulis, 'check_in'},
        reason: 'penghapusan tidak boleh melewatkan koleksi yang ditulis '
            'sinkronisasi maupun check-in.',
      );
      expect(
        PenghapusanAkun.koleksiDiketahui,
        contains('check_in'),
        reason: 'check-in milik akun wajib terhapus bersama akunnya',
      );
    });

    test('daftar tidak punya entri kosong atau duplikat', () async {
      for (final nama in PenghapusanAkun.koleksiDiketahui) {
        expect(nama.trim(), isNotEmpty);
      }
      expect(
        PenghapusanAkun.koleksiDiketahui.toSet().length,
        PenghapusanAkun.koleksiDiketahui.length,
        reason: 'koleksi dobel di daftar berarti ada yang dihapus dua kali',
      );
    });
  });

  group('hapus data di Firestore', () {
    // CATATAN PENTING soal tes di grup ini.
    //
    // `fake_cloud_firestore` membuat dokumen induk ikut menghapus subkoleksinya.
    // Firestore sungguhan tidak melakukan itu. Jadi tes yang memeriksa subkoleksi
    // SESUDAH dokumen induk dihapus akan lulus walau loop penghapusan tidak
    // berjalan sama sekali — persis bug yang paling harus dicek.
    //
    // Karena itu tiap koleksi diperiksa lewat [PenghapusanAkun.hapusKoleksi]
    // yang tidak menghapus dokumen induk. Tes di bawah sudah diverifikasi
    // gagal kalau loop itu dimatikan.

    test('hapusKoleksi mengosongkan satu koleksi tanpa menyentuh yang lain',
        () async {
      await koleksi('bookmarks').doc('1_5').set({'surahId': 1});
      await koleksi('bookmarks').doc('2_255').set({'surahId': 2});
      await koleksi('progress').doc('1').set({'verseNumber': 10});

      await svc.hapusKoleksi(uid, 'bookmarks');

      final sisaBookmark = await koleksi('bookmarks').get();
      expect(
        sisaBookmark.docs,
        isEmpty,
        reason: 'bookmark harus kosong setelah dihapus',
      );

      final sisaProgress = await koleksi('progress').get();
      expect(
        sisaProgress.docs.length,
        1,
        reason: 'hapusKoleksi("bookmarks") tidak boleh ikut menghapus koleksi '
            'lain. Kalau ini kosong, penghapusan satu akun bisa menghapus data '
            'pengguna lain.',
      );
    });

    test('setiap koleksi yang diketahui benar-benar dihapus', () async {
      for (final nama in PenghapusanAkun.koleksiDiketahui) {
        await koleksi(nama).doc('a').set({'x': 1});
        await koleksi(nama).doc('b').set({'x': 2});
        await koleksi(nama).doc('c').set({'x': 3});
      }

      for (final nama in PenghapusanAkun.koleksiDiketahui) {
        await svc.hapusKoleksi(uid, nama);
      }

      for (final nama in PenghapusanAkun.koleksiDiketahui) {
        final sisa = await koleksi(nama).get();
        expect(
          sisa.docs,
          isEmpty,
          reason: 'koleksi "$nama" masih punya ${sisa.docs.length} dokumen. '
              'Di Firestore sungguhan dokumen yang tertinggal di sini akan '
              'menggantung selamanya tanpa ada tombol untuk menghapusnya.',
        );
      }
    });

    test('hapusDataSinkronisasi memproses SETIAP koleksi yang diketahui', () async {
      // Ini satu-satunya pemeriksaan yang benar-benar menguji loop di
      // [PenghapusanAkun.hapusDataSinkronisasi].
      //
      // Isi subkoleksi tidak bisa dipakai untuk menguji ini: pada
      // `fake_cloud_firestore`, `users/{uid}` yang dihapus ikut menghapus
      // seluruh subkoleksinya, sehingga subkoleksi selalu terlihat kosong
      // walau loop-nya tidak berjalan. Di Firestore sungguhan itu tidak
      // terjadi, jadi data yang koleksinya terlewat akan menggantung selamanya.
      final diproses = <String>[];
      svc.catatKoleksiDiproses = diproses;

      await svc.hapusDataSinkronisasi(uid);

      expect(
        diproses,
        containsAll(PenghapusanAkun.koleksiDiketahui),
        reason: 'koleksi yang diproses: $diproses. Koleksi yang tidak diproses '
            'akan menggantung di server tanpa ada tombol untuk menghapusnya.',
      );
    });

    test('hapusDataSinkronisasi menghapus semua koleksi sekaligus', () async {
      await koleksi('bookmarks').doc('1_5').set({'surahId': 1});
      await koleksi('progress').doc('1').set({'verseNumber': 10});
      await koleksi('history').doc('1700000000000').set({'surahId': 1});
      await koleksi('prayerLogs').doc('2026-10-01_Subuh').set({'completed': true});
      await koleksi('check_in').doc('2026-10-01').set({'tanggal': '2026-10-01'});

      await svc.hapusDataSinkronisasi(uid);

      // Pengecekan dilakukan lewat path yang dibuat ulang, bukan lewat
      // reference yang sudah dipakai. `fake_cloud_firestore` mengembalikan data
      // basi kalau reference yang sama dipakai berulang, yang akan membuat tes
      // ini selalu lulus.
      for (final nama in [
        'bookmarks',
        'progress',
        'history',
        'prayerLogs',
        'check_in',
      ]) {
        final sisa =
            await cloud.collection('users').doc(uid).collection(nama).get();
        expect(sisa.docs, isEmpty, reason: 'koleksi "$nama" tidak terhapus');
      }
    });

    test('menghapus dokumen induk users/{uid}', () async {
      await cloud.collection('users').doc(uid).set({'ada': true});

      await svc.hapusDataSinkronisasi(uid);

      final doc = await cloud.collection('users').doc(uid).get();
      expect(doc.exists, isFalse, reason: 'dokumen induk harus ikut terhapus');
    });

    test('TIDAK menyentuh data pengguna lain', () async {
      await cloud
          .collection('users')
          .doc('user-lain')
          .collection('bookmarks')
          .doc('1_5')
          .set({'surahId': 1});
      await koleksi('bookmarks').doc('1_5').set({'surahId': 1});

      await svc.hapusDataSinkronisasi(uid);

      final milikLain = await cloud
          .collection('users')
          .doc('user-lain')
          .collection('bookmarks')
          .get();
      expect(
        milikLain.docs.length,
        1,
        reason: 'akun yang dihapus hanya boleh menyentuh UID-nya sendiri. '
            'Data akun lain yang hilang berarti bug yang paling serius '
            'sekali di fitur ini.',
      );
    });

    test('aman dijalankan dua kali', () async {
      await svc.hapusDataSinkronisasi(uid);
      // Penghapusan kedua tidak akan dipakai pengguna secara normal, tapi
      // harus tidak melempargalat kalau terjadi.
      await expectLater(svc.hapusDataSinkronisasi(uid), completes);
    });
  });

  group('penghapusan data lokal', () {
    late ReadingLocalDatasource bacaan;
    late PrayerLocalDatasource sholat;

    setUp(() {
      bacaan = ReadingLocalDatasource(
        ReadingLocalDatabase.forTesting(NativeDatabase.memory()),
      );
      sholat = PrayerLocalDatasource(
        PrayerLocalDatabase.forTesting(NativeDatabase.memory()),
      );
    });

    test('deleteAllSyncedData mengosongkan ketiga tabel', () async {
      await bacaan.addBookmark(surahId: 1, verseNumber: 5);
      await bacaan.upsertProgress(
        surahId: 1,
        surahName: 'Al-Fatihah',
        verseNumber: 7,
        readAt: DateTime(2026, 10, 1),
      );
      await bacaan.addHistory(
        surahId: 1,
        surahName: 'Al-Fatihah',
        verseNumber: 1,
        readAt: DateTime(2026, 10, 1),
        durationSeconds: 30,
      );

      await bacaan.deleteAllSyncedData();

      expect((await bacaan.getAllBookmarks()), isEmpty, reason: 'bookmark');
      expect((await bacaan.getAllProgress()), isEmpty, reason: 'progres');
      expect(
        (await bacaan.getHistoryInRange(
          DateTime(2000),
          DateTime(2100),
        )),
        isEmpty,
        reason: 'riwayat bacaan',
      );
    });

    test('deleteAllLogs mengosongkan riwayat sholat', () async {
      await sholat.upsertLog(
        date: '2026-10-01',
        prayerName: 'Subuh',
        status: PrayerStatus.completed,
        completedAt: DateTime(2026, 10, 1, 5, 30),
      );

      await sholat.deleteAllLogs();

      expect(await sholat.allLogs(), isEmpty);
    });
  });
}
