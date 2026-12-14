import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/card_header.dart';
import '../../../../shared/widgets/modern_card.dart';
import '../../../ads/banner_iklan.dart';
import '../../models/prayer_log.dart';

/// Kartu "Sholat Hari Ini": daftar 5 sholat + progres + persentase.
///
/// Warna kartu & teks mengikuti tema aktif (terang maupun malam).
class PrayerProgressCard extends StatelessWidget {
  const PrayerProgressCard({
    super.key,
    required this.statuses,
    this.onSeeSchedule,
    this.title = 'Sholat Hari Ini',
    this.onDark = false,
  });

  /// Nama sholat -> statusnya hari ini.
  final Map<String, PrayerStatus> statuses;
  final VoidCallback? onSeeSchedule;
  final String title;

  /// True kalau kartu ditampilkan di atas permukaan gelap beranda.
  final bool onDark;

  int get _completed =>
      statuses.values.where((s) => s == PrayerStatus.completed).length;

  @override
  Widget build(BuildContext context) {
    const total = PrayerNames.total;
    final fraction = total == 0 ? 0.0 : _completed / total;
    final percent = (fraction * 100).round();

    return ModernCard(
      dark: onDark,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            icon: Icons.mosque_outlined,
            title: title,
            subtitle: 'Tandai sholat yang sudah kamu kerjakan',
            onDark: onDark,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: onDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : AppColors.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: onDark
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.primary.withValues(alpha: 0.14),
                ),
              ),
              child: Text(
                '$_completed / $total',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: onDark ? AppColors.goldLight : AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          _StatusRow(
            label: 'Subuh',
            status: statuses['Subuh'] ?? PrayerStatus.unmarked,
            onDark: onDark,
          ),
          _StatusRow(
            label: 'Dzuhur',
            status: statuses['Dzuhur'] ?? PrayerStatus.unmarked,
            onDark: onDark,
          ),
          _StatusRow(
            label: 'Ashar',
            status: statuses['Ashar'] ?? PrayerStatus.unmarked,
            onDark: onDark,
          ),
          _StatusRow(
            label: 'Maghrib',
            status: statuses['Maghrib'] ?? PrayerStatus.unmarked,
            onDark: onDark,
          ),
          _StatusRow(
            label: 'Isya',
            status: statuses['Isya'] ?? PrayerStatus.unmarked,
            onDark: onDark,
          ),
          const SizedBox(height: 15),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ModernProgressBar(
              value: value,
              onDark: onDark,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Progress hari ini',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: onDark
                        ? Colors.white.withValues(alpha: 0.68)
                        : mutedTextColor(context),
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: onDark ? AppColors.goldLight : AppColors.primary,
                ),
              ),
            ],
          ),
          if (onSeeSchedule != null) ...[
            const SizedBox(height: 14),
            ModernPillButton(
              label: 'Lihat Jadwal',
              icon: Icons.schedule_rounded,
              onTap: onSeeSchedule,
              expanded: true,
              filled: !onDark,
              onDark: onDark,
            ),
          ],
          const SizedBox(height: 14),
          BannerIklan(onDark: onDark),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.status,
    required this.onDark,
  });

  final String label;
  final PrayerStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final done = status == PrayerStatus.completed;
    final cancelled = status == PrayerStatus.cancelled;
    final scheme = Theme.of(context).colorScheme;
    final warnaIkon = onDark ? AppColors.goldLight : AppColors.primary;
    final warnaRedup =
        onDark ? Colors.white.withValues(alpha: 0.48) : mutedTextColor(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: done
              ? onDark
                  ? <Color>[
                      AppColors.gold.withValues(alpha: 0.18),
                      AppColors.gold.withValues(alpha: 0.05),
                    ]
                  : <Color>[
                      AppColors.primary.withValues(alpha: 0.11),
                      AppColors.primary.withValues(alpha: 0.035),
                    ]
              : onDark
                  ? <Color>[
                      Colors.white.withValues(alpha: 0.08),
                      Colors.white.withValues(alpha: 0.03),
                    ]
                  : <Color>[
                      scheme.surface,
                      Color.alphaBlend(
                        AppColors.primary.withValues(alpha: 0.025),
                        scheme.surface,
                      ),
                    ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: done
              ? onDark
                  ? AppColors.gold.withValues(alpha: 0.30)
                  : AppColors.primary.withValues(alpha: 0.16)
              : onDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : AppColors.primary.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: child,
            ),
            child: Icon(
              done
                  ? Icons.check_circle
                  : cancelled
                      ? Icons.cancel_outlined
                      : Icons.radio_button_unchecked,
              key: ValueKey(status),
              size: 18,
              color: done ? warnaIkon : warnaRedup,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
              color: cancelled
                  ? warnaRedup
                  : onDark
                      ? Colors.white
                      : scheme.onSurface,
            ),
          ),
          if (cancelled) ...[
            const SizedBox(width: 6),
            Text(
              'Dibatalkan',
              style: TextStyle(
                fontSize: 10.5,
                color: warnaRedup,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
