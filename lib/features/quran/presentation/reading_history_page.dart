import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/quran_repository.dart';
import '../../../core/settings_provider.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../providers/reading_history_provider.dart';
import '../models/reading_progress.dart';
import '../../ads/banner_iklan.dart';

/// Halaman Riwayat Bacaan.
class ReadingHistoryPage extends ConsumerStatefulWidget {
  const ReadingHistoryPage({super.key});

  @override
  ConsumerState<ReadingHistoryPage> createState() => _ReadingHistoryPageState();
}

class _ReadingHistoryPageState extends ConsumerState<ReadingHistoryPage> {
  @override
  void initState() {
    super.initState();
    // Refresh saat buka halaman
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(readingHistoryProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(readingHistoryProvider);
    final data = historyAsync.valueOrNull;
    final totalAyat = _hitungAyatUnik(data);
    final hariAktif = data?.length ?? 0;

    return Scaffold(
      body: Column(
        children: [
          AppPageHeader(
            eyebrow: 'AL-QUR\'AN',
            title: 'Riwayat Bacaan',
            subtitle: const Text('Jejak bacaan 7 hari terakhir'),
            icon: Icons.history_rounded,
            actions: [
              _GlassAction(
                icon: Icons.refresh_rounded,
                tooltip: 'Segarkan',
                onPressed: () =>
                    ref.read(readingHistoryProvider.notifier).refresh(),
              ),
            ],
            bottom: _HistorySummary(
              ayat: totalAyat,
              hari: hariAktif,
              memuat: historyAsync.isLoading,
            ),
          ),
          Expanded(child: _buildContent(historyAsync)),
        ],
      ),
    );
  }

  Widget _buildContent(
    AsyncValue<Map<String, List<ReadingHistory>>> historyAsync,
  ) {
    return historyAsync.when(
      data: (groupedHistory) {
        if (groupedHistory.isEmpty) {
          return _buildEmptyState();
        }

        // Sort dates descending (newest first)
        final sortedDates = groupedHistory.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, AppSpacing.bottomContentWithSafeArea(context)),
          // +1 untuk banner di akhir daftar.
          itemCount: sortedDates.length + 1,
          itemBuilder: (context, index) {
            // Item terakhir bukan tanggal, tapi iklan.
            if (index == sortedDates.length) {
              return const Padding(
                padding: EdgeInsets.only(top: 16),
                child: BannerIklan(),
              );
            }
            final dateStr = sortedDates[index];
            final entries = groupedHistory[dateStr]!;
            final displayDate = formatHistoryDate(dateStr);

            return _buildDateSection(context, displayDate, entries);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            const Text('Gagal memuat riwayat'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(readingHistoryProvider.notifier).refresh(),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  /// Jumlah ayat unik dari seluruh riwayat, bukan jumlah baris.
  ///
  /// Database hanya menahan ayat yang sama dalam 5 detik, jadi membaca satu
  /// ayat lalu naik-turun lagi bisa menghasilkan dua baris untuk ayat yang
  /// sama. Angka di header harus tetap masuk akal.
  int _hitungAyatUnik(Map<String, List<ReadingHistory>>? data) {
    if (data == null) return 0;
    final unik = <String>{};
    for (final entries in data.values) {
      for (final entry in entries) {
        unik.add('${entry.surahId}:${entry.verseNumber}');
      }
    }
    return unik.length;
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.primary.withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Icon(
                Icons.history_rounded,
                color: accentColorOnSurface(context),
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Riwayat Bacaan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Mulai membaca Al-Qur\'an dan riwayat bacaan akan tersimpan '
              'secara otomatis.',
              style: TextStyle(
                fontSize: 13.5,
                color: mutedTextColor(context),
                height: 1.55,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/quran/1'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Mulai Membaca'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSection(
    BuildContext context,
    String displayDate,
    List<ReadingHistory> entries,
  ) {
    final jumlahAyat =
        entries.map((e) => '${e.surahId}:${e.verseNumber}').toSet().length;
    final accent = accentColorOnSurface(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: SettingsProvider().headerGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                displayDate,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '$jumlahAyat ayat',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        ModernCard(
          radius: 18,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < entries.length; index++) ...[
                if (index > 0)
                  const Divider(height: 1, indent: 68, endIndent: 16),
                _buildHistoryItem(
                  context,
                  entries[index],
                  index == entries.length - 1,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    ReadingHistory history,
    bool isLast,
  ) {
    final surah = QuranRepository.surah(history.surahId);
    if (surah == null) return const SizedBox.shrink();

    final accent = accentColorOnSurface(context);
    final adaDurasi =
        history.durationSeconds != null && history.durationSeconds! > 0;

    return InkWell(
      borderRadius: isLast
          ? const BorderRadius.vertical(bottom: Radius.circular(18))
          : BorderRadius.zero,
      onTap: () => _onItemTap(history),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
        child: Row(
          children: [
            _SurahNumber(number: history.surahId),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    surah.latin,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Ayat ${history.verseNumber} • Juz ${history.juz}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(history.readAt),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: mutedTextColor(context),
                  ),
                ),
                if (adaDurasi) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      _formatDuration(history.durationSeconds!),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: mutedTextColor(context),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTap(ReadingHistory history) {
    context.push('/quran/${history.surahId}?ayah=${history.verseNumber}');
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}dtk';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (remainingSeconds == 0) return '${minutes}min';
    return '${minutes}min ${remainingSeconds}dtk';
  }
}

/// Panel kaca ringkas di bawah judul header.
class _HistorySummary extends StatelessWidget {
  const _HistorySummary({
    required this.ayat,
    required this.hari,
    required this.memuat,
  });

  final int ayat;
  final int hari;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.10)
            : AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              value: memuat ? '—' : '$ayat',
              label: 'Ayat dibaca',
            ),
          ),
          const _SummaryDivider(),
          Expanded(
            child: _SummaryItem(
              value: memuat ? '—' : '$hari',
              label: 'Hari aktif',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOnSurface(context);
    final muted = mutedTextColor(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: muted,
          ),
        ),
      ],
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      height: 24,
      color: isDark
          ? Colors.white.withValues(alpha: 0.16)
          : AppColors.primary.withValues(alpha: 0.14),
    );
  }
}

/// Tombol aksi bulat bergaya kaca di header.
class _GlassAction extends StatelessWidget {
  const _GlassAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.14)
          : AppColors.primary.withValues(alpha: 0.08),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : AppColors.primary,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// Badge nomor surah dengan gradien tipis.
class _SurahNumber extends StatelessWidget {
  const _SurahNumber({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOnSurface(context);

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.22),
            accent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
      ),
    );
  }
}
