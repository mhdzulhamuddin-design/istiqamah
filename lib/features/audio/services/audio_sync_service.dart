import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/verse_timestamp.dart';

/// Cache timeline terukur agar sinkronisasi langsung tersedia offline
/// setelah audio pernah diputar/diunduh sekali.
class AudioSyncService {
  AudioSyncService._();

  static String cacheKey(String qariId, int bitrate, int surahId) =>
      'verse_timeline_${qariId}_${bitrate}_$surahId';

  static Future<VerseTimeline?> loadCached(
    String qariId,
    int bitrate,
    int surahId,
    int verseCount,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey(qariId, bitrate, surahId));
      if (raw == null || raw.isEmpty) return null;
      final timeline =
          VerseTimeline.fromJson(json.decode(raw) as List<dynamic>);
      // Validasi: jumlah ayat harus cocok dengan surah ini.
      if (timeline.verses.length != verseCount) return null;
      if (timeline.verses.isEmpty || timeline.verses.first.surahId != surahId) {
        return null;
      }
      return timeline;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveCached(
    String qariId,
    int bitrate,
    int surahId,
    VerseTimeline timeline,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        cacheKey(qariId, bitrate, surahId),
        json.encode(timeline.toJson()),
      );
    } catch (e) {
      // Timeline hanya cache: kalau gagal, sinkronisasi ayat dihitung ulang
      // di pemutaran berikutnya, jadi tidak fatal tapi tetap perlu terlihat
      // kalau sering terjadi.
      debugPrint('AudioSync GAGAL simpan timeline: $e');
    }
  }
}
