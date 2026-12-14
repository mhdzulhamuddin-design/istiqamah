import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'konfigurasi_iklan.dart';

/// Layanan Interstitial Ad — iklan layar penuh yang tampil di titik transisi.
///
/// Contoh penggunaan:
///
/// ```dart
/// final interstisial = LayananInterstisial.instance;
/// await interstisial.muat();
/// await interstisial.tampilkan();
/// ```
///
/// Jeda antar tayangan diatur oleh [KonfigurasiIklan.jedaInterstitial] agar
/// pengguna tidak terganggu terlalu sering.
class LayananInterstisial {
  LayananInterstisial._();

  static final LayananInterstisial instance = LayananInterstisial._();

  /// ID unit iklan interstitial dari [KonfigurasiIklan].
  static const String idUnit = KonfigurasiIklan.interstitialUnitId;

  InterstitialAd? _iklan;
  bool _sedangMemuat = false;
  DateTime? _terakhirTampil;

  /// Muat iklan interstitial di latar belakang. Panggil sebelum iklan
  /// diperlukan (mis. saat halaman dimuat) supaya siap saat dipanggil.
  Future<void> muat() async {
    if (_sedangMemuat || _iklan != null) return;
    _sedangMemuat = true;

    try {
      await InterstitialAd.load(
        adUnitId: idUnit,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _iklan = ad;
            ad.fullScreenContentCallback =
                FullScreenContentCallback<InterstitialAd>(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _iklan = null;
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint(
                  'Interstitial Ad gagal ditampilkan: ${error.code} ${error.message}',
                );
                ad.dispose();
                _iklan = null;
              },
            );
            debugPrint('Interstitial Ad siap ditampilkan.');
          },
          onAdFailedToLoad: (error) {
            debugPrint(
              'Interstitial Ad gagal dimuat: ${error.code} ${error.message}',
            );
          },
        ),
      );
    } catch (e) {
      debugPrint('Pemuatan Interstitial Ad gagal: $e');
    } finally {
      _sedangMemuat = false;
    }
  }

  /// Tampilkan iklan interstitial kalau sudah siap dan jeda sudah terpenuhi.
  ///
  /// Mengembalikan true kalau iklannya benar-benar ditampilkan.
  Future<bool> tampilkan() async {
    if (_iklan == null) return false;

    const jeda = KonfigurasiIklan.jedaInterstitial;
    if (jeda > Duration.zero && _terakhirTampil != null) {
      final sejak = DateTime.now().difference(_terakhirTampil!);
      if (sejak < jeda) {
        debugPrint(
            'Interstitial Ad dilewati: jeda antar tayangan belum habis.');
        _iklan?.dispose();
        _iklan = null;
        return false;
      }
    }

    final ad = _iklan!;
    _iklan = null;
    _terakhirTampil = DateTime.now();

    try {
      await ad.show();
      return true;
    } catch (e) {
      debugPrint('Penampilan Interstitial Ad gagal: $e');
      ad.dispose();
      return false;
    }
  }

  /// Buang iklan yang masih dimuat (mis. saat pindah halaman).
  void buang() {
    _iklan?.dispose();
    _iklan = null;
  }
}
