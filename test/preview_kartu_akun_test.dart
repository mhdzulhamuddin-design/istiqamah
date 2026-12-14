import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/sync/sinkronisasi_service.dart';
import 'package:quranku/features/settings/account_card.dart';

/// Pratinjau kartu akun dalam status sudah masuk.
///
/// Alasan file ini ada: status "belum masuk" sudah tertutup golden halaman
/// Pengaturan, tapi status "sudah masuk" tidak pernah ditampilkan di mana pun
/// di pratinjau. Padahal justru di situ Surel panjang pernah terbelah jadi
/// `appistiqamah@gmail.co` lalu `m`.
///
/// Tanpa golden, tidak ada satu pun artefak yang bisa dilihat mata untuk
/// memastikan surel itu sudah benar. Tes fungsional bisa lulus sementara
/// tampilannya tetap salah.
///
/// Jalankan dengan:
///
///     flutter test --update-goldens test/preview_kartu_akun_test.dart
void main() {
  const lebar = 360.0;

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
    required String nama,
    String? email,
    required StatusSinkron status,
    String? pesan,
    DateTime? terakhir,
    required Brightness brightness,
    required String namaGolden,
  }) async {
    await muatFontAsli();

    await tester.binding.setSurfaceSize(const Size(lebar, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: brightness == Brightness.dark
            ? buildDarkTheme(AppColors.primary)
            : buildLightTheme(AppColors.primary),
        home: Scaffold(
          backgroundColor:
              brightness == Brightness.dark ? AppColors.dark : AppColors.cream,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: AccountCard(
                sudahMasuk: true,
                nama: nama,
                email: email,
                statusSinkron: status,
                pesanSinkron: pesan,
                terakhirSinkron: terakhir,
                onSinkronkan: () {},
                onHapusAkun: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AccountCard),
      matchesGoldenFile('golden/$namaGolden.png'),
    );
  }

  testWidgets('kartu akun, sudah masuk, mode terang', (tester) async {
    await potret(
      tester,
      // Nama yang dipakai perangkat sungguhan, termasuk yang bukan nama orang.
      nama: 'istiqamah app',
      email: 'appistiqamah@gmail.com',
      status: StatusSinkron.berhasil,
      terakhir: DateTime.now(),
      brightness: Brightness.light,
      namaGolden: 'kartu_akun_masuk',
    );
  });

  testWidgets('kartu akun, sudah masuk, mode gelap', (tester) async {
    await potret(
      tester,
      nama: 'istiqamah app',
      email: 'appistiqamah@gmail.com',
      status: StatusSinkron.berhasil,
      terakhir: DateTime.now(),
      brightness: Brightness.dark,
      namaGolden: 'kartu_akun_masuk_gelap',
    );
  });

  testWidgets('kartu akun, sinkron gagal', (tester) async {
    await potret(
      tester,
      nama: 'istiqamah app',
      email: 'appistiqamah@gmail.com',
      status: StatusSinkron.gagal,
      pesan: 'permission-denied',
      terakhir: null,
      brightness: Brightness.light,
      namaGolden: 'kartu_akun_gagal',
    );
  });

  testWidgets('kartu akun, nama panjang dua kata', (tester) async {
    await potret(
      tester,
      nama: 'Muhammad Zulhamuddin Uddin',
      email: 'zh.uddin@contoh-panjang-sekali.id',
      status: StatusSinkron.berhasil,
      terakhir: DateTime.now().subtract(const Duration(days: 3)),
      brightness: Brightness.light,
      namaGolden: 'kartu_akun_nama_panjang',
    );
  });
}
