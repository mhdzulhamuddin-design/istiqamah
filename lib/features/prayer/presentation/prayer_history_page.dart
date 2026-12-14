import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../ads/banner_iklan.dart';
import '../models/prayer_log.dart';
import '../providers/prayer_provider.dart';
import 'widgets/prayer_history_item.dart';

enum HistoryFilter { day, week, month }

extension _HistoryFilterLabel on HistoryFilter {
  String get label => switch (this) {
        HistoryFilter.day => 'Hari',
        HistoryFilter.week => 'Minggu',
        HistoryFilter.month => 'Bulan',
      };
}

/// Halaman Riwayat Sholat.
///
/// Menampilkan tandaan sholat yang benar-benar tersimpan di perangkat,
/// dikelompokkan per tanggal. Filter Hari/Minggu/Bulan hanya mengubah rentang
/// data, bukan isi tandaan.
class PrayerHistoryPage extends StatefulWidget {
  const PrayerHistoryPage({super.key});

  @override
  State<PrayerHistoryPage> createState() => _PrayerHistoryPageState();
}

class _PrayerHistoryPageState extends State<PrayerHistoryPage> {
  HistoryFilter _filter = HistoryFilter.day;
  Map<String, Map<String, PrayerLog>> _history = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  (DateTime, DateTime) _range(HistoryFilter f) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (f) {
      case HistoryFilter.day:
        return (today, today);
      case HistoryFilter.week:
        final start = today.subtract(Duration(days: today.weekday - 1));
        return (start, today);
      case HistoryFilter.month:
        return (DateTime(now.year, now.month, 1), today);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final (from, to) = _range(_filter);
    final result = await prayerProvider.history(from: from, to: to);
    if (!mounted) return;
    setState(() {
      _history = result;
      _loading = false;
    });
  }

  Future<void> _changeFilter(HistoryFilter f) async {
    if (_filter == f) return;
    setState(() => _filter = f);
    await _load();
  }

  /// Kembali ke jadwal shalat bila tidak ada riwayat navigasi.
  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/prayer-times');
    }
  }

  int get _completedCount => _history.values
      .expand((m) => m.values)
      .where((log) => log.status == PrayerStatus.completed)
      .length;

  int get _cancelledCount => _history.values
      .expand((m) => m.values)
      .where((log) => log.status == PrayerStatus.cancelled)
      .length;

  @override
  Widget build(BuildContext context) {
    // Riwayat terbaru di atas.
    final keys = _history.keys.toList()..sort((a, b) => b.compareTo(a));
    final totalSlot = keys.length * PrayerNames.total;
    final percent = totalSlot == 0 ? 0.0 : _completedCount / totalSlot;

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.history_toggle_off_rounded,
            title: 'Riwayat Sholat',
            subtitle: const Text('Catatan ibadah yang kamu tandai sendiri'),
            onBack: () => _back(context),
            actions: [
              IconButton(
                onPressed: () => context.push('/prayer-statistics'),
                tooltip: 'Statistik Sholat',
                icon: const Icon(Icons.bar_chart_rounded),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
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
                        _buildSummary(keys.length, percent),
                        const SizedBox(height: 14),
                        _buildFilterCard(),
                        const SizedBox(height: 18),
                        SectionTitle(
                          'Catatan Ibadah',
                          subtitle: keys.isEmpty
                              ? 'Belum ada data pada rentang ini'
                              : '${keys.length} hari • $_completedCount sholat ditandai'
                                  '${_cancelledCount > 0 ? ' • $_cancelledCount dibatalkan' : ''}',
                        ),
                        const SizedBox(height: 10),
                        if (keys.isEmpty)
                          _buildEmpty(context)
                        else
                          for (final key in keys)
                            PrayerHistoryItem(
                              dateKey: key,
                              statuses: {
                                for (final e in (_history[key] ?? {}).entries)
                                  e.key: e.value.status,
                              },
                            ),
                        const SizedBox(height: AppSpacing.lg),
                        const BannerIklan(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildSummary(int days, double percent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ringkasan Riwayat',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: mutedTextColor(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  days == 0 ? 'Belum ada catatan' : '$days hari tercatat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$_completedCount dari ${days * PrayerNames.total} sholat',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(percent * 100).round()}%',
                style: TextStyle(
                  fontSize: 20,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  color: primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'selesai',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard() {
    final (from, to) = _range(_filter);
    final fmt = DateFormat('d MMM yyyy', 'id_ID');

    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final f in HistoryFilter.values) ...[
                if (f != HistoryFilter.values.first) const SizedBox(width: 7),
                Expanded(
                  child: _FilterPill(
                    label: f.label,
                    selected: _filter == f,
                    onTap: () => _changeFilter(f),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.date_range_rounded,
                size: 14,
                color: mutedTextColor(context),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${fmt.format(from)} - ${fmt.format(to)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedTextColor(context),
                  ),
                ),
              ),
              Text(
                '$_completedCount sholat',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => ModernCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.history_rounded,
                size: 28,
                color: accentColorOnSurface(context),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Belum ada riwayat pada rentang ini',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Tandai sholat yang sudah ditunaikan di halaman Jadwal Shalat, '
              'lalu kembali ke sini untuk melihat catatannya.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: mutedTextColor(context),
              ),
            ),
          ],
        ),
      );
}

/// Tombol pil untuk memilih rentang riwayat.
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.primary;

    return Material(
      color:
          selected ? primary : primary.withValues(alpha: isDark ? 0.14 : 0.07),
      borderRadius: BorderRadius.circular(AppRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : accentColorOnSurface(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
