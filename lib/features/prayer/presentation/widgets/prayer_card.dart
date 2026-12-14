import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../models/prayer_log.dart';

/// Satu baris jadwal shalat bergaya daftar: ikon, nama, waktu, dan status
/// di sebelah kanan (Selesai / Sekarang / Tandai).
///
/// Ketuk baris untuk membuka konfirmasi menandai sudah sholat atau
/// membatalkan tandaan (pengguna tetap harus menandai sendiri).
class PrayerCard extends StatelessWidget {
  const PrayerCard({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.status,
    required this.onMark,
    required this.onCancel,
    this.highlighted = false,
    this.isUpcoming = true,
    this.showDivider = false,
  });

  final String prayerName;
  final String prayerTime;
  final PrayerStatus status;
  final VoidCallback onMark;
  final VoidCallback onCancel;

  /// Waktu shalat ini sedang berjalan (kartu "Waktu Shalat Sekarang").
  final bool highlighted;

  /// Waktu shalat ini belum tiba.
  final bool isUpcoming;

  /// Garis pemisah di atas baris (untuk daftar di dalam satu kartu).
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final done = status == PrayerStatus.completed;
    final cancelled = status == PrayerStatus.cancelled;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDivider)
          Divider(
            height: 1,
            indent: 64,
            endIndent: 14,
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        InkWell(
          onTap: () => _confirm(context, done: done),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.07)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: highlighted
                  ? Border.all(
                      color: AppColors.primary
                          .withValues(alpha: isDark ? 0.30 : 0.16),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary
                        .withValues(alpha: isDark ? 0.20 : 0.09),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary
                          .withValues(alpha: isDark ? 0.30 : 0.12),
                    ),
                  ),
                  child: Icon(
                    PrayerNames.icon(prayerName),
                    color: primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        prayerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          height: 1.15,
                          letterSpacing: -0.15,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        prayerTime.isEmpty ? '--:--' : prayerTime,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                          height: 1.15,
                          color:
                              highlighted ? primary : mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _trailing(context, done: done, cancelled: cancelled),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _trailing(BuildContext context,
      {required bool done, required bool cancelled}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final success = isDark ? const Color(0xFF6FD3A0) : const Color(0xFF1E8E5A);

    if (done) {
      return _pill(
        context,
        background: success.withValues(alpha: isDark ? 0.18 : 0.10),
        border: success.withValues(alpha: isDark ? 0.30 : 0.18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, color: success, size: 14),
            const SizedBox(width: 4),
            Text(
              'Selesai',
              style: TextStyle(
                color: success,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    if (cancelled) {
      return _pill(
        context,
        background: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.55),
        border: Colors.transparent,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cancel_outlined,
              color: mutedTextColor(context),
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              'Dibatalkan',
              style: TextStyle(
                color: mutedTextColor(context),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (highlighted) {
      return _pill(
        context,
        background: AppColors.primary,
        border: AppColors.primary,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            const Text(
              'Sekarang',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    if (prayerTime.isEmpty) {
      return Text(
        'Belum tersedia',
        style: TextStyle(
          color: mutedTextColor(context),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (isUpcoming) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Belum tiba',
            style: TextStyle(
              color: mutedTextColor(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.access_time_rounded,
            color: mutedTextColor(context),
            size: 14,
          ),
        ],
      );
    }

    return _pill(
      context,
      background: AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.09),
      border: AppColors.primary.withValues(alpha: isDark ? 0.30 : 0.16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline_rounded, color: primary, size: 14),
          const SizedBox(width: 4),
          Text(
            'Tandai',
            style: TextStyle(
              color: primary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(
    BuildContext context, {
    required Color background,
    required Color border,
    required Widget child,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: border),
        ),
        child: child,
      );

  /// Konfirmasi sebelum menandai atau membatalkan (opsi batal selalu ada).
  Future<void> _confirm(BuildContext context, {required bool done}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text(
          done ? 'Batalkan tandaan?' : 'Tandai sudah sholat?',
          style: const TextStyle(fontSize: 17),
        ),
        content: Text(
          done
              ? 'Tandaan sholat $prayerName hari ini akan dihapus.'
              : 'Sholat $prayerTime akan ditandai sudah sholat.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              // Tombol "Batalkan" memakai warna permukaan, bukan abu-abu tetap.
              // Di tema gelap, `Colors.grey.shade600` tampak seperti tombol
              // utama padahal ia hanya pembatal.
              backgroundColor: done
                  ? Theme.of(ctx).colorScheme.surfaceContainerHighest
                  : AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(done ? 'Batalkan' : 'Tandai'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (done) {
        onCancel();
      } else {
        onMark();
      }
    }
  }
}
