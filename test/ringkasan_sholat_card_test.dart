import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quranku/features/home/ringkasan_sholat_card.dart';

void main() {
  testWidgets('kartu ringkasan menampilkan jadwal dan empat aksi', (tester) async {
    final now = DateTime(2026, 11, 9, 13);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 320,
              child: RingkasanSholatCard(
                times: const {
                  'Subuh': '04:30',
                  'Dzuhur': '12:09',
                  'Ashar': '15:32',
                  'Maghrib': '18:14',
                  'Isya': '19:30',
                },
                now: now,
                lokasi: 'Yogyakarta',
                zonaWaktu: 'WIB',
                onTapSholat: () {},
                onTapLokasi: () {},
                aksi: [
                  AksiCepatBeranda(
                    icon: Icons.mosque_outlined,
                    label: 'Masjid',
                    onTap: () {},
                  ),
                  AksiCepatBeranda(
                    icon: Icons.menu_book_outlined,
                    label: 'Al-Qur\'an',
                    onTap: () {},
                  ),
                  AksiCepatBeranda(
                    icon: Icons.play_circle_outline_rounded,
                    label: 'Kajian',
                    onTap: () {},
                  ),
                  AksiCepatBeranda(
                    icon: Icons.grid_view_rounded,
                    label: 'Lainnya',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Sholat Ashar'), findsOneWidget);
    expect(find.text('Lokasi Anda'), findsOneWidget);
    expect(find.text('Masjid'), findsOneWidget);
    expect(find.text('Al-Qur\'an'), findsOneWidget);
    expect(find.text('Kajian'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
  });
}
