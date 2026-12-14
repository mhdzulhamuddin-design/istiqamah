import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/features/home/all_features_page.dart';
import 'package:quranku/features/support/support_pages.dart';
import 'package:quranku/features/video/kajian_page.dart';
import 'package:quranku/features/video/video_kajian_section.dart';

/// Pratinjau tema gelap untuk halaman yang sebelumnya hanya punya versi terang.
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

  Future<void> potret(
    WidgetTester tester, {
    required String path,
    required Widget Function() halaman,
    required String golden,
    bool precacheIkon = false,
    bool gelap = true,
  }) async {
    await muatFontAsli();
    final router = GoRouter(
      initialLocation: path,
      routes: [
        GoRoute(path: path, builder: (_, __) => halaman()),
        GoRoute(path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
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
        theme: gelap
            ? buildDarkTheme(AppColors.primary)
            : buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    if (precacheIkon) {
      final context = tester.element(find.byType(MaterialApp));
      await tester.runAsync(() async {
        for (final asset in [
          AppIconAssets.quran,
          AppIconAssets.jadwalShalat,
          AppIconAssets.doa,
          AppIconAssets.tasbih,
          AppIconAssets.arahKiblat,
          AppIconAssets.calendar,
          AppIconAssets.panduanShalat,
          AppIconAssets.semua,
          AppIconAssets.bookmark,
          AppIconAssets.istiqamah,
          AppIconAssets.pengingatSholat,
          AppIconAssets.riwayatSholat,
          AppIconAssets.statistikSholat,
          AppIconAssets.ubahLokasi,
          AppIconAssets.kajian,
          AppIconAssets.riwayatBacaan,
          AppIconAssets.alarmAdzan,
          AppIconAssets.kabarIslam,
          AppIconAssets.posisiBerdiri,
          AppIconAssets.posisiRuku,
          AppIconAssets.posisiSujud,
          AppIconAssets.posisiDuduk,
          AppIconAssets.murottalPlay,
          AppIconAssets.murottalDownload,
          AppIconAssets.murottalSettings,
        ]) {
          await precacheImage(AssetImage(asset), context);
        }
      });
      await tester.pump();
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(golden),
    );
  }

  testWidgets('Kajian mode gelap', (tester) async {
    for (final video in daftarKajianVideo) {
      KajianVideo.tandaiGagal(video.thumbnail);
    }
    await potret(
      tester,
      path: '/kajian',
      halaman: () => const KajianPage(muatTerbaru: false),
      golden: 'golden/kajian_gelap.png',
    );
  });

  testWidgets('Semua Fitur mode gelap', (tester) async {
    await potret(
      tester,
      path: '/all-features',
      halaman: () => const AllFeaturesPage(),
      golden: 'golden/semu_fitur_gelap.png',
      precacheIkon: true,
    );
  });

  testWidgets('Tentang Aplikasi mode gelap', (tester) async {
    await potret(
      tester,
      path: '/about',
      halaman: () => const AboutPage(),
      golden: 'golden/tentang_gelap.png',
    );
  });

  testWidgets('Tentang Aplikasi mode terang', (tester) async {
    await potret(
      tester,
      path: '/about',
      halaman: () => const AboutPage(),
      golden: 'golden/tentang.png',
      gelap: false,
    );
  });
}
