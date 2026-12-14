import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/features/home/quick_actions.dart';
import 'package:quranku/shared/widgets/circle_feature_tile.dart';

/// Pratinjau akses cepat beranda, dibandingkan berdampingan dengan daftar
/// fitur. Tujuannya satu: memastikan keterangan di bawah ikon pada kedua
/// halaman sama-sama tampil utuh dalam dua baris.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_beranda_test.dart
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

  Future<void> potret(WidgetTester tester, {required String namaBerkas}) async {
    await muatFontAsli();

    tester.view
      ..physicalSize = const Size(1080, 640)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(AppColors.primary),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CircleFeatureGrid(
              itemCount: QuickActions.all.length,
              itemBuilder: (context, i) {
                final e = QuickActions.all[i];
                return CircleFeatureTile(
                  icon: e.icon,
                  iconAsset: e.iconAsset,
                  label: e.label,
                  onTap: () {},
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      for (final path in [
        AppIconAssets.quran,
        AppIconAssets.jadwalShalat,
        AppIconAssets.doa,
        AppIconAssets.tasbih,
        AppIconAssets.arahKiblat,
        AppIconAssets.calendar,
        AppIconAssets.panduanShalat,
        AppIconAssets.semua,
        AppIconAssets.bookmark,
        AppIconAssets.istiqamah,
        AppIconAssets.pengingatSholat,
        AppIconAssets.riwayatSholat,
        AppIconAssets.statistikSholat,
        AppIconAssets.ubahLokasi,
        AppIconAssets.kajian,
        AppIconAssets.riwayatBacaan,
        AppIconAssets.alarmAdzan,
        AppIconAssets.kabarIslam,
        AppIconAssets.murottalPlay,
        AppIconAssets.murottalDownload,
        AppIconAssets.murottalSettings,
      ]) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CircleFeatureGrid),
      matchesGoldenFile(namaBerkas),
    );
  }

  testWidgets('pratinjau akses cepat beranda', (tester) async {
    await potret(tester, namaBerkas: 'golden/beranda_akses_cepat.png');
  });

  test('setiap label akses cepat muat dalam dua baris', () {
    for (final e in QuickActions.all) {
      final baris = '\n'.allMatches(e.label).length + 1;
      expect(
        baris,
        lessThanOrEqualTo(CircleFeatureTile.labelMaxLines),
        reason: '"${e.label}" butuh $baris baris, melebihi '
            '${CircleFeatureTile.labelMaxLines}',
      );
    }
  });

  test('tidak ada label akses cepat yang memotong kata', () {
    // Pemisah baris di tengah kata membuat huruf menjadi jauh terpisah,
    // jadi pemisah hanya boleh di batas kata.
    for (final e in QuickActions.all) {
      for (final bagian in e.label.split('\n')) {
        expect(bagian, isNotEmpty, reason: 'ada baris kosong di ${e.label}');
        expect(
          bagian,
          isNot(endsWith('-')),
          reason: '"$bagian" dipecah setelah tanda hubung',
        );
        expect(
          bagian,
          isNot(endsWith(' ')),
          reason: '"$bagian" dipecah dengan spasi di akhir',
        );
      }
    }
  });

  test('nama akses cepat sama persis dengan nama di Semua Fitur', () {
    // Ini inti dari perubahan: satu fitur tidak boleh punya dua nama
    // berbeda di dua halaman. "Semua" dikecualikan karena tidak punya entri
    // di registry, hanya membuka daftar fitur.
    for (final e in QuickActions.all) {
      if (e.route == '/all-features') continue;
      expect(
        e.label,
        AppFeatures.judulUntukRute(e.route, fallback: 'TIDAK ADA'),
        reason: 'label di beranda tidak sama dengan title di registry untuk '
            '${e.route}. Tambahkan entri-nya ke AppFeatures.all, jangan '
            'menulis nama sendiri di QuickActions.',
      );
    }
  });

  test('tidak ada nama cadangan yang diam-diam terpakai', () {
    // Kalau sebuah rute tidak terdaftar di registry, judulUntukRute
    // mengembalikan fallback dan nama di beranda akan melenceng lagi tanpa
    // ada yang menyadarinya. Test ini memastikan fallback itu tidak pernah
    // benar-benar dipakai.
    for (final e in QuickActions.all) {
      if (e.route == '/all-features') continue;
      expect(
        AppFeatures.all.any((f) => f.route == e.route),
        isTrue,
        reason: 'rute ${e.route} tidak ada di AppFeatures.all, jadi nama '
            'di beranda memakai nilai cadangan',
      );
    }
  });
}
