import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/quran_data.dart';
import '../../core/quran_repository.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/section_title.dart';
import '../ads/bawah_navigasi_dengan_iklan.dart';
import 'juz_data.dart';
import 'models/reading_progress.dart';
import 'murottal_download.dart';
import 'providers/last_read_provider.dart';
import 'quran_meta.dart';
import 'widgets/quran_pattern.dart';

/// Seberapa jauh kartu progres "Lanjutkan" menggantung di bawah hero.
///
/// Kartu tingginya ~72dp, jadi 24dp di bawah hero berarti ~48dp kartu itu
/// menutupi hijau header — cukup untuk terasa menyatu tanpa menutup judul
/// "Al-Qur'an" dan ajakan membaca.
const double _kartuProgresTurun = 24;

/// Halaman utama Al-Qur'an.
///
/// Susunannya mengikuti referensi terbaru: hero hijau dengan ajakan membaca,
/// kartu progres yang melayang, empat pintasan, daftar seluruh 114 surah, dan
/// banner fitur unggulan.
class SurahListPage extends StatefulWidget {
  const SurahListPage({super.key});

  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  final ScrollController _scrollController = ScrollController();
  bool _latarTerang = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_perbaruiStatusBar);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_perbaruiStatusBar)
      ..dispose();
    super.dispose();
  }

  /// Di atas hero, ikon status bar harus putih. Setelah hero tergulir,
  /// latarnya berubah terang sehingga ikon perlu diganti menjadi gelap.
  void _perbaruiStatusBar() {
    final terang =
        _scrollController.hasClients && _scrollController.offset > 180;
    if (terang == _latarTerang) return;
    setState(() => _latarTerang = terang);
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
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Hero dan kartu "Lanjutkan" disatukan dalam satu Stack seperti
            // halaman Beranda: sebagian kartu menutupi hijau header, bukan
            // berdiri di bawahnya dengan jarak.
            const SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _QuranHero(),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -_kartuProgresTurun,
                    child: _ProgressCard(),
                  ),
                ],
              ),
            ),
            // Ruang untuk bagian kartu yang menggantung di bawah hero.
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16,
                _kartuProgresTurun + 8,
                16,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _QuickTiles(),
                    const SizedBox(height: 16),
                    SectionTitle(
                      'Daftar Surah',
                      subtitle:
                          '${QuranRepository.surahs.length} surah • urut mushaf',
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: QuranRepository.surahs.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _SurahCard(surah: QuranRepository.surahs[index]),
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                AppSpacing.bottomContent,
              ),
              sliver: SliverToBoxAdapter(child: _FeaturedBanner()),
            ),
          ],
        ),
        bottomNavigationBar: const BawahNavigasiDenganIklan(currentIndex: 1),
      ),
    );
  }
}

/// Latar khusus halaman Al-Qur'an: putih dengan sentuhan mint yang sangat
/// tipis di mode terang, dan latar gelap standar di mode gelap.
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

String _targetBaca(ReadingProgress? progress) {
  if (progress == null) return '/quran/1';
  return '/quran/${progress.surahId}?ayah=${progress.verseNumber}';
}

/// Hero hijau dengan identitas aplikasi, ajakan membaca, dan ilustrasi mushaf.
class _QuranHero extends ConsumerWidget {
  const _QuranHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = SettingsProvider();
    final progress = ref.watch(lastReadProvider).valueOrNull;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(28),
      ),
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
              // Sama seperti Beranda dan Jadwal Shalat: latar hero cukup
              // siluet masjid. Pola tambahan dibuang supaya keempat tab utama
              // memakai satu bahasa visual yang sama.
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _QuranHeroPainter()),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  MediaQuery.paddingOf(context).top + 8,
                  18,
                  // Ruang ekstra di bawah tombol supaya kartu progres yang
                  // ditarik ke atas menimpa area hijau, bukan tombol "Mulai
                  // Membaca".
                  68,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BrandRow(settings: settings),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 225),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Al-Qur\'an',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 36,
                              height: 1.08,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '“Petunjuk Hidup\nSepanjang Masa”',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 11),
                    _TombolMulaiMembaca(target: _targetBaca(progress)),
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

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.settings});

  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.65),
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
                'Al-Qur\'an, Teman Sepanjang Hidup',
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
          icon: Icons.search_rounded,
          tooltip: 'Cari surah atau ayat',
          onPressed: () => context.push('/search'),
        ),
        const SizedBox(width: 6),
        _HeroAction(
          icon: Icons.settings_rounded,
          tooltip: 'Pengaturan',
          onPressed: () => context.push('/settings'),
        ),
      ],
    );
  }
}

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

