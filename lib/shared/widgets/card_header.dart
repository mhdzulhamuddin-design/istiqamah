import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Header standar untuk kartu-kartu di beranda.
///
/// Semua kartu ringkasan (lanjutkan membaca, sholat, aktivitas) memakai
/// susunan yang sama: ikon dalam kotak berwarna tema, judul, keterangan
/// pendukung, dan satu elemen tambahan di kanan bila perlu. Sebelumnya tiap
/// kartu menyusun header sendiri-sendiri sehingga tinggi, ukuran ikon, dan
/// jaraknya berbeda-beda.
class CardHeader extends StatelessWidget {
  const CardHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.iconColor,
    this.iconBackground,
    this.onDark = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Warna ikon. Bawaannya warna utama tema.
  final Color? iconColor;

  /// Latar kotak ikon. Bawaannya warna utama dengan alpha rendah.
  final Color? iconBackground;

  /// True kalau header berada di atas kartu gelap bergradien.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warnaIkon =
        iconColor ?? (onDark ? AppColors.goldLight : AppColors.primary);
    final warnaLatar = iconBackground ??
        (onDark
            ? Colors.white.withValues(alpha: 0.12)
            : warnaIkon.withValues(alpha: 0.10));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: warnaLatar,
            gradient: iconBackground == null
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      warnaIkon.withValues(alpha: onDark ? 0.22 : 0.12),
                      warnaIkon.withValues(alpha: onDark ? 0.06 : 0.03),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: onDark
                  ? Colors.white.withValues(alpha: 0.16)
                  : warnaIkon.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: warnaIkon.withValues(alpha: onDark ? 0.10 : 0.035),
                blurRadius: onDark ? 10 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: warnaIkon, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: onDark ? Colors.white : scheme.onSurface,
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
                    height: 1.3,
                    color: onDark
                        ? Colors.white.withValues(alpha: 0.68)
                        : mutedTextColor(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}
