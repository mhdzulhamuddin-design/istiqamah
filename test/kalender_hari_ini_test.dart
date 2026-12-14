import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/hijri_date.dart';
import 'package:quranku/core/hijri_events.dart';
import 'package:quranku/features/calendar/hijri_calendar_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kartu info berada di bawah beberapa kartu lain, jadi harus di-scroll
/// supaya masuk pohon widget sebelum dicek.
Future<void> _gulirKeInfo(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    if (find.text('Keterangan').evaluate().isNotEmpty) return;
    await tester.drag(
      find.byType(ListView).first,
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
  }
}

Future<GoRouter> _bangunKalender(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/calendar',
    routes: [
      GoRoute(
        path: '/calendar',
        builder: (_, __) => const HijriCalendarPage(),
      ),
      GoRoute(path: '/:apaSaja', builder: (_, __) => const SizedBox.shrink()),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildDarkTheme(AppColors.primary),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
    final dir = Directory('test/.tmp_kalender')..createSync(recursive: true);
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method.startsWith('get')) return dir.path;
      return null;
    });
  });

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('kalender menampilkan keterangan tanggal hari ini', (tester) async {
    await _bangunKalender(tester);

    final hariIni = DateTime.now();
    expect(find.text('Hari Ini'), findsOneWidget);
    expect(
      find.text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(hariIni)),
      findsWidgets,
    );
    expect(find.text(HijriDate.fromGregorian(hariIni).label), findsWidgets);
    await _gulirKeInfo(tester);
    expect(find.text('Keterangan'), findsOneWidget);

    final agenda = HijriEvents.judulPada(hariIni);
    if (agenda != null) {
      expect(find.textContaining(agenda), findsWidgets);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('keterangan tetap tampil pada tanggal tanpa peristiwa',
      (tester) async {
    await _bangunKalender(tester);

    final hariIni = DateTime.now();
    DateTime? tanggalBiasa;
    for (var d = 1; d <= 31; d++) {
      final tanggal = DateTime(hariIni.year, hariIni.month, d);
      if (tanggal.month != hariIni.month) continue;
      if (tanggal.day == hariIni.day) continue;
      if (HijriEvents.judulPada(tanggal) == null) {
        tanggalBiasa = tanggal;
        break;
      }
    }
    expect(tanggalBiasa, isNotNull, reason: 'harus ada tanggal tanpa agenda');

    await tester.tap(find.text('${tanggalBiasa!.day}').first);
    await tester.pumpAndSettle();
    await _gulirKeInfo(tester);

    expect(find.text('Keterangan'), findsOneWidget);
    expect(find.textContaining('Tidak ada peristiwa khusus'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('memilih tanggal ber-peristiwa menampilkan judul agenda',
      (tester) async {
    await _bangunKalender(tester);

    final hariIni = DateTime.now();
    for (var d = 1; d <= 31; d++) {
      final tanggal = DateTime(hariIni.year, hariIni.month, d);
      if (tanggal.month != hariIni.month) continue;
      final agenda = HijriEvents.judulPada(tanggal);
      if (agenda == null || tanggal.day == hariIni.day) continue;

      await tester.tap(find.text('$d').first);
      await tester.pumpAndSettle();
      await _gulirKeInfo(tester);
      expect(find.text('Keterangan'), findsOneWidget);
      expect(find.text(agenda), findsWidgets);
      expect(tester.takeException(), isNull);
      return;
    }
    // Bulan ini tidak punya agenda; cukup pastikan tidak ada error.
    expect(tester.takeException(), isNull);
  });
}
