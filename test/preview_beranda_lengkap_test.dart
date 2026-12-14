import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/core/settings_provider.dart';
import 'package:quranku/features/home/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman Beranda utuh, terang dan gelap.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory('test/.tmp_beranda')..createSync(recursive: true);
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method.startsWith('get')) return dir.path;
      return null;
    });
  });

  Future<void> muatFontAsli() async {
    const folder = 'test/golden/fonts';
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      'MaterialIcons': 'materialicons-regular.otf',
    };
    for (final entry in pasangan.entries) {
      final file = File('$folder/${entry.value}');
      if (!file.existsSync()) return;
      final bytes = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  }

  Future<void> potret(
    WidgetTester tester, {
    required Brightness brightness,
    required String golden,
  }) async {
    await muatFontAsli();
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => HomePage(
            tampilIklan: false,
            waktuPratinjau: DateTime(2026, 11, 27),
          ),
        ),
        GoRoute(
            path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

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

    final context = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      for (final asset in [
        AppIconAssets.quran,
        AppIconAssets.jadwalShalat,
        AppIconAssets.doa,
        AppIconAssets.tasbih,
        AppIconAssets.calendar,
        AppIconAssets.arahKiblat,
        AppIconAssets.panduanShalat,
        AppIconAssets.semua,
      ]) {
        await precacheImage(AssetImage(asset), context);
      }
    });
    await tester.pump();

    await expectLater(
      find.byType(HomePage),
      matchesGoldenFile(golden),
    );
  }

  testWidgets('Beranda lengkap - terang', (tester) async {
    await potret(
      tester,
      brightness: Brightness.light,
      golden: 'golden/beranda_lengkap.png',
    );
  });

  testWidgets('Beranda lengkap - gelap', (tester) async {
    await potret(
      tester,
      brightness: Brightness.dark,
      golden: 'golden/beranda_lengkap_gelap.png',
    );
  });

  testWidgets('Beranda dalam bahasa Inggris', (tester) async {
    SettingsProvider().bahasa.value = 'en';
    addTearDown(() => SettingsProvider().bahasa.value = 'id');
    await potret(
      tester,
      brightness: Brightness.light,
      golden: 'golden/beranda_inggris.png',
    );
  });
}
