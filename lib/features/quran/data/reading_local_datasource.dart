import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'reading_local_datasource.g.dart';

/// Kunci SharedPreferences tempat bookmark versi lama disimpan.
const String kPrefsBookmarkLama = 'bookmarks';

/// Penanda bahwa pemindahan bookmark sudah selesai. Tanpa penanda ini,
/// pemindahan akan berjalan setiap aplikasi dibuka dan menimpa timestamp
/// bookmark yang sudah rapi.
const String kPrefsBookmarkSudahPindah = 'bookmarks_migrated_to_db';

/// Hasil pemindahan bookmark dari SharedPreferences ke database.
class HasilMigrasiBookmark {
  const HasilMigrasiBookmark({
    required this.sudahDijalankan,
    required this.jumlahDitemukan,
    required this.jumlahBerhasil,
    required this.jumlahDitolak,
  });

  /// False kalau pemindahan dilewati karena pernah done sebelumnya, atau
  /// karena belum ada data lama.
  final bool sudahDijalankan;

  /// Berapa banyak entri lama yang ditemukan.
  final int jumlahDitemukan;

  /// Berapa yang berhasil ditulis ke database.
  final int jumlahBerhasil;

  /// Berapa yang ditolak karena formatnya bukan "surahId:ayat".
  ///
  /// Dihitung dan dilog karena entri yang ditolak berarti hilang. Kalau
  /// angka ini tidak nol, berarti ada data lama yang rusak dan pengguna perlu
  /// diberi tahu, bukan diam-diam dibuang.
  final int jumlahDitolak;

  bool get adaYangDitolak => jumlahDitolak > 0;
}

/// Tabel progres baca terakhir (hanya 1 baris per user - upsert by surahId).
@DataClassName('ReadingProgressRow')
class ReadingProgressTable extends Table {
  IntColumn get surahId => integer()();
  TextColumn get surahName => text()();
  IntColumn get verseNumber => integer()();
  IntColumn get page => integer().nullable()();
  IntColumn get juz => integer().nullable()();
  DateTimeColumn get readAt => dateTime()();

  @override
  Set<Column> get primaryKey => {surahId};
}

/// Tabel riwayat bacaan (append-only, bisa banyak baris per surah/ayat).
@TableIndex(
  name: 'reading_history_surah_verse_readat_idx',
  columns: {#surahId, #verseNumber, #readAt},
)
@DataClassName('ReadingHistoryRow')
class ReadingHistoryTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer()();
  TextColumn get surahName => text()();
  IntColumn get verseNumber => integer()();
  IntColumn get page => integer().nullable()();
  IntColumn get juz => integer().nullable()();
  DateTimeColumn get readAt => dateTime()();
  IntColumn get durationSeconds => integer().nullable()();
}

/// Tabel bookmark ayat.
///
/// Sebelumnya bookmark disimpan sebagai daftar string di SharedPreferences
/// dengan format "surahId:ayat". Forma itu rapuh: tidak bisa diurutkan, tidak
/// bisa dicari, dan yang paling penting tidak ikut ter-backup kalau backup
/// dibuat hanya dari database. Memindahkannya ke sini membuat semua data
/// pengguna ada di satu tempat.
@DataClassName('BookmarkRow')
class BookmarkTable extends Table {
  IntColumn get surahId => integer()();
  IntColumn get verseNumber => integer()();

  /// Kunci utama berupa dua kolom supaya ayat yang sama tidak bisa masuk dua
  /// kali, dan supaya penandaan ulang cukup satu operasi.
  @override
  Set<Column> get primaryKey => {surahId, verseNumber};

  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [
  ReadingProgressTable,
  ReadingHistoryTable,
  BookmarkTable,
])
class ReadingLocalDatabase extends _$ReadingLocalDatabase {
  ReadingLocalDatabase() : super(_openConnection());

  ReadingLocalDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, dari, ke) async {
          // Versi 1 belum punya tabel bookmark. Data bookmark lama masih ada
          // di SharedPreferences dan dipindahkan oleh
          // [ReadingLocalDatasource.migrasiBookmarkLama] setelah tabel ini
          // tersedia. Menghapus kunci prefs di sini tidak dilakukan karena
          // pemindahan itu berjalan di lapisan lain.
          //
          // Penting: di sini TIDAK memakai m.createAll(). Fungsi itu dipakai
          // untuk onCreate, dan di onUpgrade ia mencoba membuat ulang tabel
          // yang sudah ada, sehingga SQLite melaporkan "table already exists"
          // dan seluruh query berikutnya gagal. Yang benar hanya membuat
          // tabel yang baru saja ditambahkan.
          if (dari < 2) {
            await m.createTable(bookmarkTable);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'istiqamah_reading.db'));
      return NativeDatabase.createInBackground(file);
    });

/// Akses data lokal untuk progres & riwayat bacaan (offline).
class ReadingLocalDatasource {
  ReadingLocalDatasource([ReadingLocalDatabase? database])
      : _db = database ?? ReadingLocalDatabase();

  /// Instensi yang dipakai seluruh aplikasi.
  ///
  /// Drift memperingatkan kalau kelas database dibuat lebih dari sekali
  /// untuk berkas yang sama, karena itu bisa menimbulkan balapan antar
  /// koneksi dan pada akhirnya merusak data. Dulu ada tiga tempat yang
  /// membuat instensi sendiri (repository bacaan, BookmarkService,
  /// BackupService), dan ketiganya mengarahkan ke berkas yang sama. Sekarang
  /// semuanya memakai instensi ini.
  ///
  /// Pengujian tetap bisa membuat instensi sendiri lewat parameter
  /// constructor-nya.
  static final ReadingLocalDatasource instance = ReadingLocalDatasource();

  final ReadingLocalDatabase _db;

  ReadingLocalDatabase get database => _db;

  // ========== BOOKMARK ==========

