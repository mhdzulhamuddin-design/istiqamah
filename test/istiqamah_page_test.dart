import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/features/activity/istiqamah_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('halaman Istiqamah menampilkan streak, kalender, dan target',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = GoRouter(
      initialLocation: '/istiqamah',
      routes: [
        GoRoute(
          path: '/istiqamah',
          builder: (_, __) => const IstiqamahPage(),
        ),
        GoRoute(
            path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Istiqamah'), findsWidgets);
    expect(find.text('Peta Istiqamah'), findsOneWidget);
    expect(find.text('Progres Hari Ini'), findsOneWidget);
    expect(find.text('Target Harian'), findsOneWidget);
    expect(find.text('5 waktu (tetap)'), findsOneWidget);
  });
}
