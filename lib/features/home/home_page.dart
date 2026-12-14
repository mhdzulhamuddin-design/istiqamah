import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/hijri_date.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/quran_repository.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/circle_feature_tile.dart';
import '../../shared/widgets/modern_card.dart';
import '../../shared/widgets/section_title.dart';
import '../activity/check_in_card.dart';
import '../activity/star_service.dart';
import '../activity/ibadah_hari_ini_card.dart';
import '../ads/banner_iklan.dart';
import '../ads/bawah_navigasi_dengan_iklan.dart';
import '../notifications/pemberitahuan_service.dart';
import '../news/kabar_islam_section.dart';
import '../prayer/models/prayer_log.dart';
import '../prayer/presentation/widgets/prayer_progress_card.dart';
import '../prayer/providers/prayer_provider.dart';
import '../quran/widgets/continue_reading_card.dart';
import '../settings/foto_profil_service.dart';
import '../../shared/widgets/foto_profil.dart';
import '../video/video_kajian_section.dart';
import 'agenda_hijriah_card.dart';
import 'bersapaan_pengguna.dart';
import 'hadith_hari_ini_card.dart';
import 'home_slider.dart';
import 'ornamen_masjid.dart';
import 'quick_actions.dart';
import 'ringkasan_sholat_card.dart';

/// Sapaan singkat mengikuti waktu setempat supaya Beranda terasa lebih hidup.
String sapaanWaktuBeranda({DateTime? now}) {
  final teks = AppStrings(SettingsProvider().bahasa.value);
  return teks.sapaanWaktu((now ?? DateTime.now()).hour);
}

