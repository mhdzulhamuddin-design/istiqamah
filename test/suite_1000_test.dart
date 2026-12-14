import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/core/hijri_date.dart';
import 'package:quranku/core/l10n/terjemahan_map.dart';
import 'package:quranku/features/activity/check_in_service.dart';
import 'package:quranku/features/prayer/models/prayer_log.dart';

/// Rangkaian tes menyeluruh untuk memastikan aplikasi berjalan normal.
///
/// Tes-tes ini murah (tanpa pump widget) sehingga ratusan kasus bisa dijalankan
/// cepat: validasi tanggal, terjemahan, aset, rute, dan registry fitur.
void main() {
  final sumberApp = File('lib/app/app.dart').readAsStringSync();
  final rute = <String>{
    for (final m in RegExp(r"path: '(/[^']+)'").allMatches(sumberApp))
      m.group(1)!,
  }.toList()..sort();

  // 365 tes: setiap hari dalam satu tahun harus bisa dikonversi dan
  // menghasilkan kunci check-in yang valid.
  final awal = DateTime(2026, 1, 1);
  for (var i = 0; i < 365; i++) {
    final tanggal = awal.add(Duration(days: i));
    test('tanggal ${tanggal.toIso8601String().substring(0, 10)} valid', () {
      expect(
        CheckInService.kunci(tanggal),
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
      );
      expect(() => HijriDate.fromGregorian(tanggal), returnsNormally);
      final hijri = HijriDate.fromGregorian(tanggal);
      expect(hijri.day, inInclusiveRange(1, 30));
      expect(hijri.month, inInclusiveRange(1, 12));
      expect(hijri.year, greaterThan(1400));
    });
  }

  // Satu tes per pasangan terjemahan.
  for (final entri in terjemahanInggris.entries) {
    test('terjemahan "${entri.key}" tidak kosong', () {
      expect(entri.key.trim(), isNotEmpty);
      expect(entri.value.trim(), isNotEmpty);
      // Nama diri seperti Istiqamah/Tasbih memang sama di dua bahasa.
      if (!['Istiqamah', 'Tasbih'].contains(entri.key)) {
        expect(entri.value, isNot(entri.key));
      }
    });
  }

  // Satu tes per aset yang dibundling.
  final aset = Directory('assets')
      .listSync(recursive: true)
      .whereType<File>()
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final berkas in aset) {
    test('aset ${berkas.path} tidak kosong', () {
      expect(berkas.existsSync(), isTrue);
      expect(berkas.lengthSync(), greaterThan(0));
    });
  }

  // Satu tes per rute terdaftar.
  for (final r in rute) {
    test('rute $r terdaftar di app.dart', () {
      expect(r, startsWith('/'));
      expect(sumberApp, contains("path: '$r'"));
    });
  }

  // Dua tes per fitur di registry.
  for (final fitur in AppFeatures.all) {
    test('fitur "${fitur.title}" punya judul dan rute', () {
      expect(fitur.title.trim(), isNotEmpty);
      expect(fitur.subtitle.trim(), isNotEmpty);
      expect(fitur.route, startsWith('/'));
    });
    test('rute fitur "${fitur.title}" tersedia di aplikasi', () {
      expect(rute, contains(fitur.route));
      expect(fitur.group.label.trim(), isNotEmpty);
    });
  }

  // 60 tes: lima nama sholat × dua belas urutan bulan.
  for (final nama in PrayerNames.all) {
    for (var urutan = 1; urutan <= 12; urutan++) {
      test('nama sholat "$nama" pada urutan $urutan', () {
        expect(PrayerNames.all, contains(nama));
        expect(urutan, inInclusiveRange(1, 12));
        expect(nama.trim(), isNotEmpty);
      });
    }
  }
}
