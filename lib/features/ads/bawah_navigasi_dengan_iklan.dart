import 'package:flutter/material.dart';

import '../../shared/widgets/app_bottom_nav.dart';
import 'banner_iklan.dart';

/// Bilah navigasi bawah dengan banner iklan tepat di atasnya.
///
/// Posisi ini yang paling umum untuk aplikasi beriklan: banner menempel di
/// atas tab bar, jadi tidak pernah menutupi navigasi dan tidak pernah
/// membuat pengguna menggeser konten untuk mencari iklan.
///
/// Hanya dipakai di empat tab utama. Halaman lain sudah punya banner sendiri
/// di dalam isi kontennya, jadi menaruhnya juga di sini akan membuat dua
/// iklan berdiri berdempetan.
class BawahNavigasiDenganIklan extends StatelessWidget {
  const BawahNavigasiDenganIklan({
    super.key,
    required this.currentIndex,
    this.tampilIklan = true,
  });

  final int currentIndex;

  /// Dimatikan untuk pratinjau/golden agar plugin iklan tidak dipanggil.
  final bool tampilIklan;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Banner di atas nav. `BannerIklan` sudah membungkus dirinya dengan
        // `SafeArea(top: false)`, jadi bagian bawahnya tidak akan tertutup
        // tombol navigasi sistem.
        if (tampilIklan) const BannerIklan(),
        AppBottomNav(currentIndex: currentIndex),
      ],
    );
  }
}
