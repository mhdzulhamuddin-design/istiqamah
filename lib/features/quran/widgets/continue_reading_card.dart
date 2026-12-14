import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/quran_repository.dart';
import '../../audio/providers/murottal_player.dart';
import '../models/reading_progress.dart';
import '../providers/last_read_provider.dart';

/// Kartu "Terakhir dibaca" di Beranda.
///
/// Versi ringkas ini menggantikan kartu putih berisi progress bar dan bagian
/// murottal. Informasi yang paling penting—surah dan ayat terakhir—tetap
/// ditampilkan, tetapi dalam satu baris hijau yang sesuai dengan desain
/// beranda. Bila belum ada riwayat bacaan, kartu mengajak pengguna memulai
/// dari Al-Fatihah.
class ContinueReadingCard extends ConsumerWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastReadAsync = ref.watch(lastReadProvider);
    final audioSurahId = murottalPlayer.surahId;
    final audioAyah = murottalPlayer.currentAyah.value;

    return lastReadAsync.when(
      data: (progress) => _buildCard(
        context,
        progress: progress,
        audioSurahId: audioSurahId,
        audioAyah: audioAyah,
      ),
      loading: () => const _KartuTerakhirDibacaSkeleton(),
      error: (_, __) => const _KartuTerakhirDibaca(
        subtitle: 'Riwayat bacaan belum bisa dimuat',
        title: 'Buka Al-Qur\'an',
        icon: Icons.menu_book_rounded,
        tujuan: '/quran',
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required ReadingProgress? progress,
    required int? audioSurahId,
    required int? audioAyah,
  }) {
    final adaAudio = audioSurahId != null && audioAyah != null;

    if (progress == null && !adaAudio) {
      return const _KartuTerakhirDibaca(
        subtitle: 'Belum ada riwayat bacaan',
        title: 'Mulai dari Al-Fatihah',
        icon: Icons.menu_book_rounded,
        tujuan: '/quran/1',
      );
    }

    final surahId = progress?.surahId ?? audioSurahId!;
    final surah = QuranRepository.surah(surahId);
    if (surah == null) {
      return const _KartuTerakhirDibaca(
        subtitle: 'Riwayat bacaan belum bisa dimuat',
        title: 'Buka Al-Qur\'an',
        icon: Icons.menu_book_rounded,
        tujuan: '/quran',
      );
    }

    if (progress != null) {
      return _KartuTerakhirDibaca(
        subtitle: 'Sudah baca Quran? Terakhir dibaca',
        title: 'QS. ${surah.latin}: Ayat ${progress.verseNumber}',
        icon: Icons.auto_stories_rounded,
        tujuan: '/quran/${progress.surahId}?ayah=${progress.verseNumber}',
      );
    }

    return _KartuTerakhirDibaca(
      subtitle: 'Terakhir didengar',
      title: '${surah.latin} • Ayat $audioAyah',
      icon: Icons.headphones_rounded,
      tujuan: '/quran/$audioSurahId?ayah=$audioAyah&play=1',
    );
  }
}

/// Satu-satunya bentuk kartu terakhir dibaca, dipakai untuk data bacaan,
/// murottal, maupun keadaan kosong.
class _KartuTerakhirDibaca extends StatelessWidget {
  const _KartuTerakhirDibaca({
    required this.subtitle,
    required this.title,
    required this.icon,
    required this.tujuan,
  });

  final String subtitle;
  final String title;
  final IconData icon;
  final String tujuan;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final radius = BorderRadius.circular(20);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, AppColors.primaryDark],
        ),
        borderRadius: radius,
        boxShadow: AppShadow.melayang(primary),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(tujuan),
          splashColor: Colors.white.withValues(alpha: 0.12),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: primary, size: 23),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.86),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kerangka kartu saat riwayat bacaan masih dimuat.
class _KartuTerakhirDibacaSkeleton extends StatelessWidget {
  const _KartuTerakhirDibacaSkeleton();

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withValues(alpha: 0.08)),
      ),
    );
  }
}
