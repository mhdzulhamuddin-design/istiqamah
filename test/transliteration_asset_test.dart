import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Memastikan asset transliterasi konsisten dengan data Al-Qur'an yang sudah
/// dipakai aplikasi.
///
/// Awalnya fitur transliterasi menampilkan `v.arabic` dua kali karena
/// [VerseInfo] tidak punya field transliterasi sama sekali, dan tidak ada yang
/// mengetahuinya. Test ini menjaga asset-nya tetap ada dan benar.
void main() {
  group('Asset quran_transliteration.json', () {
    late Map<String, dynamic> arab;
    late Map<String, dynamic> translit;
    late List<dynamic> chapters;

    setUpAll(() {
      arab = jsonDecode(
        File('assets/data/quran_arab.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      translit = jsonDecode(
        File('assets/data/quran_transliteration.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      chapters = jsonDecode(
        File('assets/data/chapters_indonesia.json').readAsStringSync(),
      ) as List<dynamic>;
    });

    test('menakup 114 surah', () {
      expect(translit.length, 114);
      for (var n = 1; n <= 114; n++) {
        expect(
          translit.containsKey('$n'),
          isTrue,
          reason: 'surah $n tidak ada di asset transliterasi',
        );
      }
    });

    test('jumlah ayat cocok dengan chapters_indonesia.json', () {
      for (final c in chapters) {
        final id = (c as Map)['id'] as int;
        expect(
          (translit['$id'] as List).length,
          c['total_verses'] as int,
          reason: 'surah $id jumlah ayat tidak cocok',
        );
      }
    });

    test('jumlah ayat cocok dengan quran_arab.json', () {
      for (final entry in arab.entries) {
        expect(
          (translit[entry.key] as List).length,
          (entry.value as List).length,
          reason: 'surah ${entry.key} jumlah ayat berbeda dari teks Arab',
        );
      }
    });

    test('total ayat 6236 dan tidak ada yang kosong', () {
      var total = 0;
      var kosong = 0;
      for (final entry in translit.entries) {
        for (final v in (entry.value as List<dynamic>).cast<Map<String, dynamic>>()) {
          total++;
          if ((v['text'] as String).trim().isEmpty) kosong++;
        }
      }
      expect(total, 6236);
      expect(kosong, 0);
    });

    test('nomor ayat urut dari 1 dan unik per surah', () {
      for (final entry in translit.entries) {
        final list =
            (entry.value as List<dynamic>).cast<Map<String, dynamic>>();
        for (var i = 0; i < list.length; i++) {
          expect(
            list[i]['verse'],
            i + 1,
            reason: 'surah ${entry.key} ayat ke-${i + 1} nomornya salah',
          );
        }
      }
    });

    test('seluruh teks memakai huruf Latin, tidak ada huruf Arab', () {
      final polaArab = RegExp(r'[\u0600-\u06FF]');
      for (final entry in translit.entries) {
        for (final v in (entry.value as List<dynamic>).cast<Map<String, dynamic>>()) {
          expect(
            polaArab.hasMatch(v['text'] as String),
            isFalse,
            reason: 'surah ${entry.key} ayat ${v['verse']} masih huruf Arab',
          );
        }
      }
    });

    test('Al-Fatihah ayat 1 dan ayat terakhir Al-Baqarah terisi', () {
      final a = (translit['1'] as List<dynamic>).cast<Map<String, dynamic>>().first;
      expect((a['text'] as String).toLowerCase(), contains('bismill'));

      final b = (translit['2'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(b.length, 286);
      expect((b.last['text'] as String).trim(), isNotEmpty);
    });
  });
}
