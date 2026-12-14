import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';

/// Tes untuk pemindahan bookmark dari SharedPreferences ke database.
///
/// Ini bagian yang paling rawan: kalau pemindahan salah, bookmark pengguna
/// hilang tanpa ada yang memberi tahu. Setiap tes di sini sengaja memakai
/// data yang/sepertinya realistis, termasuk data yang rusak.
void main() {
  late ReadingLocalDatabase db;
  late ReadingLocalDatasource sumber;

  setUp(() {
    db = ReadingLocalDatabase.forTesting(NativeDatabase.memory());
    sumber = ReadingLocalDatasource(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> prefsLama(List<String> isi) async {
    SharedPreferences.setMockInitialValues(
      isi.isEmpty ? {} : {kPrefsBookmarkLama: isi},
    );
  }

  group('pemindahan bookmark lama', () {
    test('memindahkan seluruh entri dengan format benar', () async {
      await prefsLama(['2:255', '1:1', '114:6']);

      final hasil = await sumber.migrasiBookmarkLama();

      expect(hasil.sudahDijalankan, isTrue);
      expect(hasil.jumlahDitemukan, 3);
      expect(hasil.jumlahBerhasil, 3);
      expect(hasil.jumlahDitolak, 0);

      final semua = await sumber.getAllBookmarks();
      expect(semua.length, 3);
      expect(
        semua.map((b) => '${b.surahId}:${b.verseNumber}').toSet(),
        {'2:255', '1:1', '114:6'},
      );
    });

    test('hanya berjalan sekali', () async {
      await prefsLama(['2:255']);
      expect((await sumber.migrasiBookmarkLama()).jumlahBerhasil, 1);

      // Percobaan kedua harus dilewati, dan bookmark tidak boleh digandakan.
      final kedua = await sumber.migrasiBookmarkLama();

      expect(kedua.sudahDijalankan, isFalse);
      expect(await sumber.countBookmarks(), 1);
    });

    test('data lama tidak menimpa data yang sudah ada', () async {
      // Situasi: pengguna sudah menandai lewat versi baru, tapi prefs lama
      // masih ada karena tidak pernah dihapus. Kalau pemindahan berjalan lagi,
      // timestamp dan isi bisa berubah.
      await sumber.addBookmark(surahId: 18, verseNumber: 10);
      await prefsLama(['2:255', '1:1']);

      final hasil = await sumber.migrasiBookmarkLama();

      expect(hasil.sudahDijalankan, isFalse,
          reason: 'pemindahan harus dilewati kalau tabel sudah terisi');
      expect(await sumber.countBookmarks(), 1);
      final semua = await sumber.getAllBookmarks();
      expect(semua[0].surahId, 18);
    });

    test('prefs lama tidak dihapus, jadi masih bisa dipulihkan', () async {
      await prefsLama(['2:255']);
      await sumber.migrasiBookmarkLama();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(kPrefsBookmarkLama), ['2:255']);
    });

    test('entri rusak dihitung dan dilog, bukan dibuang diam-diam',
        () async {
      await prefsLama([
        '2:255', // benar
        'rusak', // tanpa titik dua
        'abc:1', // bukan angka
        '1:xyz', // ayat bukan angka
        '0:5', // surah tidak mungkin nol
        '1:0', // ayat tidak mungkin nol
        '1:2:3', // terlalu banyak bagian
        '', // kosong
      ]);

      final hasil = await sumber.migrasiBookmarkLama();

      expect(hasil.jumlahDitemukan, 8);
      expect(hasil.jumlahBerhasil, 1);
      expect(hasil.jumlahDitolak, 7);
      expect(hasil.adaYangDitolak, isTrue);
      expect(await sumber.countBookmarks(), 1);
    });

    test('daftar kosong tidak dianggap pemindahan berhasil', () async {
      await prefsLama([]);

      final hasil = await sumber.migrasiBookmarkLama();

      expect(hasil.sudahDijalankan, isTrue);
      expect(hasil.jumlahDitemukan, 0);
      expect(await sumber.countBookmarks(), 0);
    });

    test('semua entri rusak tetap menandai sudah pindah, agar tidak diulang',
        () async {
      // Kalau semua rusak, pemindahan tetap dicatat selesai supaya tidak
      // dicoba lagi tiap aplikasi dibuka. Data yang rusak memang tidak bisa
      // diselamatkan, tapi mencoba terus tidak menguntungkan.
      await prefsLama(['rusak', 'abc:1']);
      await sumber.migrasiBookmarkLama();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kPrefsBookmarkSudahPindah), isTrue);

      final kedua = await sumber.migrasiBookmarkLama();
      expect(kedua.sudahDijalankan, isFalse);
    });
  });

  group('pengaturan bookmark setelah migrasi', () {
    test('menandai dan menghapus ayat', () async {
      await sumber.addBookmark(surahId: 2, verseNumber: 255);
      expect(await sumber.getBookmark(2, 255), isNotNull);

      await sumber.removeBookmark(surahId: 2, verseNumber: 255);
      expect(await sumber.getBookmark(2, 255), isNull);
      expect(await sumber.countBookmarks(), 0);
    });

    test('menandai dua kali tidak menghasilkan baris ganda', () async {
      await sumber.addBookmark(surahId: 2, verseNumber: 255);
      await sumber.addBookmark(surahId: 2, verseNumber: 255);
      expect(await sumber.countBookmarks(), 1);
    });

    test('replaceAll menimpa daftar sepenuhnya', () async {
      await sumber.addBookmark(surahId: 1, verseNumber: 1);

      await sumber.replaceAllBookmarks([
        BookmarkTableCompanion(
          surahId: const Value(3),
          verseNumber: const Value(4),
          createdAt: Value(DateTime(2026, 1, 1)),
        ),
        BookmarkTableCompanion(
          surahId: const Value(5),
          verseNumber: const Value(6),
          createdAt: Value(DateTime(2026, 1, 2)),
        ),
      ]);

      expect(await sumber.countBookmarks(), 2);
      expect(await sumber.getBookmark(1, 1), isNull);
    });

    test('bookmark terurut dari yang terbaru', () async {
      await sumber.replaceAllBookmarks([
        BookmarkTableCompanion(
          surahId: const Value(1),
          verseNumber: const Value(1),
          createdAt: Value(DateTime(2026, 1, 1)),
        ),
        BookmarkTableCompanion(
          surahId: const Value(2),
          verseNumber: const Value(2),
          createdAt: Value(DateTime(2026, 1, 3)),
        ),
        BookmarkTableCompanion(
          surahId: const Value(3),
          verseNumber: const Value(3),
          createdAt: Value(DateTime(2026, 1, 2)),
        ),
      ]);

      final urutan = (await sumber.getAllBookmarks()).map((b) => b.surahId).toList();
      expect(urutan, [2, 3, 1]);
    });
  });
}
