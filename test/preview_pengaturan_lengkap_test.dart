import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/preload_gambar.dart';

/// Pratinjau utuh halaman Pengaturan dalam satu gambar, dari header hijau
/// sampai kartu penutup.
///
/// Dua golden lain memotret bagian atas (`pengaturan_tampilan.png`) dan bawah
/// (`pengaturan_bawah.png`) secara terpisah. File ini melengkapinya dengan
/// gambar tunggal yang mudah dilihat sekilas untuk menilai ritme seluruh
/// halaman: jarak antar kartu, konsistensi ikon, dan posisi tombol Keluar.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_pengaturan_lengkap_test.dart
void main() {
  Future<void> muatFontAsli() async {
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      'MaterialIcons': 'materialicons-regular.otf',
    };
    for (final entry in pasangan.entries) {
      final file = File('test/golden/fonts/${entry.value}');
      if (!file.existsSync()) {
        // ignore: avoid_print
        print('Lewati muat font: ${file.path} tidak ada.');
        return;
      }
      final bytes = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  }

  Future<void> potret(
    WidgetTester tester, {
    required Brightness brightness,
    required String namaGolden,
  }) async {
    await muatFontAsli();
    SharedPreferences.setMockInitialValues(<String, Object>{});

    // Tinggi ini membuat seluruh isi halaman muat tanpa scroll, dengan sisa
    // bawah yang pas untuk bottom navigation (tidak ada ruang kosong besar).
    await tester.binding.setSurfaceSize(const Size(384, 2820));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsPage(),
        ),
        GoRoute(path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    await muatIkonNavigasi(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? buildDarkTheme(AppColors.primary)
              : buildLightTheme(AppColors.primary),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SettingsPage),
      matchesGoldenFile('golden/$namaGolden.png'),
    );
  }

  testWidgets('pengaturan lengkap, mode terang', (tester) async {
    await potret(
      tester,
      brightness: Brightness.light,
      namaGolden: 'pengaturan_lengkap',
    );
  });

  testWidgets('pengaturan lengkap, mode gelap', (tester) async {
    await potret(
      tester,
      brightness: Brightness.dark,
      namaGolden: 'pengaturan_lengkap_gelap',
    );
  });
}