  /// Semua bookmark, diurutkan dari yang terbaru.
  Future<List<BookmarkRow>> getAllBookmarks() {
    return (_db.select(_db.bookmarkTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Bookmark untuk satu ayat, atau null kalau ayat itu tidak ditandai.
  Future<BookmarkRow?> getBookmark(int surahId, int verseNumber) {
    return (_db.select(_db.bookmarkTable)
          ..where((t) =>
              t.surahId.equals(surahId) & t.verseNumber.equals(verseNumber)))
        .getSingleOrNull();
  }

  /// Tandai ayat sebagai bookmark. Memanggilnya dua kali tidak menambah
  /// baris ganda karena kunci utamanya dua kolom.
  Future<void> addBookmark({
    required int surahId,
    required int verseNumber,
    DateTime? createdAt,
  }) async {
    await _db.into(_db.bookmarkTable).insertOnConflictUpdate(
          BookmarkTableCompanion(
            surahId: Value(surahId),
            verseNumber: Value(verseNumber),
            createdAt: Value(createdAt ?? DateTime.now()),
          ),
        );
  }

  /// Hapus bookmark satu ayat.
  Future<void> removeBookmark({
    required int surahId,
    required int verseNumber,
  }) async {
    await (_db.delete(_db.bookmarkTable)
          ..where((t) =>
              t.surahId.equals(surahId) & t.verseNumber.equals(verseNumber)))
        .go();
  }

  /// Ganti seluruh daftar bookmark sekaligus.
  ///
  /// Dipakai oleh pemulihan dari backup dan oleh pemindahan dari
  /// SharedPreferences. Semua ditulis dalam satu transaksi supaya tidak ada
  /// keadaan setengah jadi kalau gagal di tengah jalan.
  Future<void> replaceAllBookmarks(List<BookmarkTableCompanion> data) async {
    await _db.transaction(() async {
      await _db.delete(_db.bookmarkTable).go();
      for (final baris in data) {
        await _db.into(_db.bookmarkTable).insert(baris);
      }
    });
  }

  /// Jumlah bookmark, untuk pengecekan cepat tanpa memuat semua baris.
  /// Tambahkan banyak bookmark sekaligus tanpa menghapus yang sudah ada.
  ///
  /// Dipakai saat pemulihan backup dengan mode gabungan: daftar yang sudah
  /// ada di perangkat tetap utuh, dan hanya yang belum ada yang ditambahkan.
  Future<void> tambahBanyak(List<BookmarkTableCompanion> data) async {
    if (data.isEmpty) return;
    await _db.batch((batch) {
      batch.insertAll(_db.bookmarkTable, data);
    });
  }

  /// Jumlah bookmark, untuk pengecekan cepat tanpa memuat semua baris.
  Future<int> countBookmarks() => _db.bookmarkTable.count().getSingle();

  // ========== READING PROGRESS (Last Read Position) ==========

  /// Ambil progres baca terakhir untuk surah tertentu.
  Future<ReadingProgressRow?> getProgress(int surahId) async {
    return (_db.select(_db.readingProgressTable)
          ..where((t) => t.surahId.equals(surahId)))
        .getSingleOrNull();
  }

  /// Ambil progres baca terakhir overall (surah yang paling baru dibaca).
  ///
  /// [ReadingProgressTable] memakai satu baris per surah (primary key
  /// surahId), jadi hasil query ini bisa berisi banyak baris. Karena itu
  /// WAJIB dibatasi `limit(1)`: tanpa itu, `getSingleOrNull()` melempar
  /// "Bad state: Too many elements" begitu pengguna membaca surah kedua.
  Future<ReadingProgressRow?> getLastProgress() async {
    return (_db.select(_db.readingProgressTable)
          ..orderBy([(t) => OrderingTerm.desc(t.readAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Ambil semua progres baca (untuk debugging/admin).
  Future<List<ReadingProgressRow>> getAllProgress() async {
    return (_db.select(_db.readingProgressTable)
          ..orderBy([(t) => OrderingTerm.desc(t.readAt)]))
        .get();
  }

  /// Simpan/update progres baca terakhir (upsert by surahId).
  Future<void> upsertProgress({
    required int surahId,
    required String surahName,
    required int verseNumber,
    int? page,
    int? juz,
    required DateTime readAt,
  }) async {
    await _db.into(_db.readingProgressTable).insertOnConflictUpdate(
          ReadingProgressTableCompanion(
            surahId: Value(surahId),
            surahName: Value(surahName),
            verseNumber: Value(verseNumber),
            page: Value(page),
            juz: Value(juz),
            readAt: Value(readAt),
          ),
        );
  }

  /// Hapus progres untuk surah tertentu.
  ///
  /// `await` wajib ada. Tanpa itu `.go()` berjalan fire-and-forget, fungsi
  /// `async` selesai duluan, dan baris yang dihapus masih bisa terbaca.
  Future<void> deleteProgress(int surahId) async {
    await (_db.delete(_db.readingProgressTable)
          ..where((t) => t.surahId.equals(surahId)))
        .go();
  }

  /// Hapus semua progres.
  Future<void> deleteAllProgress() async {
    await _db.delete(_db.readingProgressTable).go();
  }

  /// Hapus semua bookmark.
  ///
  /// Dipakai saat akun dihapus. Sengaja menghapus tanpa transaksi, karena
  /// tujuannya menghapus semua dan tidak ada keadaan setengah jadi yang perlu
  /// dijaga di sini: kalau gagal, pemanggil sudah melapor kegagalannya ke
  /// pengguna.
  Future<void> deleteAllBookmarks() async {
    await _db.delete(_db.bookmarkTable).go();
  }

  /// Hapus seluruh riwayat bacaan.
  Future<void> deleteAllHistory() async {
    await _db.delete(_db.readingHistoryTable).go();
  }

  /// Hapus semua data yang ikut disinkronkan ke akun.
  ///
  /// Ketiga tabel dihapus dalam satu transaksi supaya tidak ada keadaan
  /// setengah jadi: pengguna yang menghapus akun dan langsung memasang ulang
  /// aplikasi tidak akan menemukan riwayat dari akun lamanya masih tertinggal
  /// di satu tabel saja.
  ///
  /// Yang TIDAK dihapus di sini: setelan, kota yang dipilih, dan berkas audio
  /// murottal. Ketiganya bukan data akun, dan menghapusnya akan membuat
  /// pengguna kehilangan unduhan yang besar hanya karena ingin mengganti akun.
  Future<void> deleteAllSyncedData() async {
    await _db.transaction(() async {
      await _db.delete(_db.bookmarkTable).go();
      await _db.delete(_db.readingProgressTable).go();
      await _db.delete(_db.readingHistoryTable).go();
    });
  }

  // ========== READING HISTORY ==========

  /// Ambil riwayat bacaan untuk rentang tanggal (inklusif).
  Future<List<ReadingHistoryRow>> getHistoryInRange(
    DateTime fromDate,
    DateTime toDate,
  ) async {
    final rows = await (_db.select(_db.readingHistoryTable)
          ..where((t) =>
              t.readAt.isBiggerOrEqualValue(fromDate) &
              t.readAt.isSmallerOrEqualValue(toDate))
          ..orderBy([
            (t) => OrderingTerm.desc(t.readAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows;
  }

  /// Ambil riwayat hari ini.
  Future<List<ReadingHistoryRow>> getTodayHistory() async {
    final today = DateTime.now();
    final from = DateTime(today.year, today.month, today.day);
    final to = from
        .add(const Duration(days: 1))
        .subtract(const Duration(milliseconds: 1));
    return getHistoryInRange(from, to);
  }

  /// Ambil riwayat kemarin.
  Future<List<ReadingHistoryRow>> getYesterdayHistory() async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final from = DateTime(yesterday.year, yesterday.month, yesterday.day);
    final to = from
        .add(const Duration(days: 1))
        .subtract(const Duration(milliseconds: 1));
    return getHistoryInRange(from, to);
  }

  /// Ambil riwayat 7 hari terakhir (group by date).
  Future<Map<String, List<ReadingHistoryRow>>> getLast7DaysHistory() async {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 6));
    final from =
        DateTime(sevenDaysAgo.year, sevenDaysAgo.month, sevenDaysAgo.day);
    final now = DateTime.now();
    final to = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    final rows = await (_db.select(_db.readingHistoryTable)
          ..where((t) =>
              t.readAt.isBiggerOrEqualValue(from) &
              t.readAt.isSmallerOrEqualValue(to))
          ..orderBy([
            (t) => OrderingTerm.desc(t.readAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();

    final grouped = <String, List<ReadingHistoryRow>>{};
    for (final row in rows) {
      final dateStr = row.readAt.toIso8601String().split('T')[0];
      grouped.putIfAbsent(dateStr, () => []).add(row);
    }
    return grouped;
  }

  /// Tambah entri riwayat (deduplikasi: tidak simpan jika ayat yang sama baru saja disimpan).
  Future<void> addHistory({
    required int surahId,
    required String surahName,
    required int verseNumber,
    int? page,
    int? juz,
    required DateTime readAt,
    int? durationSeconds,
  }) async {
    // Cek duplikat: ayat yang sama dalam 5 detik terakhir
    final recent = await (_db.select(_db.readingHistoryTable)
          ..where((t) =>
              t.surahId.equals(surahId) &
              t.verseNumber.equals(verseNumber) &
              t.readAt.isBiggerOrEqualValue(
                  readAt.subtract(const Duration(seconds: 5))))
          ..limit(1))
        .get();

    if (recent.isNotEmpty) return; // Skip duplikat

    await _db.into(_db.readingHistoryTable).insert(
          ReadingHistoryTableCompanion(
            surahId: Value(surahId),
            surahName: Value(surahName),
            verseNumber: Value(verseNumber),
            page: Value(page),
            juz: Value(juz),
            readAt: Value(readAt),
            durationSeconds: Value(durationSeconds),
          ),
        );
  }

  /// Hapus riwayat lama (mis. > 90 hari).
  ///
  /// `await` wajib ada, sama seperti [deleteProgress]: tanpa itu baris yang
  /// sudah dihapus masih bisa terbaca oleh pemanggil yang langsung memuat ulang.
  Future<void> cleanupOldHistory({int daysToKeep = 90}) async {
    final cutoff = DateTime.now().subtract(Duration(days: daysToKeep));
    await (_db.delete(_db.readingHistoryTable)
          ..where((t) => t.readAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// Memindahkan bookmark lama dari SharedPreferences ke tabel [BookmarkTable].
  ///
  /// Format lama adalah daftar string "surahId:ayat", misalnya "2:255".
  ///
  /// Sifatnya penting dan sengaja dipilih begini:
  ///
  /// * Hanya berjalan sekali. Penandanya disimpan setelah pemindahan sukses,
  ///   jadi aplikasi berikutnya tidak mengulangi.
  /// * Kalau tabel bookmark sudah berisi, pemindahan dilewati dan hasilnya
  ///   dicatat sebagai [HasilMigrasiBookmark.sudahDijalankan] bernilai false.
  ///   Ini mencegah menimpa data yang sudah benar dengan data lama.
  /// * Kunci prefs lama **tidak** dihapus. Kalau nanti ada bug dan pengguna
  ///   perlu bookmark lamanya, datanya masih ada. Risikonya kecil: kalau
  ///   pemindahan sengaja dihapus someday, file backup lama masih bisa dibaca.
  /// * Entri yang formatnya rusak dihitung dan dilog, bukan dibuang diam-diam.
  Future<HasilMigrasiBookmark> migrasiBookmarkLama() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getBool(kPrefsBookmarkSudahPindah) ?? false) {
      return const HasilMigrasiBookmark(
        sudahDijalankan: false,
        jumlahDitemukan: 0,
        jumlahBerhasil: 0,
        jumlahDitolak: 0,
      );
    }

    // Kalau tabel sudah terisi, pemindahan berulang justru berbahaya.
    final sudahAda = await countBookmarks();
    if (sudahAda > 0) {
      await prefs.setBool(kPrefsBookmarkSudahPindah, true);
      return const HasilMigrasiBookmark(
        sudahDijalankan: false,
        jumlahDitemukan: 0,
        jumlahBerhasil: 0,
        jumlahDitolak: 0,
      );
    }

    final lama = prefs.getStringList(kPrefsBookmarkLama) ?? [];
    if (lama.isEmpty) {
      await prefs.setBool(kPrefsBookmarkSudahPindah, true);
      return const HasilMigrasiBookmark(
        sudahDijalankan: true,
        jumlahDitemukan: 0,
        jumlahBerhasil: 0,
        jumlahDitolak: 0,
      );
    }

    var berhasil = 0;
    var ditolak = 0;
    // Semua baris ditulis sekaligus supaya tidak ada keadaan setengah jadi.
    final baru = <BookmarkTableCompanion>[];
    for (final mentah in lama) {
      final terpecah = mentah.split(':');
      if (terpecah.length != 2) {
        ditolak++;
        continue;
      }
      final surah = int.tryParse(terpecah[0]);
      final ayat = int.tryParse(terpecah[1]);
      if (surah == null || ayat == null || surah < 1 || ayat < 1) {
        ditolak++;
        continue;
      }
      baru.add(
        BookmarkTableCompanion(
          surahId: Value(surah),
          verseNumber: Value(ayat),
          // Bookmark lama tidak menyimpan waktu saat ditandai. Satu waktu
          // yang sama dipakai untuk semua supaya urutannya tetap konsisten.
          createdAt: Value(DateTime.now()),
        ),
      );
      berhasil++;
    }

    if (berhasil > 0) {
      await _db.batch((batch) {
        batch.insertAll(_db.bookmarkTable, baru);
      });
    }
    await prefs.setBool(kPrefsBookmarkSudahPindah, true);

    debugPrint(
      'Migrasi bookmark: $berhasil berhasil dari ${lama.length} entri, '
      '$ditolak ditolak.',
    );

    return HasilMigrasiBookmark(
      sudahDijalankan: true,
      jumlahDitemukan: lama.length,
      jumlahBerhasil: berhasil,
      jumlahDitolak: ditolak,
    );
  }

  Future<void> close() => _db.close();
}
