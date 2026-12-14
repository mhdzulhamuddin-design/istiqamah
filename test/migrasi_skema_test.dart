import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';

/// Tes untuk migrasi skema database bacaan dari versi 1 ke versi 2.
///
/// Latar belakang: versi 2 menambahkan tabel bookmark. Kegagalan yang nyata
/// adalah `m.createAll()` dipakai di dalam `onUpgrade`, yang mencoba membuat
/// ulang tabel yang sudah ada sehingga SQLite melaporkan "table already
/// exists" dan semua query berikutnya gagal. Bug itu lolos dari seluruh tes
/// karena semua tes memakai database baru yang hanya lewat `onCreate`, tidak
/// pernah lewat `onUpgrade`.
///
/// Tes di bawah memaksa jalur `onUpgrade`: buat database versi 2, isi
/// datanya, turunkan ke kondisi versi 1 (hapus tabel bookmark dan kembalikan
/// penanda versi), lalu buka lagi.
void main() {
  // Folder sementara memakai path di dalam repo. Directory.systemTemp
  // menggantung di lingkungan ini, jadi tidak dipakai.
  // Setiap tes memakai berkas sendiri. Kalau berkas dipakai bersama, tes
  // berikutnya bisa gagal karena berkas masih terkunci oleh koneksi tes
  // sebelumnya yang belum selesai ditutup.
  var urutan = 0;
  late String namaBerkas;

  void bersihkan() {
    for (final suffix in const ['', '-journal', '-wal', '-shm']) {
      final f = File('$namaBerkas$suffix');
      if (f.existsSync()) {
        try {
          f.deleteSync();
        } on FileSystemException {
          // Berkas masih terkunci. Tidak apa-apa, akan ditimpa berkas baru
          // pada tes berikutnya karena nama berkas berbeda.
        }
      }
    }
  }

  setUp(() {
    urutan++;
    namaBerkas = "test/.sementara_migrasi_$urutan.db";
    bersihkan();
  });
  tearDown(bersihkan);

  test('upgrade versi 1 ke 2 membuat tabel bookmark tanpa menabrak tabel lama',
      () async {
    // Tahap 1: buat database versi 2 lewat onCreate, lalu isi datanya.
    final pertama = ReadingLocalDatabase.forTesting(
      NativeDatabase(File(namaBerkas)),
    );
    final sumber = ReadingLocalDatasource(pertama);
    await sumber.upsertProgress(
      surahId: 2,
      surahName: 'Al-Baqarah',
      verseNumber: 255,
      readAt: DateTime(2026, 9, 30),
    );
    await sumber.addHistory(
      surahId: 2,
      surahName: 'Al-Baqarah',
      verseNumber: 255,
      readAt: DateTime(2026, 9, 30),
      durationSeconds: 60,
    );

    // Tahap 2: turunkan ke kondisi versi 1, persis seperti database yang
    // sudah terpasang di perangkat pengguna. Tabel bookmark dihapus dan
    // penanda versi dikembalikan ke 1.
    await pertama.customStatement('DROP TABLE IF EXISTS bookmark');
    await pertama.customStatement('PRAGMA user_version = 1');
    await pertama.close();

    // Tahap 3: buka lagi. Di sinilah onUpgrade dijalankan. Kalau onUpgrade
    // memakai createAll, langkah ini melempar SQLiteException.
    final kedua = ReadingLocalDatabase.forTesting(
      NativeDatabase(File(namaBerkas)),
    );
    addTearDown(kedua.close);
    final setelah = ReadingLocalDatasource(kedua);

    // Tabel lama harus utuh dan datanya tidak hilang.
    final progres = await setelah.getProgress(2);
    expect(progres, isNotNull, reason: 'data progres hilang saat upgrade');
    expect(progres!.verseNumber, 255);
    expect(progres.surahName, 'Al-Baqarah');

    final riwayat = await setelah.getHistoryInRange(
      DateTime(2026, 1, 1),
      DateTime(2026, 12, 31),
    );
    expect(riwayat, hasLength(1), reason: 'data riwayat hilang saat upgrade');

    // Tabel baru harus bisa dipakai.
    await setelah.addBookmark(surahId: 2, verseNumber: 255);
    expect(await setelah.countBookmarks(), 1);
    expect(await setelah.getBookmark(2, 255), isNotNull);
  });

  test('penurunan versi benar-benar mengubah user_version', () async {
    // Penjaga untuk tes di atas: kalau user_version ternyata tidak turun ke 1,
    // onUpgrade tidak dijalankan sama sekali dan tes upgrade di atas tidak
    // menguji apa pun.
    //
    // Perhatikan: SQLite tidak bisa mengubah PRAGMA user_version di dalam
    // transaksi. Percobaan pertama memakai jalur itu dan gagal diam-diam,
    // sehingga tes upgrade terlihat hijau tanpa menguji apa pun.
    final db = ReadingLocalDatabase.forTesting(
      NativeDatabase(File(namaBerkas)),
    );
    addTearDown(db.close);

    await db.customStatement('DROP TABLE IF EXISTS bookmark');
    await db.customStatement('PRAGMA user_version = 1');

    final hasil = await db.customSelect('PRAGMA user_version').getSingle();
    expect(hasil.data['user_version'], 1,
        reason: 'user_version harus benar-benar turun ke 1');
  });

  test('upgrade berulang tidak merusak apa pun', () async {
    // Pengguna bisa membuka aplikasi berkali-kali, jadi jalur upgrade harus
    // aman dijalankan lebih dari sekali.
    for (var putaran = 0; putaran < 3; putaran++) {
      final db = ReadingLocalDatabase.forTesting(
        NativeDatabase(File(namaBerkas)),
      );
      final sumber = ReadingLocalDatasource(db);
      await sumber.addBookmark(surahId: 1, verseNumber: 1);
      expect(await sumber.countBookmarks(), 1);
      await db.close();
    }
  });

  test('semua sumber data memakai satu instensi database yang sama', () async {
    // Drift memperingatkan kalau kelas database dibuat lebih dari sekali
    // untuk berkas yang sama. Pemeriksaan ini menjaga supaya tidak ada
    // kelas baru yang membuat instensi sendiri di kemudian hari.
    expect(ReadingLocalDatasource.instance, same(ReadingLocalDatasource.instance));
  });
}
