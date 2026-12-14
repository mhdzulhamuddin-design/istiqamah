import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/quran_data.dart';
import 'package:quranku/core/quran_repository.dart';
import 'package:quranku/features/quran/reader_page.dart';
import 'package:quranku/features/quran/surah_list_page.dart';
import 'package:quranku/features/quran/widgets/verse_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/preload_gambar.dart';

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
        continue;
      }
      final bytes = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  }

  final folder = Directory('test/.sementara_quran');

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    if (!folder.existsSync()) folder.createSync(recursive: true);

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            channel, (call) async => folder.absolute.path);

    await muatFontAsli();
    await QuranRepository.init();
  });

  tearDownAll(() {
    if (!folder.existsSync()) return;
    // Windows mempertahankan handle berkas DB sedikit lebih lama. Gagal hapus
    // tidak boleh menggagalkan seluruh suite; folder dipakai ulang di setUpAll.
    try {
      folder.deleteSync(recursive: true);
    } on FileSystemException {
      // ignore
    }
  });

  testWidgets('pratinjau daftar surah', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await muatIkonNavigasi(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          home: const SurahListPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ignore: avoid_print
    print('EXCEPTION LIST: ${tester.takeException()}');

    await expectLater(
      find.byType(SurahListPage),
      matchesGoldenFile('golden/quran_surah_list.png'),
    );
  });

  testWidgets('daftar surah menampilkan seluruh 114 surah', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          home: const SurahListPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Lihat Semua'), findsNothing);
    expect(find.text('114 surah • urut mushaf'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('An-Nas'),
      600,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 200,
    );
    expect(find.text('An-Nas'), findsOneWidget);
  });

  testWidgets('pratinjau pembaca surah', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          home: const ReaderPage(surahId: 1),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ignore: avoid_print
    print('EXCEPTION READER: ${tester.takeException()}');

    await expectLater(
      find.byType(ReaderPage),
      matchesGoldenFile('golden/quran_reader.png'),
    );
  });

  testWidgets('pratinjau kartu ayat', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 1600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final verse = QuranData.verses[1]!.first;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: VerseCard(
              verse: verse,
              highlighted: true,
              active: true,
              sounding: true,
              bookmarked: true,
              arabicSize: 24,
              translationSize: 16,
              showTranslation: true,
              showTransliteration: true,
              onBookmark: () {},
              onPlay: () {},
              onCopy: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(VerseCard),
      matchesGoldenFile('golden/quran_verse_card.png'),
    );
  });

  testWidgets('pratinjau daftar surah (gelap)', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await muatIkonNavigasi(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          darkTheme: buildDarkTheme(AppColors.primary),
          themeMode: ThemeMode.dark,
          home: const SurahListPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ignore: avoid_print
    print('EXCEPTION LIST DARK: ${tester.takeException()}');

    await expectLater(
      find.byType(SurahListPage),
      matchesGoldenFile('golden/quran_surah_list_dark.png'),
    );
  });

  testWidgets('pratinjau pembaca surah (gelap)', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          darkTheme: buildDarkTheme(AppColors.primary),
          themeMode: ThemeMode.dark,
          home: const ReaderPage(surahId: 1),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ignore: avoid_print
    print('EXCEPTION READER DARK: ${tester.takeException()}');

    await expectLater(
      find.byType(ReaderPage),
      matchesGoldenFile('golden/quran_reader_dark.png'),
    );
  });

  testWidgets('pratinjau kartu ayat (gelap)', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 1600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final verse = QuranData.verses[1]!.first;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        darkTheme: buildDarkTheme(AppColors.primary),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: VerseCard(
              verse: verse,
              highlighted: true,
              active: true,
              sounding: true,
              bookmarked: true,
              arabicSize: 24,
              translationSize: 16,
              showTranslation: true,
              showTransliteration: true,
              onBookmark: () {},
              onPlay: () {},
              onCopy: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(VerseCard),
      matchesGoldenFile('golden/quran_verse_card_dark.png'),
    );
  });
}
