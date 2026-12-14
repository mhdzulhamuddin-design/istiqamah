import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/l10n/app_strings.dart';

void main() {
  test('label utama punya padanan bahasa Inggris', () {
    final id = AppStrings('id');
    final en = AppStrings('en');

    expect(id.beranda, 'Beranda');
    expect(en.beranda, 'Home');
    expect(id.jadwalShalat, 'Jadwal Shalat');
    expect(en.jadwalShalat, 'Prayer');
    expect(en.aksesCepat, 'Quick Access');
    expect(en.lihatSemua, 'See all');
  });

  test('sapaan mengikuti jam dan bahasa', () {
    expect(AppStrings('id').sapaanWaktu(8), 'Selamat pagi');
    expect(AppStrings('id').sapaanWaktu(20), 'Selamat malam');
    expect(AppStrings('en').sapaanWaktu(8), 'Good morning');
    expect(AppStrings('en').sapaanWaktu(20), 'Good night');
  });
}
