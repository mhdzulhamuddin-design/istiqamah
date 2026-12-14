import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/preload_gambar.dart';

/// Pratinjau bagian atas halaman Pengaturan.
///
/// Alasan file ini ada: halaman Pengaturan tidak pernah punya pratinjau, dan
/// justru di sini ditemukan judul yang terpotong ("Ukuran Font Terje...").
/// `flutter analyze` dan seluruh tes lain tidak bisa menangkapnya, karena
/// pemotongan teks bukan galat sintaks dan bukan overflow.
///
/// Halaman ini bisa dirender tanpa database maupun lokasi karena seluruh
/// isinya dibaca dari SettingsProvider, jadi pratinjau tidak perlu mock
/// apa pun. Harus ada GoRouter karena halaman memakai context.push.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_pengaturan_test.dart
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
    required double tinggiPx,
    required Brightness brightness,
  }) async {
    await muatFontAsli();

    // Bagian unduhan di halaman ini membaca SharedPreferences secara sinkron
    // saat build. Tanpa mock, pemanggilan itu melempar MissingPluginException
    // dan seluruh halaman gagal dirender.
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsPage(),
        ),
        GoRoute(path: '/:apa saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    tester.view
      ..physicalSize = Size(1080, tinggiPx)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await muatIkonNavigasi(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? buildDarkTheme(AppColors.primary)
              : buildLightTheme(AppColors.primary),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('pratinjau pengaturan - bagian tampilan', (tester) async {
    await potret(tester, tinggiPx: 1500, brightness: Brightness.light);
    await expectLater(
      find.byType(SettingsPage),
      matchesGoldenFile('golden/pengaturan_tampilan.png'),
    );
  });

  testWidgets('pratinjau pengaturan - bagian tampilan gelap', (tester) async {
    await potret(tester, tinggiPx: 1500, brightness: Brightness.dark);
    await expectLater(
      find.byType(SettingsPage),
      matchesGoldenFile('golden/pengaturan_tampilan_gelap.png'),
    );
  });

  // Judul pengaturan harus terbaca utuh. Dengan maxLines satu, judul seperti
  // "Ukuran Font Terjemahan" terpotong dan informasi yang sebenarnya masih muat
  // jadi hilang.
  //
  // Pemeriksaan dilakukan lewat RenderParagraph.didExceedMaxLines, bukan dengan
  // membaca isi String teksnya. Tanda pemotongan baru ditambahkan saat render,
  // sementara isi String-nya tetap utuh, jadi memeriksa isi String tidak akan
  // pernah menemukan apa pun.
  testWidgets('tidak ada teks pengaturan yang terpotong', (tester) async {
    await potret(tester, tinggiPx: 1500, brightness: Brightness.light);

    final terpotong = <String>[];
    for (final obj in tester.allRenderObjects) {
      if (obj is! RenderParagraph) continue;
      if (!obj.didExceedMaxLines) continue;
      final teks = obj.text;
      if (teks == null) continue;
      terpotong.add(teks.toPlainText());
    }

    expect(
      terpotong,
      isEmpty,
      reason: 'halaman Pengaturan memotong teks berikut: '
          '${terpotong.join(" | ")}',
    );
  });
}
