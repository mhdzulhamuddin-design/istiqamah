import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/video/kajian_feed_service.dart';
import 'package:quranku/features/video/kajian_page.dart';
import 'package:quranku/features/video/video_kajian_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman Kajian dengan bagian "Terbaru dari YouTube" terisi.
/// Data contoh disuntik lewat cache SharedPreferences supaya tidak bergantung
/// pada jaringan. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_kajian_terbaru_test.dart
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

  testWidgets('pratinjau kajian dengan video terbaru', (tester) async {
    await muatFontAsli();

    final sekarang = DateTime.now();
    final contoh = [
      {
        'id': 'contoh1',
        'title': 'Adab Berdoa dalam Islam',
        'channel': 'Hanan Attaki',
        'category': 'Hanan Attaki',
        'published':
            sekarang.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
      },
      {
        'id': 'contoh2',
        'title': 'Tafsir Al-Baqarah: Sesi 12',
        'channel': 'Ustadz Abdul Somad Official',
        'category': 'UAS',
        'published':
            sekarang.subtract(const Duration(hours: 3)).millisecondsSinceEpoch,
      },
      {
        'id': 'contoh3',
        'title': 'Sirah Nabi: Hijrah ke Madinah',
        'channel': 'Khalid Basalamah Official',
        'category': 'Khalid Basalamah',
        'published':
            sekarang.subtract(const Duration(hours: 6)).millisecondsSinceEpoch,
      },
      {
        'id': 'contoh4',
        'title': 'Fikih Puasa: Hal yang Membatalkan',
        'channel': 'Yufid.TV',
        'category': 'Fikih',
        'published':
            sekarang.subtract(const Duration(hours: 9)).millisecondsSinceEpoch,
      },
    ];

    SharedPreferences.setMockInitialValues({
      KajianFeedService.kunciCache: jsonEncode(contoh),
      KajianFeedService.kunciWaktu: sekarang.millisecondsSinceEpoch,
    });

    // Semua thumbnail memakai fallback gradien agar pratinjau stabil.
    for (final video in daftarKajianVideo) {
      KajianVideo.tandaiGagal(video.thumbnail);
    }
    for (final item in contoh) {
      KajianVideo.tandaiGagal(
        'https://i.ytimg.com/vi/${item['id']}/hqdefault.jpg',
      );
    }

    final router = GoRouter(
      initialLocation: '/kajian',
      routes: [
        GoRoute(
          path: '/kajian',
          builder: (_, __) => const KajianPage(),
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
      matchesGoldenFile('golden/kajian_terbaru.png'),
    );
  });
}
