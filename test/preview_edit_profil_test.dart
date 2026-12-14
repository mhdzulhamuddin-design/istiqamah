import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/auth/auth_providers.dart';
import 'package:quranku/core/auth/auth_service.dart';
import 'package:quranku/features/settings/edit_profil_page.dart';

class _AkunEmail extends AuthService {
  @override
  bool get punyaKataSandi => true;
}

/// Pratinjau halaman Edit Profil (bukan bottom sheet lagi), terang dan gelap.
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

  Future<void> potret(
    WidgetTester tester, {
    required Brightness brightness,
    required String namaGolden,
  }) async {
    await muatFontAsli();
    await tester.binding.setSurfaceSize(const Size(384, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(_AkunEmail())],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? buildDarkTheme(AppColors.primary)
              : buildLightTheme(AppColors.primary),
          routerConfig: GoRouter(
            initialLocation: '/edit-profil',
            routes: [
              GoRoute(
                path: '/edit-profil',
                builder: (_, __) => const EditProfilPage(),
              ),
              GoRoute(
                path: '/settings',
                builder: (_, __) => const Scaffold(body: SizedBox.shrink()),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(EditProfilPage),
      matchesGoldenFile('golden/$namaGolden.png'),
    );
  }

  testWidgets('halaman edit profil, mode terang', (tester) async {
    await potret(
      tester,
      brightness: Brightness.light,
      namaGolden: 'edit_profil_terang',
    );
  });

  testWidgets('halaman edit profil, mode gelap', (tester) async {
    await potret(
      tester,
      brightness: Brightness.dark,
      namaGolden: 'edit_profil_gelap',
    );
  });
}
