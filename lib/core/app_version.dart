/// Nomor versi aplikasi — satu sumber kebenaran untuk seluruh UI.
///
/// Angka build di `pubspec.yaml` (`1.1.0+3`) dan `versionName`/`versionCode`
/// di `android/app/build.gradle` harus mengikuti konstanta ini.
class AppVersion {
  const AppVersion._();

  /// Versi yang ditampilkan ke pengguna (semantic version).
  static const String nama = '1.1.0';

  /// Nomor build untuk Play Store; naik setiap rilis.
  static const int build = 3;

  static const String label = 'Versi $nama';
}
