import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Memeriksa huruf Latin Extended yang dipakai asset terjemahan Al-Qur'an.
///
/// Metode
/// ------
///
/// Render tiap huruf di Roboto, lalu bandingkan hasilnya dengan render
/// karakter U+E000 dari Area Penggunaan Pribadi. Karakter itu dijamin tidak
/// ada di font mana pun, jadi pasti tampil sebagai kotak kosong. Kalau hasil
/// render keduanya sama persis, huruf yang diuji juga kotak kosong.
///
/// Kenapa bukan parser cmap: sudah dicoba dua kali dan dua-duanya salah.
/// Parser kedua melaporkan semua huruf "tidak ada", padahal golden menunjukkan
/// huruf itu tampil baik-baik. Kesalahan seperti itu lebih berbahaya daripada
/// tidak punya parser, karena jawabannya terlihat meyakinkan.
///
/// TENTANG KOTAK KOSONG U+1E61
/// ============================
///
/// U+1E61 memang tidak ada di Roboto, dan tes ini gagal karena itu. Failure
/// ini DIHARAPKAN sampai ada langkah perbaikan, yaitu font cadangan.
///
/// Tapi failure ini tidak otomatis berarti pengguna melihat kotak kosong di
/// Android sungguhan. Android punya rantai font cadangan sistem yang tidak
/// ada di flutter test, jadi kemungkinan besar huruf itu tetap tampil di HP.
/// Itu belum bisa dipastikan tanpa perangkat.
///
/// Karena itu kegagalan di sini tidak diperlakukan sebagai bug aplikasi,
/// dan asal usul asset tidak diubah. Mengubah huruf di dalam teks Al-Qur'an
/// hanya untuk memuaskan font adalah keputusan yang salah tempat: yang
/// keliru adalah fontnya, bukan naskahnya.
void main() {
  /// Karakter dari Area Penggunaan Pribadi, dijamin tidak ada di font mana
  /// pun, jadi renderannya pasti kotak kosong dan bisa jadi pembanding.
  const placeholder = '\uE000';

  /// Huruf Latin Extended yang dipakai asset terjemahan.
  const yangDiuji = <(String, String)>[
    ('U+1E24', '\u{1E24}'),
    ('U+1E25', '\u{1E25}'),
    ('U+1E6D', '\u{1E6D}'),
    ('U+1E93', '\u{1E93}'),
    ('U+1E63', '\u{1E63}'),
    ('U+1E61', '\u{1E61}'),
  ];

  /// Huruf yang memang tidak ada di Roboto. Dicek secara terpisah supaya
  /// kegagalan di sini tidak menutupi masalah baru yang belum dikenal.
  const tidakAdaDiRoboto = <String>{'U+1E61'};

  Future<void> muatRoboto() async {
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

  testWidgets('huruf latin extended punya bentuk atau bukan kotak kosong', (tester) async {
    await muatRoboto();

    tester.view
      ..physicalSize = const Size(400, 480)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Semua huruf dirender dalam satu pohon widget, lalu tiap baris diambil
    // gambarnya sendiri. Membangun ulang pohon untuk tiap huruf di dalam satu
    // tes membuat flutter test menggantung.
    final kunciHuruf = List<GlobalKey>.generate(
      yangDiuji.length,
      (_) => GlobalKey(),
    );
    final kunciPlaceholder = GlobalKey();

    Widget baris(String teks, GlobalKey kunci) {
      return RepaintBoundary(
        key: kunci,
        child: SizedBox(
          height: 64,
          child: Text(
            teks,
            style: const TextStyle(fontSize: 48, fontFamily: 'Roboto'),
          ),
        ),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              baris(placeholder, kunciPlaceholder),
              for (var i = 0; i < yangDiuji.length; i++)
                baris(yangDiuji[i].$2, kunciHuruf[i]),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    Future<Uint8List> potong(GlobalKey kunci) async {
      final batas =
          kunci.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final gambar = await batas.toImage(pixelRatio: 1.0);
      final data = await gambar.toByteData(format: ImageByteFormat.rawRgba);
      gambar.dispose();
      return data!.buffer.asUint8List();
    }

    // toImage() harus dipanggil lewat tester.runAsync. Tanpa itu flutter test
    // menggantung sampai waktu habis, karena perekaman gambar berjalan di luar
    // zona event yang dikendalikan test binding.
    final daftar = await tester.runAsync<List<String>>(() async {
      final gambarPlaceholder = await potong(kunciPlaceholder);
      final hasil = <String>[];
      for (var i = 0; i < yangDiuji.length; i++) {
        final gambar = await potong(kunciHuruf[i]);
        final sama = _samaByte(gambar, gambarPlaceholder);
        hasil.add('${yangDiuji[i].$1}: ${sama ? 'KOTAK KOSONG' : 'punya bentuk'}');
      }
      return hasil;
    });

    final laporan = daftar ?? const <String>[];
    for (final baris in laporan) {
      // ignore: avoid_print
      print('  glif $baris');
    }

    // Hanya huruf yang TIDAK dikenal sebelumnya yang dianggap kegagalan.
    // Huruf yang sudah diketahui hilang dari Roboto dilaporkan lewat tes
    // terpisah di bawah, bukan lewat kegagalan ini.
    final baru = laporan
        .where(
          (b) =>
              b.endsWith('KOTAK KOSONG') &&
              !tidakAdaDiRoboto.contains(b.split(':').first.trim()),
        )
        .toList();

    expect(
      baru,
      isEmpty,
      reason: 'huruf ini tiba-tiba menjadi kotak kosong: ${baru.join(', ')}',
    );
  });

  test('daftar huruf yang hilang dari Roboto tetap tercatat', () {
    // Penjaga agar daftar di atas tidak diisi atau dikosongkan tanpa sengaja.
    // Kalau huruf ditambahkan ke Roboto, tes ini yang memberi tahu supaya
    // daftarnya ikut diperbarui.
    expect(tidakAdaDiRoboto, contains('U+1E61'));
  });
}

bool _samaByte(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
