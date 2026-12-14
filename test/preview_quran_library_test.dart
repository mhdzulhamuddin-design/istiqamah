import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/auth/auth_providers.dart';
import 'package:quranku/core/quran_repository.dart';
import 'package:quranku/features/bookmark/bookmark_page.dart';
import 'package:quranku/features/quran/data/bookmark_service.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';
import 'package:quranku/features/quran/presentation/reading_history_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman pendukung Al-Qur'an yang membaca database lokal.
///
/// Dipisah dari `preview_quran_test.dart` karena provider pembaca menutup
/// database bersama saat widget tree dibuang. Bila test database berjalan
/// setelah test pembaca, koneksi yang sudah tertutup membuat query menggantung.
/// File terpisah mendapat proses dan folder sementara sendiri.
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

  final folder = Directory('test/.sementara_quran_library');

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

  tearDownAll(() async {
    await ReadingLocalDatasource.instance.close();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  testWidgets('pratinjau daftar bookmark', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await BookmarkService.instance.gantiSemuaDariKunci([
        '1:1',
        '2:255',
        '18:10',
      ]);
    });

    // AppPageHeader memakai context.canPop() dari GoRouter, jadi pratinjau
    // ini perlu router sungguhan alih-alih MaterialApp(home: ...).
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const BookmarkPage()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream<User?>.value(null)),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // ignore: avoid_print
    print('EXCEPTION BOOKMARK: ${tester.takeException()}');

    await expectLater(
      find.byType(BookmarkPage),
      matchesGoldenFile('golden/quran_bookmark_list.png'),
    );
  });

  testWidgets('pratinjau riwayat bacaan', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Waktu baca dibuat tetap supaya label jam di golden tidak berubah
    // setiap kali test dijalankan, sementara tanggalnya tetap hari ini.
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final ds = ReadingLocalDatasource.instance;
    await tester.runAsync(() async {
      await ds.addHistory(
        surahId: 1,
        surahName: 'Al-Fatihah',
        verseNumber: 1,
        page: 1,
        juz: 1,
        readAt: hariIni.add(const Duration(hours: 8, minutes: 15)),
        durationSeconds: 42,
      );
      await ds.addHistory(
        surahId: 2,
        surahName: 'Al-Baqarah',
        verseNumber: 255,
        page: 42,
        juz: 3,
        readAt: hariIni.add(const Duration(hours: 9, minutes: 30)),
        durationSeconds: 95,
      );
      await ds.addHistory(
        surahId: 18,
        surahName: 'Al-Kahf',
        verseNumber: 10,
        page: 296,
        juz: 15,
        readAt: hariIni.add(const Duration(hours: 10, minutes: 45)),
        durationSeconds: 180,
      );
    });

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const ReadingHistoryPage()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(AppColors.primary),
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // ignore: avoid_print
    print('EXCEPTION HISTORY: ${tester.takeException()}');

    await expectLater(
      find.byType(ReadingHistoryPage),
      matchesGoldenFile('golden/quran_reading_history.png'),
    );
  });
}
