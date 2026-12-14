import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/home/chip_sholat_berikutnya.dart';
import 'package:quranku/features/home/sholat_berikutnya.dart';

/// Pratinjau chip sholat berikutnya di dalam kartu sapaan, supaya tampilannya
/// bisa diperiksa tanpa menyalakan perangkat.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_chip_berikutnya_test.dart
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

  /// Meniru kartu sapaan beranda: gradasi tema, sapaan, judul, tanggal, lalu
  /// chip sholat berikutnya. Tujuannya menilai apakah chip ini terlihat
  /// menyatu dengan kartu, bukan menilai kartu seutuhnya.
  Widget kartu(SholatBerikutnya? berikut, {String sapaan = 'Selamat Sore'}) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF176B5B), Color(0xFF0E4B40)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            sapaan,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.3,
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
              letterSpacing: -0.3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ChipSholatBerikutnya(berikutnya: berikut),
        ],
      ),
    );
  }

  Future<void> potret(
    WidgetTester tester, {
    required List<(String, SholatBerikutnya?)> kasus,
    required String namaBerkas,
  }) async {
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
                for (final (judul, data) in kasus) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                  kartu(data),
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
      matchesGoldenFile(namaBerkas),
    );
  }

  // Jam acá dipilih supaya tiap kasus menghasilkan kalimat sisa waktu yang
  // berbeda, termasuk yang satu jam dan yang tepat satu menit.
  SholatBerikutnya pada(String nama, String jam, Duration sisa) =>
      SholatBerikutnya(nama: nama, jam: jam, sisa: sisa);

  testWidgets('pratinjau semua bentuk chip', (tester) async {
    await potret(
      tester,
      namaBerkas: 'golden/chip_sholat_berikutnya.png',
      kasus: [
        ('Sisa jam dan menit', pada('Ashar', '15:27', const Duration(hours: 2, minutes: 12))),
        ('Sisa menit saja', pada('Maghrib', '18:18', const Duration(minutes: 27))),
        ('Tepat satu jam', pada('Isya', '19:27', const Duration(hours: 1))),
        ('Sebentar lagi', pada('Subuh', '04:56', const Duration(minutes: 1))),
        ('Tanpa jadwal (kosong)', null),
      ],
    );
  });

  testWidgets('tanpa jadwal chip kosong tidak menambah ruang kosong', (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Center(child: ChipSholatBerikutnya(berikutnya: null)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ukuran = tester.getSize(find.byType(ChipSholatBerikutnya));
    expect(ukuran.height, 0);
    expect(ukuran.width, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chip tidak meluber di layar sempit', (tester) async {
    await muatFontAsli();
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Center(
            child: ChipSholatBerikutnya(
              berikutnya: pada('Isya', '19:27', const Duration(hours: 1)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final ukuran = tester.getSize(find.byType(ChipSholatBerikutnya));
    expect(ukuran.width, lessThanOrEqualTo(320));
  });
}
