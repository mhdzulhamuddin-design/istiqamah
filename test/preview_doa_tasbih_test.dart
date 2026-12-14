import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/features/doa/doa_page.dart';
import 'package:quranku/features/tasbih/tasbih_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman Doa dan Tasbih setelah disamakan dengan bahasa desain
/// Beranda/Al-Qur'an. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_doa_tasbih_test.dart
void main() {
  Future<void> muatFontAsli() async {
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      'MaterialIcons': 'materialicons-regular.otf',
      'Noto Naskh Arabic': 'NotoNaskhArabic-preview.ttf',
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
    required Widget halaman,
    required Brightness brightness,
  }) async {
    await muatFontAsli();
    SharedPreferences.setMockInitialValues(<String, Object>{});

    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/pratinjau',
      routes: [
        GoRoute(
          path: '/pratinjau',
          builder: (_, __) => halaman,
        ),
        GoRoute(
          path: '/:halaman',
          builder: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: brightness == Brightness.dark
            ? buildDarkTheme(AppColors.primary)
            : buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      await precacheImage(AssetImage(AppIconAssets.doa), context);
      await precacheImage(AssetImage(AppIconAssets.tasbih), context);
    });
    await tester.pumpAndSettle();
  }

  testWidgets('pratinjau halaman Doa', (tester) async {
    await potret(
      tester,
      halaman: const DoaPage(),
      brightness: Brightness.light,
    );
    await expectLater(
      find.byType(DoaPage),
      matchesGoldenFile('golden/doa_daftar.png'),
    );
  });

  testWidgets('pratinjau halaman Doa mode gelap', (tester) async {
    await potret(
      tester,
      halaman: const DoaPage(),
      brightness: Brightness.dark,
    );
    await expectLater(
      find.byType(DoaPage),
      matchesGoldenFile('golden/doa_daftar_gelap.png'),
    );
  });

  testWidgets('pratinjau halaman Tasbih', (tester) async {
    await potret(
      tester,
      halaman: const TasbihPage(),
      brightness: Brightness.light,
    );
    await expectLater(
      find.byType(TasbihPage),
      matchesGoldenFile('golden/tasbih.png'),
    );
  });

  testWidgets('pratinjau halaman Tasbih mode gelap', (tester) async {
    await potret(
      tester,
      halaman: const TasbihPage(),
      brightness: Brightness.dark,
    );
    await expectLater(
      find.byType(TasbihPage),
      matchesGoldenFile('golden/tasbih_gelap.png'),
    );
  });
}
