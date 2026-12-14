import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Permukaan kartu modern yang dipakai di beranda.
///
/// Satu sumber untuk radius, gradien, garis tepi, dan bayangan supaya seluruh
/// kartu beranda terasa satu keluarga dengan slider: sudut membulat besar,
/// gradien emerald tipis, garis tepi halus, dan bayangan berlapis.
class ModernCard extends StatelessWidget {
  const ModernCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.dark = false,
    this.onTap,
    this.radius = AppRadius.xl,
    this.margin = EdgeInsets.zero,
    this.background,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// True untuk kartu gelap bergradien emerald, dipakai pada kartu yang
  /// kontennya berupa sorotan (mis. hero dan ayat hari ini).
  final bool dark;

  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry margin;

  /// Lapisan dekoratif opsional di belakang konten, mis. ornamen masjid.
  final Widget? background;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.primary;
    final border = BorderRadius.circular(radius);

    final gradien = dark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              primary,
              Color.alphaBlend(
                Colors.black.withValues(alpha: 0.16),
                primary,
              ),
            ],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              isDarkMode ? scheme.surface : Colors.white,
              Color.alphaBlend(
                primary.withValues(alpha: isDarkMode ? 0.08 : 0.018),
                isDarkMode ? scheme.surface : Colors.white,
              ),
            ],
          );

    final isi = Stack(
      children: <Widget>[
        if (background != null)
          Positioned.fill(child: IgnorePointer(child: background)),
        if (dark)
          Positioned(
            right: -42,
            top: -56,
            child: _glow(
              168,
              AppColors.gold.withValues(alpha: 0.20),
            ),
          ),
        if (dark)
          Positioned(
            left: -70,
            bottom: -90,
            child: _glow(
              190,
              Colors.white.withValues(alpha: 0.07),
            ),
          ),
        if (!dark)
          Positioned(
            top: 0,
            left: 24,
            right: 24,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Colors.transparent,
                    Colors.white.withValues(
                      alpha: isDarkMode ? 0.10 : 0.92,
                    ),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        Padding(padding: padding, child: child),
      ],
    );

    final konten = Ink(
      decoration: BoxDecoration(
        gradient: gradien,
        borderRadius: border,
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.15)
              : scheme.outlineVariant.withValues(
                  alpha: isDarkMode ? 0.55 : 0.60,
                ),
        ),
      ),
      child: onTap == null
          ? isi
          : InkWell(
              onTap: onTap,
              borderRadius: border,
              splashColor:
                  (dark ? Colors.white : primary).withValues(alpha: 0.08),
              highlightColor:
                  (dark ? Colors.white : primary).withValues(alpha: 0.04),
              child: isi,
            ),
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: border,
        boxShadow: AppShadow.modern(primary, dark: dark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: border,
        clipBehavior: Clip.antiAlias,
        child: konten,
      ),
    );
  }

  static Widget _glow(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      );
}

/// Bilah progres bergradien emerald-ke-emas, senada dengan aksen slider.
class ModernProgressBar extends StatelessWidget {
  const ModernProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.onDark = false,
  });

  final double value;
  final double height;

  /// True kalau bilah berada di atas kartu gelap.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final fraction = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColoredBox(
              color: onDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : primary.withValues(alpha: 0.11),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: onDark
                          ? <Color>[AppColors.goldLight, AppColors.gold]
                          : <Color>[primary, AppColors.gold],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol pil serbaguna untuk kartu beranda.
///
/// Bentuknya mengikuti tombol pada slider: pil kaca di atas kartu gelap, dan
/// pil emerald lembut/penuh di atas kartu terang.
class ModernPillButton extends StatelessWidget {
  const ModernPillButton({
    super.key,
    required this.label,
    this.icon = Icons.arrow_forward_rounded,
    this.onTap,
    this.onDark = false,
    this.expanded = false,
    this.filled = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool onDark;
  final bool expanded;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final warnaTeks = onDark || filled ? Colors.white : primary;
    final warnaIkon = onDark || filled ? AppColors.goldLight : warnaTeks;

    final kotak = Container(
      width: expanded ? double.infinity : null,
      padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.14)
            : filled
                ? null
                : primary.withValues(alpha: 0.09),
        gradient: !onDark && filled
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[primary, AppColors.primaryDark],
              )
            : null,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.24)
              : primary.withValues(alpha: filled ? 0.0 : 0.16),
        ),
        boxShadow: filled && !onDark
            ? <BoxShadow>[
                BoxShadow(
                  color: primary.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment:
            expanded ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: warnaTeks,
              fontSize: 12,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
          if (icon != null) ...<Widget>[
            const SizedBox(width: 6),
            Icon(icon, size: 15, color: warnaIkon),
          ],
        ],
      ),
    );

    if (onTap == null) return kotak;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: kotak,
      ),
    );
  }
}
