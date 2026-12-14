import 'package:flutter/foundation.dart';

/// Konfigurasi ID unit iklan Google AdMob.
///
/// Default-nya adalah ID UJI resmi Google supaya build debug tetap bisa
/// menampilkan iklan contoh tanpa akun AdMob. Untuk rilis, ID asli disuntik
/// lewat `--dart-define`, jadi tidak perlu mengubah kode atau menyimpan ID
/// produksi di repository:
///
/// ```
/// flutter build apk --release \
///   -PadmobAppId=ca-app-pub-XXXX~YYYY \
///   --dart-define=ADMOB_APP_ID=ca-app-pub-XXXX~YYYY \
///   --dart-define=ADMOB_BANNER_ID=... \
///   --dart-define=ADMOB_APP_OPEN_ID=... \
///   --dart-define=ADMOB_INTERSTITIAL_ID=... \
///   --dart-define=ADMOB_REWARDED_ID=...
/// ```
///
/// `ADMOB_APP_ID` harus sama dengan `-PadmobAppId` karena dipakai baik oleh
/// SDK (Dart) maupun manifest Android. ID uji di produksi melanggar kebijakan
/// AdMob dan bisa membuat akun ditangguhkan.
class KonfigurasiIklan {
  KonfigurasiIklan._();

  static const String _appIdUji = 'ca-app-pub-3940256099942544~3347511713';
  static const String _bannerUji = 'ca-app-pub-3940256099942544/6300978111';
  static const String _appOpenUji = 'ca-app-pub-3940256099942544/9257395921';
  static const String _interstitialUji =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _rewardedUji = 'ca-app-pub-3940256099942544/5224354917';

  static const String appId =
      String.fromEnvironment('ADMOB_APP_ID', defaultValue: _appIdUji);

  static const String bannerUnitId =
      String.fromEnvironment('ADMOB_BANNER_ID', defaultValue: _bannerUji);

  static const String appOpenUnitId =
      String.fromEnvironment('ADMOB_APP_OPEN_ID', defaultValue: _appOpenUji);

  static const String interstitialUnitId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: _interstitialUji,
  );

  static const String rewardedUnitId =
      String.fromEnvironment('ADMOB_REWARDED_ID', defaultValue: _rewardedUji);

  /// True kalau build masih memakai ID uji. Dipakai untuk memperingatkan di log
  /// saat aplikasi dijalankan sebagai release.
  static bool get pakaiIdUji =>
      appId == _appIdUji ||
      bannerUnitId == _bannerUji ||
      appOpenUnitId == _appOpenUji ||
      interstitialUnitId == _interstitialUji ||
      rewardedUnitId == _rewardedUji;

  /// Iklan hanya dijalankan pada build rilis.
  ///
  /// Di debug, permintaan iklan ke AdMob gagal karena perangkat sering tidak
  /// punya akses/WebView yang siap, sehingga log penuh pesan error dan UI
  /// ikut melambat. Karena iklan bukan bagian inti aplikasi, debug build
  /// melewatkannya seluruhnya.
  static const bool diaktifkan = !kDebugMode;

  // =========================================================================
  // PENGATURAN PERILAKU IKLAN
  // =========================================================================

  static const Duration jedaAppOpen = Duration(seconds: 15);
  static const Duration jedaInterstitial = Duration(seconds: 60);
  static const bool tampilkanAppOpenPertamaKali = true;
}