class _TombolMulaiMembaca extends StatelessWidget {
  const _TombolMulaiMembaca({required this.target});

  final String target;

  @override
  Widget build(BuildContext context) {
    const warnaKuning = Color(0xFFF5C542);
    const warnaTeks = Color(0xFF103D33);

    return Material(
      color: warnaKuning,
      borderRadius: BorderRadius.circular(AppRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(target),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mulai Membaca',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: warnaTeks,
                ),
              ),
              SizedBox(width: 7),
              Icon(
                Icons.arrow_forward_rounded,
                size: 17,
                color: warnaTeks,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi dekoratif: siluet masjid di kejauhan dan mushaf di atas rehal.
///
/// Digambar sendiri agar tetap tajam di semua ukuran layar dan tidak
/// bergantung pada koneksi internet.
class _QuranHeroPainter extends CustomPainter {
  const _QuranHeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final w = size.width;
    final h = size.height;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.82, h * 0.46),
          radius: w * 0.42,
        ),
      );
    canvas.drawCircle(Offset(w * 0.82, h * 0.46), w * 0.42, glow);

    final masjid = Paint()..color = Colors.white.withValues(alpha: 0.065);
    final emas = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Kubah utama.
    final pusatKubah = Offset(w * 0.79, h * 0.53);
    final radiusKubah = w * 0.095;
    final kubah = Path()
      ..addArc(
        Rect.fromCircle(center: pusatKubah, radius: radiusKubah),
        math.pi,
        math.pi,
      )
      ..close();
    canvas.drawPath(kubah, masjid);
    canvas.drawRect(
      Rect.fromLTRB(
        pusatKubah.dx - radiusKubah,
        pusatKubah.dy,
        pusatKubah.dx + radiusKubah,
        h * 0.74,
      ),
      masjid,
    );
    canvas.drawLine(
      Offset(pusatKubah.dx, pusatKubah.dy - radiusKubah - 7),
      Offset(pusatKubah.dx, pusatKubah.dy - radiusKubah),
      emas,
    );

    // Menara di kiri dan kanan kubah.
    for (final x in [w * 0.62, w * 0.96]) {
      final menara = Rect.fromLTRB(x - 4, h * 0.47, x + 4, h * 0.74);
      canvas.drawRect(menara, masjid);
      canvas.drawPath(
        Path()
          ..addArc(
            Rect.fromCircle(center: Offset(x, h * 0.47), radius: 5),
            math.pi,
            math.pi,
          )
          ..close(),
        masjid,
      );
      canvas.drawLine(
        Offset(x, h * 0.47 - 7),
        Offset(x, h * 0.47),
        emas,
      );
    }

    // Siluet bangunan rendah di kaki langit.
    final bangunan = Path()
      ..moveTo(w * 0.54, h * 0.74)
      ..lineTo(w * 0.54, h * 0.69)
      ..lineTo(w * 0.58, h * 0.69)
      ..lineTo(w * 0.58, h * 0.72)
      ..lineTo(w * 0.66, h * 0.72)
      ..lineTo(w * 0.66, h * 0.66)
      ..lineTo(w * 0.72, h * 0.66)
      ..lineTo(w * 0.72, h * 0.74)
      ..close();
    canvas.drawPath(bangunan, masjid);

