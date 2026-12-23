import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Sel grid berupa lingkaran ikon berlabel - model yang sama dengan akses
/// cepat di beranda.
///
/// Dipisah ke sini supaya beranda dan halaman "Semua Fitur" benar-benar memakai
/// satu komponen yang sama, bukan dua salinan yang bisa lama-lama berbeda
/// ukuran atau warna. Model yang disalin manual pernah jadi sumber bug
/// berulang di aplikasi ini.
class CircleFeatureTile extends StatelessWidget {
  const CircleFeatureTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
    this.onDark = false,
    this.iconAsset,
  });

  final IconData icon;

  /// Aset ikon berwarna. Kalau diisi, dipakai sebagai pengganti [icon].
  final String? iconAsset;
  final String label;
  final VoidCallback onTap;

  /// Keterangan panjang. Tidak muat di dalam lingkaran, jadi muncul saat
  /// label ditekan lama.
  final String? tooltip;

  /// True kalau tile berada di atas kartu gelap.
  final bool onDark;

  /// Diameter lingkaran ikon.
  static const double circleSize = 64;

  /// Ukuran label. 11px terlalu kecil untuk dibaca tanpa memiringkan kepala,
  /// dan itu salah satu alasan akses cepat terasa seperti aplikasi lama.
  static const double labelFontSize = 12;

  /// Panjang minimum sel grid. Nilainya mengikuti isi tile:
  /// padding atas 2 + lingkaran 64 + jarak 8 + dua baris label
  /// (12 * 1.2 * 2 = 28.8) + padding bawah 2 = 104.8.
  ///
  /// Bulatkan ke 110 supaya ada ruang lega dan tidak meluber 1px.
  ///
  /// Label memakai dua baris, bukan satu. Sebagian nama fitur panjang
  /// ("Pengaturan Murottal", "Kebijakan Privasi", "Kalender Hijriah") tidak
  /// muat di lebar satu sel dengan font 12, dan dengan satu baris plus
  /// ellipsis namanya jadi terpotong jadi tidak terbaca.
  static const double cellExtent = 110;

  /// Jumlah baris label. Dua baris cukup untuk nama fitur terpanjang di
  /// registry, tanpa perlu membuat sel terlalu tinggi.
  static const int labelMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;
    final warnaIkon = onDark ? AppColors.goldLight : primary;

    // Lingkaran memakai gradasi tipis, bukan warna pekat. Warna pekat dengan
    // alpha rendah membuat sekumpulan lingkaran terlihat seperti titik-titik
    // gelap yang ramai, terutama saatTema Gelap. Gradasi dari warna primer
    // menuju warna primer yang lebih transparan memberi kesan materialized
    // tanpa menambah bobot visual.
    final lingkaran = Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? <Color>[
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.05),
                ]
              : <Color>[
                  primary.withValues(alpha: 0.12),
                  primary.withValues(alpha: 0.03),
                ],
        ),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.16)
              : primary.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: warnaIkon.withValues(alpha: onDark ? 0.10 : 0.035),
            blurRadius: onDark ? 10 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: appFeatureIcon(
        icon,
        color: warnaIkon,
        size: circleSize,
        asset: iconAsset,
        circular: iconAsset != null,
      ),
    );

    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      splashColor: warnaIkon.withValues(alpha: 0.08),
      highlightColor: warnaIkon.withValues(alpha: 0.04),
      child: Padding(
        // Lingkaran diposisikan dari atas dengan jarak tetap. Kalau kolom
        // dipusatkan, tile berlabel dua baris membuat ikonnya naik dan tidak
        // sejajar dengan tile berlabel satu baris.
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            lingkaran,
            const SizedBox(height: AppSpacing.xs),
            // Padding horizontal 1px supaya huruf yang menempel ke tepi
            // sel (mis. huruf "g" pada "Pengaturan") tidak terpotong oleh
            // overflow ellipsis.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: labelMaxLines,
                overflow: TextOverflow.ellipsis,
                // Height 1.2 menjaga jarak antarbaris tetap rapat sehingga
                // dua baris masih muat di dalam cellExtent.
                style: TextStyle(
                  fontSize: labelFontSize,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  // Warna diambil dari tema, bukan ditulis manual, supaya
                  // label tetap kontras saat pengguna berganti tema gelap.
                  color: onDark
                      ? Colors.white.withValues(alpha: 0.92)
                      : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final catatan = tooltip;
    if (catatan == null || catatan.isEmpty) return tile;
    return Tooltip(message: catatan, child: tile);
  }
}

/// Grid lingkaran 4 kolom, dipakai beranda dan "Semua Fitur".
class CircleFeatureGrid extends StatelessWidget {
  const CircleFeatureGrid(
      {super.key, required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          // Jarak antarbaris lebih longgar daripada antar kolom. Baris punya
          // label dua baris di bawahnya, jadi kalau jaraknya sama dengan
          // jarak kolom, label baris di atas terlihat menempel ke lingkaran
          // baris berikutnya.
          mainAxisSpacing: AppSpacing.xl,
          crossAxisSpacing: 6,
          mainAxisExtent: CircleFeatureTile.cellExtent,
        ),
        itemBuilder: itemBuilder,
      );
}
