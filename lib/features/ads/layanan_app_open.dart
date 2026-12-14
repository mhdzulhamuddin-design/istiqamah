import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/splash_state.dart';
import 'konfigurasi_iklan.dart';

/// Layanan App Open Ad — iklan yang tampil saat aplikasi dibuka.
///
/// Kenapa format ini, bukan interstitial biasa: App Open Ad dirancang
/// persis untuk saat aplikasi masuk ke latar depan. Penampilannya tidak
/// memotong alur pengguna karena tidak ada tombol "tutup" yang bisa
/// sengaja tertekan, dan Google mengukur format ini untuk hal yang
/// Sedikit lebih baik daripada interstitial biasa.
/// Tiga hal yang dijaga supaya aplikasi ini tidak kehilangan pengguna:
///
///  * **Tidak tampil di layar splash.** Iklan baru ditampilkan setelah
///    beberapa frame pertama tergambar. Kalau iklan muncul lebih dulu,
///    pengguna membuka aplikasi ini dan yang pertama mereka lihat adalah
///    iklan, bukan aplikasi.
///
///  * **Ada jeda antar tayangan.** Tanpa jeda, iklan muncul setiap kali
///    pengguna berpindah aplikasi, dan itu cepat membuat pengguna uninstall.
///
///  * **Pelancaran pertama setelah pemasangan dilewati.** Ini rekomendasi
///    resmi Google: pengguna yang baru memasang belum tahu aplikasinya
///    berguna apa, dan menahan iklannya di detik pertama adalah cara tercepat
/// kehilangan mereka. Kusus di bawah bisa diubah kalau memang perlu.
///    perlu.
class LayananAppOpen {
  LayananAppOpen._();

  static final LayananAppOpen instance = LayananAppOpen._();

  /// ID unit App Open dari [KonfigurasiIklan].
  ///
  /// Ganti di [KonfigurasiIklan.appOpenUnitId] dengan ID asli dari AdMob
  /// sebelum rilis. ID uji Google hanya untuk pengembangan.
  static const String idUnit = KonfigurasiIklan.appOpenUnitId;

  /// Tampilkan iklan juga pada PELANCARAN PERTAMA setelah pemasangan.
  ///
  /// `true` - iklan pembuka muncul setiap kali aplikasi dibuka, termasuk
  /// pembukaan pertama.
  static const bool tampilkanPadaPelancaranPertama =
      KonfigurasiIklan.tampilkanAppOpenPertamaKali;

  /// Jeda minimum antar tayangan App Open Ad.
  ///
  /// Ini bukan jeda "tidak boleh terlalu sering", melainkan jeda anti-ganda.
  /// Yang dilindungi hanya kasus ketika dua iklannya tayang dalam hitungan
  /// detik yang sama, misalnya karena event siklus hidup terpicu dua kali
  /// untuk satu pembukaan.
  ///
  /// Nilai sebelumnya 4 jam tidak lagi dipakai: dengan jeda seperti itu,
  /// pengguna yang membuka aplikasi beberapa kali dalam sehari hanya akan
  /// melihat iklan sekali saja.
  static const Duration jedaAntarTayangan = KonfigurasiIklan.jedaAppOpen;

  /// Jeda minimum aplikasi harus di latar belakang sebelum iklannya
  /// ditampilkan lagi.
  ///
  /// Nol: pengguna yang sebentar berpindah aplikasi lalu kembali tetap mendapat
  /// iklannya. Yang memicu tayang adalah pengguna benar-benar menutup lalu
  /// membuka kembali aplikasi.
  static const Duration jedaDiLatarBelakang = Duration.zero;

  static const String _kTerakhirTampil = 'iklan_app_open_terakhir';
  static const String _kPernahDibuka = 'iklan_app_open_pernah';

  AppOpenAd? _iklan;
  bool _sedangMemuat = false;
  final bool _sudahTampilPermanen = false;

  /// Berapa kali ada percobaan menampilkan iklan.
  ///
  /// Yang dihitung adalah **percobaan**, bukan pemanggilan [tampilkan].
  /// Alasannya: [tampilkan] bisa dilewati oleh jeda latar belakang, sehingga
  /// menghitungnya tidak akan bisa membedakan "tidak ada percobaan" dari
  /// "percobaan tapi ditolak jeda".
  ///
  /// Hanya untuk pengujian. Yang penting di aplikasi sungguhan: satu
  /// pembukaan tidak boleh menghasilkan dua percobaan.
  @visibleForTesting
  int percobaanTampil = 0;