/// Beranda aplikasi.
///
/// Susunan dari atas ke bawah mengikuti urutan pakai sehari-hari:
/// sapaan dan ringkasan sholat → terakhir dibaca → kajian → kabar →
/// sorotan → ibadah harian → ayat hari ini.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    this.tampilIklan = true,
    this.waktuPratinjau,
  });

  /// Dimatikan hanya untuk pratinjau/golden supaya tidak memanggil plugin iklan.
  final bool tampilIklan;

  /// Tanggal tetap untuk pratinjau/golden agar hitungan agenda deterministik.
  final DateTime? waktuPratinjau;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  /// Jarak dari tepi atas header ke awal kartu putih ringkasan.
  static const double _ringkasanOffset = 112;

  /// Nama lokasi yang tampil di kartu ringkasan. Nilai awal adalah lokasi
  /// yang sama dengan bawaan halaman Jadwal Sholat, lalu diganti dari
  /// SharedPreferences setelah dibaca.
  String _locationName = 'Jakarta';
  double _locationLng = 106.8456;

  /// Status bar perlu ikon gelap saat latar di belakangnya sudah putih.
  bool _statusBarGelap = false;

  /// Kunci untuk menggulir ke bagian Kajian Live dari aksi cepat.
  final GlobalKey _kajianKey = GlobalKey();

  /// Akun yang fotonya sudah dimuat dari SharedPreferences.
  String? _fotoMuatUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initializeDateFormatting('id_ID', null);
    prayerProvider.loadToday();
    unawaited(_loadLocation());
    PemberitahuanService.instance.muat();
    // Lencana lonceng harus ikut bertambah saat aplikasi dibiarkan terbuka
    // melewati waktu sholat, tanpa menunggu pengguna menarik layar.
    _pemberitahuanTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final times = prayerProvider.times;
      if (times.isNotEmpty) {
        PemberitahuanService.instance.sinkronkanJadwalSholat(times);
      }
    });
    _refreshDailyVerse();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _pemberitahuanTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // --- Ayat hari ini ------------------------------------------------------
  //
  // Pemilihannya sudah pasti berganti tiap hari, tapi [_HomePageState] tidak
  // pernah rebuild sendiri. Tanpa mekanisme berikut, kartu akan "beku" di
  // ayat kemarin kalau aplikasi dibiarkan terbuka melewati tengah malam.

  /// Tanggal (tahun-bulan-hari) saat ayat terakhir dihitung.
  DateTime _dailyVerseDay = _todayDate();

  /// Timer yang memicu rebuild tepat saat pergantian hari.
  Timer? _midnightTimer;

  /// Timer yang menyegarkan lencana pemberitahuan saat waktu sholat lewat.
  Timer? _pemberitahuanTimer;

  static DateTime _todayDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Pasang ulang countdown ke tengah malam, lalu paksa kartu dihitung ulang.
  void _refreshDailyVerse() {
    _dailyVerseDay = _todayDate();
    _midnightTimer?.cancel();
    final now = DateTime.now();
    // Ditambah 1 detik agar pergantian hari terlewat sedikit pun.
    final nextMidnight = DateTime(now.year, now.month, now.day + 1)
        .add(const Duration(seconds: 1));
    _midnightTimer = Timer(
      nextMidnight.difference(now),
      () {
        if (!mounted) return;
        setState(_refreshDailyVerse);
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Lokasi bisa berubah dari halaman Jadwal Sholat; muat ulang saat
    // aplikasi kembali ke depan.
    unawaited(_loadLocation());
    // Jaring pengaman untuk kasus aplikasi ditutup semalaman lalu dibuka
    // lagi: saat kembali ke depan, hari sudah berbeda sehingga kartu perlu
    // dihitung ulang.
    if (_todayDate() != _dailyVerseDay) {
      setState(_refreshDailyVerse);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.dark : const Color(0xFFF2FAF6);
    final overlay = isDark || !_statusBarGelap
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    // Ambil data pengguna di build utama supaya ref.watch tidak dipanggil dari
    // dalam callback ListenableBuilder header.
    //
    // Memakai `profilUserProvider`, bukan `authStateProvider`: stream status
    // masuk tidak memancarkan apa pun saat pengguna mengubah nama lewat halaman
    // Edit Profil, sehingga sapaan di bawah akan tetap menampilkan nama lama.
    final user = ref.watch(profilUserProvider).valueOrNull;
    final uid = user?.uid;
    if (uid != null && uid != _fotoMuatUid) {
      _fotoMuatUid = uid;
      unawaited(FotoProfilService.muat(uid));
    }
    final nama = user == null
        ? null
        : pilihNamaTampil(
            namaGoogle: user.displayName,
            email: user.email,
          );
    final fotoUrl = user?.photoURL;
    final sudahMasuk = user != null;

    return Scaffold(
      backgroundColor: background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay.copyWith(statusBarColor: Colors.transparent),
        child: RefreshIndicator(
          onRefresh: _refresh,
          edgeOffset: 8,
          color: AppColors.primary,
          backgroundColor: Theme.of(context).colorScheme.surface,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  // Jadwal sholat dimuat asinkron dari cache. Tanpa
                  // mendengarkan provider, kartu ringkasan akan tetap
                  // menampilkan "Atur jadwal" sampai ada rebuild lain.
                  child: ListenableBuilder(
                    listenable: prayerProvider,
                    builder: (context, _) => _buildHeaderSection(
                      context,
                      uid: uid,
                      nama: nama,
                      fotoUrl: fotoUrl,
                      sudahMasuk: sudahMasuk,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    14,
                    16,
                    AppSpacing.bottomContent,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      CheckInCard(now: widget.waktuPratinjau),
                      const SizedBox(height: 10),
                      AgendaHijriahCard(now: widget.waktuPratinjau),
                      const SizedBox(height: 10),
                      const ContinueReadingCard(),
                      const SizedBox(height: 10),
                      const IbadahHariIniCard(),
                      const SizedBox(height: 18),
                      // Bagian ini menggabungkan Kajian Live dan baris Video
                      // dalam satu widget agar state pemutar tidak terpisah.
                      KeyedSubtree(
                        key: _kajianKey,
                        child: const VideoKajianSection(),
                      ),
                      const SizedBox(height: 24),
                      const KabarIslamSection(),
                      const SizedBox(height: 24),
                      // Slider gambar tetap ada supaya pengguna melihat
                      // sorotan sebelum melanjutkan daftar ibadah hari ini.
                      // Semua gambarnya aset lokal, jadi tetap tampil tanpa
                      // internet.
                      SectionTitle(
                        strings(context).sorotan,
                        subtitle: strings(context).pilihanHarimu,
                      ),
                      const SizedBox(height: 12),
                      const HomeSlider(),
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 26),
                      SectionTitle(
                        strings(context).ayatHariIni,
                        subtitle: strings(context).renunganSingkat,
                      ),
                      const SizedBox(height: 12),
                      _buildDailyVerseCard(context),
                      const SizedBox(height: 26),
                      const SectionTitle(
                        'Hadits Hari Ini',
                        subtitle: 'Renungan singkat dari Sunnah',
                      ),
                      const SizedBox(height: 12),
                      HadithHariIniCard(now: widget.waktuPratinjau),
                      const SizedBox(height: 16),
                      _iklan(),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BawahNavigasiDenganIklan(
        currentIndex: 0,
        tampilIklan: widget.tampilIklan,
      ),
    );
  }

  /// Mengubah warna ikon status bar saat header hijau sudah tergulir.
  ///
  /// Ambangnya adalah titik tengah status bar berada di atas kartu putih.
  /// Begitu latar di belakang ikon menjadi putih, ikon putih tidak lagi
  /// terbaca.
  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final threshold = _ringkasanOffset + MediaQuery.paddingOf(context).top / 2;
    final gelap = notification.metrics.pixels >= threshold ||
        notification.metrics.pixels < -4;
    if (gelap != _statusBarGelap) {
      setState(() => _statusBarGelap = gelap);
    }
    return false;
  }

  /// Tarik-untuk-menyegarkan: memuat ulang jadwal sholat, lokasi, dan ayat
  /// hari ini tanpa harus menutup aplikasi.
  Future<void> _refresh() async {
    await prayerProvider.loadToday();
    await _loadLocation();
    if (!mounted) return;
    setState(_refreshDailyVerse);
  }

  /// Banner iklan. Bingkai abu-abu sebelumnya membuat iklan terlihat seperti
  /// kartu yang rusak; banner sudah punya alas sendiri dari [BannerIklan].
  Widget _iklan() =>
      widget.tampilIklan ? const BannerIklan() : const SizedBox.shrink();

  // --- Header hijau dan kartu ringkasan ---------------------------------

  Widget _buildHeaderSection(
    BuildContext context, {
    required String? uid,
    required String? nama,
    required String? fotoUrl,
    required bool sudahMasuk,
  }) {
    final settings = SettingsProvider();
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = topInset + 210;
    final cardTop = topInset + _ringkasanOffset;
    final (gregorian, hijri) = _todayDates();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerHeight,
          child: _buildGreenHeader(
            context,
            topInset: topInset,
            uid: uid,
            nama: nama,
            fotoUrl: fotoUrl,
            sudahMasuk: sudahMasuk,
            gregorian: gregorian,
            hijri: hijri,
            primary: settings.headerPrimary,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, cardTop, 16, 4),
          child: _buildRingkasanSholatCard(context),
        ),
      ],
    );
  }

  Widget _buildGreenHeader(
    BuildContext context, {
    required double topInset,
    required String? uid,
    required String? nama,
    required String? fotoUrl,
    required bool sudahMasuk,
    required String gregorian,
    required String hijri,
    required Color primary,
  }) {
    final settings = SettingsProvider();
    final teks = AppStrings(settings.bahasa.value);
    final putihRedup = Colors.white.withValues(alpha: 0.64);

    return Container(
      decoration: BoxDecoration(
        gradient: settings.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        child: Stack(
          children: [
            const Positioned(
              right: -32,
              bottom: -18,
              width: 215,
              height: 175,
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
              padding: EdgeInsets.fromLTRB(20, topInset + 14, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              teks.assalamu,
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.2,
                                letterSpacing: 0.25,
                                fontWeight: FontWeight.w600,
                                color: putihRedup,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              nama ?? teks.sahabat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.35,
                                height: 1.15,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${sapaanWaktuBeranda(now: widget.waktuPratinjau)} • ${teks.berkah}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                height: 1.2,
                                color: Colors.white.withValues(alpha: 0.68),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _headerIconButton(
                        icon: Icons.search_rounded,
                        tooltip: 'Cari',
                        onTap: () => context.push('/search'),
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: StarService.instance.total,
                        builder: (context, jumlah, __) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 14, color: AppColors.goldLight),
                              const SizedBox(width: 3),
                              Text(
                                '$jumlah',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _buildNotificationButton(context),
                      const SizedBox(width: 4),
                      _buildHeaderAvatar(
                        uid: uid,
                        fotoUrl: fotoUrl,
                        nama: nama,
                        sudahMasuk: sudahMasuk,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.nightlight_round,
                          size: 11,
                          color: AppColors.goldLight.withValues(alpha: 0.90),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$hijri  •  $gregorian',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.2,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PemberitahuanService.instance.belumDibaca,
      builder: (context, jumlah, _) => _headerIconButton(
        icon: jumlah > 0
            ? Icons.notifications_active_rounded
            : Icons.notifications_none_rounded,
        tooltip: jumlah > 0 ? 'Pemberitahuan ($jumlah baru)' : 'Pemberitahuan',
        onTap: () => context.push('/pemberitahuan'),
        badge: jumlah > 0
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 1.5),
                ),
              )
            : null,
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: onTap,
            tooltip: tooltip,
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            iconSize: 23,
            color: Colors.white,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: Icon(icon),
          ),
          if (badge != null)
            Positioned(
              right: 6,
              top: 6,
              child: badge,
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderAvatar({
    required String? uid,
    required String? fotoUrl,
    required String? nama,
    required bool sudahMasuk,
  }) {
    final bersih = nama?.trim();
    final inisial =
        (bersih == null || bersih.isEmpty) ? null : bersih[0].toUpperCase();
    final fallback = ColoredBox(
      color: Colors.white.withValues(alpha: 0.16),
      child: Center(
        child: inisial == null
            ? const Icon(
                Icons.person_outline_rounded,
                size: 22,
                color: AppColors.goldLight,
              )
            : Text(
                inisial,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );

    return Tooltip(
      message:
          sudahMasuk ? 'Buka pengaturan akun' : 'Masuk untuk menyinkronkan',
      child: GestureDetector(
        onTap: () => context.push(sudahMasuk ? '/settings' : '/login'),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.68),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: ValueListenableBuilder<int>(
            valueListenable: FotoProfilService.versi,
            builder: (context, _, __) => FotoProfil(
              path: uid == null ? null : FotoProfilService.pathUntuk(uid),
              url: fotoUrl,
              fallback: fallback,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRingkasanSholatCard(BuildContext context) {
    final teks = AppStrings(SettingsProvider().bahasa.value);
    return RingkasanSholatCard(
      times: prayerProvider.times,
      lokasi: _locationName,
      zonaWaktu: _zonaWaktu(_locationLng),
      onTapSholat: _bukaJadwalSholat,
      onTapLokasi: _bukaLokasi,
      // Isi kartu mengikuti akses cepat Beranda: delapan fitur dalam grid
      // 4 kolom, sumber datanya tetap QuickActions.all.
      aksiWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  teks.aksesCepat,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/all-features'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  teks.lihatSemua,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          CircleFeatureGrid(
            itemCount: QuickActions.all.length,
            itemBuilder: (context, index) {
              final aksi = QuickActions.all[index];
              return CircleFeatureTile(
                icon: aksi.icon,
                iconAsset: aksi.iconAsset,
                label: strings(context).terjemah(aksi.label),
                onTap: () => context.push(aksi.route),
              );
            },
          ),
        ],
      ),
    );
  }

  String _zonaWaktu(double longitude) {
    if (longitude >= 127.5) return 'WIT';
    if (longitude >= 112.5) return 'WITA';
    return 'WIB';
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString('prayer_location');
    final lng = prefs.getDouble('prayer_lng');
    if (!mounted) return;

    final namaBaru =
        (nama == null || nama.trim().isEmpty) ? 'Jakarta' : nama.trim();
    final lngBaru = lng ?? 106.8456;
    if (namaBaru == _locationName && lngBaru == _locationLng) return;

    setState(() {
      _locationName = namaBaru;
      _locationLng = lngBaru;
    });
  }

  Future<void> _bukaJadwalSholat() async {
    await context.push('/prayer-times');
    if (!mounted) return;
    await prayerProvider.loadToday();
    await _loadLocation();
  }

  Future<void> _bukaLokasi() async {
    await context.push('/location');
    if (!mounted) return;
    await prayerProvider.loadToday();
    await _loadLocation();
  }

  /// Tanggal hari ini (Masehi + Hijriah) untuk header.
  ///
  /// Ini adalah informasi yang selalu terlihat di layar beranda, jadi di
  /// sinilah kesalahan tanggal paling menonjol. Semuanya lewat satu sumber:
  /// [HijriDate].
  DateTime _waktuSekarang() => widget.waktuPratinjau ?? DateTime.now();

  (String, String) _todayDates() {
    final now = _waktuSekarang();
    final gregorianDate = DateFormat('d MMM yyyy', 'id_ID').format(now);
    final hijriDate = HijriDate.fromGregorian(now).label;
    return (gregorianDate, hijriDate);
  }

  /// Menentukan surah + ayat untuk "Ayat Hari Ini".
  ///
  /// Dipilih dari urutan ayat Al-Qur'an berdasarkan hari ke-n dalam setahun,
  /// sehingga benar-benar berganti setiap hari, tetapi tetap sama bila
  /// aplikasi dibuka beberapa kali di hari yang sama.
  (int surahId, int ayah) _dailyVerseRef() {
    final now = _waktuSekarang();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    // Jumlah ayat Al-Qur'an.
    const totalAyat = 6236;
    // Lompatan agar ayat tidak selalu berurutan dari awal tiap pergantian hari.
    var remaining = (dayOfYear * 127) % totalAyat;

    for (final surah in QuranRepository.surahs) {
      final count = QuranRepository.verses(surah.id).length;
      if (remaining < count) return (surah.id, remaining + 1);
      remaining -= count;
    }
    return (1, 1);
  }

  Widget _buildDailyVerseCard(BuildContext context) {
    final (surahId, ayah) = _dailyVerseRef();
    final surah = QuranRepository.surah(surahId);
    final verses = QuranRepository.verses(surahId);
    final verse =
        (ayah >= 1 && ayah <= verses.length) ? verses[ayah - 1] : null;

    // Al-Qur'an belum selesai dimuat (hanya mungkin di splash) -> jangan
    // menampilkan kartu kosong yang menyesatkan.
    if (surah == null || verse == null) return const SizedBox.shrink();

    const gold = AppColors.goldLight;

    return ModernCard(
      dark: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      background: const OrnamenMasjid(
        opacity: 0.05,
        color: Colors.white,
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
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      gold.withValues(alpha: 0.24),
                      gold.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: gold.withValues(alpha: 0.18)),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: gold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      // Label berasal dari data sungguhan, jadi tidak pernah
                      // meleset dari ayat yang ditampilkan.
                      'QS. ${surah.latin} : $ayah',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.1,
                        color: gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.meaning} • ${surah.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.3,
                        color: Colors.white.withValues(alpha: 0.64),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Salin ayat hari ini',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.10),
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                onPressed: () => _copyDailyVerse(
                  surah: surah.latin,
                  ayah: ayah,
                  arabic: verse.arabic,
                  translation: verse.translation,
                ),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Kutipan ayat diberi alas kaca agar terpisah jelas dari terjemahan
          // tanpa perlu garis tebal.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.075),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: gold.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tanda kutip dekoratif, bukan bagian dari teks ayat.
                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.format_quote_rounded,
                    size: 22,
                    color: gold.withValues(alpha: 0.55),
                  ),
                ),
                Text(
                  verse.arabic,
                  textAlign: TextAlign.right,
                  textDirection: ui.TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 27,
                    height: 1.95,
                    color: Color(0xFFF6E7B8),
                  ),
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                const SizedBox(height: 10),
                Text(
                  // Terjemahan diambil dari data, bukan teks manual.
                  verse.translation,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.65,
                    color: Colors.white.withValues(alpha: 0.84),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Satu tombol utama yang lebar: aksi paling mungkin setelah
          // membaca penggalan ayat adalah membuka ayat lengkapnya.
          ModernPillButton(
            label: 'Baca Ayat Lengkap',
            icon: Icons.menu_book_rounded,
            onTap: () => context.push('/quran/$surahId?ayah=$ayah'),
            onDark: true,
            expanded: true,
          ),
        ],
      ),
    );
  }

  /// Menyalin ayat hari ini beserta terjemahannya ke papan klip.
  ///
  /// Ini aksi kecil yang sering dicari setelah membaca: mengirim ayat ke
  /// keluarga atau menyimpannya di catatan, tanpa harus membuka halaman baca
  /// lebih dulu.
  Future<void> _copyDailyVerse({
    required String surah,
    required int ayah,
    required String arabic,
    required String translation,
  }) async {
    await Clipboard.setData(
      ClipboardData(
        text: 'QS. $surah : $ayah\n\n$arabic\n\n"$translation"',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ayat hari ini disalin')),
    );
  }
}
