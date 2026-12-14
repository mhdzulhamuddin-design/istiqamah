import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

/// Satu kartu pada slider beranda.
///
/// Gambar latar sengaja disimpan sebagai aset lokal supaya slider tetap
/// tampil tanpa koneksi internet. Teks ditulis di Flutter, bukan dibakar ke
/// dalam gambar, agar tetap tajam di semua ukuran layar dan mudah dibaca
/// pembaca layar.
class _Sorotan {
  const _Sorotan({
    required this.gambar,
    required this.label,
    required this.judul,
    required this.keterangan,
    required this.aksi,
    required this.rute,
    required this.ikon,
  });

  final String gambar;
  final String label;
  final String judul;
  final String keterangan;
  final String aksi;
  final String rute;
  final IconData ikon;
}

/// Slider gambar di beranda, diletakkan tepat di atas kartu "Menu Utama".
///
/// Perilaku:
///  * bergeser otomatis tiap 6 detik, berhenti saat pengguna sedang menggeser;
///  * bisa digeser tanpa batas ke kiri/kanan (loop mulus, bukan memutar balik);
///  * indikator titik di bawah kartu menunjukkan posisi saat ini;
///  * seluruh kartu bisa diketuk untuk membuka halaman terkait.
class HomeSlider extends StatefulWidget {
  const HomeSlider({super.key});

  @override
  State<HomeSlider> createState() => _HomeSliderState();
}

class _HomeSliderState extends State<HomeSlider> with WidgetsBindingObserver {
  static const List<_Sorotan> _daftar = <_Sorotan>[
    _Sorotan(
      gambar: 'assets/images/slider/slide_quran.png',
      label: 'AL-QUR\'AN',
      judul: 'Baca Al-Qur\'an',
      keterangan: 'Lanjutkan tilawah kapan pun, lengkap dengan terjemahan.',
      aksi: 'Mulai membaca',
      rute: '/quran',
      ikon: Icons.menu_book_rounded,
    ),
    _Sorotan(
      gambar: 'assets/images/slider/slide_prayer.png',
      label: 'JADWAL SHOLAT',
      judul: 'Waktu Sholat Hari Ini',
      keterangan: 'Cek jadwal, pengingat, dan arah kiblat dalam satu tempat.',
      aksi: 'Lihat jadwal',
      rute: '/prayer-times',
      ikon: Icons.mosque_rounded,
    ),
    _Sorotan(
      gambar: 'assets/images/slider/slide_guide.png',
      label: 'PANDUAN SHOLAT',
      judul: 'Belajar Sholat Lebih Tenang',
      keterangan: 'Tuntunan gerakan dan bacaan, dari niat hingga salam.',
      aksi: 'Buka panduan',
      rute: '/panduan-sholat',
      ikon: Icons.self_improvement_rounded,
    ),
  ];

  /// Halaman awal dibuat jauh di tengah supaya slider bisa digeser ke dua
  /// arah tanpa batas. Nilainya kelipatan jumlah slide agar slide pertama
  /// tetap menjadi yang tampil pertama.
  static const int _halamanAwal = 3000;
  static const Duration _jedaPutar = Duration(seconds: 6);

  final PageController _controller = PageController(initialPage: _halamanAwal);
  Timer? _timer;
  int _halaman = _halamanAwal;
  bool _sedangDigeser = false;

