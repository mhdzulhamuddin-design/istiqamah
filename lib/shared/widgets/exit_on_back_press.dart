import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Menutup aplikasi ketika tombol back HP ditekan di halaman tab utama
/// (Beranda / Al-Qur'an / Jadwal Shalat / Lainnya).
///
/// Dibuat double-press supaya tidak keluar tidak sengaja: back pertama
/// menampilkan snackbar, back kedua dalam [exitWindow] menutup aplikasi.
///
/// Wrapper ini hanya dipasang pada route tab utama. Halaman detail (baca
/// Quran, doa, bookmark, dsb) tidak memakainya, jadi tombol back di sana
/// tetap berfungsi seperti biasa untuk kembali ke halaman sebelumnya.
class ExitOnBackPress extends StatefulWidget {
  final Widget child;

  const ExitOnBackPress({super.key, required this.child});

  @override
  State<ExitOnBackPress> createState() => _ExitOnBackPressState();
}

class _ExitOnBackPressState extends State<ExitOnBackPress> {
  /// Jeda maksimum untuk menekan back kedua kali.
  static const Duration exitWindow = Duration(seconds: 2);

  /// Waktu back terakhir ditekan, null bila belum "bersiap" keluar.
  DateTime? _armedAt;

  void _handleBack(BuildContext context) {
    final now = DateTime.now();
    final armedAt = _armedAt;

    // Back kedua dalam masa tenggang: tutup aplikasi.
    if (armedAt != null && now.difference(armedAt) < exitWindow) {
      _armedAt = null;
      // Perilaku sama seperti tombol back Android di root: menutup activity
      // dan mengembalikan aplikasi ke layar utama.
      SystemNavigator.pop();
      return;
    }

    // Back pertama: beri tahu dulu sebelum benar-benar keluar.
    _armedAt = now;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Tekan sekali lagi untuk keluar'),
        duration: exitWindow,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        // Pop selalu ditahan di sini; keputusan keluar/pops ada di callback.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack(context);
        },
        child: widget.child,
      );
}
