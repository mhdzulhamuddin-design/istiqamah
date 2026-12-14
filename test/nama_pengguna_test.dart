import 'package:flutter_test/flutter_test.dart';

import 'package:quranku/features/home/bersapaan_pengguna.dart';

void main() {
  group('pilihNamaTampil', () {
    test('pakai nama lengkap dari Google kalau ada', () {
      expect(
        pilihNamaTampil(namaGoogle: 'Muhammad Zulhamuddin', email: 'a@b.com'),
        'Muhammad Zulhamuddin',
      );
    });

    test('pakai bagian email sebelum @ kalau nama kosong', () {
      expect(
        pilihNamaTampil(namaGoogle: null, email: 'zulhamuddin@gmail.com'),
        'Zulhamuddin',
      );
    });

    test('nama yang hanya spasi diperlakukan sebagai tidak ada', () {
      expect(
        pilihNamaTampil(namaGoogle: '   ', email: 'zulhamuddin@gmail.com'),
        'Zulhamuddin',
      );
    });

    test('tanpa nama dan tanpa email tidak menampilkan apa pun', () {
      expect(pilihNamaTampil(namaGoogle: null, email: null), isNull);
    });

    test('email tanpa @ dianggap tidak punya nama', () {
      expect(pilihNamaTampil(namaGoogle: null, email: 'bukanemail'), isNull);
    });
  });

  group('rapikanNama', () {
    test('memecah titik menjadi spasi dan menkapitalkan tiap kata', () {
      expect(rapikanNama('muhammad.zulh.amuddin'), 'Muhammad Zulh Amuddin');
    });

    test('memecah garis bawah', () {
      expect(rapikanNama('siti_aisyah'), 'Siti Aisyah');
    });

    test('memecah garis penghubung', () {
      expect(rapikanNama('budi-santoso'), 'Budi Santoso');
    });

    test('menghapus angka di dalam nama', () {
      expect(rapikanNama('user123'), 'User');
      expect(rapikanNama('ahmad2020'), 'Ahmad');
    });

    test('menghapus spasi berlebih', () {
      // Spasi ikut jadi pemisah. Kalau tidak, nama yang ditulis pengguna
      // sebagai "Muhammad  Zulhamuddin" akan tampil dengan spasi ganda.
      expect(rapikanNama('  a  b  '), 'A B');
    });

    test('nama yang sudah rapi tidak berubah', () {
      expect(rapikanNama('Muhammad'), 'Muhammad');
    });

    test('seluruh karakter adalah pemisah, nama dikembalikan utuh', () {
      // Kalau semua karakter dihapus, tidak ada yang tersisa untuk
      // ditampilkan, jadi lebih baik tampilkan apa adanya daripada kosong.
      expect(rapikanNama('123'), '123');
    });

    test('huruf besar di tengah nama tidak dihapus', () {
      // Pemisah hanya titik/garis/angka. Huruf tidak boleh ikut hilang.
      expect(rapikanNama('abC'), 'Abc');
    });
  });
}