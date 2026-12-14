import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/app_version.dart';
import '../../core/splash_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  /// True kalau animasi splash sudah dimulai.
  ///
  /// Animasi baru dimulai setelah fase iklan selesai. Kalau dimulai dari
  /// awal, splash-nya sudah selesai beranimasi di belakang layar iklan, dan
  /// yang muncul setelah iklan ditutup bukan animasi splash melainkan beranda.
  bool _splashMulai = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    // Menunggu fase iklan. Kalau iklannya sudah selesai (mis. pengguna
    //igation dari recent, atau iklannya gagal dimuat), splash langsung
    // berjalan.
    if (SplashState.iklanSelesai.value) {
      _mulaiSplash();
    } else {
      SplashState.iklanSelesai.addListener(_mulaiSplash);
    }
  }

  /// Mulai animasi splash dan jadwalkan navigasinya.
  void _mulaiSplash() {
    if (_splashMulai) return;
    _splashMulai = true;
    SplashState.iklanSelesai.removeListener(_mulaiSplash);

    _controller.forward();

    // Navigasi ke beranda setelah animasi splash selesai.
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) _tungguIklanLaluPindah();
    });
  }

  /// Tunggu fase iklan pembuka selesai, lalu pindah ke beranda.
  ///
  /// Ada batas waktu supaya splash tidak menggantung selamanya kalau iklannya
  /// tidak pernah selesai (misalnya jaringan mati di tengah pemuatan).
  Future<void> _tungguIklanLaluPindah() async {
    for (var i = 0; i < 60; i++) {
      if (SplashState.iklanSelesai.value) break;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    SplashState.iklanSelesai.removeListener(_mulaiSplash);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: CustomPaint(
                painter: _BackgroundPatternPainter(),
              ),
            ),
            // Isi splash baru muncul SETELAH fase iklan selesai.
            //
            // Tanpa ini, urutannya jadi: splash terlihat dulu, lalu iklan
            // menutupinya, lalu splash terlihat lagi setelah iklan ditutup.
            // Yang diminta adalah iklannya yang lebih dulu, baru splash-nya.
            //
            // Selama fase iklan berjalan, yang tampil hanya latar gradien —
            // persis seperti layar splash Android milik sistem, jadi tidak
            // ada kedipan kosong yang aneh.
            ValueListenableBuilder<bool>(
              valueListenable: SplashState.iklanSelesai,
              builder: (context, iklanSelesai, _) {
                if (!iklanSelesai) return const SizedBox.shrink();
                return _kontenSplash();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Isi splash: logo, nama, dan batang progres.
  Widget _kontenSplash() {
    return Stack(
      children: [
        // Content
        Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 60,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _wordmark(),
                      const SizedBox(height: 12),
                      // Tagline
                      Text(
                        'Baca, Dengarkan, dan Dekat\ndengan Al-Qur\'an',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.35,
                          color: Colors.white.withValues(alpha: 0.76),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Loading indicator
                      SizedBox(
                        width: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          child: const LinearProgressIndicator(
                            backgroundColor: Color(0x33FFFFFF),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.secondary),
                            minHeight: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Version
        Positioned(
          bottom: MediaQuery.of(context).padding.bottom + 20,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              AppVersion.label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Wordmark "Istiqamah" dengan gradasi tipis dan titik emas.
  ///
  /// Tetap satu widget [Text] supaya mudah ditemukan pengujian dan pembaca
  /// layar. [ShaderMask] hanya mengubah warna, bukan struktur teksnya.
  Widget _wordmark() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Nama aplikasi dalam aksara Arab sebagai overline brand.
        Text(
          'استقامة',
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontSize: 24,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: AppColors.gold.withValues(alpha: 0.95),
            shadows: [
              Shadow(
                color: AppColors.gold.withValues(alpha: 0.28),
                blurRadius: 14,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Color(0xFFF6E7B8),
                  Colors.white,
                ],
                stops: [0.0, 0.52, 1.0],
              ).createShader(bounds),
              child: const Text(
                'Istiqamah',
                style: TextStyle(
                  fontSize: 40,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.1,
                  color: Colors.white,
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(left: 4, bottom: 7),
              decoration: BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.55),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: 30,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: LinearGradient(
              colors: [
                AppColors.gold.withValues(alpha: 0),
                AppColors.gold,
                AppColors.gold.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const patternSize = 40.0;
    final cols = (size.width / patternSize).ceil() + 1;
    final rows = (size.height / patternSize).ceil() + 1;

    for (int i = 0; i < cols; i++) {
      for (int j = 0; j < rows; j++) {
        final x = i * patternSize;
        final y = j * patternSize;
        canvas.drawCircle(
            Offset(x + patternSize / 2, y + patternSize / 2), 15, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
