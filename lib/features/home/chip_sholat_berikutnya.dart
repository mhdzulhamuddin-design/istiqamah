import 'package:flutter/material.dart';

import 'sholat_berikutnya.dart';
import 'package:quranku/app/theme.dart';

/// Chip yang menampilkan waktu sholat berikutnya dan sisa waktunya.
///
/// Dipakai di kartu sapaan beranda. Sengaja widget terpisah supaya bisa
/// diuji dan dipratinjau tanpa{Kubernetes} seluruh halaman beranda, yang
/// bergantung pada database.
class ChipSholatBerikutnya extends StatelessWidget {
  const ChipSholatBerikutnya({
    super.key,
    required this.berikutnya,
    this.lebarPenuh = false,
    this.onTap,
    this.onDark = false,
  });

  /// Hasil [hitungSholatBerikutnya]. Null berarti semua waktu sudah lewat
  /// atau jadwal belum dimuat, dan widget ini menampilkan konteks yang
  /// berbeda untuk dua kasus itu.
  final SholatBerikutnya? berikutnya;

  /// True untuk bentuk bar selebar kartu, dipakai di hero beranda.
  ///
  /// Bentuk chip biasa tetap dipertahankan karena dipakai di halaman lain
  /// dan di pratinjau. Dua bentuk ini sengaja berbagi perhitungan yang sama,
  /// bukan menyalin logika sisa waktu.
  final bool lebarPenuh;

  /// Aksi saat bar diketuk, biasanya membuka halaman jadwal sholat.
  ///
  /// Hanya berlaku untuk bentuk [lebarPenuh]. Bentuk chip biasa dibiarkan
  /// tanpa aksi karena dipakai sebagai informasi di dalam kartu lain.
  final VoidCallback? onTap;

  /// True kalau bar berada di atas kartu gelap (hero beranda).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final data = berikutnya;

    // Tanpa jadwal, jangan tampilkan apa pun: chip kosong hanya menambah
    // ruang kosong di kartu yang memang sedang dihias.
    if (data == null) return const SizedBox.shrink();

    if (lebarPenuh) return _bar(context, data, onTap, onDark);

    return _chip(
      context,
      icon: _ikon(data.nama),
      isi: '${data.nama} ${data.jam}',
      catatan: data.sisaTerbaca,
    );
  }

  /// Bentuk bar: ikon sholat, nama + sisa waktu, lalu jam sholat yang
  /// ditonjolkan di kanan. Jam dibuat besar supaya bisa dibaca sekilas,
  /// sementara hitungan menuju waktunya menempel pada nama sholat.
  static Widget _bar(
    BuildContext context,
    SholatBerikutnya data,
    VoidCallback? onTap,
    bool onDark,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final primary = onDark ? AppColors.primary : scheme.primary;
    final teksUtama = scheme.onSurface;
    final teksRedup = mutedTextColor(context);

    final bar = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        gradient: onDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.white],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primary.withValues(alpha: 0.13),
                  primary.withValues(alpha: 0.04),
                ],
              ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.30)
              : primary.withValues(alpha: 0.16),
        ),
        boxShadow: onDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(_ikon(data.nama), size: 20, color: primary),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SHOLAT BERIKUTNYA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 0.7,
                    fontWeight: FontWeight.w700,
                    color: teksRedup,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      data.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.1,
                        color: teksUtama,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '• ${data.sisaSingkat}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: teksRedup,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            data.jam,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: primary,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: primary.withValues(alpha: 0.70),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return bar;

    // GestureDetector, bukan InkWell: latar bar berupa gradasi, sehingga
    // ripple InkWell akan tertutup lapisan gradasi dan tidak terlihat.
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: bar,
    );
  }

  static IconData _ikon(String nama) => switch (nama) {
        'Subuh' => Icons.wb_sunny_outlined,
        'Dzuhur' => Icons.wb_sunny_rounded,
        'Ashar' => Icons.wb_cloudy_rounded,
        'Maghrib' => Icons.wb_twilight_rounded,
        'Isya' => Icons.nightlight_round,
        _ => Icons.access_time_rounded,
      };

  /// Bentuk chip: ikon, waktu NAManya, lalu sisa waktu dengan huruf lebih
  /// kecil dan lebih redup supaya tidak bersaing dengan nama soltanya.
  static Widget _chip(
    BuildContext context, {
    required IconData icon,
    required String isi,
    required String catatan,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(width: 8),
          Text(
            isi,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            catatan,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Versi chip untuk dipakai di luar kartu gradien, misalnya di halaman
/// jadwal. Warnanya mengikuti tema, bukan putih.
class ChipSholatBerikutnyaMuted extends StatelessWidget {
  const ChipSholatBerikutnyaMuted({super.key, required this.berikutnya});

  final SholatBerikutnya? berikutnya;

  @override
  Widget build(BuildContext context) {
    final data = berikutnya;
    if (data == null) return const SizedBox.shrink();

    return ChipSholatBerikutnya._chip(
      context,
      icon: ChipSholatBerikutnya._ikon(data.nama),
      isi: '${data.nama} ${data.jam}',
      catatan: data.sisaTerbaca,
    );
  }
}
