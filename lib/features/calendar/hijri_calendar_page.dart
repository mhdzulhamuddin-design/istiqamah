import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/hijri_date.dart';
import '../../core/hijri_events.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../../shared/widgets/section_title.dart';
import '../activity/activity_dashboard_card.dart';
import '../activity/check_in_service.dart';
import '../activity/star_service.dart';
import '../ads/banner_iklan.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/presentation/widgets/prayer_progress_card.dart';
import '../prayer/providers/prayer_provider.dart';

/// Kalender Masehi-Hijriah dengan ringkasan ibadah hari ini.
///
/// Tanggal Hijriah dihitung lewat [HijriDate] (Ummul Qura), bukan asumsi
/// "setiap bulan 30 hari", sehingga nama bulan dan tanggalnya konsisten dengan
/// halaman lain.
class HijriCalendarPage extends StatefulWidget {
  const HijriCalendarPage({super.key});

  @override
  State<HijriCalendarPage> createState() => _HijriCalendarPageState();
}

class _HijriCalendarPageState extends State<HijriCalendarPage> {
  DateTime _selectedDate = DateTime.now();
  int _displayedMonth = DateTime.now().month;
  int _displayedYear = DateTime.now().year;

  /// Nama bulan Hijri dari [HijriDate] - satu sumber kebenaran, bukan daftar
  /// sendiri yang bisa berbeda dengan halaman lain.
  final List<String> _hijriMonthNames = HijriDate.monthNames;