  /// Berapa kali [tampilkan] dipanggil.
  ///
  /// Berbeda dengan [percobaanTampil]: yang ini menghitung saat iklannya
  /// benar-benar dicoba ditampilkan, bukan saat prosesnya dimulai.
  ///
  /// Yang dipakai untuk memeriksa urutan layar: iklannya tidak boleh
  /// dicoba tampil sebelum layar splash selesai.
  @visibleForTesting
  int pemanggilanTampil = 0;

  /// Catat satu percobaan menampilkan iklan. Hanya untuk pengujian.
  @visibleForTesting
  void catatPercobaan() => percobaanTampil++;

  /// Berapa kali alur sudah siap menampilkan iklannya.
  ///
  /// Berbeda dengan [pemanggilanTampil]: yang ini dihitung SEBELUM iklannya
  /// benar-benar dimuat, jadi tetap berguna di lingkungan pengujian tempat
  /// plugin AdMob tidak pernah mengembalikan iklan sungguhan.
  ///
  /// Ini yang dipakai untuk memeriksa urutan layar: alur ini tidak boleh
  /// mencapai titik ini sebelum layar splash selesai.
  @visibleForTesting
  int siapDitampilkan = 0;

  /// Catat bahwa alur sudah siap menampilkan iklan. Hanya untuk pengujian.
  @visibleForTesting
  void catatSiapDitampilkan() => siapDitampilkan++;

  /// Setel ulang semua penghitung. Hanya untuk pengujian.
  @visibleForTesting
  void resetSemuaPenghitung() {
    percobaanTampil = 0;
    pemanggilanTampil = 0;
    siapDitampilkan = 0;
  }

  /// Setel ulang penghitung. Hanya untuk pengujian.
  @visibleForTesting
  void resetPenghitung() => percobaanTampil = 0;

