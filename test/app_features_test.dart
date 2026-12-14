import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/app_features.dart';

void main() {
  test('Masjid Terdekat sudah dihapus dari registry dan pencarian', () {
    expect(
      AppFeatures.all.any((fitur) => fitur.route == '/masjid-terdekat'),
      isFalse,
    );
    expect(AppFeatures.search('masjid'), isEmpty);
    expect(AppFeatures.search('terdekat'), isEmpty);
  });

  test('grup Bantuan sudah dihapus dari registry', () {
    const tersembunyi = AppFeatures.tersembunyi;
    expect(tersembunyi, contains('Lanjut Baca'));

    for (final judul in tersembunyi) {
      expect(AppFeatures.tampil.any((f) => f.title == judul), isFalse);
    }
    expect(AppFeatures.all.any((f) => f.route == '/backup'), isFalse);
    expect(AppFeatures.all.any((f) => f.route == '/about'), isFalse);
  });

  test('pencarian tidak mengembalikan fitur yang dihapus', () {
    expect(AppFeatures.search('lanjut baca'), isEmpty);
    expect(AppFeatures.search('bantuan'), isEmpty);
    expect(AppFeatures.search('privasi'), isEmpty);
  });
}
