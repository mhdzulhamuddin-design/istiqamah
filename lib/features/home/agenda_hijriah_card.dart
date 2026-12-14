import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/hijri_events.dart';
import '../../shared/widgets/modern_card.dart';

/// Kartu kecil berisi agenda hijriah yang paling dekat.
///
/// Tampil sebagai satu baris ringkas di bawah header supaya tidak mengganggu
/// alur utama beranda. Mengetuknya membuka kalender hijriah.
class AgendaHijriahCard extends StatelessWidget {
  const AgendaHijriahCard({super.key, this.now});

  /// Dipakai pratinjau/golden supaya hitungan mundur tidak berubah tiap hari.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final agenda = HijriEvents.berikutnya(now: now);
    if (agenda == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

    return ModernCard(
      radius: 16,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      onTap: () => context.push('/calendar'),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.24),
              ),
            ),
            child: Icon(
              Icons.event_rounded,
              size: 19,
              color: gold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings(context).terjemah('Agenda Hijriah Terdekat'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  agenda.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.15,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${agenda.hijri} • ${agenda.gregorian}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.2,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Text(
              agenda.countdownLabel,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Icon(Icons.chevron_right_rounded, size: 17, color: muted),
        ],
      ),
    );
  }
}