    _gambarMushaf(canvas, w, h);
    _gambarBintang(canvas, w, h);
  }

  void _gambarMushaf(Canvas canvas, double w, double h) {
    canvas.save();
    canvas.translate(w * 0.76, h * 0.79);
    canvas.rotate(-0.10);

    final lebarBuku = w * 0.30;
    final tinggiBuku = w * 0.135;
    final kayu = Paint()
      ..color = const Color(0xFF8A6339).withValues(alpha: 0.95)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Rehal: dua pasang kaki bersilang.
    canvas.drawLine(
      Offset(-lebarBuku * 0.52, tinggiBuku * 0.8),
      Offset(lebarBuku * 0.48, tinggiBuku * 1.65),
      kayu,
    );
    canvas.drawLine(
      Offset(lebarBuku * 0.52, tinggiBuku * 0.8),
      Offset(-lebarBuku * 0.48, tinggiBuku * 1.65),
      kayu,
    );

    final sampul = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: lebarBuku,
        height: tinggiBuku * 1.18,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      sampul,
      Paint()..color = const Color(0xFF073B31),
    );
    canvas.drawRRect(
      sampul,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.gold.withValues(alpha: 0.9),
    );

    final halaman = Paint()..color = const Color(0xFFFFFCF1);
    final kiri = Path()
      ..moveTo(-lebarBuku * 0.46, -tinggiBuku * 0.28)
      ..quadraticBezierTo(
        -lebarBuku * 0.24,
        -tinggiBuku * 0.45,
        -1,
        -tinggiBuku * 0.30,
      )
      ..lineTo(-1, tinggiBuku * 0.32)
      ..quadraticBezierTo(
        -lebarBuku * 0.25,
        tinggiBuku * 0.22,
        -lebarBuku * 0.46,
        tinggiBuku * 0.36,
      )
      ..close();
    final kanan = Path()
      ..moveTo(lebarBuku * 0.46, -tinggiBuku * 0.28)
      ..quadraticBezierTo(
        lebarBuku * 0.24,
        -tinggiBuku * 0.45,
        1,
        -tinggiBuku * 0.30,
      )
      ..lineTo(1, tinggiBuku * 0.32)
      ..quadraticBezierTo(
        lebarBuku * 0.25,
        tinggiBuku * 0.22,
        lebarBuku * 0.46,
        tinggiBuku * 0.36,
      )
      ..close();
    canvas.drawPath(kiri, halaman);
    canvas.drawPath(kanan, halaman);

    final garis = Paint()
      ..color = const Color(0xFF8B7440).withValues(alpha: 0.30)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 4; i++) {
      final y = -tinggiBuku * 0.12 + i * tinggiBuku * 0.09;
      canvas.drawLine(
        Offset(-lebarBuku * 0.38, y),
        Offset(-lebarBuku * 0.08, y + 1),
        garis,
      );
      canvas.drawLine(
        Offset(lebarBuku * 0.08, y + 1),
        Offset(lebarBuku * 0.38, y),
        garis,
      );
    }

    const medali = Offset.zero;
    canvas.drawCircle(
      medali,
      tinggiBuku * 0.21,
      Paint()..color = const Color(0xFF0E4B40),
    );
    canvas.drawCircle(
      medali,
      tinggiBuku * 0.21,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = AppColors.gold,
    );
    canvas.drawCircle(
      medali,
      tinggiBuku * 0.10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.goldLight.withValues(alpha: 0.9),
    );

    canvas.restore();
  }

  void _gambarBintang(Canvas canvas, double w, double h) {
    final bintang = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.55);
    for (final titik in [
      Offset(w * 0.55, h * 0.20),
      Offset(w * 0.92, h * 0.28),
      Offset(w * 0.68, h * 0.12),
    ]) {
      final r = titik.dx == w * 0.92 ? 1.4 : 1.0;
      canvas.drawCircle(titik, r, bintang);
    }
  }

  @override
  bool shouldRepaint(covariant _QuranHeroPainter oldDelegate) => false;
}

