import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/auth/validasi_sandi.dart';

void main() {
  test('sandi kuat diterima dan dapat skor penuh', () {
    const sandi = 'Istiqamah1!';
    expect(galatSandiKuat(sandi), isNull);
    expect(skorSandi(sandi), 5);
    expect(labelKekuatanSandi(5), 'Sangat kuat');
  });

  test('sandi pendek ditolak dengan alasan yang jelas', () {
    final galat = galatSandiKuat('Ab1!');
    expect(galat, isNotNull);
    expect(galat, contains('Minimal 8 karakter'));
  });

  test('sandi tanpa simbol dan kapital ditolak', () {
    final galat = galatSandiKuat('istiqamah12');
    expect(galat, contains('Ada huruf kapital'));
    expect(galat, contains('Ada simbol'));
  });

  test('sandi kosong punya pesan khusus', () {
    expect(galatSandiKuat('   '), 'Kata sandi wajib diisi.');
    expect(skorSandi(''), 0);
  });
}
