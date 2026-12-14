import 'package:flutter/material.dart';

import '../../../core/app_features.dart';

/// Skema posisi tubuh saat sholat.
///
/// Sekarang memakai aset ikon lokal `ic_posisi_*.png` yang disiapkan aplikasi.
/// Widget ini murni dekoratif dan tidak punya interaksi, jadi kalau gambar
/// gagal dimuat, keterangan tekstualnya tetap terbaca.
class SkemaPosisiSholat extends StatelessWidget {
  const SkemaPosisiSholat({super.key});

  static const List<({String judul, String keterangan, String aset})> _poses = [
    (
      judul: 'Berdiri (qiyam)',
      keterangan: 'Membaca takbiratul ihram, doa iftitah, lalu Al-Fatihah.',
      aset: AppIconAssets.posisiBerdiri,
    ),
    (
      judul: 'Ruku',
      keterangan: 'Tangan berpegangan pada lutut. Tasbih diucapkan dua rakaat.',
      aset: AppIconAssets.posisiRuku,
    ),
    (
      judul: 'Sujud',
      keterangan: 'Dahi, hidung, dada, dan kedua tangan menyentuh lantai.',
      aset: AppIconAssets.posisiSujud,
    ),
    (
      judul: 'Duduk',
      keterangan:
          'Di antara dua sujud, dan di rakaat terakhir untuk tasyahhud.',
      aset: AppIconAssets.posisiDuduk,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final pose in _poses)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 84,
                  child: Image.asset(
                    pose.aset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pose.judul,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        pose.keterangan,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
