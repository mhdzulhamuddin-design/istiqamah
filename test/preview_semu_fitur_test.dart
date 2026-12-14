import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/features/home/all_features_page.dart';

/// Tes ini hanya untuk membuat berkas gambar pratinjau halaman "Semua Fitur"
/// di folder test/golden/. Jalankan dengan:
///
///     flutter test --update-goldens test/preview_semu_fitur_test.dart
///
/// Berkas PNG-nya bisa dibuka langsung untuk mengecek tampilan tanpa perlu
/// menyalakan perangkat. Gambar yang sudah ada di folder itu jadi acuan:
/// jalankan ulang tanpa --update-goldens untuk membandingkan.
void main() {
  // Tanpa ini, flutter test memakai font dummy (Ahem) yang menggambar setiap
  // huruf sebagai kotak hitam. Layout-nya tetap bisa dicek, tapi pratinjau
  // tidak terbaca dan tidak berguna menilai panjang label.
  //
  // Font Roboto disalin dari cache Flutter ke test/golden/fonts supaya hasil
  // golden sama dengan tampilan di perangkat. Kalau berkasnya hilang, tes
  // dilewati dengan pesan jelas, bukan gagal diam-diam.
  Future<void> muatFontAsli() async {
    const folder = 'test/golden/fonts';
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      // Nama keluarga harus persis 'MaterialIcons' supaya cocok dengan
      // fontFamily yang dipakai IconData bawaan Flutter.
      'MaterialIcons': 'materialicons-regular.otf',
    };
    for (final entry in pasangan.entries) {
      final file = File('$folder/${entry.value}');
      if (!file.existsSync()) {
        // ignore: avoid_print
        print(
          'Lewati muat font: ${file.path} tidak ada. Salin dari '
          'bin/cache/artifacts/material_fonts Flutter SDK.',
        );
        return;
      }
      final bytes = ByteData.sublistView(file.readAsBytesSync());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  }

  Future<void> potret(
    WidgetTester tester, {
    required double tinggiPx,
  }) async {
    await muatFontAsli();

    // Halaman memakai GoRouter (tombol kembali di header dan navigasi saat
    // ikon ditekan), jadi pratinjau perlu router sungguhan. Rute-stub saja
    // karena yang diuji hanya tampilannya.
    //
    // Router dibuat di dalam fungsi, bukan di atas file: GoRouter menyentuh
    // WidgetsBinding saat constructed, dan membuatnya sebelum testWidgets
    // sempat jalan membuat Flutter menolak karena binding sudah terkunci ke
    // binding yang lain.
    final router = GoRouter(
      initialLocation: '/all-features',
      routes: [
        GoRoute(
          path: '/all-features',
          builder: (_, __) => const AllFeaturesPage(),
        ),
        GoRoute(
            path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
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

    // Image.asset dimuat async. Tanpa precache, golden bisa mengambil gambar
    // sebelum aset selesai decay sehingga ikon tampak kosong.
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

  testWidgets('pratinjau Semua Fitur', (tester) async {
    await potret(tester, tinggiPx: 2340);
    await expectLater(
      find.byType(AllFeaturesPage),
      matchesGoldenFile('golden/semu_fitur.png'),
    );
  });

  testWidgets('pratinjau Semua Fitur - layar pendek', (tester) async {
    await potret(tester, tinggiPx: 900);
    await expectLater(
      find.byType(AllFeaturesPage),
      matchesGoldenFile('golden/semu_fitur_pendek.png'),
    );
  });
}
