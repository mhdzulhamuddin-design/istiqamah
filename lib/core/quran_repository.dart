import 'quran_data.dart';

class QuranRepository {
  static Future<void> init() async {
    await QuranData.load();
  }

  static List<SurahInfo> get surahs => QuranData.surahs;

  static List<VerseInfo> verses(int surahId) => QuranData.verses[surahId] ?? [];

  static SurahInfo? surah(int id) {
    try {
      return QuranData.surahs.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<SurahInfo> search(String query) {
    final q = query.toLowerCase();
    return QuranData.surahs
        .where((s) =>
            s.latin.toLowerCase().contains(q) ||
            s.arabic.contains(query) ||
            s.meaning.toLowerCase().contains(q) ||
            '${s.id}'.contains(q))
        .toList();
  }

  /// Get global ayah number (1-6236) for audio URL
  static int getGlobalAyahNumber(int surahId, int ayahInSurah) {
    int total = 0;
    for (var s in QuranData.surahs) {
      if (s.id == surahId) {
        return total + ayahInSurah;
      }
      total += s.verses;
    }
    return ayahInSurah;
  }

  /// Get audio URL for a specific ayah (Misyari Rashid Alafasy)
  static String getAudioUrl(int surahId, int ayahInSurah) {
    final globalNum = getGlobalAyahNumber(surahId, ayahInSurah);
    return 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$globalNum.mp3';
  }

  /// Get audio URL for a full surah (Misyari Rashid Alafasy)
  static String getSurahAudioUrl(int surahId) {
    final globalNum = getGlobalAyahNumber(surahId, 1);
    return 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$globalNum.mp3';
  }
}
