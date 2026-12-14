import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/core/quran_data.dart';
import 'package:quranku/features/search/search_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman Pencarian setelah disamakan dengan bahasa desain
/// Beranda/Al-Qur'an. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_pencarian_test.dart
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

  /// Mengisi [QuranData.verses] dari berkas JSON tanpa rootBundle, supaya
  /// daftar surah populer bisa dirender di lingkungan `flutter test`.
  void isiQuranData() {
    if (QuranData.loaded) return;

    Map<String, dynamic> baca(String path) =>
        json.decode(File(path).readAsStringSync()) as Map<String, dynamic>;

    final arab = baca('assets/data/quran_arab.json');
    final terjemahan = baca('assets/data/quran_indonesia.json');
    final chapters = json.decode(
      File('assets/data/chapters_indonesia.json').readAsStringSync(),
    ) as List<dynamic>;
    QuranData.surahs = chapters
        .map((c) => SurahInfo.fromJson(c as Map<String, dynamic>))
        .toList();

    for (final entry in arab.entries) {
      final surah = int.parse(entry.key);
      final listArab = entry.value as List<dynamic>;
      final listId =
          (terjemahan[entry.key] as List<dynamic>?) ?? const <dynamic>[];
      QuranData.verses[surah] = [];
      for (var i = 0; i < listArab.length; i++) {
        final a = listArab[i] as Map<String, dynamic>;
        final t =
            i < listId.length ? listId[i] as Map<String, dynamic> : const {};
        QuranData.verses[surah]!.add(VerseInfo(
          number: (a['verse'] as int?) ?? (i + 1),
          arabic: (a['text'] as String?) ?? '',
          translation: (t['text'] as String?) ?? '',
          transliteration: '',
        ));
      }
    }
    QuranData.loaded = true;
  }

  Future<void> potret(
    WidgetTester tester, {
    required Brightness brightness,
  }) async {
    isiQuranData();
    await muatFontAsli();
    SharedPreferences.setMockInitialValues(<String, Object>{});

    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/pencarian',
      routes: [
        GoRoute(
          path: '/pencarian',
          builder: (_, __) => const SearchPage(),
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
      for (final path in [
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
        AppIconAssets.murottalPlay,
        AppIconAssets.murottalDownload,
        AppIconAssets.murottalSettings,
      ]) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets('pratinjau halaman Pencarian', (tester) async {
    await potret(tester, brightness: Brightness.light);
    await expectLater(
      find.byType(SearchPage),
      matchesGoldenFile('golden/pencarian.png'),
    );
  });

  testWidgets('pratinjau halaman Pencarian mode gelap', (tester) async {
    await potret(tester, brightness: Brightness.dark);
    await expectLater(
      find.byType(SearchPage),
      matchesGoldenFile('golden/pencarian_gelap.png'),
    );
  });
}
