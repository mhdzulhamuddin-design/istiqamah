import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/settings_provider.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider();
    final teks = AppStrings(settings.bahasa.value);

    return ValueListenableBuilder<String>(
      valueListenable: settings.headerTheme,
      builder: (context, _, __) => ValueListenableBuilder<bool>(
        valueListenable: settings.darkMode,
        builder: (context, _, __) {
          final scheme = Theme.of(context).colorScheme;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final primary = settings.headerPrimary;
          // Navigasi terang mengikuti referensi, tetapi tetap gelap saat
          // pengguna memilih tema gelap agar tidak menyilaukan.
          final surface = isDark ? AppColors.darkSurface : scheme.surface;
          final muted = isDark
              ? Colors.white.withValues(alpha: 0.60)
              : scheme.onSurfaceVariant.withValues(alpha: 0.72);
          final indicator = primary.withValues(alpha: isDark ? 0.22 : 0.12);

          /// Ikon aset tidak ikut terwarnai oleh [IconTheme] milik
          /// `NavigationBar`, jadi warnanya ditentukan di sini. `srcIn`
          /// memakai bentuk asetnya saja dan mengganti seluruh warnanya dengan
          /// warna hijau (aktif) atau abu (nonaktif).
          Widget ikonAset(String nama, Color warna) => Image.asset(
                'assets/icons/$nama',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
                color: warna,
                colorBlendMode: BlendMode.srcIn,
                filterQuality: FilterQuality.high,
              );

          return SafeArea(
            top: false,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: surface,
                indicatorColor: indicator,
                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                height: 68,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
                  (states) {
                    final selected = states.contains(WidgetState.selected);
                    return TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? primary : muted,
                    );
                  },
                ),
                iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
                  (states) {
                    final selected = states.contains(WidgetState.selected);
                    return IconThemeData(
                      size: selected ? 25 : 23,
                      color: selected ? primary : muted,
                    );
                  },
                ),
              ),
              child: NavigationBar(
                selectedIndex: currentIndex,
                onDestinationSelected: (i) {
                  switch (i) {
                    case 0:
                      context.go('/');
                      break;
                    case 1:
                      context.go('/quran');
                      break;
                    case 2:
                      context.go('/prayer-times');
                      break;
                    case 3:
                      context.go('/settings');
                      break;
                  }
                },
                backgroundColor: surface,
                indicatorColor: indicator,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                height: 68,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  NavigationDestination(
                    icon: ikonAset('home.png', muted),
                    selectedIcon: ikonAset('home.png', primary),
                    label: teks.beranda,
                  ),
                  NavigationDestination(
                    icon: ikonAset('quran.png', muted),
                    selectedIcon: ikonAset('quran.png', primary),
                    label: teks.quran,
                  ),
                  // Masjid dari aset lokal, bukan `Icons.mosque`: bentuknya
                  // sama dengan ornamen di header, jadi navigasi dan identitas
                  // aplikasi memakai satu bahasa visual yang sama.
                  NavigationDestination(
                    icon: ikonAset('minaret.png', muted),
                    selectedIcon: ikonAset('minaret.png', primary),
                    label: teks.jadwalShalat,
                  ),
                  // Tab akun/pengaturan memakai ikon orang supaya langsung
                  // terbaca sebagai identitas pengguna, bukan sekadar menu.
                  NavigationDestination(
                    icon: ikonAset('user.png', muted),
                    selectedIcon: ikonAset('user.png', primary),
                    label: teks.lainnya,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
