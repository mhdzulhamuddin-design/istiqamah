import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/hijri_date.dart';
import 'package:quranku/core/hijri_events.dart';

void main() {
  DateTime cariTanggal(bool Function(DateTime, int, int) cocok) {
    final awal = DateTime(2026, 1, 1);
    for (var i = 0; i < 400; i++) {
      final tanggal = DateTime(awal.year, awal.month, awal.day + i);
      final hijri = HijriDate.fromGregorian(tanggal);
      if (cocok(tanggal, hijri.month, hijri.day)) return tanggal;
    }
    throw StateError('Tanggal tidak ditemukan dalam rentang 400 hari.');
  }

  test('judulPada memakai sumber agenda yang sama dengan Beranda', () {
    final tanggal = cariTanggal((_, bulan, hari) => bulan == 1 && hari == 1);
    expect(HijriEvents.judulPada(tanggal), 'Awal Tahun Baru Hijriah');

    final asyura = cariTanggal((_, bulan, hari) => bulan == 1 && hari == 10);
    expect(HijriEvents.judulPada(asyura), 'Asyura');

    final idulFitri = cariTanggal((_, bulan, hari) => bulan == 10 && hari == 1);
    expect(HijriEvents.judulPada(idulFitri), 'Idul Fitri');
  });

  test('judulPada null pada tanggal tanpa peristiwa', () {
    final awal = DateTime(2026, 1, 1);
    DateTime? kosong;
    for (var i = 0; i < 400 && kosong == null; i++) {
      final tanggal = DateTime(awal.year, awal.month, awal.day + i);
      if (HijriEvents.judulPada(tanggal) == null) kosong = tanggal;
    }
    expect(kosong, isNotNull);
    expect(HijriEvents.judulPada(kosong!), isNull);
  });
}
