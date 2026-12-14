// Skrip verifikasi sekali pakai: membandingkan HijriDate dengan nilai acuan
// yang diambil dari API Aladhan. Jalankan: dart run tool/verify_hijri.dart
import '../lib/core/hijri_date.dart';

/// Nilai acuan (hari, bulan, tahun) dari api.aladhan.com/v1/gToH.
final List<List<Object>> acuan = [
  // tanggal Masehi -> [hari, bulan, tahun] Hijri
  [DateTime(2012, 1, 5), 11, 2, 1433],
  [DateTime(2013, 6, 7), 28, 7, 1434],
  [DateTime(2014, 11, 8), 15, 1, 1436],
  [DateTime(2016, 3, 2), 22, 5, 1437],
  [DateTime(2018, 8, 1), 19, 11, 1439],
  [DateTime(2019, 9, 19), 20, 1, 1441],
  [DateTime(2020, 9, 8), 20, 1, 1442],
  [DateTime(2021, 8, 28), 20, 1, 1443],
  [DateTime(2022, 8, 10), 12, 1, 1444],
  [DateTime(2023, 7, 19), 1, 1, 1445],
  [DateTime(2024, 4, 1), 22, 9, 1445],
  [DateTime(2024, 7, 7), 1, 1, 1446],
  [DateTime(2025, 6, 26), 1, 1, 1447],
  [DateTime(2026, 2, 18), 1, 9, 1447],
  [DateTime(2026, 9, 30), 19, 4, 1448],
];

void main() {
  var lolos = 0;
  var gagal = 0;
  for (final a in acuan) {
    final g = a[0] as DateTime;
    final h = HijriDate.fromGregorian(g);
    final benar = h.day == a[1] && h.month == a[2] && h.year == a[3];
    if (benar) {
      lolos++;
    } else {
      gagal++;
      print('GAGAL ${g.toIso8601String().substring(0, 10)}: '
          'dapat ${h.label} ($h.day/$h.month/$h.year), '
          'harapan ${a[1]}/${a[2]}/${a[3]}');
    }
  }
  print('---');
  print('Lolos : $lolos / ${acuan.length}');
  print('Gagal : $gagal');
  print('Hari ini : ${HijriDate.fromGregorian(DateTime(2026, 9, 30)).label}');
}
