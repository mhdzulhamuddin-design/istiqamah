import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/video/kajian_page.dart';
import 'package:quranku/features/video/video_kajian_section.dart';

/// Membuat berkas pratinjau halaman Kajian di test/golden/kajian.png.
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_kajian_test.dart
void main() {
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

  testWidgets('pratinjau halaman Kajian', (tester) async {
    await muatFontAsli();

    // Thumbnail jaringan sengaja dianggap gagal supaya pratinjau memakai
    // fallback gradien yang stabil, tidak bergantung pada koneksi.
    for (final video in daftarKajianVideo) {
      KajianVideo.tandaiGagal(video.thumbnail);
    }

    final router = GoRouter(
      initialLocation: '/kajian',
      routes: [
        GoRoute(
          path: '/kajian',
          builder: (_, __) => const KajianPage(muatTerbaru: false),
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
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(KajianPage),
      matchesGoldenFile('golden/kajian.png'),
    );
  });
}
