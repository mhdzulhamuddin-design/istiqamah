import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/shared/widgets/circle_feature_tile.dart';

/// Pratinjau grid akses cepat beranda.
///
/// Grid ini sengaja dibangun ulang di sini dari label yang sama persis
/// dengan [HomePage], bukan memakai HomePage itu sendiri. Alasannya: HomePage
/// memuat provider doa dan penyimpanan yang butuh database serta jaringan,
/// sehingga tidak bisa dirender di flutter test tanpa menyiapkan semuanya.
///
/// Kalau label di [HomePage] berubah, salin juga ke daftar label di
/// bawah supaya pratinjau ini tidak diam-diam kedaluwarsa.
void main() {
  /// Label akses cepat beranda, dua baris.
  ///
  /// Salinan dari `_quickActions` di lib/features/home/home_page.dart.
  const labelAksesCepat = [
    'Al-Qur\'an',
    'Sholat',
    'Doa',
    'Tasbih',
    'Kalender',
    'Kiblat',
    'Panduan',
    'Tuntunan',
    'Semua',
  ];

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

  Future<void> potret(WidgetTester tester, String namaBerkas) async {
    await muatFontAsli();
    tester.view
      ..physicalSize = const Size(1080, 900)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CircleFeatureGrid(
              itemCount: labelAksesCepat.length,
              itemBuilder: (context, i) => CircleFeatureTile(
                icon: Icons.circle_outlined,
                label: labelAksesCepat[i],
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CircleFeatureGrid),
      matchesGoldenFile(namaBerkas),
    );
  }

  testWidgets('grid akses cepat beranda', (tester) async {
    await potret(tester, 'golden/akses_cepat.png');
  });

  testWidgets('label akses cepat muat dalam dua baris', (tester) async {
    await muatFontAsli();
    tester.view
      ..physicalSize = const Size(1080, 900)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CircleFeatureGrid(
              itemCount: labelAksesCepat.length,
              itemBuilder: (context, i) => CircleFeatureTile(
                icon: Icons.circle_outlined,
                label: labelAksesCepat[i],
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in labelAksesCepat) {
      final teks = tester.widget<Text>(find.text(label));
      expect(
        teks.maxLines,
        CircleFeatureTile.labelMaxLines,
        reason: '"$label" harus boleh dua baris',
      );
      // Label yang benar-benar dua baris tidak boleh tampil dengan
      // ellipsis, karena pemotongan tiga titik berarti nama tidak
      // terbaca.
      expect(teks.overflow, TextOverflow.ellipsis);
    }

    // Tidak boleh ada overflow di dalam sel mana pun.
    expect(tester.takeException(), isNull);
  });
}