/// Kartu progres bacaan terakhir yang melayang di bawah hero.
class _ProgressCard extends ConsumerWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(lastReadProvider).valueOrNull;
    final surah = progress == null
        ? QuranRepository.surah(1)
        : QuranRepository.surah(progress.surahId);
    final ayat = progress?.verseNumber ?? 1;
    final total = surah?.verses ?? 0;
    final nilai =
        progress == null || total <= 0 ? 0.0 : (ayat / total).clamp(0.0, 1.0);
    final persen = (nilai * 100).round();
    final target = _targetBaca(progress);
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: AppShadow.modern(AppColors.primary),
      ),
      child: Row(
        children: [
          _ProgressRing(value: nilai, percent: persen),
          const SizedBox(width: 11),
          Container(
            width: 1,
            height: 48,
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  progress == null
                      ? 'Mulai dari Al-Fatihah'
                      : 'Surah ${surah?.latin ?? 'Al-Qur\'an'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  progress == null
                      ? 'Ayat 1 dari ${total > 0 ? total : 7}'
                      : 'Ayat $ayat dari $total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: mutedTextColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: nilai,
                    minHeight: 5,
                    backgroundColor: primary.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => context.push(target),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              minimumSize: const Size(0, 38),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_rounded, size: 16),
                const SizedBox(width: 5),
                Text(
                  progress == null ? 'Mulai' : 'Lanjutkan',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value, required this.percent});

  final double value;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;

    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: primary.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(primary),
            ),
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
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Progres',
                style: TextStyle(
                  fontSize: 7,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: mutedTextColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Empat pintasan cepat di bawah kartu progres.
class _QuickTiles extends ConsumerWidget {
  const _QuickTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(lastReadProvider).valueOrNull;
    final target = _targetBaca(progress);

    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.menu_book_rounded,
            label: 'Mushaf\nDigital',
            onTap: () => context.push(target),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.translate_rounded,
            label: 'Terjemahan',
            onTap: () async {
              await SettingsProvider().setShowTranslation(true);
              if (context.mounted) context.push(target);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.auto_stories_rounded,
            label: 'Tafsir\nRingkas',
            onTap: () => _tampilkanTafsirRingkas(context, ref),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickTile(
            icon: Icons.star_rounded,
            label: 'Bookmark',
            onTap: () => context.push('/bookmark'),
          ),
        ),
      ],
    );
  }
}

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

