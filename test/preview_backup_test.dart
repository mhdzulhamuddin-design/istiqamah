import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/backup/backup_page.dart';
import 'package:quranku/features/backup/backup_service.dart';

/// Tes untuk halaman Cadangan Data.
///
/// Dua hal yang dipelajari saat menulis tes ini, keduanya dicatat di sini
/// supaya tidak diulang:
///
/// * Golden tidak dipakai untuk halaman ini. Percobaan pertama menghasilkan
///   berkas gambar berisi layar merah Flutter, yang artinya halamannya
///   melempar. Golden hanya memberi tahu ada yang salah tanpa menyebut apa.
///   [WidgetTester.takeException] langsung memberi tahu penyebabnya.
/// * Folder sementara memakai path di dalam repo, bukan
///   [Directory.systemTemp]. Di lingkungan ini pemanggilan
///   systemTemp.createTemp menggantung tanpa galat, jadi seluruh tes
///   berhenti tanpa pesan.
void main() {
  /// Folder kerja sementara di dalam repo.
  Directory preppingDirektori() {
    final dir = Directory('test/.sementara_backup');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  void bersihkanDirektori() {
    final dir = Directory('test/.sementara_backup');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    BackupService.aturFolderAkar(null);
  }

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

  Future<void> bangunHalaman(WidgetTester tester, {double lebar = 384}) async {
    await muatFontAsli();

    // Halaman memanggil path_provider, yang tidak ada di flutter test.
    preppingDirektori();
    BackupService.aturFolderAkar(Directory('test/.sementara_backup'));
    addTearDown(bersihkanDirektori);

    // Router dibuat di dalam fungsi, bukan di atas file: GoRouter menyentuh
    // WidgetsBinding saat constructed, dan membuatnya sebelum testWidgets
    // sempat jalan membuat Flutter menolak.
    final router = GoRouter(
      initialLocation: '/backup',
      routes: [
        GoRoute(path: '/backup', builder: (_, __) => const BackupPage()),
        GoRoute(path: '/apa-saja', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);

    tester.view
      ..physicalSize = Size(lebar * 2.8125, 2340)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        routerConfig: router,
      ),
    );
    // pumpAndSettle tidak dipakai supaya tes tidak menggantung kalau nanti
    // ada animasi yang tidak pernah selesai.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('halaman cadangan bisa dibangun tanpa melempar', (tester) async {
    await bangunHalaman(tester);

    final galat = tester.takeException();
    expect(galat, isNull,
        reason: 'halaman cadangan melempar saat dibangun: $galat');
    expect(find.byType(BackupPage), findsOneWidget);
  });

  testWidgets('halaman punya tombol aksi dan keadaan kosong', (tester) async {
    await bangunHalaman(tester);

    // Tanpa ini, halaman bisa tampil tapi tidak ada yang bisa diketuk.
    expect(find.text('Buat Cadangan'), findsOneWidget);
    expect(find.text('Isi Cadangan'), findsOneWidget);
    expect(find.textContaining('Belum ada berkas cadangan'), findsOneWidget);
  });

  testWidgets('halaman tidak meluber di layar sempit', (tester) async {
    await bangunHalaman(tester, lebar: 320);
    expect(tester.takeException(), isNull);
  });
}
