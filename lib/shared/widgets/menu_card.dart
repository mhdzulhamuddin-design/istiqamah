import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import 'modern_card.dart';

/// Kartu menu untuk sekumpulan fitur di beranda.
///
/// Kenapa perlu komponen sendiri, bukan sekadar `Card` berisi grid:
///
///  * Lebar. Delapan lingkaran ikon dalam empat kolom memerlukan lebar penuh.
///    Kalau kartu ini memakai padding 18 seperti kartu lain, tiap sel hanya
///    sekitar 64px, dan label dua baris seperti "Kalender Hijriah" akan
///    terpotong ellipsis. Lebar yang dipakai di sini sengaja 12 supaya sel
///    tetap >= 74px.
///  * Judul. Tanpa judul, isi kartu terlihat seperti errno disembunyikan
///    di beranda. Dengan judul dan jumlah isinya, pengguna tahu apa yang
///    ada di dalamnya sebelum menyentuh apa pun.
///  * "Lihat Semua". Semua menu di dalam kartu adalah jalan
///    pintas, dan halaman lengkapnya sudah ada di `/all-features`. Tombol
///    diheader membuat hubungan itu jelas.
class MenuCard extends StatelessWidget {
  const MenuCard({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.subtitle,
    this.lihatSemuaRoute,
    this.dark = false,
  });

  final String title;

  /// Keterangan singkat di bawah judul. Null kalau tidak perlu.
  final String? subtitle;

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// Rute halaman lengkap. Kalau null, tombol "Lihat Semua" tidak muncul.
  final String? lihatSemuaRoute;

  /// True untuk kartu gelap bergradien emerald di beranda.
  final bool dark;

  /// Padding isi.
  ///
  /// 12, bukan 18 seperti kartu lain. Alasannya ada di komentar kelas: grid
  /// empat kolom di dalam kartu butuh ruang lebih supaya label fitur yang
  /// panjang tidak terpotong.
  static const double contentPadding = 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;

    return ModernCard(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(
        contentPadding,
        15,
        contentPadding,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, primary, scheme),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: itemCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: 4,
              mainAxisExtent: 98,
            ),
            itemBuilder: itemBuilder,
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, Color primary, ColorScheme scheme) {
    final warnaIkon = dark ? AppColors.goldLight : primary;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? <Color>[
                      Colors.white.withValues(alpha: 0.14),
                      Colors.white.withValues(alpha: 0.05),
                    ]
                  : <Color>[
                      primary.withValues(alpha: 0.12),
                      primary.withValues(alpha: 0.03),
                    ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: 0.16)
                  : primary.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: warnaIkon.withValues(alpha: dark ? 0.10 : 0.035),
                blurRadius: dark ? 10 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(Icons.apps_rounded, color: warnaIkon, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: dark ? Colors.white : scheme.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.68)
                        : mutedTextColor(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (lihatSemuaRoute != null) ...[
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => context.push(lihatSemuaRoute!),
            style: TextButton.styleFrom(
              backgroundColor: dark
                  ? Colors.white.withValues(alpha: 0.12)
                  : primary.withValues(alpha: 0.09),
              foregroundColor: dark ? Colors.white : primary,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 34),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
                side: BorderSide(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.22)
                      : primary.withValues(alpha: 0.12),
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: dark ? AppColors.goldLight : null,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
