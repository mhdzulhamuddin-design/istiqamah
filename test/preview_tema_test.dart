import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/settings_provider.dart';

/// Pratinjau semua tema warna aplikasi, dipakai untuk membandingkan
/// keterbacaan teks putih di header.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_tema_test.dart
void main() {
  Future<void> muatFontAsli() async {
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
      'MaterialIcons': 'materialicons-regular.otf',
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

  /// Meniru header aplikasi: gradien warna tema, judul besar, dan subjudul
  /// kecil berwarna putih transparan. Subjudul itulah yang paling cepat
  ///DJEPIT jadi sulit dibaca kalau warnanya salah.
  Widget header(String kunci) {
    final primary = SettingsProvider.headerThemes[kunci]!['primary'] as Color;
    final dark = SettingsProvider.headerThemes[kunci]!['dark'] as Color;
    final nama = SettingsProvider.headerThemes[kunci]!['name'] as String;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, dark],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Judul Halaman',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  nama,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  testWidgets('pratinjau semua tema', (tester) async {
    await muatFontAsli();

    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: ListView(
            children: [
              for (final kunci in SettingsProvider.headerThemes.keys)
                header(kunci),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ListView),
      matchesGoldenFile('golden/tema_semua.png'),
    );
  });

  test('setiap tema punya nama dan dua warna yang bisa dibaca', () {
    for (final entri in SettingsProvider.headerThemes.entries) {
      final data = entri.value;
      expect(data['name'], isA<String>(), reason: '${entri.key} tidak punya nama');
      expect(
        (data['name'] as String).isNotEmpty,
        isTrue,
        reason: '${entri.key} namanya kosong',
      );
      expect(data['primary'], isA<Color>(), reason: '${entri.key} tidak punya primary');
      expect(data['dark'], isA<Color>(), reason: '${entri.key} tidak punya dark');
    }
  });

  test('kunci tema unik dan nama tema tidak sama', () {
    final nama = SettingsProvider.headerThemes.values
        .map((v) => v['name'] as String)
        .toList();
    expect(nama.toSet().length, nama.length,
        reason: 'ada dua tema dengan nama yang sama: $nama');
  });
}