  /// Muat iklan saat aplikasi masih di layar splash.
  ///
  /// Pemuatan butuh jaringan dan memakan waktu beberapa detik. Kalau baru
  /// dimuat saat aplikasi mau menampilkan iklannya, iklannya tidak akan
  /// pernah siap. Dimuat lebih awal, iklannya sudah tersedia saat dibutuhkan.
  Future<void> muat() async {
    if (_sedangMemuat || _iklan != null) return;
    _sedangMemuat = true;

    try {
      await AppOpenAd.load(
        adUnitId: idUnit,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _iklan = ad;
            ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _iklan = null;
                tandaiFaseIklanSelesai();
                // Muat ulang supaya iklannya siap untuk pembukaan berikutnya.
                muat();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint(
                  'App Open Ad gagal ditampilkan: ${error.code} ${error.message}',
                );
                ad.dispose();
                _iklan = null;
                tandaiFaseIklanSelesai();
                muat();
              },
            );
            debugPrint('App Open Ad siap ditampilkan.');
          },
          onAdFailedToLoad: (error) {
            debugPrint(
              'App Open Ad gagal dimuat: ${error.code} ${error.message}',
            );
          },
        ),
      );
    } catch (e) {
      debugPrint('Pemuatan App Open Ad gagal: $e');
    } finally {
      _sedangMemuat = false;
    }
  }

  /// Catat bahwa aplikasi baru saja dibuka.
  ///
  /// Mengembalikan true kalau ini **pembukaan pertama** sejak aplikasi
  /// dipasang, dan menandainya supaya tidak terulang.
  ///
  /// Pencatatan dilakukan TERPISAH dari apakah iklannya berhasil dimuat.
  /// Kalau keduanya digabung, maka pada perangkat yang tidak punya
  /// Google Play Services (atau jaringan buruk saat itu) penandainya tidak
  /// pernah terisi, dan aturan "lewati pembukaan pertama" justru
  /// berlaku pada pembukaan KEDUA - bukan yang pertama. Itu persis
  /// kebalikannya dari yang diinginkan.
  Future<bool> catatPembukaan() async {
    final prefs = await SharedPreferences.getInstance();
    final pernah = prefs.getBool(_kPernahDibuka) ?? false;
    if (pernah) return false;
    await prefs.setBool(_kPernahDibuka, true);
    return true;
  }

  /// Apakah jeda antar tayangan sudah habis.
  ///
  /// Dipisah dari [tampilkan] supaya aturannya bisa diuji tanpa plugin
  /// AdMob. Aturan ini yang menentukan seberapa sering pengguna
  /// diganggu, jadi pemeriksaan manual saja tidak cukup.
  Future<bool> jedaSudahHabis() async {
    final prefs = await SharedPreferences.getInstance();
    final terakhir = prefs.getInt(_kTerakhirTampil);
    if (terakhir == null) return true;
    final sejak = DateTime.now().millisecondsSinceEpoch - terakhir;
    return sejak >= jedaAntarTayangan.inMilliseconds;
  }

  /// Tampilkan App Open Ad kalau semua syaratnya terpenuhi.
  ///
  /// Mengembalikan true kalau iklannya benar-benar ditampilkan.
  ///
  /// Pemeriksaan "pembukaan pertama" TIDAK dilakukan di sini. Ia dilakukan di
  /// [catatPembukaan], yang dipanggil setiap kali aplikasi dibuka — hasilnya
  /// tidak bergantung pada apakah iklannya kebetulan berhasil dimuat.
  Future<bool> tampilkan() async {
    pemanggilanTampil++;
    if (_sudahTampilPermanen) return false;
    if (_iklan == null) return false;

    if (!await jedaSudahHabis()) {
      debugPrint('App Open Ad dilewati: jeda antar tayangan belum habis.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final ad = _iklan!;
    _iklan = null;

    try {
      await ad.show();
      await prefs.setInt(
        _kTerakhirTampil,
        DateTime.now().millisecondsSinceEpoch,
      );
      return true;
    } catch (e) {
      debugPrint('Penampilan App Open Ad gagal: $e');
      ad.dispose();
      return false;
    }
  }

  /// Tunggu sampai iklannya siap, dengan batas waktu.
  ///
  /// Mengembalikan true kalau iklannya siap ditampilkan.
  ///
  /// Batasnya dihitung dari JUMLAH PENUNDAAN, bukan dari `DateTime.now()`.
  /// Alasannya: `DateTime.now()` di lingkungan pengujian Flutter tidak ikut
  /// maju dengan jam palsu, sehingga batas berbasis waktu tidak akan pernah
  /// tercapai dan loop-nya menggantung selamanya. Dengan jumlah iterasi yang
  /// tetap, batasnya pasti tercapai.
  ///
  /// 40 kali penundaan 200 milidetik sama dengan 8 detik.
  Future<bool> tungguSiap({
    int maksimalPenundaan = 40,
    Duration jeda = const Duration(milliseconds: 200),
  }) async {
    for (var i = 0; i < maksimalPenundaan; i++) {
      if (_iklan != null) return true;
      await Future.delayed(jeda);
    }
    return _iklan != null;
  }

  /// Kapan aplikasi terakhir kali masuk ke latar belakang.
  ///
  /// Dipakai untuk mengukur durasi di latar belakang. Hanya untuk
  /// pengujian, tapi diekspos karena bug pernah membuat nilai ini tertimpa
  /// setiap kali aplikasi kembali ke foreground.
  @visibleForTesting
  DateTime? get terakhirDiLatarBelakang => _terakhirDiLatarBelakang;

  /// Tandai bahwa fase iklan pembuka sudah selesai.
  ///
  /// Dipanggil baik saat iklan ditutup, saat gagal ditampilkan, maupun saat
  /// memang tidak ditampilkan. Yang penting fase ini sudah lewat, supaya
  /// layar splash tidak menunggu sesuatu yang tidak akan terjadi.
  static void tandaiFaseIklanSelesai() {
    SplashState.iklanSelesai.value = true;
  }

  /// Tandai bahwa aplikasi baru saja dibuka dari latar belakang.
  ///
  /// Dipanggil saat aplikasi masuk ke latar depan. Penting untuk membedakan
  /// "pengguna baru membuka aplikasi" dari "pengguna kembali dari aplikasi
  /// lain": yang kedua tidak boleh langsung dibanjiri iklan.
  DateTime? _terakhirDiLatarBelakang;

  void catatPindahLatarBelakang() {
    _terakhirDiLatarBelakang = DateTime.now();
  }

  /// True kalau aplikasi sudah cukup lama di latar belakang.
  ///
  /// Kalau [jedaDiLatarBelakang] nol, jawabannya selalu true: tidak ada jeda
  /// yang diminta, jadi tidak ada yang perlu diperiksa.
  bool sudahCukupJeda() {
    const jeda = jedaDiLatarBelakang;
    if (jeda <= Duration.zero) return true;

    final t = _terakhirDiLatarBelakang;
    if (t == null) return false;
    return DateTime.now().difference(t) >= jeda;
  }
}
