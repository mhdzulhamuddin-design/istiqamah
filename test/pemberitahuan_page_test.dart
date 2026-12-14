import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/notifications/pemberitahuan_page.dart';
import 'package:quranku/features/notifications/pemberitahuan_service.dart';
import 'package:quranku/features/prayer/providers/prayer_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('halaman pemberitahuan menampilkan entri dan status pengingat',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await PemberitahuanService.instance.muat(paksa: true);
    await PemberitahuanService.instance.tambahBanyak([
      Pemberitahuan(
        id: 'uji-halaman',
        judul: 'Judul uji',
        isi: 'Isi pemberitahuan uji.',
        waktu: DateTime.now(),
        jenis: JenisPemberitahuan.info,
      ),
    ]);
    // Isi jadwal lebih dulu supaya halaman tidak mencoba memuat database
    // saat pengujian.
    prayerProvider.setTimes(<String, String>{'Subuh': '00:00'});

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const PemberitahuanPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pemberitahuan'), findsOneWidget);
    expect(find.text('Judul uji'), findsOneWidget);
    expect(find.text('Pengingat sholat belum aktif'), findsOneWidget);
  });
}
