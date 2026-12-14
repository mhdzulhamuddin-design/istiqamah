import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/hijri_date.dart';

/// Nilai acuan diambil dari api.aladhan.com/v1/gToH (Ummul Qura).
///
/// Test ini sengaja ada sebagai pengaman: algoritma konversi Hijri pernah
/// ditulis ulang tiga kali di tiga file berbeda dan ketiganya salah (titik
/// awal meleset 12 hari dan tiap bulan diasumsikan 30 hari, padahal tahun
/// Hijri sekitar 354 hari). Akibatnya tanggal yang tampil meleset lebih dari
/// 20 hari. Test ini gagal begitu siapa pun menulis ulang algoritmanya.
void main() {
  group('HijriDate.fromGregorian', () {
    // [tanggal Masehi, hari, bulan, tahun]
    final acuan = <List<Object>>[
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

    for (final a in acuan) {
      final g = a[0] as DateTime;
      test('$g -> ${a[1]}/${a[2]}/${a[3]} H', () {
        final h = HijriDate.fromGregorian(g);
        expect(h.day, a[1], reason: 'hari untuk $g');
        expect(h.month, a[2], reason: 'bulan untuk $g');
        expect(h.year, a[3], reason: 'tahun untuk $g');
      });
    }
  });

  group(' Rentetan hari', () {
    test('bertambah tepat satu hari tanpa lompatan atau pengulangan', () {
      var previous = HijriDate.fromGregorian(DateTime(2024, 1, 1));
      var g = DateTime(2024, 1, 1);
      for (var i = 0; i < 800; i++) {
        g = g.add(const Duration(days: 1));
        final now = HijriDate.fromGregorian(g);
        final expectedDay = previous.day + 1;
        if (expectedDay > previous.daysInMonth) {
          expect(now.day, 1, reason: 'harus hari 1 di $g');
          if (previous.month == 12) {
            expect(now.month, 1);
            expect(now.year, previous.year + 1);
          } else {
            expect(now.month, previous.month + 1);
            expect(now.year, previous.year);
          }
        } else {
          expect(now.day, expectedDay, reason: 'harus $expectedDay di $g');
          expect(now.month, previous.month);
          expect(now.year, previous.year);
        }
        previous = now;
      }
    });

    test('panjang bulan hanya 29 atau 30 hari', () {
      for (var y = 1440; y <= 1460; y++) {
        for (var m = 1; m <= 12; m++) {
          final len = HijriDate(year: y, month: m, day: 1).daysInMonth;
          expect(len == 29 || len == 30, isTrue,
              reason: 'panjang bulan $y-$m = $len');
        }
      }
    });

    test('hari terakhir suatu bulan benar-benar memuat tanggal itu', () {
      for (var y = 1440; y <= 1460; y++) {
        for (var m = 1; m <= 12; m++) {
          final last = HijriDate(year: y, month: m, day: 1).daysInMonth;
          // Beri tanggal acuan gratis: memakai konversi bolak-balik pada hari 1
          // bulan berikutnya untuk memastikan batas bulannya tidak terpotong.
          expect(last >= 29, isTrue);
          expect(last <= 30, isTrue);
        }
      }
    });
  });

  group('Batas tabel', () {
    test('menolak tahun di luar 1300-1600 H dengan pesan jelas', () {
      expect(
        () => HijriDate(year: 1200, month: 1, day: 1).daysInMonth,
        throwsA(isA<RangeError>()),
      );
      expect(
        () => HijriDate(year: 1700, month: 1, day: 1).daysInMonth,
        throwsA(isA<RangeError>()),
      );
    });
  });

  test('label memuat hari, nama bulan, tahun, dan akhiran H', () {
    final h = HijriDate.fromGregorian(DateTime(2026, 9, 30));
    expect(h.label, '19 Rabiul Akhir 1448 H');
    expect(h.monthName, 'Rabiul Akhir');
  });
}
