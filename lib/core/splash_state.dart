import 'package:flutter/foundation.dart';

/// Keadaan fase iklan pembuka saat aplikasi dibuka.
///
/// Dipakai dua pihak: pengatur App Open Ad dan layar splash. Keduanya perlu
/// tahu hal yang sama — apakah fase iklannya sudah lewat — supaya urutannya
/// bisa ditentukan secara pasti, bukan dengan menebak-nebak hitungan detik.
///
/// Urutan yang dikehendaki: **iklan pembuka dulu, baru layar splash**.
/// Tanpa koordinasi di sini, timer splash berjalan di belakang layar iklan,
/// splash-nya selesai tanpa pernah terlihat, dan yang muncul setelah iklan
/// ditutup adalah beranda — bukan splash.
class SplashState {
  SplashState._();

  /// True kalau fase iklan pembuka sudah selesai.
  ///
  /// True berarti iklan sudah ditampilkan dan ditutup, atau memang tidak
  /// bisa ditampilkan (gagal dimuat, dilewati, atau dilewati karena jeda).
  /// Apa pun hasilnya, fase ini sudah lewat dan tidak akan menahan apa pun.
  static final ValueNotifier<bool> iklanSelesai = ValueNotifier<bool>(false);

  /// Kembalikan ke keadaan awal.
  ///
  /// Dipanggil saat aplikasi dibuka dari awal supaya nilai yang tertinggal dari
  /// sesi sebelumnya tidak ikut terbawa.
  static void reset() {
    iklanSelesai.value = false;
  }
}
