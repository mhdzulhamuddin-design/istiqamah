import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/theme.dart';
import 'konfigurasi_iklan.dart';

/// Banner AdMob untuk diletakkan di bagian bawah halaman.
///
/// Tiga hal yang sengaja dikerjakan di sini:
///
///  * **Ukuran adaptif.** Ukuran tetap 320x50 hanya memenuhi separuh
///    lebar layar 360dp, jadi banner terlihat seperti tempelan kecil di
///    tengah. Ukuran adaptif mengikuti lebar yang benar-benar tersedia.
///  * **Label "Iklan".** Iklan yang tidak diberi label sering dikira bagian
///    dari aplikasi. Di sebagian wilayah penandaan iklan diwajibkan, dan
///    label ini membuat iklannya tidak mengejutkan pengguna.
///  * **Alas sendiri.** Banner dari Google punya background semi-transparan,
///    jadi isi halaman di bawahnya terlihat menembus ke dalam iklan dan
///    iklannya sendiri jadi tidak terbaca. Alas berwarna permukaan menutupinya.
///
/// Kegagalan pemuaatan iklan **tidak pernah** boleh membuat aplikasi error.
/// Iklan adalah pelengkap; seluruh isi aplikasi tetap harus lengkap dan bisa
/// dibaca tanpa satu pun iklan termuat.
class BannerIklan extends StatefulWidget {
  const BannerIklan({
    super.key,
    this.terapkanBatasSistem = false,
    this.onDark = false,
  });

  /// Apakah banner ini yang menghitung jarak aman terhadap tombol navigasi
  /// sistem.
  ///
  /// Standarnya **false**, dan itu disengaja.
  ///
  /// Kalau banner memakai SafeArea sendiri sementara ada widget lain di
  /// bawahnya yang juga memakainya, inset sistem dihitung dua kali. Akibatnya
  /// muncul ruang kosong yang tidak perlu di antara keduanya.
  ///
  /// Yang benar:
  ///
  ///  * Di dalam isi halaman, `ListView` yang menambahkannya lewat
  ///    `MediaQuery.viewPaddingOf(context).bottom`.
  ///  * Di atas tab bar, `AppBottomNav` yang mengaturnya.
  ///
  /// Setel ini `true` hanya kalau banner dipasang di tempat yang benar-benar
  /// tidak punya penanganan inset sama sekali.
  final bool terapkanBatasSistem;

  /// True kalau banner berada di dalam kartu gelap, supaya label "Iklan"
  /// tetap terbaca dan alasnya tidak menyatu dengan latar terang.
  final bool onDark;

  /// ID unit iklan banner dari [KonfigurasiIklan].
  ///
  /// Ganti di [KonfigurasiIklan.bannerUnitId] dengan ID asli dari AdMob
  /// sebelum rilis. ID uji Google hanya untuk pengembangan.
  static const String idUnit = KonfigurasiIklan.bannerUnitId;

  @override
  State<BannerIklan> createState() => _BannerIklanState();
}

