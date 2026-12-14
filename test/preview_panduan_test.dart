import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/core/quran_data.dart';
import 'package:quranku/features/prayer/presentation/panduan_sholat_page.dart';

/// Tes ini membuat berkas gambar pratinjau halaman "Panduan Sholat" di
/// folder test/golden/. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_panduan_test.dart
///
/// Dua hal yang perlu diketahui soal tes pratinjau:
///
/// * Halaman ini memuat teks Arab, jadi tanpa font sungguhan hasilnya hanya
///   kotak-kotak hitam. Font disalin dari cache Flutter ke
///   test/golden/fonts oleh test/preview_semu_fitur_test.dart.
/// * [QuranData.load] tidak bisa dipakai di sini. Fungsi itu membaca asset
///   lewat rootBundle, sedangkan flutter test tidak menyediakan channel asset
///   sehingga pemanggilannya menggantung selamanya. Karena itu
///   [isiQuranData] mengisi [QuranData.verses] langsung dari berkas JSON,
///   dengan struktur yang sama persis dengan yang dilakukan
///   [QuranData.load] di aplikasi sungguhan.
void main() {
  Future<void> muatFontAsli() async {
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      'MaterialIcons': 'materialicons-regular.otf',
      // Font Arab asli (Noto Naskh) tidak ada di mesin ini, jadi dipakai
      // font Dubai yang glif Arab-nya setara dan lisensinya bebas. Daftarkan
      // dengan nama yang sama dengan nama cadangan di kFontCadanganArab,
      // supaya pratinjau memakai jalur font yang sama dengan perangkat.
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

  /// Mengisi [QuranData.verses] dari berkas JSON, meniru apa yang dilakukan
  /// [QuranData.load] tetapi tanpa rootBundle.
  void isiQuranData() {
    if (QuranData.loaded) return;

    Map<String, dynamic> baca(String path) =>
        json.decode(File(path).readAsStringSync()) as Map<String, dynamic>;

    final arab = baca('assets/data/quran_arab.json');
    final terjemahan = baca('assets/data/quran_indonesia.json');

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
    required double tinggiPx,
    required String namaBerkas,
    required Future<void> Function(WidgetTester) setelah,
  }) async {
    isiQuranData();
    await muatFontAsli();

    final router = GoRouter(
      initialLocation: '/panduan-sholat',
      routes: [
        GoRoute(
          path: '/panduan-sholat',
          builder: (_, __) => const PanduanSholatPage(),
        ),
        GoRoute(path: '/apa-saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    tester.view
      ..physicalSize = Size(1080, tinggiPx)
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

    // Aset posisi tubuh dimuat async; precache supaya golden tidak mengambil
    // gambar sebelum ikon selesai ditampilkan.
    final context = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      for (final path in [
        AppIconAssets.posisiBerdiri,
        AppIconAssets.posisiRuku,
        AppIconAssets.posisiSujud,
        AppIconAssets.posisiDuduk,
      ]) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pump();

    await setelah(tester);

    await expectLater(
      find.byType(PanduanSholatPage),
      matchesGoldenFile(namaBerkas),
    );
  }

  testWidgets('pratinjau bagian atas Panduan Sholat', (tester) async {
    await potret(
      tester,
      tinggiPx: 2340,
      namaBerkas: 'golden/panduan_atas.png',
      setelah: (_) async {},
    );
  });

  testWidgets('pratinjau bagian bacaan', (tester) async {
    await potret(
      tester,
      tinggiPx: 2340,
      namaBerkas: 'golden/panduan_bacaan.png',
      setelah: (tester) async {
        final listView = find.byType(Scrollable).last;
        for (var i = 0; i < 6; i++) {
          await tester.drag(listView, const Offset(0, -700));
          await tester.pumpAndSettle();
        }
      },
    );
  });
}