  int get _indeksAktif => _halaman % _daftar.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mulaiPutarOtomatis();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Jangan biarkan timer berjalan saat aplikasi di latar belakang; animasi
    // halaman yang tidak terlihat hanya membuang baterai.
    if (state == AppLifecycleState.resumed) {
      _mulaiPutarOtomatis();
    } else {
      _timer?.cancel();
    }
  }

  void _mulaiPutarOtomatis() {
    _timer?.cancel();
    _timer = Timer.periodic(_jedaPutar, (_) {
      if (!mounted || _sedangDigeser || !_controller.hasClients) return;
      _controller.nextPage(
        duration: const Duration(milliseconds: 560),
        curve: Curves.easeOutCubic,
      );
    });
  }

  /// Berhenti sebentar saat pengguna menyentuh kartu, lalu lanjut lagi.
  ///
  /// Notifikasi gulir dari animasi otomatis tidak punya [dragDetails],
  /// jadi hanya geseran jari yang benar-benar menjeda timer.
  bool _pantauGulir(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _sedangDigeser = true;
      _timer?.cancel();
    } else if (notification is ScrollEndNotification) {
      _sedangDigeser = false;
      _mulaiPutarOtomatis();
    }
    return false;
  }

  void _buka(_Sorotan sorotan) {
    _timer?.cancel();
    // Saat pengguna kembali dari halaman tujuan, putar otomatis dilanjutkan
    // lagi supaya slider tidak "mati" setelah sekali diketuk.
    context.push(sorotan.rute).whenComplete(() {
      if (mounted) _mulaiPutarOtomatis();
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          // Gambar memakai rasio 16:9, lalu teks diletakkan di panel putih
          // bawah supaya kartu terasa ringan seperti kartu video di referensi.
          final tinggiGambar =
              (constraints.maxWidth / 1.78).clamp(170.0, 230.0);
          const tinggiKonten = 138.0;
          final tinggi = tinggiGambar + tinggiKonten;

          return SizedBox(
            height: tinggi,
            child: Stack(
              children: [
                Positioned.fill(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _pantauGulir,
                    child: PageView.builder(
                      controller: _controller,
                      padEnds: false,
                      onPageChanged: (halaman) {
                        setState(() => _halaman = halaman);
                      },
                      itemBuilder: (context, index) {
                        final sorotan = _daftar[index % _daftar.length];
                        return _KartuSorotan(
                          sorotan: sorotan,
                          tinggiGambar: tinggiGambar,
                          onTap: () => _buka(sorotan),
                        );
                      },
                    ),
                  ),
                ),
                // Titik indikator ditempatkan di dalam kartu supaya tetap
                // terlihat tanpa menambah tinggi slider. IgnorePointer membuat
                // geseran yang dimulai dari titik tetap diteruskan ke PageView.
                Positioned(
                  right: 20,
                  bottom: 22,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_daftar.length, (index) {
                          final aktif = index == _indeksAktif;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 6,
                            width: aktif ? 20 : 6,
                            decoration: BoxDecoration(
                              color: aktif
                                  ? AppColors.gold
                                  : AppColors.primary.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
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

class _KartuSorotan extends StatelessWidget {
  const _KartuSorotan({
    required this.sorotan,
    required this.tinggiGambar,
    required this.onTap,
  });

  final _Sorotan sorotan;
  final double tinggiGambar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.xl);

    return Semantics(
      button: true,
      label: '${sorotan.judul}. ${sorotan.keterangan}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: radius,
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: AppShadow.modern(AppColors.primary),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: tinggiGambar,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      sorotan.gambar,
                      fit: BoxFit.cover,
                      // Kalau aset gagal dimuat (mis. saat pengujian widget),
                      // kartu tetap punya latar berwarna, bukan kotak kosong.
                      errorBuilder: (context, error, stackTrace) => ColoredBox(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    // Sedikit gelap di bagian atas supaya label dan ikon
                    // putih tetap terbaca di atas foto yang terang.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.42],
                          colors: [
                            Colors.black.withValues(alpha: 0.22),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label(sorotan.label),
                          const Spacer(),
                          _Ikon(sorotan.ikon),
                        ],
                      ),
                    ),
                    // Lapisan sentuh di atas gambar agar seluruh kartu bisa
                    // diketuk, termasuk area gambar dan teks.
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onTap,
                          excludeFromSemantics: true,
                          splashColor: Colors.white.withValues(alpha: 0.10),
                          highlightColor: Colors.white.withValues(alpha: 0.04),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sorotan.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 18,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          sorotan.keterangan,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: mutedTextColor(context),
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _TombolAksi(label: sorotan.aksi),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.isi);

  final String isi;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          isi,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 9.5,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
      );
}

class _Ikon extends StatelessWidget {
  const _Ikon(this.ikon);

  final IconData ikon;

  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.94),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(ikon, size: 17, color: AppColors.primary),
      );
}

class _TombolAksi extends StatelessWidget {
  const _TombolAksi({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(11, 7, 9, 7),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 13,
              color: Colors.white,
            ),
          ],
        ),
      );
}