  final List<String> _gregorianMonthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];

  Map<String, int> _getHijriDate(DateTime date) {
    final h = HijriDate.fromGregorian(date);
    return {'year': h.year, 'month': h.month, 'day': h.day};
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  void _previousMonth() {
    setState(() {
      if (_displayedMonth == 1) {
        _displayedMonth = 12;
        _displayedYear--;
      } else {
        _displayedMonth--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_displayedMonth == 12) {
        _displayedMonth = 1;
        _displayedYear++;
      } else {
        _displayedMonth++;
      }
    });
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = now;
      _displayedMonth = now.month;
      _displayedYear = now.year;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hijri = _getHijriDate(_selectedDate);
    final hijriMonthName = _hijriMonthNames[hijri['month']! - 1];

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                AppSpacing.bottomContent,
              ),
              children: [
                _buildDateCard(hijri, hijriMonthName),
                const SizedBox(height: 12),
                _buildHariIniCard(),
                const SizedBox(height: 16),
                _buildCalendar(),
                const SizedBox(height: 20),
                const SectionTitle(
                  'Informasi Tanggal',
                  subtitle: 'Detail tanggal yang sedang dipilih',
                ),
                const SizedBox(height: 10),
                _buildInfoCard(),
                const SizedBox(height: 20),
                const SectionTitle(
                  'Ibadah Hari Ini',
                  subtitle: 'Tandaan sholat dan aktivitas ibadahmu',
                ),
                const SizedBox(height: 10),
                ListenableBuilder(
                  listenable: prayerProvider,
                  builder: (context, _) => PrayerProgressCard(
                    statuses: {
                      for (final name in PrayerNames.all)
                        name: prayerProvider.statusOf(name),
                    },
                    onSeeSchedule: () => context.push('/prayer-times'),
                  ),
                ),
                const SizedBox(height: 12),
                // Ringkasan aktivitas ibadah hari ini.
                const ActivityDashboardCard(),
                const SizedBox(height: 16),
                // Iklan di akhir halaman, setelah seluruh isi kalender dan
                // ringkasan. Di tengah halaman, banner akan merusak
                // keselarasan grid kalender.
                const BannerIklan(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _buildHeader() => AppPageHeader(
        icon: Icons.calendar_month_rounded,
        title: 'Kalender Hijriah',
        subtitle: Text(terjemahTeks('Tanggal Masehi dan Hijriah')),
        actions: [
          IconButton(
            onPressed: _goToToday,
            tooltip: 'Hari Ini',
            icon: const Icon(Icons.today_rounded),
          ),
        ],
      );

  /// Kartu tanggal terpilih bergaya hero gelap, seperti kartu utama Beranda.
  Widget _buildDateCard(Map<String, int> hijri, String hijriMonthName) {
    final isToday = _isToday(_selectedDate);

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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.goldLight.withValues(alpha: 0.26),
                      AppColors.goldLight.withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.goldLight.withValues(alpha: 0.30),
                  ),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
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
                      'Tanggal Terpilih',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        color: Colors.white.withValues(alpha: 0.62),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                          .format(_selectedDate),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldLight.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: 0.32),
                    ),
                  ),
                  child: const Text(
                    'Hari ini',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.075),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.nights_stay_rounded,
                  size: 18,
                  color: AppColors.goldLight,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tanggal Hijriah',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.58),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${hijri['day']} $hijriMonthName ${hijri['year']} H',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.62),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Ringkasan "hari ini" yang selalu memakai tanggal sistem. Sumber Hijriah
  /// dan agenda sama dengan Beranda supaya keterangannya tidak bisa beda.
  Widget _buildHariIniCard() {
    final hariIni = DateTime.now();
    final hijri = HijriDate.fromGregorian(hariIni);
    final agenda = HijriEvents.judulPada(hariIni);
    final scheme = Theme.of(context).colorScheme;

    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: InkWell(
        onTap: _goToToday,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.today_rounded,
                color: accentColorOnSurface(context),
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hari Ini',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: mutedTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(hariIni),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hijri.label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldTua,
                    ),
                  ),
                  if (agenda != null) ...[
                    const SizedBox(height: 7),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: AppColors.goldTua,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Peristiwa hari ini: $agenda',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedTextColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: mutedTextColor(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final primary = accentColorOnSurface(context);
    final hijriMonth = _getHijriDate(
      DateTime(_displayedYear, _displayedMonth, 1),
    )['month']!;

    return ModernCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              _navButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Bulan sebelumnya',
                onTap: _previousMonth,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${_gregorianMonthNames[_displayedMonth - 1]} '
                      '$_displayedYear',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_hijriMonthNames[hijriMonth - 1]} H',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.goldLight : AppColors.goldTua,
                      ),
                    ),
                  ],
                ),
              ),
              _navButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Bulan berikutnya',
                onTap: _nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final day in const [
                'Sen',
                'Sel',
                'Rab',
                'Kam',
                'Jum',
                'Sab',
                'Min',
              ])
                SizedBox(
                  width: 38,
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: day == 'Jum' ? primary : mutedTextColor(context),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _buildCalendarGrid(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendDot(primary, 'Dipilih'),
              const SizedBox(width: 14),
              _legendDot(
                isDark ? AppColors.goldLight : AppColors.goldTua,
                'Hari ini',
                outlined: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.primary.withValues(alpha: 0.07),
        foregroundColor: accentColorOnSurface(context),
        minimumSize: const Size(38, 38),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      icon: Icon(icon, size: 20),
    );
  }

  Widget _legendDot(Color color, String label, {bool outlined = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: outlined ? Colors.transparent : color,
            shape: BoxShape.circle,
            border: outlined ? Border.all(color: color, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: mutedTextColor(context),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarGrid() => ValueListenableBuilder<int>(
        valueListenable: CheckInService.instance.versi,
        builder: (context, _, __) => _buildCalendarGridContent(),
      );

  Widget _buildCalendarGridContent() {
    final daysInMonth = _daysInMonth(_displayedYear, _displayedMonth);
    final firstDayOfMonth = DateTime(_displayedYear, _displayedMonth, 1);
    final startDay = firstDayOfMonth.weekday - 1; // Senin = 0
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    List<Widget> rows = [];
    List<Widget> currentRow = [];

    // Sel kosong untuk hari-hari sebelum tanggal satu bulan ini.
    for (int i = 0; i < startDay; i++) {
      currentRow.add(const SizedBox(width: 38, height: 40));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayedYear, _displayedMonth, day);
      final isToday = _isToday(date);
      final isSelected = _isSameDay(date, _selectedDate);

      final agenda = HijriEvents.judulPada(date);
      final sudahCheckIn = CheckInService.instance.sudah(date);
      final hijri = HijriDate.fromGregorian(date);

      currentRow.add(
        Tooltip(
          message: '${hijri.label} • ${agenda ?? 'Tidak ada peristiwa khusus'}',
          child: GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 38,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : isToday
                        ? AppColors.gold
                            .withValues(alpha: isDark ? 0.18 : 0.12)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(13),
                border: isToday && !isSelected
                    ? Border.all(
                        color: AppColors.gold
                            .withValues(alpha: isDark ? 0.60 : 0.55),
                        width: 1.4,
                      )
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected || isToday
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : isToday
                              ? (isDark
                                  ? AppColors.goldLight
                                  : AppColors.goldTua)
                              : scheme.onSurface,
                    ),
                  ),
                  if (agenda != null || sudahCheckIn)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (agenda != null)
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 9,
                            color: isSelected
                                ? Colors.white
                                : AppColors.goldTua,
                          ),
                        if (sudahCheckIn)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 9,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      );

      // Mulai baris baru setelah Minggu.
      if ((startDay + day) % 7 == 0) {
        rows.add(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: currentRow,
          ),
        );
        currentRow = [];
      }
    }

    if (currentRow.isNotEmpty) {
      while (currentRow.length < 7) {
        currentRow.add(const SizedBox(width: 38, height: 40));
      }
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: currentRow,
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildInfoCard() {
    final hijri = _getHijriDate(_selectedDate);
    final hijriMonth = _hijriMonthNames[hijri['month']! - 1];
    final agenda = HijriEvents.judulPada(_selectedDate);
    final isToday = _isToday(_selectedDate);

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoItem(
            Icons.calendar_today_rounded,
            'Tanggal Masehi',
            DateFormat('dd MMMM yyyy', 'id_ID').format(_selectedDate),
          ),
          const SizedBox(height: 11),
          _buildInfoItem(
            Icons.calendar_month_rounded,
            'Tanggal Hijriah',
            '${hijri['day']} $hijriMonth ${hijri['year']} H',
          ),
          const SizedBox(height: 11),
          _buildInfoItem(
            Icons.wb_sunny_rounded,
            'Hari',
            DateFormat('EEEE', 'id_ID').format(_selectedDate),
          ),
          // Keterangan selalu tampil supaya tanggal yang dipilih tidak pernah
          // kehilangan konteks. Sumber peristiwa sama dengan Beranda.
          const SizedBox(height: 11),
          _buildInfoItem(
            agenda != null
                ? Icons.auto_awesome_rounded
                : Icons.info_outline_rounded,
            'Keterangan',
            agenda ??
                (isToday
                    ? 'Hari ini (tidak ada peristiwa khusus)'
                    : 'Tidak ada peristiwa khusus'),
          ),
          const SizedBox(height: 11),
          ValueListenableBuilder<int>(
            valueListenable: CheckInService.instance.versi,
            builder: (context, _, __) {
              final sudahMasuk = ProviderScope.containerOf(context)
                      .read(profilUserProvider)
                      .valueOrNull !=
                  null;
              final sudah = CheckInService.instance.sudah(_selectedDate);
              // Sudah check-in tidak bisa dibatalkan — hanya ditandai.
              if (sudah) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 18, color: accentColorOnSurface(context)),
                      const SizedBox(width: 8),
                      Text(
                        'Sudah check-in',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: accentColorOnSurface(context),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: !sudahMasuk
                      ? () => context.push('/login')
                      : () async {
                          final ditambah = await CheckInService.instance
                              .toggle(_selectedDate);
                          if (ditambah) {
                            await StarService.instance.tambah();
                          }
                        },
                  icon: Icon(
                    !sudahMasuk
                        ? Icons.lock_outline_rounded
                        : Icons.check_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    !sudahMasuk
                        ? 'Masuk untuk check-in'
                        : 'Check-in tanggal ini (+10 bintang)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accentColorOnSurface(context),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.32),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.push('/prayer-times'),
              icon: Icon(Icons.access_time_rounded, size: 19),
              label: Text(terjemahTeks('Lihat Jadwal Shalat')),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/prayer-history'),
                  icon: Icon(Icons.history_rounded, size: 18),
                  label: Text(terjemahTeks('Riwayat')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accentColorOnSurface(context),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.32),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/prayer-statistics'),
                  icon: Icon(Icons.bar_chart_rounded, size: 18),
                  label: Text(terjemahTeks('Statistik')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accentColorOnSurface(context),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.32),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.08),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.12),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: accentColorOnSurface(context),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  color: mutedTextColor(context),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
