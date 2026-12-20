import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme.dart';
import '../../../core/auth/fitur_terkunci.dart';
import '../../../core/hijri_date.dart';
import '../../../core/settings_provider.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../activity/activity_dashboard_card.dart';
import '../../home/ornamen_masjid.dart';
import '../data/prayer_api_config.dart';
import '../data/prayer_repository.dart';
import '../models/prayer_log.dart';
import '../providers/prayer_provider.dart';
import '../services/prayer_notification_service.dart';
import 'adhan_alarm_page.dart';
import 'widgets/prayer_card.dart';

/// Halaman Jadwal Shalat + fitur Tandai Sudah Sholat (Prayer Tracker).
///
/// Susunannya mengikuti bahasa desain Beranda dan Al-Qur'an: hero hijau,
/// kartu ringkasan yang melayang, empat pintasan cepat, judul bagian yang
/// konsisten, dan kartu permukaan lembut. Seluruh data jadwal tetap berasal
/// dari API/cache yang sama seperti sebelumnya.
class PrayerSchedulePage extends ConsumerStatefulWidget {
  const PrayerSchedulePage({super.key});

  @override
  ConsumerState<PrayerSchedulePage> createState() => _PrayerSchedulePageState();
}

class _PrayerSchedulePageState extends ConsumerState<PrayerSchedulePage>
    with WidgetsBindingObserver {
  Map<String, dynamic>? _timings;
  bool _loading = true;
  String _error = '';
  bool _notificationsEnabled = false;

  /// True bila jadwal yang tampil berasal dari cache (offline).
  bool _fromCache = false;

  /// Tanggal jadwal tersimpan, mis. "28 Sep 2026".
  String _cacheDateLabel = '';

  /// Kapan jadwal terakhir berhasil diperbarui dari internet.
  String _updatedLabel = '';

  double _latitude = -6.2088;
  double _longitude = 106.8456;
  String _locationName = 'Jakarta';

  /// Tanggal saat data terakhir dimuat, dipakai untuk mendeteksi pergantian
  /// hari tanpa perlu setState berkala.
  DateTime _loadedDay = _today();

  /// Timer pergantian hari: memuat ulang jadwal tepat setelah tengah malam.
  Timer? _midnightTimer;

  final ScrollController _scrollController = ScrollController();

  /// Status bar perlu ikon gelap saat latar di belakangnya sudah terang.
  bool _latarTerang = false;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_perbaruiStatusBar);
    _loadPreferences();
    PrayerNotificationService.init();
    prayerProvider.loadToday();
    // Scheduler in-app: bunyikan adzan + buka popup saat aplikasi terbuka.
    AdhanScheduler.instance.onAdhan = _onAdhanInApp;
    _checkPendingAdhan();
    _scheduleMidnightRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Jaring pengaman: HP tidur/ditutup melewati tengah malam.
    if (state == AppLifecycleState.resumed && _today() != _loadedDay) {
      _onNewDay();
    }
  }

  /// Muat ulang seluruh data setelah pergantian hari.
  ///
  /// Tanpa ini kartu "Waktu Shalat Sekarang" kosong antara 00:00 dan Subuh,
  /// tidak ada shalat yang ditandai, dan jadwal masih milik hari kemarin.
  void _onNewDay() {
    _loadedDay = _today();
    _scheduleMidnightRefresh();
    prayerProvider.loadToday();
    _fetchPrayerTimes();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1)
        .add(const Duration(seconds: 1));
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      if (!mounted) return;
      setState(_onNewDay);
    });
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _scrollController
      ..removeListener(_perbaruiStatusBar)
      ..dispose();
    WidgetsBinding.instance.removeObserver(this);
    AdhanScheduler.instance.stop();
    super.dispose();
  }

  /// Ganti ikon status bar saat hero hijau sudah tergulir ke atas.
  void _perbaruiStatusBar() {
    final terang =
        _scrollController.hasClients && _scrollController.offset > 170;
    if (terang == _latarTerang) return;
    setState(() => _latarTerang = terang);
  }

  /// Notifikasi adzan diketuk saat aplikasi tertutup -> buka halaman alarm.
  Future<void> _checkPendingAdhan() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final pending = await PrayerNotificationService.takePendingAdhan();
    if (pending != null && mounted) {
      context.push('/adhan-alarm?prayer=$pending&location=$_locationName');
    }
  }

  /// Dipanggil scheduler saat waktu shalat tiba dan aplikasi sedang dibuka.
  void _onAdhanInApp(String prayerName) {
    if (!mounted) return;
    if (!_notificationsEnabled) return;
    context.push('/adhan-alarm?prayer=$prayerName&location=$_locationName');
  }

  Future<void> _toggleAdzan(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications', value);
    // Ada jeda I/O di atas, jadi halaman bisa sudah ditutup. Tanpa cek
    // mounted, Flutter melempar "setState() called after dispose()".
    if (!mounted) return;
    setState(() => _notificationsEnabled = value);
    if (value) {
      final granted = await PrayerNotificationService.requestPermissions();
      if (!granted && mounted) {
        _showSnack('Izin notifikasi ditolak — adzan mungkin tidak bersuara');
      }
      await PrayerNotificationService.scheduleAdzan(
        timings: _timings?['timings'] as Map<String, dynamic>?,
        locationName: _locationName,
      );
      if (!mounted) return;
      await AdhanScheduler.instance.start(
        PrayerRepository.extractTimes(
          _timings?['timings'] as Map<String, dynamic>?,
        ),
        location: _locationName,
      );
      if (mounted) _showSnack('Adzan diaktifkan untuk $_locationName');
    } else {
      // WAJIB: adzan dan pengingat harus dibatalkan dua-duanya. Dulu hanya
      // adzan yang dibatalkan, sehingga pengingat yang sudah pernah aktif
      // tidak pernah bisa dimatikan dan notifikasi tetap muncul tiap hari.
      await PrayerNotificationService.cancelAllPrayerNotifications();
      AdhanScheduler.instance.stop();
      if (mounted) _showSnack('Adzan dinonaktifkan');
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _latitude = prefs.getDouble('prayer_lat') ?? -6.2088;
      _longitude = prefs.getDouble('prayer_lng') ?? 106.8456;
      _locationName = prefs.getString('prayer_location') ?? 'Jakarta';
      _notificationsEnabled = prefs.getBool('prayer_notifications') ?? false;
    });
    _fetchPrayerTimes();
  }

  Future<void> _fetchPrayerTimes() async {
    if (mounted) setState(() => _loading = true);
    try {
      final now = DateTime.now();
      final timestamp = (now.millisecondsSinceEpoch / 1000).round();
      // Metode Kemenag RI (Subuh 20°, Isya 18°) + madzhab Syafi'i,
      // sama seperti aplikasi jadwal shalat Indonesia lainnya.
      final url = Uri.parse(
        PrayerApiConfig.timingsUrl(_latitude, _longitude, timestamp),
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _timings = data['data'];
            _loading = false;
            _error = '';
            _fromCache = false;
            _updatedLabel =
                DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(now);
          });
        }
        // Simpan cache agar tetap bisa dibuka saat offline.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            'prayer_timings_cache', json.encode(data['data']));
        await prefs.setInt(
            'prayer_timings_method', PrayerApiConfig.methodVersion);
        final readable = data['data']?['date']?['readable'] as String?;
        if (readable != null && readable.isNotEmpty) {
          await prefs.setString('prayer_timings_cache_date', readable);
        }
        // Zona yang dikembalikan Aladhan dipakai untuk alarm. Tanpa ini,
        // jadwal Makassar tetap dibunyikan menurut zona WIB perangkat.
        final zonaApi = data['data']?['meta']?['timezone'] as String?;
        await PrayerNotificationService.simpanZonaDariApi(zonaApi);
        // Beri tahu provider agar tombol tandaan punya waktu shalat.
        final times = PrayerRepository.extractTimes(
            _timings?['timings'] as Map<String, dynamic>?);
        prayerProvider.setTimes(times);
        // Jalankan scheduler in-app agar popup adzan muncul saat app terbuka.
        // `start` menerapkan zona lokasi dulu supaya jamnya tidak bergeser.
        await AdhanScheduler.instance.start(times, location: _locationName);
        if (_notificationsEnabled) {
          await PrayerNotificationService.scheduleAdzan(
            timings: _timings?['timings'] as Map<String, dynamic>?,
            locationName: _locationName,
          );
        }
        // Pengingat (sebelum/setelah) sesuai preferensi pengguna.
        await PrayerNotificationService.scheduleReminders(times);
      } else {
        final cached = await _loadCachedTimings();
        if (mounted) {
          setState(() {
            _error = cached ? '' : 'Gagal memuat jadwal shalat';
            _fromCache = cached;
            _loading = false;
          });
        }
      }
    } catch (e) {
      final cached = await _loadCachedTimings();
      if (mounted) {
        setState(() {
          _error = cached ? '' : 'Periksa koneksi internet Anda';
          _fromCache = cached;
          _loading = false;
        });
      }
    }
  }

  /// Muat jadwal tersimpan (offline). Kembalikan true bila cache ada.
  Future<bool> _loadCachedTimings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('prayer_timings_cache');
      if (raw == null) return false;
      final decoded = json.decode(raw) as Map<String, dynamic>;
      prayerProvider.setTimes(PrayerRepository.extractTimes(
          decoded['timings'] as Map<String, dynamic>?));
      if (mounted && _timings == null) {
        setState(() {
          _timings = decoded;
          _cacheDateLabel = prefs.getString('prayer_timings_cache_date') ?? '';
        });
      }
      return true;
    } catch (_) {
      return false; // cache rusak - abaikan
    }
  }

  Future<void> _changeLocation() async {
    // Aplikasi memakai GoRouter. Navigator.push membuat stack yang tidak
    // sinkron dengan router dan bisa membuat tombol back keluar dari aplikasi.
    final result = await context.push('/location');
    if (result == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _latitude = prefs.getDouble('prayer_lat') ?? -6.2088;
      _longitude = prefs.getDouble('prayer_lng') ?? 106.8456;
      _locationName = prefs.getString('prayer_location') ?? 'Jakarta';
    });
    // Lokasi berubah berarti zona bisa ikut berubah. Buang zona lama sebelum
    // jadwal baru diambil, supaya alarm tidak memakai WIB di kota WITA/WIT.
    await PrayerNotificationService.lupaZonaTersimpan();
    await PrayerNotificationService.terapkanZonaWaktuLokasi();
    unawaited(_fetchPrayerTimes());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlay = isDark || !_latarTerang
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: _latarHalaman(context),
        body: RefreshIndicator(
          onRefresh: _fetchPrayerTimes,
          edgeOffset: 8,
          color: AppColors.primary,
          backgroundColor: Theme.of(context).colorScheme.surface,
          child: _buildContent(context),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      ),
    );
  }

  /// Latar khusus halaman jadwal: putih dengan sentuhan mint tipis.
  Color _latarHalaman(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness == Brightness.dark) {
      return theme.scaffoldBackgroundColor;
    }
    return Color.alphaBlend(
      AppColors.primary.withValues(alpha: 0.035),
      Colors.white,
    );
  }

  Widget _buildContent(BuildContext context) {
    final times = _extractedTimes();
    final now = DateTime.now();
    final gregorian = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);
    final hijri = HijriDate.fromGregorian(now).label;
    final currentTime = now.hour * 60 + now.minute;

    final prayers = [
      {
        'name': 'Subuh',
        'time': _timings?['timings']?['Fajr'] as String?,
        'icon': Icons.wb_sunny_outlined,
      },
      {
        'name': 'Dzuhur',
        'time': _timings?['timings']?['Dhuhr'] as String?,
        'icon': Icons.wb_sunny,
      },
      {
        'name': 'Ashar',
        'time': _timings?['timings']?['Asr'] as String?,
        'icon': Icons.wb_cloudy,
      },
      {
        'name': 'Maghrib',
        'time': _timings?['timings']?['Maghrib'] as String?,
        'icon': Icons.wb_twilight,
      },
      {
        'name': 'Isya',
        'time': _timings?['timings']?['Isha'] as String?,
        'icon': Icons.nights_stay,
      },
    ];

    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        _buildHero(context),
        // Kartu ringkasan sengaja dinaikkan agar terlihat menyatu dengan
        // hero, seperti kartu melayang pada Beranda dan Al-Qur'an.
        Transform.translate(
          offset: const Offset(0, -16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListenableBuilder(
              listenable: prayerProvider,
              builder: (context, _) => _NowPrayerCard(
                times: times,
                statuses: {
                  for (final name in PrayerNames.all)
                    name: prayerProvider.statusOf(name),
                },
                zonaWaktu: _zonaWaktu(_longitude),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            AppSpacing.bottomContent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_fromCache) ...[
                _buildOfflineBanner(),
                const SizedBox(height: 14),
              ],
              _buildQuickTiles(context),
              const SizedBox(height: 18),
              SectionTitle(
                'Jadwal Hari Ini',
                subtitle: '$gregorian • $hijri',
              ),
              const SizedBox(height: 10),
              if (_timings == null && _loading)
                _buildLoadingCard()
              else if (_timings == null)
                _buildErrorCard(context)
              else ...[
                ListenableBuilder(
                  listenable: prayerProvider,
                  builder: (context, _) => ModernCard(
                    radius: 20,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < prayers.length; i++)
                          Builder(
                            builder: (context) {
                              final name = prayers[i]['name'] as String;
                              final time = (prayerProvider.times[name] ??
                                      times[name] ??
                                      '')
                                  .toString();
                              final minutes = _toMinutes(time);
                              return PrayerCard(
                                prayerName: name,
                                prayerTime: time,
                                status: prayerProvider.statusOf(name),
                                highlighted: _isCurrentPrayer(
                                    name, prayers, currentTime),
                                isUpcoming: minutes > currentTime,
                                showDivider: i > 0,
                                onMark: () => _markPrayer(name),
                                onCancel: () => _cancelPrayer(name),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    _fromCache
                        ? 'Metode: ${PrayerApiConfig.methodName} • jadwal tersimpan'
                        : 'Metode: ${PrayerApiConfig.methodName}'
                            '${_updatedLabel.isNotEmpty ? ' • diperbarui $_updatedLabel' : ''}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: mutedTextColor(context),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const SectionTitle(
                'Pengingat & Adzan',
                subtitle: 'Agar tidak terlewat saat waktunya tiba',
              ),
              const SizedBox(height: 10),
              _buildAdzanCard(),
              const SizedBox(height: 18),
              const SectionTitle(
                'Ibadah Hari Ini',
                subtitle: 'Ringkasan amalan dan progres harianmu',
              ),
              const SizedBox(height: 10),
              const ActivityDashboardCard(),
              const SizedBox(height: 18),
              const SectionTitle(
                'Doa Setelah Shalat',
                subtitle: 'Dibaca setelah menunaikan shalat fardhu',
              ),
              const SizedBox(height: 10),
              _buildDoaCard(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  /// Hero hijau dengan identitas aplikasi, tanggal, dan pemilih lokasi.
  Widget _buildHero(BuildContext context) {
    final settings = SettingsProvider();
    final now = DateTime.now();
    final gregorian = DateFormat('d MMM yyyy', 'id_ID').format(now);
    final hijri = HijriDate.fromGregorian(now).label;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: ValueListenableBuilder<String>(
        valueListenable: settings.headerTheme,
        builder: (context, _, __) => Container(
          decoration: BoxDecoration(
            gradient: settings.headerGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: OrnamenMasjid(
                  opacity: 0.10,
                  color: Colors.white,
                  emas: AppColors.goldLight,
                ),
              ),
              Positioned(
                top: -74,
                right: -44,
                width: 190,
                height: 190,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.035),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  MediaQuery.paddingOf(context).top + 8,
                  18,
                  26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color:
                                  AppColors.goldLight.withValues(alpha: 0.65),
                              width: 1.2,
                            ),
                          ),
                          child: const Icon(
                            Icons.mosque,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Istiqamah',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17.5,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Jadwal Shalat & Pengingat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.76),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _HeroAction(
                          icon: _notificationsEnabled
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_none_rounded,
                          tooltip: 'Pengingat Sholat',
                          onPressed: () => context.push('/prayer-reminders'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Jadwal Shalat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '“Tepat waktu, tenang beribadah”',
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Icon(
                          Icons.nightlight_round,
                          size: 11,
                          color: AppColors.goldLight.withValues(alpha: 0.90),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '$hijri  •  $gregorian',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.2,
                              color: Colors.white.withValues(alpha: 0.66),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _LocationPill(
                      location: _locationName,
                      onTap: _changeLocation,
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

  Widget _buildQuickTiles(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.menu_book_rounded,
            label: 'Panduan\nSholat',
            onTap: () => context.push('/panduan-sholat'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.history_rounded,
            label: 'Riwayat',
            onTap: () => context.push('/prayer-history'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.bar_chart_rounded,
            label: 'Statistik',
            onTap: () => context.push('/prayer-statistics'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.explore_rounded,
            label: 'Arah\nKiblat',
            onTap: () => context.push('/qiblat'),
          ),
        ),
      ],
    );
  }

  Widget _buildOfflineBanner() => Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 20,
              color: AppColors.goldTua,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _cacheDateLabel.isEmpty
                    ? 'Mode offline — menampilkan jadwal tersimpan.'
                    : 'Mode offline — jadwal tersimpan $_cacheDateLabel.',
                style: const TextStyle(fontSize: 11.5, height: 1.35),
              ),
            ),
            TextButton(
              onPressed: _fetchPrayerTimes,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldTua,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      );

  Widget _buildLoadingCard() => const ModernCard(
        radius: 20,
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Memuat jadwal shalat hari ini…',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _buildErrorCard(BuildContext context) => ModernCard(
        radius: 20,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat jadwal',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              _error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _fetchPrayerTimes,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
              ),
            ),
          ],
        ),
      );

  /// Kartu kontrol adzan: toggle + tautan pengaturan pengingat.
  Widget _buildAdzanCard() {
    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.12),
                  ),
                ),
                child: Icon(
                  _notificationsEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adzan Otomatis',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _notificationsEnabled
                          ? 'Bunyi, popup, dan tampil di layar kunci'
                          : 'Ketuk untuk menyalakan adzan saat waktunya',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _notificationsEnabled,
                onChanged: _toggleAdzan,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: ModernPillButton(
              label: 'Atur pengingat & per-sholat',
              icon: Icons.tune_rounded,
              onTap: () => context.push('/prayer-reminders'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoaCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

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
                    color: AppColors.gold.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  color: gold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Doa Umum Setelah Shalat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    letterSpacing: -0.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Setelah salam, dibaca: Astaghfirullah 3×, lalu doa berikut.',
            style: TextStyle(
              fontSize: 11.5,
              color: mutedTextColor(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              children: const [
                Text(
                  'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا '
                      'الْجَلَالِ وَالْإِكْرَامِ',
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.8,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: kFontCadanganArab,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ '
                      'حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.8,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: kFontCadanganArab,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '"Ya Allah, Engkau adalah keselamatan dan dari-Mu keselamatan. '
            'Maha berkah Engkau, wahai Tuhan yang memiliki keagungan dan '
            'kemuliaan. Ya Tuhan kami, berilah kami kebaikan di dunia dan '
            'kebaikan di akhirat, serta peliharalah kami dari siksa neraka."',
            style: TextStyle(
              fontSize: 12.5,
              color: bodyTextColor(context),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '(HR. Muslim No. 591 • Q.S. Al-Baqarah 2:201)',
            style: TextStyle(
              fontSize: 10.5,
              color: gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// Tandai sholat sudah ditunaikan (hanya dari aksi pengguna).
  Future<void> _markPrayer(String name) async {
    if (prayerProvider.times.isEmpty) {
      prayerProvider.setTimes(_extractedTimes());
    }
    final jalan = await Writer(ref).jalankan(
      context,
      () => prayerProvider.markCompleted(name),
      fitur: 'riwayat-sholat',
    );
    if (!mounted || !jalan) return;
    _showSnack('✓ Sholat $name ditandai sudah sholat');
    setState(() {});
  }

  /// Batalkan tandaan jika salah menekan tombol.
  Future<void> _cancelPrayer(String name) async {
    final jalan = await Writer(ref).jalankan(
      context,
      () => prayerProvider.cancelMark(name),
      fitur: 'riwayat-sholat',
    );
    if (!mounted || !jalan) return;
    _showSnack('Tandaan sholat $name dibatalkan');
    setState(() {});
  }

  Map<String, String> _extractedTimes() {
    final t = _timings?['timings'] as Map<String, dynamic>?;
    return PrayerRepository.extractTimes(t);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
  }

  /// Label zona waktu berdasarkan longitude lokasi.
  String _zonaWaktu(double longitude) {
    if (longitude >= 127.5) return 'WIT';
    if (longitude >= 112.5) return 'WITA';
    return 'WIB';
  }

  /// Ubah "04:37" atau "04:37 (WIB)" menjadi menit sejak tengah malam.
  static int _toMinutes(String raw) {
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
    if (m == null) return -1;
    return int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
  }

  bool _isCurrentPrayer(
      String name, List<Map<String, dynamic>> prayers, int currentTime) {
    final index = prayers.indexWhere((p) => p['name'] == name);
    if (index == -1) return false;

    final prayerTime = _toMinutes('${prayers[index]['time']}');
    if (prayerTime < 0) return false;

    if (index == prayers.length - 1) {
      return prayerTime <= currentTime;
    }

    final nextPrayerTime = _toMinutes('${prayers[index + 1]['time']}');

    return prayerTime <= currentTime && currentTime < nextPrayerTime;
  }
}

/// Kartu ringkasan waktu shalat sekarang + shalat berikutnya.
///
/// Jam dan hitungan mundur diperbarui setiap detik di dalam widget ini saja,
/// sehingga seluruh halaman tidak ikut dibangun ulang.
class _NowPrayerCard extends StatefulWidget {
  const _NowPrayerCard({
    required this.times,
    required this.statuses,
    required this.zonaWaktu,
  });

  final Map<String, String> times;
  final Map<String, PrayerStatus> statuses;
  final String zonaWaktu;

  @override
  State<_NowPrayerCard> createState() => _NowPrayerCardState();
}

class _NowPrayerCardState extends State<_NowPrayerCard> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static DateTime? _parse(String? raw, DateTime acuan) {
    if (raw == null || raw.isEmpty) return null;
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
    if (m == null) return null;
    final jam = int.tryParse(m.group(1)!);
    final menit = int.tryParse(m.group(2)!);
    if (jam == null || menit == null) return null;
    return DateTime(acuan.year, acuan.month, acuan.day, jam, menit);
  }

  ({String nama, String jam})? _current() {
    ({String nama, String jam})? hasil;
    for (final nama in PrayerNames.all) {
      final jam = widget.times[nama];
      final waktu = _parse(jam, _now);
      if (waktu == null) continue;
      if (!waktu.isAfter(_now)) hasil = (nama: nama, jam: jam!);
    }
    return hasil;
  }

  ({String nama, String jam, Duration sisa})? _next() {
    for (final nama in PrayerNames.all) {
      final jam = widget.times[nama];
      final waktu = _parse(jam, _now);
      if (waktu == null) continue;
      if (waktu.isAfter(_now)) {
        return (nama: nama, jam: jam!, sisa: waktu.difference(_now));
      }
    }
    // Setelah Isya, shalat berikutnya adalah Subuh besok.
    final subuh = widget.times['Subuh'];
    final waktu = _parse(subuh, _now.add(const Duration(days: 1)));
    if (waktu != null) {
      return (
        nama: 'Subuh',
        jam: subuh!,
        sisa: waktu.difference(_now),
      );
    }
    return null;
  }

  String _sisa(Duration d) {
    if (d.inSeconds <= 0) return 'sekarang';
    final jam = d.inHours;
    final menit = d.inMinutes.remainder(60);
    final detik = d.inSeconds.remainder(60);
    if (jam > 0) return '$jam jam $menit mnt lagi';
    if (menit > 0) return '$menit mnt $detik dtk lagi';
    return '$detik dtk lagi';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;
    final current = _current();
    final next = _next();
    final selesai =
        widget.statuses.values.where((s) => s == PrayerStatus.completed).length;
    final progress = PrayerNames.total == 0 ? 0.0 : selesai / PrayerNames.total;
    final namaUtama = current?.nama ?? next?.nama ?? 'Memuat jadwal';
    final jamUtama = current?.jam ?? next?.jam ?? '--:--';
    final ikon = PrayerNames.icon(namaUtama);

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primary,
                      AppColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(ikon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      current == null
                          ? 'Menuju Waktu Shalat'
                          : 'Waktu Shalat Sekarang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      namaUtama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.35,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: jamUtama,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: accentColorOnSurface(context),
                            ),
                          ),
                          if (widget.zonaWaktu.isNotEmpty)
                            TextSpan(
                              text: ' ${widget.zonaWaktu}',
                              style: TextStyle(
                                fontSize: 9.5,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: mutedTextColor(context),
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 46,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Berikutnya',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next?.nama ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next == null
                          ? 'Jadwal belum tersedia'
                          : '${next.jam}${widget.zonaWaktu.isNotEmpty ? ' ${widget.zonaWaktu}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: accentColorOnSurface(context),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      next == null ? '—' : _sisa(next.sisa),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1.2,
                        color: mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.50),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: primary.withValues(alpha: 0.11),
                    valueColor: AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                '$selesai / ${PrayerNames.total} sholat',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat transparan di hero hijau.
class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.13),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 20, color: Colors.white),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// Pil lokasi di hero, ketuk untuk membuka pemilih lokasi.
class _LocationPill extends StatelessWidget {
  const _LocationPill({required this.location, required this.onTap});

  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(AppRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 16,
                color: AppColors.goldLight,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Colors.white.withValues(alpha: 0.80),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu pintasan cepat di bawah kartu ringkasan.
class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.primary;
    final latar = Color.alphaBlend(
      primary.withValues(alpha: isDark ? 0.16 : 0.10),
      scheme.surface,
    );

    return Material(
      color: latar,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: primary),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.18,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
