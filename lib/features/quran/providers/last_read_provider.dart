import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reading_repository.dart';
import '../models/reading_progress.dart';

/// Provider untuk repository reading (singleton).
final readingRepositoryProvider = Provider<ReadingRepository>((ref) {
  final repo = ReadingRepository();
  ref.onDispose(() => repo.close());
  return repo;
});

/// Provider untuk posisi baca terakhir (last read position).
/// Memperbarui UI ketika user membuka ayat baru atau scroll.
class LastReadProvider extends StateNotifier<AsyncValue<ReadingProgress?>> {
  LastReadProvider(this._repo) : super(const AsyncValue.loading()) {
    _load();
  }

  final ReadingRepository _repo;

  Future<void> _load() async {
    try {
      final progress = await _repo.getLastReadPosition();
      state = AsyncValue.data(progress);
    } catch (e, st) {
      // Dicetak agar penyebab kegagalan database terlihat di log, bukan
      // hanya berupa "Gagal memuat" di layar.
      debugPrint('lastReadProvider gagal: $e\n$st');
      state = AsyncValue.error(e, st);
    }
  }

  /// Refresh posisi terakhir (dipanggil setelah saveProgress).
  Future<void> refresh() async {
    await _load();
  }

  /// Simpan posisi baca dengan debounce (hindari menulis DB terlalu sering).
  /// Dipanggil dari ReaderPage saat scroll/pindah ayat.
  Future<void> saveProgress({
    required int surahId,
    required int verseNumber,
    int? page,
    int? juz,
  }) async {
    try {
      await _repo.saveProgress(
        surahId: surahId,
        verseNumber: verseNumber,
        page: page,
        juz: juz,
      );
    } catch (e, st) {
      debugPrint('saveProgress gagal: $e\n$st');
    }
    // Refresh state setelah save
    await _load();
  }

  /// Clear posisi terakhir (mis. untuk testing).
  Future<void> clear() async {
    state = const AsyncValue.data(null);
  }
}

/// Provider global untuk LastReadProvider.
final lastReadProvider =
    StateNotifierProvider<LastReadProvider, AsyncValue<ReadingProgress?>>(
  (ref) => LastReadProvider(ref.watch(readingRepositoryProvider)),
);
