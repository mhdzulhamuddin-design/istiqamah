import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../ads/banner_iklan.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/providers/prayer_provider.dart';
import 'activity_service.dart';

/// Halaman Istiqamah: menggabungkan streak, peta hari aktif, progres ibadah,
/// dan target harian ke dalam satu tempat.
///
/// Seluruh angka berasal dari sumber yang sudah dipakai aplikasi:
/// [ActivityService] untuk Quran/dzikir/murottal dan [prayerProvider] untuk
/// sholat. Halaman ini hanya menyajikannya, bukan menyimpan data baru.
class IstiqamahPage extends StatefulWidget {
  const IstiqamahPage({super.key});

  @override
  State<IstiqamahPage> createState() => _IstiqamahPageState();
}

class _IstiqamahPageState extends State<IstiqamahPage> {
  Set<String> _aktif = const <String>{};
  int _streak = 0;
  int _terbaik = 0;

  @override
  void initState() {
    super.initState();
    _muat();
    ActivityService.version.addListener(_muat);
  }

  @override
  void dispose() {
    ActivityService.version.removeListener(_muat);
    super.dispose();
  }

  Future<void> _muat() async {
    final aktif = await ActivityService.tanggalAktif();
    final streak = await ActivityService.streakDays();
    final terbaik = await ActivityService.bestStreak();
    if (!mounted) return;
    setState(() {
      _aktif = aktif;
      _streak = streak;
      _terbaik = terbaik;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.local_fire_department_rounded,
            eyebrow: strings(context).istiqamahEyebrow,
            title: strings(context).istiqamahPage,
            subtitle: Text(strings(context).istiqamahSub),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                AppSpacing.bottomContent,
              ),
              children: [
                _heroCard(context),
                const SizedBox(height: 12),
                _kalenderCard(context),
                const SizedBox(height: 12),
                _progresCard(context),
                const SizedBox(height: 12),
                _targetCard(context),
                const SizedBox(height: 4),
                const BannerIklan(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _heroCard(BuildContext context) {
    final pesan = _streak == 0
        ? 'Mulai dari satu ayat hari ini.'
        : _streak < 7
            ? 'Terus jaga semangatmu.'
            : 'Luar biasa, pertahankan!';
    return ModernCard(
      dark: true,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.goldLight,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_streak',
                  style: const TextStyle(
                    fontSize: 40,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'hari beruntun',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Terbaik $_terbaik hari • $pesan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kalenderCard(BuildContext context) {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final hari = List<DateTime>.generate(
      14,
      (i) => hariIni.subtract(Duration(days: 13 - i)),
    );

    return ModernCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: accentColorOnSurface(context),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Peta Istiqamah',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '14 hari terakhir',
                style: TextStyle(fontSize: 11, color: mutedTextColor(context)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 4,
            children: [
              for (final hari in hari) _selKalender(hari, hariIni),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selKalender(DateTime tanggal, DateTime hariIni) {
    final kunci = _kunciTanggal(tanggal);
    final aktif = _aktif.contains(kunci);
    final hariIniIni = tanggal == hariIni;
    final primary = AppColors.primary;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _namaHariPendek(tanggal.weekday),
          style: TextStyle(fontSize: 8, color: mutedTextColor(context)),
        ),
        const SizedBox(height: 2),
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? primary : scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: hariIniIni && !aktif
                ? Border.all(color: AppColors.gold, width: 1.6)
                : null,
          ),
          child: Text(
            '${tanggal.day}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: aktif ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _progresCard(BuildContext context) {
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
        final sholat = PrayerNames.all
            .where((n) => prayerProvider.statusOf(n) == PrayerStatus.completed)
            .length;

        return ModernCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    size: 18,
                    color: accentColorOnSurface(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Progres Hari Ini',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _barisProgres(
                context,
                icon: Icons.menu_book_rounded,
                label: 'Qur\'an',
                nilai: activity.quranAyat,
                target: settings.activityQuranTarget.value,
                satwa: 'ayat',
                route: '/quran',
              ),
              _barisProgres(
                context,
                icon: Icons.mosque_rounded,
                label: 'Sholat',
                nilai: sholat,
                target: PrayerNames.total,
                satwa: 'waktu',
                route: '/prayer-times',
              ),
              _barisProgres(
                context,
                icon: Icons.spa_rounded,
                label: 'Dzikir',
                nilai: activity.dzikir,
                target: settings.activityDzikirTarget.value,
                satwa: 'kali',
                route: '/tasbih',
              ),
              _barisProgres(
                context,
                icon: Icons.headphones_rounded,
                label: 'Murottal',
                nilai: activity.murottalMinutes,
                target: settings.activityMurottalTarget.value,
                satwa: 'menit',
                route: '/quran',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _barisProgres(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int nilai,
    required int target,
    required String satwa,
    required String route,
  }) {
    final primary = AppColors.primary;
    final nilaiAman = nilai < 0 ? 0 : nilai;
    final targetAman = target <= 0 ? 1 : target;
    final progres = (nilaiAman / targetAman).clamp(0.0, 1.0).toDouble();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 18, color: primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '$nilaiAman/$targetAman $satwa',
                          style: TextStyle(
                            fontSize: 11,
                            color: mutedTextColor(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ModernProgressBar(value: progres, height: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _targetCard(BuildContext context) {
    final settings = SettingsProvider();
    return ListenableBuilder(
      listenable: Listenable.merge([
        settings.activityQuranTarget,
        settings.activityDzikirTarget,
        settings.activityMurottalTarget,
      ]),
      builder: (context, _) {
        return ModernCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: accentColorOnSurface(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Target Harian',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _targetBaris(
                context,
                label: 'Baca Qur\'an',
                satwa: 'ayat',
                nilai: settings.activityQuranTarget.value,
                langkah: 5,
                maksimal: 1000,
                onUbah: settings.setActivityQuranTarget,
              ),
              _targetBaris(
                context,
                label: 'Dzikir',
                satwa: 'kali',
                nilai: settings.activityDzikirTarget.value,
                langkah: 10,
                maksimal: 1000,
                onUbah: settings.setActivityDzikirTarget,
              ),
              _targetBaris(
                context,
                label: 'Murottal',
                satwa: 'menit',
                nilai: settings.activityMurottalTarget.value,
                langkah: 5,
                maksimal: 180,
                onUbah: settings.setActivityMurottalTarget,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sholat',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor(context),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      '5 waktu (tetap)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _targetBaris(
    BuildContext context, {
    required String label,
    required String satwa,
    required int nilai,
    required int langkah,
    required int maksimal,
    required Future<void> Function(int) onUbah,
  }) {
    final primary = AppColors.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          _tombolTarget(
            icon: Icons.remove_rounded,
            onTap: () => onUbah((nilai - langkah).clamp(1, maksimal)),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Text(
              '$nilai $satwa',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _tombolTarget(
            icon: Icons.add_rounded,
            onTap: () => onUbah((nilai + langkah).clamp(1, maksimal)),
          ),
        ],
      ),
    );
  }

  Widget _tombolTarget({required IconData icon, required VoidCallback onTap}) =>
      Material(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
        ),
      );

  static String _kunciTanggal(DateTime tanggal) =>
      '${tanggal.year.toString().padLeft(4, '0')}-'
      '${tanggal.month.toString().padLeft(2, '0')}-'
      '${tanggal.day.toString().padLeft(2, '0')}';

  static const List<String> _namaHari = [
    'Sn',
    'Sl',
    'Rb',
    'Km',
    'Jm',
    'Sb',
    'Mg'
  ];

  static String _namaHariPendek(int weekday) =>
      _namaHari[(weekday - 1).clamp(0, 6)];
}
