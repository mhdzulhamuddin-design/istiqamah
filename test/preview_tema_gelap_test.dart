import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';

/// Pratinjau komponen inti dalam tema gelap.
///
///ADASPEKAlasan file ini ada: tema gelap pernah diubah (bayangan kartu,
/// warna kartu, skala tipografi) tanpa ada satu pun pratinjau yang memverifikasi
/// hasilnya. Semua golden lain memakai tema terang, jadi regresi di tema gelap
/// akan lolos ke rilis tanpa terlihat.
///
/// Isi halaman ini sengaja hanya komponen dari tema, bukan halaman aplikasi
/// utuh. Halaman utuh butuh database dan penyedia lokasi, sehingga golden-nya
/// sulit dibuat; komponen tema bisa diperiksa tanpa semua itu.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_tema_gelap_test.dart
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

  testWidgets('komponen inti tema gelap', (tester) async {
    await muatFontAsli();

    tester.view
      ..physicalSize = const Size(1080, 1500)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildDarkTheme(AppColors.primary),
        home: const _LembarKomponen(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(_LembarKomponen),
      matchesGoldenFile('golden/tema_gelap_komponen.png'),
    );
  });

  // Kartu gelap memakai garis, bukan bayangan, sebagai pemisah dari latar.
  // elevation dibiarkan 0 supaya pengujian ini menangkap kalau ada yang
  // mengubahnya tanpa sengaja.
  test('kartu tema gelap memakai garis pemisah', () {
    final tema = buildDarkTheme(AppColors.primary);
    expect(tema.cardTheme.elevation, 0);
    expect(tema.cardTheme.shape, isA<RoundedRectangleBorder>());
    final bentuk = tema.cardTheme.shape! as RoundedRectangleBorder;
    expect(
      bentuk.side,
      isNot(BorderSide.none),
      reason: 'kartu gelap tanpa garis akan terlihat datar di atas latar '
          'yang hampir sama warnanya',
    );
  });

  // Di tema terang, pemisahnya adalah bayangan. Kalau elevation kembali 0,
  // shadowColor tidak dihitung dan kartu jadi datar tanpa ada yang mengetahuinya.
  test('kartu tema terang memakai bayangan', () {
    final tema = buildLightTheme(AppColors.primary);
    expect(tema.cardTheme.elevation, greaterThan(0));
  });
}

/// Susunan komponen yang mewakili apa yang paling sering muncul di aplikasi:
/// kartu, cip, isian, tombol, dan baris navigasi.
class _LembarKomponen extends StatelessWidget {
  const _LembarKomponen();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          Text('Judul halaman', style: tema.textTheme.headlineSmall),
          Text(
            'Teks isi paragraf untuk memeriksa kontras dan tinggi baris.',
            style: tema.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Judul kartu'),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Isi kartu. Permukaan kartu harus terpisah jelas dari '
                    'latar, bukan menyatu.',
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Chip(label: Text('Cip')),
                      SizedBox(width: AppSpacing.sm),
                      Chip(label: Text('Cip terpilih')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Kolom pencarian',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              FilledButton(onPressed: () {}, child: const Text('Terisi')),
              const SizedBox(width: AppSpacing.md),
              OutlinedButton(onPressed: () {}, child: const Text('Garis')),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          NavigationBar(
            selectedIndex: 0,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Al-Qur\'an',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
