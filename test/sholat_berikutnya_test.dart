import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/home/sholat_berikutnya.dart';

/// Tes untuk perhitungan sholat berikutnya di kartu sapaan beranda.
///
/// Fungsinya murni dan tidak memanggil jam internal, jadi hasilnya bisa
/// diperiksa dengan waktu tetap.
void main() {
  // Map waktu dengan semua lima waktu, supaya pengujian tidak bergantung
  // pada data nyata.
  final lengkap = <String, String>{
    'Subuh': '04:56',
    'Dzuhur': '12:15',
    'Ashar': '15:27',
    'Maghrib': '18:18',
    'Isya': '19:27',
  };

  // Tanggal hanya dipakai sebagai tempat menempelnya jam, jadi nilai
  // tanggalnya sendiri tidak penting.
  DateTime pada(int jam, [int menit = 0]) =>
      DateTime(2026, 9, 30, jam, menit);

  group('menentukan sholat berikutnya', () {
    test('sebelum Subuh masih Subuh', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(3));
      expect(hasil, isNotNull);
      expect(hasil!.nama, 'Subuh');
      expect(hasil.jam, '04:56');
    });

    test('tepat di detik waktu sholat, bergeser ke yang berikutnya', () {
      // Penting: kalau jamnya sama persis, shaolat dikira sudah lewat.
      // Kalau tidak digeser,=user akan melihat sholat yang sedang
      // berlangsung sebagai "berikutnya" selama satu menit penuh.
      final hasil = hitungSholatBerikutnya(lengkap, pada(4, 56));
      expect(hasil!.nama, 'Dzuhur');
    });

    test('di antara dua waktu, mengambil yang terdekat', () {
      expect(hitungSholatBerikutnya(lengkap, pada(5))!.nama, 'Dzuhur');
      expect(hitungSholatBerikutnya(lengkap, pada(7))!.nama, 'Dzuhur');
      expect(hitungSholatBerikutnya(lengkap, pada(13))!.nama, 'Ashar');
      expect(hitungSholatBerikutnya(lengkap, pada(17))!.nama, 'Maghrib');
      expect(hitungSholatBerikutnya(lengkap, pada(19))!.nama, 'Isya');
    });

    test('setelah Isya tidak ada sholat berikutnya hari ini', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(23));
      expect(hasil, isNull);
    });

    test('tepat di waktu Isya juga dianggap sudah lewat', () {
      expect(hitungSholatBerikutnya(lengkap, pada(19, 27)), isNull);
    });
  });

  group('sisa waktu', () {
    test('dihitung benar untuk jam dan menit', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(15))!;
      expect(hasil.nama, 'Ashar');
      expect(hasil.sisa.inHours, 0);
      expect(hasil.sisa.inMinutes, 27);
      expect(hasil.sisaTerbaca, '27 menit lagi');
    });

    test('menyebut jam dan menit sekaligus', () {
      // 04:56 - 02:44 = 2 jam 12 menit.
      // Duration.inMinutes adalah total menit, jadi bagian menit diambil
      // dengan remainder, sama seperti di kode.
      final hasil = hitungSholatBerikutnya(lengkap, pada(2, 44))!;
      expect(hasil.sisa.inHours, 2);
      expect(hasil.sisa.inMinutes, 132);
      expect(hasil.sisa.inMinutes.remainder(60), 12);
      expect(hasil.sisaTerbaca, '2 jam 12 menit lagi');
    });

    test('jam tepat tanpa menit disebut jadi satu jam', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(2, 56))!;
      expect(hasil.sisaTerbaca, '2 jam lagi');
    });

    test('sisa satu menit dibaca sebagai sebentar lagi', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(4, 55))!;
      expect(hasil.sisa.inMinutes, 1);
      expect(hasil.sisaTerbaca, 'sebentar lagi');
    });

    test('versi pendek tetap memuat jam dan menit', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(2, 44))!;
      expect(hasil.sisaSingkat, '2j 12m lagi');
    });

    test('versi pendek untuk sisa di bawah satu jam', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(15))!;
      expect(hasil.sisaSingkat, '27m lagi');
    });

    test('versi pendek untuk jam tepat', () {
      final hasil = hitungSholatBerikutnya(lengkap, pada(2, 56))!;
      expect(hasil.sisaSingkat, '2j lagi');
    });
  });

  group('data rusak tidak boleh membuat kartu kosong', () {
    test('jadwal kosong menghasilkan null', () {
      expect(hitungSholatBerikutnya({}, pada(10)), isNull);
    });

    test('nilai kosong dilewati', () {
      final rusak = <String, String>{'Subuh': '', 'Dzuhur': '12:15'};
      expect(hitungSholatBerikutnya(rusak, pada(10))!.nama, 'Dzuhur');
    });

    test('format salah dilewati, bukan membuat seluruh hasil null', () {
      final rusak = <String, String>{
        'Subuh': 'bukan jam',
        'Dzuhur': '12:15',
        'Ashar': '99:99',
      };
      final hasil = hitungSholatBerikutnya(rusak, pada(10));
      expect(hasil!.nama, 'Dzuhur');
    });

    test('nilai null dan key hilang keduanya aman', () {
      final setengah = <String, String>{'Ashar': '15:27'};
      // Subuh dan Dzuhur tidak ada di map, jadi yang dipakai Ashar.
      expect(hitungSholatBerikutnya(setengah, pada(10))!.nama, 'Ashar');
    });
  });
}
