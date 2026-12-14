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

/// Pratinjau bagian bawah halaman Pengaturan: target, unduhan, bantuan, dan
/// kartu penutup bermerek.
///
/// Golden `pengaturan_tampilan.png` hanya memotret 534px pertama, jadi kartu
/// penutup yang baru ditambahkan tidak pernah terlihat di artefak mana pun.
/// File ini menggulir ke bawah dan memotret bagian itu, terang dan gelap.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_pengaturan_bawah_test.dart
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

    tester.view
      ..physicalSize = const Size(1080, 1440)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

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

    // Gulir sampai kartu penutup terlihat.
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }

    await expectLater(
      find.byType(SettingsPage),
      matchesGoldenFile('golden/$namaGolden.png'),
    );
  }

  testWidgets('pengaturan bagian bawah, mode terang', (tester) async {
    await potret(
      tester,
      brightness: Brightness.light,
      namaGolden: 'pengaturan_bawah',
    );
  });

  testWidgets('pengaturan bagian bawah, mode gelap', (tester) async {
    await potret(
      tester,
      brightness: Brightness.dark,
      namaGolden: 'pengaturan_bawah_gelap',
    );
  });
}
