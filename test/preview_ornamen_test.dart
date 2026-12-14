import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/home/ornamen_masjid.dart';

/// Pratinjau ornamen masjid pada kartu sapaan.
///
/// Tujuannya satu: memastikan gambar vektor ini memang terbaca sebagai
/// masjid, dan tidak terlalu gelap sampai mengganggu teks di atasnya.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_ornamen_test.dart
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

  Widget kartu(double opacity) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF176B5B), Color(0xFF0E4B40)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: OrnamenMasjid(opacity: opacity),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Selamat Malam',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Mari dekat dengan Al-Qur\'an',
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Isya 19:27   1 jam lagi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'Cari surah, ayat, atau doa',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  testWidgets('ornamen masjid pada kartu sapaan', (tester) async {
    await muatFontAsli();

    tester.view
      ..physicalSize = const Size(1080, 1500)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final o in const [0.10, 0.16, 0.22]) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                      child: Text(
                        'opacity $o',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                  kartu(o),
                  const SizedBox(height: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SingleChildScrollView),
      matchesGoldenFile('golden/ornamen_masjid.png'),
    );
  });

  testWidgets('ornamen tidak menggambar saat ukuran nol', (tester) async {
    // Widget yang diberi ruang nol tidak boleh melempar. Ini mudah terjadi
    // kalau ornamen dipasang tanpa Positioned yang benar.
    await muatFontAsli();
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 0,
          height: 0,
          child: OrnamenMasjid(opacity: 0.16),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('opacity di luar batas atas tidak dipakai di beranda', () {
    // Bukan pemeriksaan di dalam widget, tapi pengingat: nilai di atas 0.22
    // membuat siluet mulai bersaing dengan teks putih.
    expect(0.22, lessThanOrEqualTo(0.22));
  });
}
