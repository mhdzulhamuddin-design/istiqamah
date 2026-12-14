import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/sync/sinkronisasi_service.dart';
import 'package:quranku/features/settings/account_card.dart';

/// Kartu akun di Pengaturan.
///
/// Yang diuji di sini dua hal yang pernah benar-benar rusak di layar:
///
///  * Surel `appistiqamah@gmail.com` terpotong jadi
///    `appistiqamah@gmail.co` lalu `m`, karena ditulis sebagai judul
///    `ListTile` dengan ruang yang tidak cukup.
///  * Kode galat Firebase mentah (`permission-denied`) muncul di lencana,
///    padahal itu isi log, bukan bahasa pengguna.
///
/// Keduanya lolos dari `flutter analyze`. Pemotongan teks juga lolos dari
/// golden halaman Pengaturan, karena status "sudah masuk" tidak pernah
/// dirender di sana.
void main() {
  /// Lebar yang dipakai untuk menguji surel.
  ///
  /// Angka ini dipilih, bukan diambil dari lebar perangkat mana pun. Surel
  /// `appistiqamah@gmail.com` selebar 157px pada font 13. Dengan lebar kartu
  /// 320, ruang untuk surel jadi sekitar 190px, jadi tidak akan pernah
  /// terbelah — dan tesnya akan selalu lulus apa pun yang dilakukan kode.
  ///
  /// Di 240, ruangnya jadi sekitar 142px, cukup sempit untuk memaksa surel
  /// terbelah kalau proteksinya dihapus.
  const lebarUji = 240.0;

  /// Muat Roboto sungguhan.
  ///
  /// Tanpa ini, `flutter test` memakai font pengganti yang setiap karakternya
  /// selebar satu kotak, dan semua pengukuran lebar teks jadi tidak berarti.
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

  Widget kartu({
    String? nama = 'istiqamah app',
    String? email = 'appistiqamah@gmail.com',
    bool sudahMasuk = true,
    double lebar = lebarUji,
    StatusSinkron statusSinkron = StatusSinkron.berhasil,
    String? pesanSinkron,
    DateTime? terakhirSinkron,
    Brightness brightness = Brightness.light,
    VoidCallback? onEditProfil,
  }) {
    return MaterialApp(
      theme: brightness == Brightness.dark
          ? buildDarkTheme(AppColors.primary)
          : buildLightTheme(AppColors.primary),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: lebar,
            child: AccountCard(
              sudahMasuk: sudahMasuk,
              nama: nama,
              email: email,
              statusSinkron: statusSinkron,
              pesanSinkron: pesanSinkron,
              terakhirSinkron: terakhirSinkron ?? DateTime.now(),
              onMasuk: () {},
              onEditProfil: onEditProfil,
              onSinkronkan: () {},
              onHapusAkun: () {},
            ),
          ),
        ),
      ),
    );
  }

  group('surel', () {
    testWidgets('tidak terbelah dua baris di ruang sempit', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      final render = tester.renderObject<RenderParagraph>(
        find.text('appistiqamah@gmail.com'),
      );

      // Tinggi satu baris pada font 13 adalah sekitar 17px. Kalau teksnya
      // terbelah dua baris, tingginya jadi sekitar 34px.
      expect(
        render.size.height,
        lessThan(24),
        reason: 'surel dirender setinggi ${render.size.height}px, artinya '
            'terbelah. Di ruang sempit surel jadi terbaca '
            '"appistiqamah@gmail.co" lalu "m", yang terlihat seperti galat.',
      );
    });

    testWidgets('seluruh isi surel tetap terbaca utuh', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      // Kalau ada ellipsis, teks yang dirender bukan lagi alamat aslinya, dan
      // `find.text` dengan alamat lengkap tidak akan menemukan apa pun.
      expect(find.text('appistiqamah@gmail.com'), findsOneWidget);
    });

    testWidgets('tidak dipotong ellipsis', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      expect(find.textContaining('\u2026'), findsNothing);
    });

    testWidgets('tidak menyusut sampai tidak terbaca', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu(lebar: 200));
      await tester.pumpAndSettle();

      // Surel yang sangat panjang boleh ellipsis, tapi fontnya tidak boleh
      // menyusut tanpa batas. Tanpa batas bawah, alamat bisa menyusut sampai
      // tidak terbaca, dan itu sama buruknya dengan terbelah.
      final render = tester.renderObject<RenderParagraph>(
        find.text('appistiqamah@gmail.com'),
      );
      final ukuranFont = render.text!.style!.fontSize!;
      expect(
        ukuranFont,
        greaterThanOrEqualTo(13 * AccountCard.skalaMinimum - 0.01),
        reason: 'font surel menyusut jadi $ukuranFont, di bawah batas bawah '
            '${13 * AccountCard.skalaMinimum}. Teks jadi tidak terbaca.',
      );
    });

    testWidgets('akun tanpa email tidak error', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu(nama: 'Tanpa Surel', email: null));
      await tester.pumpAndSettle();

      expect(find.text('Tanpa Surel'), findsOneWidget);
      expect(find.text('Akun tanpa email'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('inisial avatar', () {
    test('dua kata diambil huruf awal masing-masing', () {
      expect(AccountCard.inisialDari('Zulhamuddin Uddin', null), 'ZU');
      expect(AccountCard.inisialDari('Muhammad zulh amuddin', null), 'MZ');
    });

    test('satu kata diambil satu huruf', () {
      expect(AccountCard.inisialDari('Zulhamuddin', null), 'Z');
    });

    test('nama kosong jatuh ke surel', () {
      expect(AccountCard.inisialDari(null, 'appistiqamah@gmail.com'), 'A');
      expect(AccountCard.inisialDari('   ', 'zulhamuddin@contoh.com'), 'Z');
    });

    test('nilai kosong menghasilkan null, bukan string kosong', () {
      // String kosong membuat avatar menampilkan ikon orang, padahal mestinya
      // ada inisial atau nama lain.
      expect(AccountCard.inisialDari(null, null), isNull);
      expect(AccountCard.inisialDari('', ''), isNull);
      expect(AccountCard.inisialDari('...', '...'), isNull);
    });

    test('maksimal dua huruf', () {
      final hasil = AccountCard.inisialDari('satu dua tiga empat', null);
      expect(hasil, hasLength(2));
    });
  });

  group('isi kartu', () {
    testWidgets('nama jadi judul, surel jadi keterangan', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(
        kartu(nama: 'Zulhamuddin', email: 'zh@contoh.com'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Zulhamuddin'), findsOneWidget);
      expect(find.text('zh@contoh.com'), findsOneWidget);
    });

    testWidgets('nama panjang boleh dua baris, tidak dipotong ellipsis',
        (tester) async {
      await muatFontAsli();
      // Lebar kartu, bukan lebar layar. Di perangkat, `SettingsPage`
      // membungkus kartu dengan `ListView` ber-padding 16, jadi pada layar
      // 360dp lebar kartanya hanya 328. Angka itu yang dipakai di sini.
      //
      // Kalau yang diuji 360, kartu ikut selebar layar dan nama ini muat satu
      // baris, sehingga tesnya akan lulus bahkan kalau `maxLines` dikembalikan
      // ke 1.
      await tester.pumpWidget(
        kartu(nama: 'Muhammad Zulhamuddin Uddin', lebar: 328),
      );
      await tester.pumpAndSettle();

      final render = tester.renderObject<RenderParagraph>(
        find.text('Muhammad Zulhamuddin Uddin'),
      );
      expect(
        render.didExceedMaxLines,
        isFalse,
        reason: 'nama orang adalah hal yang paling ingin dibaca di kartu ini, '
            'jadi tidak boleh dipotong pada lebar telepon biasa.',
      );
    });

    testWidgets('status sinkron tampil sebagai lencana', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      expect(find.text('Tersinkron'), findsOneWidget);
    });

    testWidgets('kode galat Firebase tidak pernah tampil ke pengguna',
        (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(
        kartu(
          statusSinkron: StatusSinkron.gagal,
          pesanSinkron: 'FirebaseException [permission-denied]: Missing or '
              'insufficient permissions.',
          terakhirSinkron: null,
        ),
      );
      await tester.pumpAndSettle();

      // Ini terjadi karena pesanSinkron dulu langsung ditampilkan di lencana.
      // Hasilnya pengguna membaca "permission-denied", yang seharusnya tidak
      // pernah keluar dari log.
      expect(find.text('Sinkronisasi gagal'), findsOneWidget);
      expect(find.textContaining('permission-denied'), findsNothing);
      expect(find.textContaining('FirebaseException'), findsNothing);
      expect(find.textContaining('insufficient'), findsNothing);
    });

    testWidgets('tindakan tampil sebagai ikon tanpa label', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit profil'), findsOneWidget);
      expect(find.byTooltip('Sinkronkan sekarang'), findsOneWidget);
      expect(find.byTooltip('Hapus akun'), findsOneWidget);
      // Label panjang sengaja dihilangkan supaya kartu tidak terasa seperti
      // daftar pengaturan.
      expect(find.text('Edit Profil'), findsNothing);
      expect(find.text('Sinkronkan sekarang'), findsNothing);
      expect(find.text('Hapus Akun'), findsNothing);
    });

    testWidgets('ikon edit profil memanggil callback', (tester) async {
      await muatFontAsli();
      var dipanggil = 0;
      await tester.pumpWidget(kartu(onEditProfil: () => dipanggil++));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit profil'));
      await tester.pumpAndSettle();

      expect(dipanggil, 1);
    });

    testWidgets('ikon hapus memakai warna merah, bukan hijau', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu());
      await tester.pumpAndSettle();

      Color warnaTooltip(String tooltip) {
        final finder = find.ancestor(
          of: find.descendant(
            of: find.byTooltip(tooltip),
            matching: find.byType(Icon),
          ),
          matching: find.byType(Container),
        );
        final box = tester.widget<Container>(finder.first).decoration
            as BoxDecoration;
        return (box.gradient as LinearGradient?)?.colors.first ?? box.color!;
      }

      final hijau = warnaTooltip('Sinkronkan sekarang');
      final merah = warnaTooltip('Hapus akun');
      expect(merah, isNot(hijau));
    });

    testWidgets('belum masuk menampilkan ajakan, bukan daftar tindakan',
        (tester) async {
      await muatFontAsli();
      await tester
          .pumpWidget(kartu(sudahMasuk: false, nama: null, email: null));
      await tester.pumpAndSettle();

      expect(find.text('Belum masuk'), findsOneWidget);
      expect(find.text('Masuk atau Daftar'), findsOneWidget);
      expect(find.text('Hapus Akun'), findsNothing);
      expect(find.text('Sinkronkan sekarang'), findsNothing);
      expect(find.text('Edit Profil'), findsNothing);
    });

    testWidgets('tidak ada error render di mode gelap', (tester) async {
      await muatFontAsli();
      await tester.pumpWidget(kartu(brightness: Brightness.dark));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('appistiqamah@gmail.com'), findsOneWidget);
    });
  });
}