Future<void> _tampilkanTafsirRingkas(
  BuildContext context,
  WidgetRef ref,
) async {
  final progress = ref.read(lastReadProvider).valueOrNull;
  final surahId = progress?.surahId ?? 1;
  final ayat = progress?.verseNumber ?? 1;
  final surah = QuranRepository.surah(surahId);
  final daftar = QuranRepository.verses(surahId);
  final ayatData = daftar.where((item) => item.number == ayat).firstOrNull ??
      daftar.firstOrNull;
  final scheme = Theme.of(context).colorScheme;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_stories_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 9),
              const Text(
                'Tafsir Ringkas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'QS. ${surah?.latin ?? 'Al-Qur\'an'}: ${ayatData?.number ?? ayat}',
            style: TextStyle(
              fontSize: 11.5,
              color: mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 16),
          if (ayatData == null)
            Text(
              'Data ayat belum tersedia. Buka pembaca untuk memuat surah ini.',
              style: TextStyle(
                fontSize: 13,
                color: mutedTextColor(context),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ayatData.arabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.8,
                      fontWeight: FontWeight.w600,
                      fontFamilyFallback: kFontCadanganArab,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ayatData.translation,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ringkasan makna dari terjemahan Kemenag.',
                    style: TextStyle(
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push('/quran/$surahId?ayah=${ayatData?.number ?? ayat}');
              },
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: const Text('Buka di Pembaca'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Kartu satu surah. Dipakai di Beranda Al-Qur'an dan halaman daftar lengkap.
class _SurahCard extends StatelessWidget {
  const _SurahCard({required this.surah});

  final SurahInfo surah;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = accentColorOnSurface(context);
    final radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadow.kartu(AppColors.primary),
      ),
      child: Material(
        color: scheme.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/quran/${surah.id}'),
          splashColor: primary.withValues(alpha: 0.06),
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 5, 9, 5),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                _OctagonBadge(number: surah.id, color: primary),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        surah.latin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.15,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        surah.arabic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: primary,
                          fontFamilyFallback: kFontCadanganArab,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 1,
                  height: 32,
                  color: scheme.outlineVariant.withValues(alpha: 0.65),
                ),
                const SizedBox(width: 9),
                SizedBox(
                  width: 68,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${surah.verses} Ayat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.mosque_rounded,
                            size: 10.5,
                            color: mutedTextColor(context),
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              placeLabel(surah.place),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.2,
                                color: mutedTextColor(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _DownloadBadge(surah: surah),
                const SizedBox(width: 4),
                _TombolPutar(surah: surah),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TombolPutar extends StatelessWidget {
  const _TombolPutar({required this.surah});

  final SurahInfo surah;

  @override
  Widget build(BuildContext context) {
    final primary = accentColorOnSurface(context);
    return Material(
      color: primary.withValues(alpha: 0.10),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/quran/${surah.id}?play=1'),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            Icons.play_arrow_rounded,
            color: primary,
            size: 21,
          ),
        ),
      ),
    );
  }
}

/// Badge nomor dengan bentuk bintang delapan sudut, meniru ornamen mushaf.
class _OctagonBadge extends StatelessWidget {
  const _OctagonBadge({required this.number, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: CustomPaint(
        painter: _OctagonPainter(color: color),
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _OctagonPainter extends CustomPainter {
  const _OctagonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.5;
    final isi = Paint()..color = color.withValues(alpha: 0.07);
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: 0.72);

    // Dua persegi yang diputar 45° membentuk bintang delapan sudut.
    for (final rotasi in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final sudut = rotasi + (math.pi / 2) * i;
        final titik = Offset(
          center.dx + math.cos(sudut) * radius,
          center.dy + math.sin(sudut) * radius,
        );
        if (i == 0) {
          path.moveTo(titik.dx, titik.dy);
        } else {
          path.lineTo(titik.dx, titik.dy);
        }
      }
      path.close();
      canvas.drawPath(path, isi);
      canvas.drawPath(path, garis);
    }
  }

  @override
  bool shouldRepaint(covariant _OctagonPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Banner ajakan mengenal fitur aplikasi di bagian bawah halaman.
class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner();

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider();
    const kuning = Color(0xFFF5C542);
    const teksGelap = Color(0xFF103D33);

    return ValueListenableBuilder<String>(
      valueListenable: settings.headerTheme,
      builder: (context, _, __) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: settings.headerGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadow.melayang(AppColors.primary),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: QuranPattern(opacity: 0.18),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 13, 11, 13),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: kuning,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Fitur Unggulan',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Nikmati pengalaman membaca Al-Qur\'an lebih nyaman dan interaktif.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            height: 1.3,
                            color: Colors.white.withValues(alpha: 0.80),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: kuning,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/help'),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pelajari',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: teksGelap,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: teksGelap,
                            ),
                          ],
                        ),
                      ),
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
}

