import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/prayer/data/wilayah_lokasi.dart';

/// Pemilih lokasi harus mencakup seluruh kabupaten/kota dan kecamatan, tidak
/// hanya daftar kota yang ditulis manual.
void main() {
  test('daftar wilayah mencakup ribuan kecamatan', () {
    final semua = WilayahLokasi(const []).semua();
    expect(semua.length, greaterThan(5000));
    expect(semua.any((l) => l.nama.toLowerCase().contains('gambir')), isTrue);
  });

  test('setiap pilihan punya koordinat yang bisa dipakai Aladhan', () {
    final semua = WilayahLokasi(const []).semua();
    for (final lokasi in semua.take(50)) {
      expect(lokasi.lat, inInclusiveRange(-90, 90));
      expect(lokasi.lng, inInclusiveRange(-180, 180));
    }
  });

  test('koordinat lama dipakai untuk kabupaten yang dikenal', () {
    final semua = WilayahLokasi([
      {'name': 'Jakarta', 'lat': -6.2088, 'lng': 106.8456},
    ]).semua();
    final jakarta = semua.firstWhere(
      (l) => l.nama.toLowerCase().contains('jakarta'),
    );
    expect(jakarta.lat, -6.2088);
    expect(jakarta.lng, 106.8456);
  });
}
