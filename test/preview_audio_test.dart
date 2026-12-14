import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/audio/presentation/audio_downloads_page.dart';
import 'package:quranku/features/audio/presentation/audio_player_page.dart';
import 'package:quranku/features/audio/presentation/audio_settings_page.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePathProvider extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      Directory.systemTemp.path;
}

/// Pratinjau halaman audio setelah disamakan dengan bahasa desain
/// Beranda/Al-Qur'an. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_audio_test.dart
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
    required Widget halaman,
    required String path,
    required Brightness brightness,
    required double tinggiPx,
  }) async {
    await muatFontAsli();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    PathProviderPlatform.instance = _FakePathProvider();

    tester.view
      ..physicalSize = Size(1080, tinggiPx)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: path,
      routes: [
        GoRoute(path: path, builder: (_, __) => halaman),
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
    // Halaman audio menyelesaikan pemuatan lewat platform/preferensi async.
    // `runAsync` memberi kesempatan future nyata selesai sebelum frame
    // berikutnya, lalu pump menampilkan hasilnya.
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('pratinjau Pengaturan Murottal', (tester) async {
    await potret(
      tester,
      halaman: const AudioSettingsPage(),
      path: '/audio-settings',
      brightness: Brightness.light,
      tinggiPx: 4200,
    );
    await expectLater(
      find.byType(AudioSettingsPage),
      matchesGoldenFile('golden/audio_pengaturan.png'),
    );
  });

  testWidgets('pratinjau Pengaturan Murottal mode gelap', (tester) async {
    await potret(
      tester,
      halaman: const AudioSettingsPage(),
      path: '/audio-settings',
      brightness: Brightness.dark,
      tinggiPx: 4200,
    );
    await expectLater(
      find.byType(AudioSettingsPage),
      matchesGoldenFile('golden/audio_pengaturan_gelap.png'),
    );
  });

  testWidgets('pratinjau Kelola Unduhan kosong', (tester) async {
    await potret(
      tester,
      halaman: const AudioDownloadsPage(),
      path: '/audio-downloads',
      brightness: Brightness.light,
      tinggiPx: 2340,
    );
    await expectLater(
      find.byType(AudioDownloadsPage),
      matchesGoldenFile('golden/audio_unduhan_kosong.png'),
    );
  });

  testWidgets('pratinjau Pemutar Murottal', (tester) async {
    await potret(
      tester,
      halaman: const AudioPlayerPage(),
      path: '/audio-player',
      brightness: Brightness.light,
      tinggiPx: 3600,
    );
    await expectLater(
      find.byType(AudioPlayerPage),
      matchesGoldenFile('golden/audio_pemutar.png'),
    );
  });

  testWidgets('pratinjau Kelola Unduhan kosong mode gelap', (tester) async {
    await potret(
      tester,
      halaman: const AudioDownloadsPage(),
      path: '/audio-downloads',
      brightness: Brightness.dark,
      tinggiPx: 2340,
    );
    await expectLater(
      find.byType(AudioDownloadsPage),
      matchesGoldenFile('golden/audio_unduhan_kosong_gelap.png'),
    );
  });
}
