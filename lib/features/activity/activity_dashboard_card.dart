import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/card_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/providers/prayer_provider.dart';
import 'activity_service.dart';

/// Kartu "Aktivitas Hari Ini": ringkasan Quran, Sholat, Dzikir, Murottal
/// beserta progres ibadah gabungan.
///
/// Warna mengikuti tema aktif. Sholat dibaca langsung dari [prayerProvider];
/// sisanya dari [ActivityService]. Kartu memperbarui diri otomatis setiap ada
/// pencatatan.
class ActivityDashboardCard extends StatelessWidget {
  const ActivityDashboardCard({super.key, this.onDark = false});

  /// True kalau kartu ditampilkan di atas permukaan gelap beranda.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider();
    return ListenableBuilder(
      listenable: Listenable.merge([
        prayerProvider,
        ActivityService.version,
        settings.activityQuranTarget,
        settings.activityDzikirTarget,
        settings.activityMurottalTarget,
      ]),
      builder: (context, _) {
        final activity = ActivityService.todaySync();
        final doneSholat = PrayerNames.all
            .where((n) => prayerProvider.statusOf(n) == PrayerStatus.completed)
            .length;

        final quranTarget = settings.activityQuranTarget.value;
        final dzikirTarget = settings.activityDzikirTarget.value;
        final murottalTarget = settings.activityMurottalTarget.value;
        final fractions = [
          activity.quranAyat / quranTarget,
          doneSholat / PrayerNames.total,
          activity.dzikir / dzikirTarget,
          activity.murottalMinutes / murottalTarget,
        ];
        final progress =
            fractions.map((f) => f.clamp(0.0, 1.0)).reduce((a, b) => a + b) /
                fractions.length;
        final percent = (progress * 100).round();

        return ModernCard(
          dark: onDark,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardHeader(
                icon: Icons.insights_rounded,
                title: 'Aktivitas Hari Ini',
                subtitle: 'Ringkasan ibadah harianmu',
                onDark: onDark,
              ),
              const SizedBox(height: 16),
              // Empat metrik disusun 2 x 2 supaya angka utama terbaca
              // cepat tanpa membuat satu baris sesak di layar sempit.
              Row(
                children: [
                  Expanded(
                    child: _metrik(
                      context,
                      icon: Icons.menu_book_rounded,
                      label: 'Quran',
                      value: '${activity.quranAyat} ayat',
                      route: '/quran',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metrik(
                      context,
                      icon: Icons.mosque_rounded,
                      label: 'Sholat',
                      value: '$doneSholat / ${PrayerNames.total}',
                      route: '/prayer-times',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _metrik(
                      context,
                      icon: Icons.spa_rounded,
                      label: 'Dzikir',
                      value: '${activity.dzikir} kali',
                      route: '/tasbih',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metrik(
                      context,
                      icon: Icons.headphones_rounded,
                      label: 'Murottal',
                      value: _formatMurottal(activity.murottalSeconds),
                      route: '/quran',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Progress Ibadah',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: onDark
                            ? Colors.white.withValues(alpha: 0.68)
                            : mutedTextColor(context),
                      ),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: onDark ? AppColors.goldLight : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => ModernProgressBar(
                  value: value,
                  height: 9,
                  onDark: onDark,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// "45 dtk" bila di bawah semenit, "15 menit" bila sudah semenit ke atas.
  static String _formatMurottal(int seconds) {
    if (seconds < 60) return '$seconds dtk';
    return '${seconds ~/ 60} menit';
  }

  /// Satu metrik ringkas yang bisa diketuk menuju halaman terkait.
  Widget _metrik(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String route,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;
    final warnaIkon = onDark ? AppColors.goldLight : primary;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: onDark
                ? <Color>[
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0.03),
                  ]
                : <Color>[
                    scheme.surface,
                    Color.alphaBlend(
                      primary.withValues(alpha: 0.035),
                      scheme.surface,
                    ),
                  ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: onDark
                ? Colors.white.withValues(alpha: 0.10)
                : primary.withValues(alpha: 0.08),
          ),
        ),
        child: InkWell(
          onTap: () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: onDark
                              ? <Color>[
                                  Colors.white.withValues(alpha: 0.12),
                                  Colors.white.withValues(alpha: 0.04),
                                ]
                              : <Color>[
                                  primary.withValues(alpha: 0.12),
                                  primary.withValues(alpha: 0.03),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: onDark
                              ? Colors.white.withValues(alpha: 0.16)
                              : primary.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Icon(icon, color: warnaIkon, size: 16),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 14,
                      color: warnaIkon.withValues(alpha: 0.55),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: onDark ? Colors.white : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: onDark
                        ? Colors.white.withValues(alpha: 0.60)
                        : mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
