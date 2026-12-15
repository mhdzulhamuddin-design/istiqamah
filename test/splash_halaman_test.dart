import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/features/splash/splash_page.dart';

/// Setelah AdMob dihapus, splash tidak lagi menunggu fase iklan pembuka.
/// Isi splash harus langsung terlihat dan tetap berpindah ke beranda.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSplash(WidgetTester tester) async {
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

  testWidgets('isi splash langsung tampil tanpa menunggu iklan',
      (tester) async {
    await pumpSplash(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Istiqamah'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('splash berpindah ke beranda setelah animasi selesai',
      (tester) async {
    await pumpSplash(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
  });
}
