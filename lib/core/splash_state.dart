import 'package:flutter/foundation.dart';

///
/// Dipakai layar splash untuk menandai bahwa tidak ada lagi fase iklan yang
/// menahan animasi. Setelah AdMob dihapus, nilainya selalu `true`.
class SplashState {
  SplashState._();

  /// Selalu `true`: tidak ada iklan pembuka yang harus ditunggu.
  static final ValueNotifier<bool> iklanSelesai = ValueNotifier<bool>(true);

  /// Kembalikan ke keadaan awal.
  ///
  /// Dipanggil saat aplikasi dibuka dari awal supaya nilai yang tertinggal dari
  /// sesi sebelumnya tidak ikut terbawa.
  static void reset() {
    iklanSelesai.value = false;
  }
}
