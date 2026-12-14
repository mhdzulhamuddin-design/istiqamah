import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'normalisasi_terjemahan.dart';

class QuranData {
  static List<SurahInfo> surahs = [];
  static Map<int, List<VerseInfo>> verses = {};
  static bool loaded = false;

  static Future<void> load() async {
    if (loaded) return;

    // Load chapters info
    final chaptersJson =
        await rootBundle.loadString('assets/data/chapters_indonesia.json');
    final List<dynamic> chaptersList = json.decode(chaptersJson);
    surahs = chaptersList.map((c) => SurahInfo.fromJson(c)).toList();

    // Muat teks Arab
    final arabJson = await rootBundle.loadString('assets/data/quran_arab.json');
    final Map<String, dynamic> arabData = json.decode(arabJson);

    // Load Indonesian translation
    final idJson =
        await rootBundle.loadString('assets/data/quran_indonesia.json');
    final Map<String, dynamic> idData = json.decode(idJson);

    // Load transliteration (Latin). Asset opsional: kalau belum ada, fitur
    // transliterasi otomatis kosong dan tidak membuat aplikasi gagal start.
    Map<String, dynamic> translitData = const {};
    try {
      final translitJson =
          await rootBundle.loadString('assets/data/quran_transliteration.json');
      translitData = json.decode(translitJson) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Transliterasi tidak termuat, fitur dimatikan: $e');
    }

    // Merge data
    for (var entry in arabData.entries) {
      final chapterNum = int.parse(entry.key);
      final List<dynamic> arabVerses = entry.value;
      final List<dynamic> idVerses = idData[entry.key] ?? [];
      final List<dynamic> translitVerses = translitData[entry.key] ?? [];

      verses[chapterNum] = [];
      for (int i = 0; i < arabVerses.length; i++) {
        final arab = arabVerses[i];
        final id = i < idVerses.length ? idVerses[i] : {};
        // Dicocokkan berdasarkan nomor ayat, bukan posisi, supaya selisih
        // urutan di sumber tidak diam-diam memindahkan teks ke ayat lain.
        final number = (arab['verse'] ?? (i + 1)) as int;
        String translit = '';
        for (final t in translitVerses) {
          if ((t['verse'] as int?) == number) {
            translit = t['text'] ?? '';
            break;
          }
        }
        verses[chapterNum]!.add(VerseInfo(
          number: number,
          arabic: arab['text'] ?? '',
          // Terjemahan di asset memuat nomor catatan kaki dari cetakan resmi
          // Kemenag, misalnya "menginfakkan6)". Dibersihkan di sini supaya
          // pengguna tidak membaca nomor yang tidak pernah punya rujukan.
          translation: normalisasiTerjemahan(id['text'] ?? ''),
          transliteration: translit,
        ));
      }
    }

    loaded = true;
  }
}

class SurahInfo {
  final int id;
  final String arabic;
  final String latin;
  final String meaning;
  final String place;
  final int verses;

  SurahInfo({
    required this.id,
    required this.arabic,
    required this.latin,
    required this.meaning,
    required this.place,
    required this.verses,
  });

  factory SurahInfo.fromJson(Map<String, dynamic> json) => SurahInfo(
        id: json['id'] ?? 0,
        arabic: json['name'] ?? '',
        latin: json['transliteration'] ?? '',
        meaning: json['translation'] ?? '',
        place: json['type'] ?? '',
        verses: json['total_verses'] ?? 0,
      );
}

class VerseInfo {
  final int number;
  final String arabic;
  final String translation;

  /// Transliterasi Latin ayat ini, mis. "Bismillaahir Rahmaanir Raheem".
  ///
  /// String kosong berarti asset transliterasi belum tersedia. Feature
  /// transliterasi harus memeriksa [_hasTransliteration] dulu - kalau tidak,
  /// ayat yang kosong akan tampil sebagai baris yang membingungkan.
  final String transliteration;

  VerseInfo({
    required this.number,
    required this.arabic,
    required this.translation,
    this.transliteration = '',
  });
}