class _BannerIklanState extends State<BannerIklan> {
  BannerAd? _ad;
  AdSize? _ukuran;
  bool _siapTampil = false;
  bool _sedangMemuat = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _muat();
  }

  void _muat() {
    if (!KonfigurasiIklan.diaktifkan) return;

    // `load()` hanya boleh dipanggil sekali. Tanpa penanda ini, perubahan
    // dependencies (mis. rotasi layar) akan memuat iklan kedua di atas iklan
    // yang masih aktif.
    if (_sedangMemuat || _ad != null || _ukuran != null) return;

    final lebarTersedia = _lebarTersedia();
    if (lebarTersedia <= 0) return;

    // Tandai sebelum await. Rotasi layar saat ukuran adaptif dihitung bisa
    // memanggil _muat() lagi; tanpa penanda ini dua BannerAd termuat dan
    // salah satunya bocor.
    _sedangMemuat = true;

    // Ukuran adaptif dihitung dulu, lalu iklan dimuat dengan ukuran itu.
    // Ukuran-banner harus cocok dengan yang diminta, kalau tidak iklan gagal
    // dimuat dan ruangnya kosong tanpa penjelasan.
    _tentukanUkuran(lebarTersedia);
  }

  double _lebarTersedia() {
    // Lebar diambil dari LayoutBuilder kalau ada. Halaman yang memakai banner
    // ini hampir semuanya memakai padding 16 di kedua sisi, jadi lebar
    // layarnya lebih sempit daripada lebar layar. Memakai lebar layar penuh
    // membuat ukuran adaptif terlalu besar dan banner meluber.
    final ukuranLayar = MediaQuery.sizeOf(context).width;
    return ukuranLayar - 32;
  }

  Future<void> _tentukanUkuran(double lebar) async {
    AdSize ukuran;
    try {
      // Fungsi ini mengembalikan `AnchoredAdaptiveBannerAdSize?` — nullable,
      // dan null berarti lebar yang diminta tidak mendukung banner adaptif
      // (mis. layar sangat sempit). Kalau null, dipakai ukuran tetap.
      final adaptif =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
        lebar.round(),
      );
      ukuran = adaptif ?? AdSize.banner;
    } catch (e) {
      debugPrint('Ukuran banner adaptif gagal: $e');
      ukuran = AdSize.banner;
    }

    if (!mounted) return;
    if (ukuran.width <= 0) {
      _sedangMemuat = false;
      return;
    }

    setState(() => _ukuran = ukuran);
    _muatIklan(ukuran);
  }

  void _muatIklan(AdSize ukuran) {
    final ad = BannerAd(
      adUnitId: BannerIklan.idUnit,
      size: ukuran,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _sedangMemuat = false;
          if (mounted) setState(() => _siapTampil = true);
        },
        onAdFailedToLoad: (ad, error) {
          // Perangkat tanpa Google Play Services (mis. emulator tanpa GApps)
          // selalu gagal memuat iklan. Itu bukan alasan aplikasi berhenti.
          debugPrint(
              'Iklan banner gagal dimuat: ${error.code} ${error.message}');
          ad.dispose();
          // Jangan tinggalkan ruang kosong seukuran banner di bawah halaman
          // ketika iklan gagal dimuat. Halaman harus tetap terasa rapat.
          _sedangMemuat = false;
          if (mounted) {
            setState(() {
              _siapTampil = false;
              _ad = null;
              _ukuran = null;
            });
          }
        },
      ),
    );

    setState(() => _ad = ad);
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!KonfigurasiIklan.diaktifkan) return const SizedBox.shrink();

    final ad = _ad;
    final ukuran = _ukuran;
    // Banner hanya memakan ruang setelah iklan benar-benar siap. Selama
    // dimuat atau setelah gagal, widget ini tidak boleh meninggalkan ruang
    // kosong seukuran banner di bawah halaman.
    if (!_siapTampil || ad == null || ukuran == null) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;

    // Jarak aman terhadap tombol sistem sengaja TIDAK diurus di sini.
    // Lihat catatan [terapkanBatasSistem] untuk alasannya.
    final isi = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label kecil. Tidak mencolok, tapi cukup untuk memberi tahu
          // pengguna bahwa ini iklan dan bukan bagian dari aplikasi.
          Text(
            'Iklan',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: widget.onDark
                  ? Colors.white.withValues(alpha: 0.55)
                  : mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            // Sudut membulat supaya tidak terlihat seperti potongan gambar
            // yang ditempel tanpa batas.
            decoration: BoxDecoration(
              color: widget.onDark ? Colors.white : scheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: widget.onDark
                  ? Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    )
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: ukuran.width.toDouble(),
              height: ukuran.height.toDouble(),
              child: AdWidget(ad: ad),
            ),
          ),
        ],
      ),
    );

    if (!widget.terapkanBatasSistem) return isi;
    return SafeArea(top: false, child: isi);
  }
}
