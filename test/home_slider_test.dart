import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/home/home_slider.dart';

void main() {
  group('aset slider', () {
    const gambar = <String>[
      'assets/images/slider/slide_quran.png',
      'assets/images/slider/slide_prayer.png',
      'assets/images/slider/slide_guide.png',
    ];

    for (final path in gambar) {
      test('$path ada dan berupa PNG', () {
        final berkas = File(path);
        expect(berkas.existsSync(), isTrue, reason: '$path tidak ada');
        expect(berkas.lengthSync(), greaterThan(10 * 1024));
        final byte = berkas.readAsBytesSync();
        expect(byte[0], 0x89);
        expect(byte[1], 0x50);
        expect(byte[2], 0x4E);
        expect(byte[3], 0x47);
      });
    }
  });

  testWidgets('slider tampil dan bergeser otomatis', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: HomeSlider(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Baca Al-Qur\'an'), findsWidgets);
    expect(find.text('AL-QUR\'AN'), findsWidgets);
    expect(find.text('Mulai membaca'), findsWidgets);
    expect(tester.takeException(), isNull);

    final pageView = tester.widget<PageView>(find.byType(PageView));
    final awal = pageView.controller!.page!.round();

    // Timer berdetak tiap 6 detik, lalu animasi 560 ms.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(pageView.controller!.page!.round(), awal + 1);
    expect(find.text('Waktu Sholat Hari Ini'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('indikator titik mengikuti slide aktif', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: HomeSlider(),
          ),
        ),
      ),
    );
    await tester.pump();

    final dots = find.byType(AnimatedContainer);
    expect(dots, findsNWidgets(3));
    // Lebar 20px untuk titik aktif dan 6px untuk yang lain, ditambah margin
    // horizontal 3px di kedua sisi.
    expect(tester.getSize(dots.at(0)), const Size(26, 6));
    expect(tester.getSize(dots.at(1)), const Size(12, 6));
    expect(tester.getSize(dots.at(2)), const Size(12, 6));
  });
}
