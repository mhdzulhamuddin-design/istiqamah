import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../data/prayer_repository.dart';
import '../providers/prayer_provider.dart';

/// Halaman Statistik Sholat.
///
/// Semua angka dihitung dari tandaan yang tersimpan di perangkat. Tidak ada
/// data contoh atau angka yang ditulis tetap di halaman ini.
class PrayerStatisticsPage extends StatefulWidget {
  const PrayerStatisticsPage({super.key});

  @override
  State<PrayerStatisticsPage> createState() => _PrayerStatisticsPageState();
}

class _PrayerStatisticsPageState extends State<PrayerStatisticsPage> {
  PrayerStatistics? _stats;
  List<DayProgress> _bars = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hasil = await Future.wait([
      prayerProvider.statistics(),
      prayerProvider.weeklyBars(),
    ]);
    if (!mounted) return;
    setState(() {
      _stats = hasil[0] as PrayerStatistics;
      _bars = hasil[1] as List<DayProgress>;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.bar_chart_rounded,
            title: 'Statistik Sholat',
            subtitle: const Text('Ringkasan ibadah dari tandaanmu'),
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/prayer-times');
              }
            },
            actions: [
              IconButton(
                onPressed: () => context.push('/prayer-history'),
                tooltip: 'Riwayat Sholat',
                icon: const Icon(Icons.history_rounded),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _stats == null
                    ? _buildEmpty(context)
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppColors.primary,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            16,
                            16,
                            AppSpacing.bottomContent,
                          ),
                          children: [
                            _buildHeroCard(context),
                            const SizedBox(height: 20),
                            const SectionTitle(
                              'Grafik Sholat Mingguan',
                              subtitle: 'Jumlah sholat yang ditandai per hari',
                            ),
                            const SizedBox(height: 10),
                            _buildWeeklyBars(context),
                            const SizedBox(height: 20),
                            const SectionTitle(
                              'Ringkasan Periode',
                              subtitle: 'Hari ini, minggu ini, dan bulan ini',
                            ),
                            const SizedBox(height: 10),
                            _statCard(
                              title: 'Hari ini',
                              value: '${_stats!.today.completed}'
                                  ' / ${_stats!.today.total}',
                              fraction: _stats!.today.fraction,
                              icon: Icons.today_rounded,
                            ),
                            const SizedBox(height: 10),
                            _statCard(
                              title: 'Minggu ini',
                              value: '${_stats!.week.completed}'
                                  ' / ${_stats!.week.total}',
                              fraction: _stats!.week.fraction,
                              icon: Icons.date_range_rounded,
                            ),
                            const SizedBox(height: 10),
                            _statCard(
                              title: 'Bulan ini',
                              value: '${_stats!.month.completed}'
                                  ' / ${_stats!.month.total}',
                              fraction: _stats!.month.fraction,
                              icon: Icons.calendar_month_rounded,
                            ),
                            const SizedBox(height: 20),
                            const SectionTitle(
                              'Progress Bulan',
                              subtitle: 'Persentase sholat yang ditandai',
                            ),
                            const SizedBox(height: 10),
                            _buildMonthProgress(context),
                            const SizedBox(height: 14),
                            Text(
                              'Statistik dihitung dari tandaan yang Anda '
                              'simpan di perangkat ini. Tidak ada data yang '
                              'dikirim ke server.',
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.5,
                                color: mutedTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // antara kartu-kartu.
                          ],
                        ),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  /// Kartu gelap berisi persentase bulan ini, mengikuti kartu hero Beranda.
  Widget _buildHeroCard(BuildContext context) {
    final percent = _stats!.monthPercent;
    return ModernCard(
      dark: true,
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.goldLight.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.goldLight,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Progress bulan ini',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.66),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_stats!.month.completed} dari ${_stats!.month.total} sholat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: percent / 100,
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.goldLight,
                        ),
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ModernProgressBar(
            value: percent / 100,
            height: 8,
            onDark: true,
          ),
          const SizedBox(height: 10),
          Text(
            percent >= 80
                ? 'MasyaAllah, ibadah bulan ini sangat konsisten.'
                : percent >= 40
                    ? 'Terus jaga konsistensi sholatmu, sedikit demi sedikit.'
                    : 'Mulai tandai sholatmu hari ini untuk melihat progres.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }

  /// Batang sholat per hari dalam minggu berjalan.
  Widget _buildWeeklyBars(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final indeksHariIni = DateTime.now().weekday - 1;
    final totalSelesai = _bars.fold<int>(0, (n, s) => n + s.completed);
    const tinggiMaks = 118.0;

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.insert_chart_rounded,
                  size: 19,
                  color: accentColorOnSurface(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '7 hari terakhir',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                '$totalSelesai sholat',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 162,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final s = _bars[i];
                final hariIni = i == indeksHariIni;
                final tersedia = s.total > 0;
                final tinggi = !tersedia
                    ? 4.0
                    : (s.completed == 0
                        ? 8.0
                        : tinggiMaks * s.fraction);
                final warna = !tersedia
                    ? scheme.surfaceContainerHighest
                    : hariIni
                        ? AppColors.gold
                        : AppColors.primary;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        tersedia ? '${s.completed}' : '-',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: hariIni
                              ? (isDark ? AppColors.goldLight : AppColors.goldTua)
                              : mutedTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(9),
                          bottom: Radius.circular(4),
                        ),
                        child: Container(
                          width: double.infinity,
                          height: tinggi,
                          decoration: BoxDecoration(
                            color: warna,
                            gradient: tersedia
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      warna,
                                      warna.withValues(alpha: 0.62),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hari[i],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: hariIni ? FontWeight.w800 : FontWeight.w600,
                          color: hariIni
                              ? accentColorOnSurface(context)
                              : mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Senin - Minggu',
                style: TextStyle(fontSize: 10.5, color: mutedTextColor(context)),
              ),
              const Spacer(),
              Text(
                'Maks. 5 sholat / hari',
                style: TextStyle(fontSize: 10.5, color: mutedTextColor(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthProgress(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = _stats!.monthPercent;
    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.24),
                  ),
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: 20,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.goldLight
                      : AppColors.goldTua,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Konsistensi bulan ini',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_stats!.month.completed} sholat ditandai dari '
                      '${_stats!.month.total} kesempatan',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ModernProgressBar(
            value: percent / 100,
            height: 9,
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required double fraction,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percent = (fraction * 100).round();

    return ModernCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.09),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary
                        .withValues(alpha: isDark ? 0.28 : 0.12),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: accentColorOnSurface(context),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ModernProgressBar(value: fraction, height: 7),
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$percent%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: mutedTextColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ModernCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bar_chart_rounded,
                    size: 28,
                    color: accentColorOnSurface(context),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Data statistik tidak tersedia',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tandai sholat di halaman Jadwal Shalat untuk mulai '
                  'mengumpulkan statistik.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
