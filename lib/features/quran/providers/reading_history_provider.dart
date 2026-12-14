import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reading_repository.dart';
import '../models/reading_progress.dart';
import 'last_read_provider.dart';

/// Provider untuk riwayat bacaan (grouped by date).
class ReadingHistoryProvider
    extends StateNotifier<AsyncValue<Map<String, List<ReadingHistory>>>> {
  ReadingHistoryProvider(this._repo) : super(const AsyncValue.loading()) {
    _load();
  }

  final ReadingRepository _repo;

  Future<void> _load() async {
    try {
      final history = await _repo.getLast7DaysHistory();
      state = AsyncValue.data(history);
    } catch (e, st) {
      // Dicetak agar penyebab kegagalan database terlihat di log.
      debugPrint('readingHistoryProvider gagal: $e\n$st');
      state = AsyncValue.error(e, st);
    }
  }

  /// Refresh riwayat.
  Future<void> refresh() async {
    await _load();
  }

  /// Tambah entri riwayat (dipanggil saat user baca ayat).
  Future<void> addHistory({
    required int surahId,
    required int verseNumber,
    int? page,
    int? juz,
    int? durationSeconds,
  }) async {
    await _repo.addHistory(
      surahId: surahId,
      verseNumber: verseNumber,
      page: page,
      juz: juz,
      durationSeconds: durationSeconds,
    );
    await _load();
  }

  /// Hapus riwayat lama.
  Future<void> cleanup({int daysToKeep = 90}) async {
    await _repo.cleanupOldHistory(daysToKeep: daysToKeep);
    await _load();
  }
}

/// Provider global untuk ReadingHistoryProvider.
final readingHistoryProvider = StateNotifierProvider<ReadingHistoryProvider,
    AsyncValue<Map<String, List<ReadingHistory>>>>(
  (ref) => ReadingHistoryProvider(ref.watch(readingRepositoryProvider)),
);

/// Helper: format tanggal untuk tampilan (Hari ini, Kemarin, atau tanggal).
String formatHistoryDate(String dateStr) {
  final date = DateTime.parse(dateStr);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final compareDate = DateTime(date.year, date.month, date.day);

  if (compareDate == today) return 'Hari ini';
  if (compareDate == yesterday) return 'Kemarin';

  // Format: Senin, 15 Januari 2025
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}
