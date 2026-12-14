import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/quran/data/catatan_ayat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    // Reset cache statis antar tes.
    CatatanAyatService.versi.value = 0;
    await CatatanAyatService.muat();
  });

  test('simpan, baca, lalu hapus catatan ayat', () async {
    await CatatanAyatService.simpan(2, 255, '  Renungan pertama  ');

    final tersimpan = CatatanAyatService.untuk(2, 255);
    expect(tersimpan, isNotNull);
    expect(tersimpan!.teks, 'Renungan pertama');
    expect(CatatanAyatService.semua(), hasLength(1));

    await CatatanAyatService.hapus(2, 255);
    expect(CatatanAyatService.untuk(2, 255), isNull);
    expect(CatatanAyatService.semua(), isEmpty);
  });

  test('catatan kosong dianggap penghapus', () async {
    await CatatanAyatService.simpan(1, 1, 'Catatan');
    await CatatanAyatService.simpan(1, 1, '   ');
    expect(CatatanAyatService.untuk(1, 1), isNull);
  });
}
