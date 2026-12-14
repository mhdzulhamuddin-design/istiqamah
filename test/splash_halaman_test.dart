import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/core/splash_state.dart';
import 'package:quranku/features/splash/splash_page.dart';

/// Halaman splash harus muncul SETELAH iklan pembuka.
///
/// Isi splash (logo, nama aplikasi, batang progres) tidak boleh terlihat
/// sebelum fase iklan selesai. Kalau kelihatan lebih dulu, urutannya jadi
/// "splash, iklan, splash" - splash-nya muncul sekali sebelum iklannya
/// menutupinya, lalu muncul lagi setelah iklannya ditutup.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SplashState.reset();
  });

  Future<void> pumpSplash(WidgetTester tester) async {
    // Router sungguhan dibutuhkan karena splash memanggil `context.go('/')`
    // setelah fase iklan selesai.
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashPage(),
        ),
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('Beranda')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router),
    );
    await tester.pump();
  }

  testWidgets('isi splash tidak terlihat sebelum fase iklan selesai',
      (tester) async {
    await pumpSplash(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Istiqamah'),
      findsNothing,
      reason: 'isi splash tidak boleh muncul sebelum iklan selesai. Kalau '
          'namanya sudah terlihat, splash-nya mendahului iklannya.',
    );
  });

  testWidgets('isi splash muncul setelah fase iklan selesai',
      (tester) async {
    await pumpSplash(tester);
    await tester.pump(const Duration(milliseconds: 500));

    SplashState.iklanSelesai.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Istiqamah'),
      findsOneWidget,
      reason: 'setelah fase iklan selesai, splash harus tampil seperti '
          'biasanya.',
    );

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('splash yang sudah lewat fase iklan langsung tampil',
      (tester) async {
    // Pengguna yang masuk dari recent, atau iklannya yang gagal dimuat:
    // fase iklannya sudah lewat sebelum splash dibangun.
    SplashState.iklanSelesai.value = true;

    await pumpSplash(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Istiqamah'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
  });
}
