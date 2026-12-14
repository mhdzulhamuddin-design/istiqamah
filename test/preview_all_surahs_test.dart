import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/quran_repository.dart';
import 'package:quranku/features/quran/surah_list_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pratinjau halaman daftar lengkap surah dan juz.
///
/// Halaman ini adalah jalur akses utama ke seluruh 114 surah dan 30 juz dari
/// halaman Al-Qur'an yang ringkas, jadi tampilannya ikut dijaga dengan golden
/// test. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_all_surahs_test.dart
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
      if (!file.existsSync()) continue;
      final bytes = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  }

  final folder = Directory('test/.sementara_all_surahs');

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
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  Future<void> tampilkan(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/all-surahs',
      routes: [
        GoRoute(
          path: '/all-surahs',
          builder: (_, __) => const AllSurahsPage(),
        ),
        GoRoute(path: '/:apa saja', builder: (_, __) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);

    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('pratinjau daftar semua surah', (tester) async {
    await tampilkan(tester);
    await expectLater(
      find.byType(AllSurahsPage),
      matchesGoldenFile('golden/quran_all_surahs.png'),
    );
  });

  testWidgets('pratinjau daftar juz', (tester) async {
    await tampilkan(tester);
    await tester.tap(find.text('Juz'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(AllSurahsPage),
      matchesGoldenFile('golden/quran_all_juz.png'),
    );
  });
}
