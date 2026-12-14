import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/modern_card.dart';
import '../../models/prayer_log.dart';

/// Satu blok riwayat per tanggal: "28 September 2026" + status 5 sholat.
class PrayerHistoryItem extends StatelessWidget {
  const PrayerHistoryItem({
    super.key,
    required this.dateKey,
    required this.statuses,
  });

  /// Tanggal `yyyy-MM-dd`.
  final String dateKey;
  final Map<String, PrayerStatus> statuses;

  int get _completed =>
      statuses.values.where((s) => s == PrayerStatus.completed).length;

  String get _title {
    final d = DateTime.parse(dateKey);
    return DateFormat('dd MMMM yyyy', 'id_ID').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final isToday = dateKey == DateFormat('yyyy-MM-dd').format(DateTime.now());
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final success = isDark ? const Color(0xFF6FD3A0) : const Color(0xFF1E8E5A);
    final semua = _completed == PrayerNames.total;

    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary
                        .withValues(alpha: isDark ? 0.28 : 0.12),
                  ),
                ),
                child: Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              letterSpacing: -0.15,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (isToday) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              'Hari ini',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.goldLight
                                    : AppColors.goldTua,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      semua
                          ? 'Lengkap — semua sholat ditandai'
                          : '$_completed dari ${PrayerNames.total} sholat ditandai',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: semua ? success : mutedTextColor(context),
                        fontWeight: semua ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: (semua ? success : AppColors.primary)
                      .withValues(alpha: isDark ? 0.18 : 0.09),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: (semua ? success : AppColors.primary)
                        .withValues(alpha: isDark ? 0.30 : 0.16),
                  ),
                ),
                child: Text(
                  '$_completed/${PrayerNames.total}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    color: semua ? success : primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ModernProgressBar(
            value: _completed / PrayerNames.total,
            height: 6,
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final name in PrayerNames.all)
                _Pill(
                  label: name,
                  status: statuses[name] ?? PrayerStatus.unmarked,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.status});

  final String label;
  final PrayerStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final done = status == PrayerStatus.completed;
    final cancelled = status == PrayerStatus.cancelled;
    final success = isDark ? const Color(0xFF6FD3A0) : const Color(0xFF1E8E5A);
    final primary = accentColorOnSurface(context);
    final muted = mutedTextColor(context);

    final background = done
        ? success.withValues(alpha: isDark ? 0.16 : 0.09)
        : cancelled
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.55)
            : primary.withValues(alpha: isDark ? 0.12 : 0.05);
    final border = done
        ? success.withValues(alpha: isDark ? 0.28 : 0.16)
        : cancelled
            ? Colors.transparent
            : primary.withValues(alpha: isDark ? 0.22 : 0.10);
    final foreground = done
        ? success
        : cancelled
            ? muted
            : primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : cancelled
                    ? Icons.cancel_outlined
                    : Icons.radio_button_unchecked_rounded,
            size: 13,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: done ? FontWeight.w800 : FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
