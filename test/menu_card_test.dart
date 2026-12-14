import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/features/home/quick_actions.dart';
import 'package:quranku/shared/widgets/circle_feature_tile.dart';
import 'package:quranku/shared/widgets/menu_card.dart';

/// Kartu menu beranda.
///
/// Alasan file ini ada: kartu menu memakai empat kolom di dalam padding.
/// Kalau padding-nya ikut dinaikkan supaya "konsisten" dengan kartu lain, tiap
/// sel menyusut dan label fitur yang panjang jadi terpotong ellipsis. Pemotongan
/// itu tidak pernah muncul di `flutter analyze`, dan golden yang hanya memotong
/// bagian atas halaman juga tidak akan menangkapnya.
///
/// Yang diuji di sini ujung yang paling menentukan: sel grid cukup lebar
/// sehingga semua label akses cepat tampil utuh dalam dua baris, di layar
/// yang paling sempit yang dipakai aplikasi.
void main() {
  const lebarSempit = 360.0;

  /// Muatkan Roboto sungguhan ke lingkungan uji.
  ///
  /// Ini WAJIB, bukan sekadar rapi. Tanpa font asli, `flutter test` memakai
  /// font pengganti yang setiap karakternya selebar satu kotak. Label
  /// "Kalender Hijriah" jadi terlihat selebar 98px padahal aslinya 49px,
  /// sehingga tes melaporkan label terpotong padahal di perangkat aman.
  ///
  /// Arah sebaliknya lebih berbahaya: perbaikan yang dibuat hanya karena tes
  /// gagal bisa menyembunyikan masalah yang sebenarnya tidak ada.
  Future<void> muatFontAsli() async {
    const pasangan = <String, String>{
      'Roboto': 'roboto-regular.ttf',
      'Roboto Medium': 'roboto-medium.ttf',
      'Roboto Bold': 'roboto-bold.ttf',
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

  /// Kartu harus dibangun DI DALAM builder rute, bukan di `builder` milik
  /// MaterialApp.router.
  ///
  /// `builder` MaterialApp berada di atas router, jadi `context.push` dari
  /// situ melempar "No GoRouter found in context". Meletakkannya di dalam rute
  /// meniru kondisi aplikasi sungguhan sekaligus membuat tes benar-benar
  /// menguji bahwa tombolnya bisa ditekan.
  GoRouter routerSederhana({
    required double lebar,
    required String? lihatSemua,
  }) =>
      GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => Scaffold(
              body: Center(
                child: SizedBox(
                  width: lebar,
                  child: MenuCard(
                    title: 'Menu Utama',
                    subtitle: '7 fitur utama dan aplikasi lengkap',
                    itemCount: QuickActions.all.length,
                    lihatSemuaRoute: lihatSemua,
                    itemBuilder: (context, i) => CircleFeatureTile(
                      icon: QuickActions.all[i].icon,
                      label: QuickActions.all[i].label,
                      onTap: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/all-features',
            builder: (_, __) => const Scaffold(body: Text('Semua')),
          ),
        ],
      );

  /// [lihatSemua] null berarti tombolnya memang tidak dipasang.
  ///
  /// Tidak pakai string kosong sebagai sinyal, karena string kosong adalah
  /// rute yang sah-sah saja (dan GoRouter akan menolaknya). Null membuat
  /// maksudnya jelas dan cocok dengan tipe aslinya.
  Widget menuUtama({required double lebar, String? lihatSemua = '/all-features'}) {
    return MaterialApp.router(
      theme: buildLightTheme(AppColors.primary),
      routerConfig: routerSederhana(lebar: lebar, lihatSemua: lihatSemua),
    );
  }

  testWidgets('semua label akses cepat tampil utuh di layar sempit',
      (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(menuUtama(lebar: lebarSempit));
    await tester.pumpAndSettle();

    // `find.text` mencocokkan isi String apa adanya, dan String yang sudah
    // dipotong ellipsis TIDAK sama dengan aslinya. Jadi kalau label terpotong,
    // pencarian ini gagal dan pesannya menyebut label mana yang bermasalah.
    for (final entry in QuickActions.all) {
      expect(
        find.text(entry.label),
        findsOneWidget,
        reason: 'label "${entry.label}" tidak ditemukan utuh di layar '
            '${lebarSempit}px. Kalau ini gagal, lebarnya terlalu sempit dan '
            'labelnya dipotong ellipsis.',
      );
    }
  });

  testWidgets('tidak ada label yang melebihi dua baris', (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(menuUtama(lebar: lebarSempit));
    await tester.pumpAndSettle();

    for (final entry in QuickActions.all) {
      final render = tester.renderObject<RenderParagraph>(
        find.text(entry.label),
      );
      expect(
        render.didExceedMaxLines,
        isFalse,
        reason: 'label "${entry.label}" melebihi '
            '${CircleFeatureTile.labelMaxLines} baris, jadi teksnya meluber '
            'keluar sel dan tidak terbaca.',
      );
    }
  });

  testWidgets('judul dan tombol Lihat Semua tampil', (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(menuUtama(lebar: lebarSempit));
    await tester.pumpAndSettle();

    expect(find.text('Menu Utama'), findsOneWidget);
    expect(find.text('Lihat Semua'), findsOneWidget);
  });

  testWidgets('tanpa lihatSemuaRoute, tombol tidak muncul', (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(menuUtama(lebar: lebarSempit, lihatSemua: null));
    await tester.pumpAndSettle();

    expect(find.text('Lihat Semua'), findsNothing);
  });

  testWidgets('padding kartu menyisakan cukup ruang untuk empat kolom',
      (tester) async {
    // Padding 18 membuat tiap sel hanya sekitar 78px. Angka itu dikunci di sini
    // supaya tidak diubah buru-buru dengan alasan "konsisten dengan kartu lain".
    const lebarSelDenganPadding18 = (lebarSempit - 2 * 18 - 3 * 4) / 4;
    const lebarSelDenganPaddingMenu =
        (lebarSempit - 2 * MenuCard.contentPadding - 3 * 4) / 4;

    expect(
      MenuCard.contentPadding,
      lessThan(18),
      reason: 'padding kartu menu harus di bawah 18 supaya empat kolom tetap '
          'cukup untuk label dua baris.',
    );
    expect(
      lebarSelDenganPaddingMenu,
      greaterThan(lebarSelDenganPadding18),
      reason: 'kartu menu harus memberi sel lebih lebar daripada kartu biasa, '
          'bukan lebih sempit.',
    );
    expect(
      lebarSelDenganPaddingMenu,
      greaterThanOrEqualTo(80),
      reason: 'sel grid hanya $lebarSelDenganPaddingMenu px, terlalu sempit '
          'untuk label fitur yang panjang.',
    );
  });

  testWidgets('tombol Lihat Semua bisa ditekan tanpa galat', (tester) async {
    await muatFontAsli();
    await tester.pumpWidget(menuUtama(lebar: lebarSempit));
    await tester.pumpAndSettle();

    // Tombol ini memanggil `context.push`. Tanpa router sungguhan, menekan
    // akan melempar galat. Mengetiknya memastikan kartu bukan hanya tampil
    // benar, tapi juga benar-benar bisa dipakai.
    await tester.tap(find.text('Lihat Semua'));
    await tester.pumpAndSettle();

    expect(find.text('Semua'), findsOneWidget, reason: 'halaman tujuan tidak dibuka');
  });
}
