import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/settings_provider.dart';
import '../../core/sync/sinkronisasi_service.dart';
import '../../shared/widgets/modern_card.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/providers/prayer_provider.dart';
import 'activity_service.dart';

/// Ringkasan ibadah hari ini di Beranda.
///
/// Kartu ini menggabungkan ringkasan yang dulu terpisah di [ActivityDashboardCard]:
/// Quran, Sholat, Dzikir, Murottal, dan streak hari aktif. Semua angka diambil
/// dari sumbernya sendiri (SharedPreferences aktivitas atau [prayerProvider])
/// supaya tidak ada dua kartu yang menampilkan informasi yang sama.
class IbadahHariIniCard extends ConsumerStatefulWidget {
  const IbadahHariIniCard({super.key});

  @override
  ConsumerState<IbadahHariIniCard> createState() => _IbadahHariIniCardState();
}

class _IbadahHariIniCardState extends ConsumerState<IbadahHariIniCard> {
  /// Streak hari aktif yang dihitung dari [ActivityService].
  int _streak = 0;

  /// Waktu sinkron terakhir yang tersimpan di perangkat, dipakai saat aplikasi
  /// baru dibuka dan [SinkronisasiService] belum menyimpan status di memori.
  DateTime? _syncTerakhirDariPrefs;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_muatStreak());
    unawaited(_muatSyncTerakhir());
    ActivityService.version.addListener(_muatStreak);
    // Status sinkron tidak dipublish lewat ValueNotifier, jadi kartu
    // menyegarkan diri berkala supaya perubahan status langsung terlihat.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ActivityService.version.removeListener(_muatStreak);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _muatStreak() async {
    final streak = await ActivityService.streakDays();
    if (!mounted) return;
    setState(() => _streak = streak);
  }

  Future<void> _muatSyncTerakhir() async {
    final prefs = await SharedPreferences.getInstance();
    final millis = prefs.getInt('sync_terakhir');
    if (!mounted || millis == null) return;
    setState(
      () => _syncTerakhirDariPrefs = DateTime.fromMillisecondsSinceEpoch(
        millis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final sudahMasuk = user != null;

    return ListenableBuilder(
      listenable: Listenable.merge([
        prayerProvider,
        ActivityService.version,
        SettingsProvider().activityQuranTarget,
        SettingsProvider().activityDzikirTarget,
        SettingsProvider().activityMurottalTarget,
      ]),
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primary = AppColors.primary;
        final muted = mutedTextColor(context);
        final hariIni = ActivityService.todaySync();
        final settings = SettingsProvider();

        final sholatSelesai = PrayerNames.all
            .where(
              (nama) => prayerProvider.statusOf(nama) == PrayerStatus.completed,
            )
            .length;

        double progres({required int nilai, required int target}) =>
            target <= 0 ? 0.0 : (nilai / target).clamp(0.0, 1.0);

        final quranTarget = settings.activityQuranTarget.value;
        final dzikirTarget = settings.activityDzikirTarget.value;
        final murottalTarget = settings.activityMurottalTarget.value;

        final progress = (progres(
                  nilai: hariIni.quranAyat,
                  target: quranTarget,
                ) +
                progres(
                  nilai: sholatSelesai,
                  target: PrayerNames.total,
                ) +
                progres(
                  nilai: hariIni.dzikir,
                  target: dzikirTarget,
                ) +
                progres(
                  nilai: hariIni.murottalSeconds,
                  target: murottalTarget * 60,
                )) /
            4;
        final percent = (progress * 100).round();

        final sync = _statusSinkron(sudahMasuk);
        final fireColor = isDark ? AppColors.goldLight : AppColors.goldTua;
        final fireBackground = isDark
            ? AppColors.gold.withValues(alpha: 0.16)
            : AppColors.gold.withValues(alpha: 0.18);

        return ModernCard(
          radius: 22,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: primary.withValues(alpha: 0.12),
                          color: primary,
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$percent%',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'hari ini',
                              style: TextStyle(
                                fontSize: 8.5,
                                height: 1,
                                fontWeight: FontWeight.w500,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                strings(context).ibadahHariIni,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.25,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StreakPill(
                              streak: _streak,
                              color: fireColor,
                              background: fireBackground,
                              onTap: () => context.push('/istiqamah'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricChip(
                                icon: Icons.menu_book_rounded,
                                label: strings(context).terjemah('Quran'),
                                value: _targetText(
                                  hariIni.quranAyat,
                                  target: quranTarget,
                                  suffix: strings(context).terjemah(' ayat'),
                                ),
                                route: '/quran',
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _MetricChip(
                                icon: Icons.mosque_rounded,
                                label: strings(context).terjemah('Sholat'),
                                value: '$sholatSelesai/${PrayerNames.total}',
                                route: '/prayer-times',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricChip(
                                icon: Icons.spa_rounded,
                                label: strings(context).terjemah('Dzikir'),
                                value: _targetText(
                                  hariIni.dzikir,
                                  target: dzikirTarget,
                                ),
                                route: '/tasbih',
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _MetricChip(
                                icon: Icons.headphones_rounded,
                                label: strings(context).terjemah('Murottal'),
                                value: _targetText(
                                  hariIni.murottalMinutes,
                                  target: murottalTarget,
                                  suffix: strings(context).terjemah(' mnt'),
                                ),
                                route: '/quran',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(sync.icon, size: 14, color: sync.color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      sync.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.2,
                        color: muted,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: sudahMasuk
                        ? 'Sinkronkan data sekarang'
                        : 'Masuk untuk sinkron',
                    child: TextButton(
                      onPressed: () =>
                          sudahMasuk ? _syncSekarang() : context.push('/login'),
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        sudahMasuk ? 'Sync' : 'Masuk',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/istiqamah'),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 14,
                          color: fireColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Lihat progres Istiqamah',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _syncSekarang() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    await SinkronisasiService.instance.sinkronkan(user.uid);
    _syncTerakhirDariPrefs =
        SinkronisasiService.instance.terakhirSinkron ?? _syncTerakhirDariPrefs;
    if (!mounted) return;
    setState(() {});
  }

  String _targetText(
    int nilai, {
    required int target,
    String suffix = '',
  }) {
    if (target <= 0) return '$nilai$suffix';
    return '$nilai/$target$suffix';
  }

  ({IconData icon, Color color, String label}) _statusSinkron(bool sudahMasuk) {
    final service = SinkronisasiService.instance;
    final DateTime? terakhir =
        service.terakhirSinkron ?? _syncTerakhirDariPrefs;

    if (!sudahMasuk) {
      return (
        icon: Icons.cloud_off_rounded,
        color: AppColors.goldTua,
        label: 'Mode offline · data tersimpan di perangkat',
      );
    }

    if (service.status == StatusSinkron.gagal) {
      return (
        icon: Icons.cloud_off_rounded,
        color: const Color(0xFFC62828),
        label: 'Sinkronisasi gagal · ketuk untuk coba lagi',
      );
    }

    if (service.status == StatusSinkron.berjalan) {
      return (
        icon: Icons.cloud_sync_rounded,
        color: AppColors.primary,
        label: 'Menyinkronkan data…',
      );
    }

    if (terakhir != null) {
      return (
        icon: Icons.cloud_done_rounded,
        color: AppColors.primary,
        label: 'Tersinkron ${_lamaWaktu(terakhir)}',
      );
    }

    if (service.status == StatusSinkron.berhasil) {
      return (
        icon: Icons.cloud_done_rounded,
        color: AppColors.primary,
        label: 'Tersimpan di cloud',
      );
    }

    return (
      icon: Icons.cloud_queue_rounded,
      color: AppColors.goldTua,
      label: 'Belum disinkronkan',
    );
  }

  String _lamaWaktu(DateTime waktu) {
    final selisih = DateTime.now().difference(waktu);
    if (selisih.inMinutes < 1) return 'baru saja';
    if (selisih.inHours < 1) return '${selisih.inMinutes} mnt lalu';
    if (selisih.inDays < 1) return '${selisih.inHours} jam lalu';
    return '${selisih.inDays} hari lalu';
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({
    required this.streak,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final int streak;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: color.withValues(alpha: 0.24)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_rounded, size: 12, color: color),
              const SizedBox(width: 4),
              Text(
                '$streak hari',
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String value;
  final String route;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: primary.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 15, color: primary),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 8.5,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
