import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/settings_provider.dart';
import '../../app/theme.dart';

/// Header gradien yang warnanya mengikuti tema header
/// yang dipilih di Pengaturan (Tema Aplikasi).
class AppGradientHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppGradientHeader({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider();
    return ValueListenableBuilder<String>(
      valueListenable: settings.headerTheme,
      builder: (context, _, __) => Container(
        padding: padding ??
            EdgeInsets.only(
              top: MediaQuery.of(context).padding.top,
              left: 20,
              right: 20,
              bottom: 20,
            ),
        decoration: BoxDecoration(gradient: settings.headerGradient),
        child: child,
      ),
    );
  }
}

/// Header seragam untuk halaman-halaman fitur.
///
/// Versi terbaru memakai permukaan terang (putih di tema terang, permukaan
/// gelap di tema gelap) dengan aksen hijau dan emas, mengikuti bahasa desain
/// kartu di Beranda. Header hijau tetap dipakai khusus di Beranda dan
/// Al-Qur'an sebagai identitas utama aplikasi.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    this.title,
    this.eyebrow,
    this.subtitle,
    this.icon,
    this.iconAsset,
    this.actions = const [],
    this.showBack = true,
    this.onBack,
    this.bottom,
    this.titleArea,
    this.bottomPadding = 20,
  });

  /// Judul besar, mis. "Al-Qur'an". Boleh dikosongkan bila [titleArea] dipakai.
  final String? title;

  /// Teks kecil di atas judul, mis. "Daftar Surah & Juz".
  final String? eyebrow;

  /// Baris keterangan di bawah judul. Bisa berupa widget agar halaman
  /// bisa menaruhnya aksi interaktif (mis. pemilih lokasi di Jadwal Shalat).
  final Widget? subtitle;

  /// Ikon di dalam kotak aksen di sebelah kiri judul.
  final IconData? icon;

  /// Aset ikon berwarna pengganti [icon], kalau tersedia.
  final String? iconAsset;

  /// Tombol di kanan, mis. pencarian atau pengingat.
  final List<Widget> actions;

  /// Tampilkan tombol kembali. Halaman tab utama featured ['false'].
  final bool showBack;

  final VoidCallback? onBack;

  /// Baris di bawah header, biasanya [TabBar].
  final Widget? bottom;

  /// Mengganti seluruh blok judul (eyebrow + judul + keterangan). Dipakai
  /// halaman yang isi utamanya berupa kendali, bukan teks.
  final Widget? titleArea;

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider();
    return ValueListenableBuilder<String>(
      valueListenable: settings.headerTheme,
      builder: (context, _, __) {
        final scheme = Theme.of(context).colorScheme;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primary = settings.headerPrimary;
        final surface = isDark ? AppColors.darkSurface : scheme.surface;
        final titleColor = isDark ? AppColors.textLight : AppColors.textDark;
        final muted = isDark
            ? Colors.white.withValues(alpha: 0.64)
            : mutedTextColor(context);
        final actionColor = isDark ? Colors.white : primary;
        final buttonBackground = isDark
            ? Colors.white.withValues(alpha: 0.08)
            : primary.withValues(alpha: 0.08);
        // Label tab mengikuti font tema. Tanpa ini, TabBar memakai TextStyle
        // mandiri yang kehilangan fontFamily tema dan jatuh ke font sistem.
        final tabLabelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            );
        final tabUnselectedLabelStyle =
            Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top,
              left: AppSpacing.lg,
              right: AppSpacing.md,
              bottom: bottomPadding,
            ),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.xl),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                tabBarTheme: TabBarThemeData(
                  labelColor: isDark ? Colors.white : primary,
                  unselectedLabelColor: muted,
                  indicatorColor: AppColors.secondary,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: tabLabelStyle,
                  unselectedLabelStyle: tabUnselectedLabelStyle,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (showBack) ...[
                        _headerButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Kembali',
                          onPressed: onBack ??
                              (context.canPop() ? () => context.pop() : null),
                          background: buttonBackground,
                          foreground: actionColor,
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (icon != null) ...[
                        _iconBadge(icon!, primary, isDark, iconAsset),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: titleArea ??
                            _defaultTitle(context, titleColor, muted),
                      ),
                      if (actions.isNotEmpty)
                        IconTheme.merge(
                          data: IconThemeData(color: actionColor),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: actions,
                          ),
                        ),
                    ],
                  ),
                  if (bottom != null) ...[
                    const SizedBox(height: 14),
                    bottom!,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Blok judul bawaan: eyebrow + judul + keterangan.
  Widget _defaultTitle(
    BuildContext context,
    Color titleColor,
    Color muted,
  ) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (eyebrow != null)
            Text(
              eyebrow!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.3,
                color: muted,
              ),
            ),
          if (title != null)
            Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: titleColor,
              ),
            ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            DefaultTextStyle(
              style: DefaultTextStyle.of(context).style.copyWith(
                    fontSize: 13,
                    color: muted,
                  ),
              child: subtitle!,
            ),
          ],
        ],
      );

  /// Kotak ikon dengan aksen hijau, sejalan dengan kartu di Beranda.
  Widget _iconBadge(
    IconData icon,
    Color primary,
    bool isDark, [
    String? asset,
  ]) =>
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              primary.withValues(alpha: isDark ? 0.30 : 0.16),
              primary.withValues(alpha: isDark ? 0.12 : 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: primary.withValues(alpha: isDark ? 0.34 : 0.18),
            width: 1,
          ),
        ),
        child: appFeatureIcon(
          icon,
          color: isDark ? AppColors.goldLight : primary,
          size: 44,
          asset: asset,
        ),
      );

  /// Tombol bulat dengan latar aksen lembut, konsisten untuk kembali maupun
  /// aksi lain di header terang.
  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color background,
    required Color foreground,
  }) =>
      Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: appIcon(icon, size: 20, color: foreground),
          visualDensity: VisualDensity.compact,
        ),
      );
}
