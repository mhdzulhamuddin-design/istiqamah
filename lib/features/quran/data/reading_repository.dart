import '../../../core/quran_repository.dart';
import '../juz_data.dart';
import '../models/reading_progress.dart';
import 'reading_local_datasource.dart';

/// Repository untuk mengelola progres dan riwayat bacaan Quran.
/// Menggunakan Drift/SQLite untuk persistensi offline.
class ReadingRepository {
  ReadingRepository([ReadingLocalDatasource? datasource])
      : _ds = datasource ?? ReadingLocalDatasource.instance;

  final ReadingLocalDatasource _ds;

  ReadingLocalDatasource get datasource => _ds;

  // ========== LAST READ POSITION ==========

  /// Dapatkan posisi baca terakhir overall.
  Future<ReadingProgress?> getLastReadPosition() async {
    final row = await _ds.getLastProgress();
    if (row == null) return null;
    return _progressFromRow(row);
  }

  /// Dapatkan posisi baca terakhir untuk surah tertentu.
  Future<ReadingProgress?> getSurahProgress(int surahId) async {
    final row = await _ds.getProgress(surahId);
    if (row == null) return null;
    return _progressFromRow(row);
  }

  /// Simpan posisi baca terakhir (dipanggil saat user scroll/pindah ayat).
  /// Menggunakan debounce internal via [ReadingProgressProvider].
  Future<void> saveProgress({
    required int surahId,
    required int verseNumber,
    int? page,
    int? juz,
  }) async {
    final surah = QuranRepository.surah(surahId);
    if (surah == null) return;

    await _ds.upsertProgress(
      surahId: surahId,
      surahName: surah.latin,
      verseNumber: verseNumber,
      page: page ?? _calculatePage(surahId, verseNumber),
      juz: juz ?? _calculateJuz(surahId, verseNumber),
      readAt: DateTime.now(),
    );
  }

  // ========== READING HISTORY ==========

  /// Dapatkan riwayat bacaan hari ini.
  Future<List<ReadingHistory>> getTodayHistory() async {
    final rows = await _ds.getTodayHistory();
    return rows.map(_historyFromRow).toList();
  }

  /// Dapatkan riwayat bacaan kemarin.
  Future<List<ReadingHistory>> getYesterdayHistory() async {
    final rows = await _ds.getYesterdayHistory();
    return rows.map(_historyFromRow).toList();
  }

  /// Dapatkan riwayat 7 hari terakhir (grouped by date).
  Future<Map<String, List<ReadingHistory>>> getLast7DaysHistory() async {
    final grouped = await _ds.getLast7DaysHistory();
    return grouped.map(
      (k, v) => MapEntry(k, v.map(_historyFromRow).toList()),
    );
  }

  /// Tambah entri riwayat (deduplikasi otomatis).
  Future<void> addHistory({
    required int surahId,
    required int verseNumber,
    int? page,
    int? juz,
    int? durationSeconds,
  }) async {
    final surah = QuranRepository.surah(surahId);
    if (surah == null) return;

    await _ds.addHistory(
      surahId: surahId,
      surahName: surah.latin,
      verseNumber: verseNumber,
      page: page ?? _calculatePage(surahId, verseNumber),
      juz: juz ?? _calculateJuz(surahId, verseNumber),
      readAt: DateTime.now(),
      durationSeconds: durationSeconds,
    );
  }

  /// Bersihkan riwayat lama.
  Future<void> cleanupOldHistory({int daysToKeep = 90}) async {
    await _ds.cleanupOldHistory(daysToKeep: daysToKeep);
  }

  // ========== HELPERS ==========

  ReadingProgress _progressFromRow(dynamic row) => ReadingProgress(
        surahId: row.surahId,
        surahName: row.surahName,
        verseNumber: row.verseNumber,
        page: row.page,
        juz: row.juz,
        readAt: row.readAt,
      );

  ReadingHistory _historyFromRow(dynamic row) => ReadingHistory(
        id: row.id,
        surahId: row.surahId,
        surahName: row.surahName,
        verseNumber: row.verseNumber,
        page: row.page,
        juz: row.juz,
        readAt: row.readAt,
        durationSeconds: row.durationSeconds,
      );

  /// Hitung halaman mushaf (asumsi standar: 604 halaman, ~15 ayat per halaman).
  /// Implementasi sederhana, bisa diperbaiki dengan data halaman yang akurat.
  int _calculatePage(int surahId, int verseNumber) {
    // Estimasi kasar: global ayat number / 15 + 1
    final globalAyah =
        QuranRepository.getGlobalAyahNumber(surahId, verseNumber);
    return ((globalAyah - 1) ~/ 15) + 1;
  }

  /// Hitung Juz dari batas mushaf pada [JuzData].
  ///
  /// Sebelumnya memakai pembagian linear `ayat / 208`, padahal itu bukan
  /// batas juz sehingga nomor yang ditampilkan hampir selalu keliru.
  int _calculateJuz(int surahId, int verseNumber) =>
      JuzData.juzOf(surahId, verseNumber) ?? 1;

  Future<void> close() => _ds.close();
}