/// Halaman daftar lengkap 114 surah dan 30 juz.
///
/// Tetap tersedia lewat rute `/all-surahs`, misalnya untuk tautan langsung
/// atau akses ke tab Juz dan filter tempat turun.
class AllSurahsPage extends StatelessWidget {
  const AllSurahsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _latarHalaman(context),
        body: Column(
          children: [
            AppPageHeader(
              icon: Icons.menu_book_rounded,
              eyebrow: strings(context).quranEyebrow,
              title: strings(context).daftarSurah,
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Surah'),
                  Tab(text: 'Juz'),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _AllSurahList(),
                  _JuzList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daftar lengkap surah dengan filter tempat turun.
class _AllSurahList extends StatefulWidget {
  const _AllSurahList();

  @override
  State<_AllSurahList> createState() => _AllSurahListState();
}

class _AllSurahListState extends State<_AllSurahList> {
  static const List<String> _filters = ['Semua', 'Makkiyah', 'Madaniyah'];

  String _filter = 'Semua';

  bool _matches(SurahInfo surah) => switch (_filter) {
        'Makkiyah' => isMakkiyah(surah.place),
        'Madaniyah' => !isMakkiyah(surah.place),
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final surahs = QuranRepository.surahs.where(_matches).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        AppSpacing.bottomContent,
      ),
      itemCount: surahs.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(
                  'Daftar Surah',
                  subtitle: '${surahs.length} surah • urut mushaf',
                ),
                const SizedBox(height: 10),
                _FilterRow(
                  filters: _filters,
                  selected: _filter,
                  onSelected: (value) => setState(() => _filter = value),
                ),
              ],
            ),
          );
        }

        final surah = surahs[index - 1];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == surahs.length ? 0 : 10,
          ),
          child: _SurahCard(surah: surah),
        );
      },
    );
  }
}

/// Tab daftar 30 juz; ketuk untuk membuka ayat awal juz di halaman baca.
class _JuzList extends StatelessWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          AppSpacing.bottomContent,
        ),
        itemCount: JuzData.total + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: SectionTitle(
                'Daftar Juz',
                subtitle: '30 juz • urut mushaf',
              ),
            );
          }

          final juz = index;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == JuzData.total ? 0 : 10,
            ),
            child: _JuzCard(juz: juz),
          );
        },
      );
}

class _JuzCard extends StatelessWidget {
  const _JuzCard({required this.juz});

  final int juz;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.gold : AppColors.goldTua;
    final radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadow.kartu(AppColors.primary),
      ),
      child: Material(
        color: scheme.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(
            '/quran/${JuzData.startSurah(juz)}?ayah=${JuzData.startAyah(juz)}',
          ),
          splashColor: AppColors.primary.withValues(alpha: 0.06),
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 10, 10, 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                _OctagonBadge(number: juz, color: gold),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Juz $juz',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.15,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        JuzData.rangeLabel(juz),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: gold.withValues(alpha: 0.22)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Mulai',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: gold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: gold,
                      ),
                    ],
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

/// Baris chip filter tempat turun.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in filters)
          _FilterPill(
            label: filter,
            selected: selected == filter,
            onTap: () => onSelected(filter),
          ),
      ],
    );
  }
}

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
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? primary : scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: selected
                  ? primary
                  : scheme.outlineVariant.withValues(alpha: 0.7),
            ),
            boxShadow: selected ? AppShadow.kartu(primary) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? Colors.white : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon "tersedia offline" bila surah sudah terunduh.
class _DownloadBadge extends StatefulWidget {
  const _DownloadBadge({required this.surah});

  final SurahInfo surah;

  @override
  State<_DownloadBadge> createState() => _DownloadBadgeState();
}

class _DownloadBadgeState extends State<_DownloadBadge> {
  late final Future<bool> _downloaded =
      MurottalDownload.downloadedVariant(widget.surah.id)
          .then((variant) => variant != null);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _downloaded,
      builder: (context, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: 2),
          child: Icon(
            Icons.cloud_done_outlined,
            size: 17,
            color: accentColorOnSurface(context),
          ),
        );
      },
    );
  }
}
