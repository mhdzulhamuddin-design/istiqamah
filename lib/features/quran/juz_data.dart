import '../../core/quran_repository.dart';

/// Batas awal tiap juz (mushaf Madinah) dalam bentuk [surah, ayat].
/// Juz 30 berakhir di An-Nas ayat 6.
class JuzData {
  JuzData._();

  /// [surahId, ayah] awal untuk Juz 1..30.
  static const List<List<int>> starts = [
    [1, 1], // 1
    [2, 142], // 2
    [2, 253], // 3
    [3, 93], // 4
    [4, 24], // 5
    [4, 148], // 6
    [5, 82], // 7
    [6, 111], // 8
    [7, 88], // 9
    [8, 41], // 10
    [9, 93], // 11
    [11, 6], // 12
    [12, 53], // 13
    [15, 1], // 14
    [17, 1], // 15
    [18, 75], // 16
    [21, 1], // 17
    [23, 1], // 18
    [25, 21], // 19
    [27, 56], // 20
    [29, 46], // 21
    [33, 31], // 22
    [36, 28], // 23
    [39, 32], // 24
    [41, 47], // 25
    [46, 1], // 26
    [51, 31], // 27
    [58, 1], // 28
    [67, 1], // 29
    [78, 1], // 30
  ];

  static const total = 30;

  static int startSurah(int juz) => starts[juz - 1][0];
  static int startAyah(int juz) => starts[juz - 1][1];

  /// [surahId, ayah] terakhir pada juz ini.
  static List<int> endOf(int juz) {
    if (juz < total) {
      final nextSurah = startSurah(juz + 1);
      final nextAyah = startAyah(juz + 1);
      if (nextAyah > 1) return [nextSurah, nextAyah - 1];
      // Juz berikutnya mulai di awal surah: akhir juz ini = surah sebelumnya.
      final prevSurah = QuranRepository.surah(nextSurah - 1);
      return [nextSurah - 1, prevSurah?.verses ?? 0];
    }
    return [114, 6];
  }

  static String _surahName(int id) =>
      QuranRepository.surah(id)?.latin ?? 'Surah $id';

  /// "Al-Fatihah 1".
  static String startLabel(int juz) =>
      '${_surahName(startSurah(juz))} ${startAyah(juz)}';

  /// "Al-Fatihah 1 – Al-Baqarah 141".
  static String rangeLabel(int juz) {
    final end = endOf(juz);
    return '${startLabel(juz)} – ${_surahName(end[0])} ${end[1]}';
  }

  /// Nomor juz untuk posisi tertentu, atau null bila di luar jangkauan.
  ///
  /// Dihitung dari batas awal juz pada [starts], bukan dari pembagian linear
  /// `ayat / 208`. Pembagian linear itu bukan batas mushaf, sehingga hasilnya
  /// meleset jauh: Al-Kahf ayat 75 adalah awal Juz 16, tapi pembagian linear
  /// memberitahu Juz 10. Data batasnya sudah benar di [starts], tinggal
  /// memakainya.
  static int? juzOf(int surahId, int ayah) {
    final target = QuranRepository.getGlobalAyahNumber(surahId, ayah);
    // Mundur dari juz terakhir supaya yang pertama cocok adalah juz terkecil
    // yang sudah dimulai.
    for (var i = starts.length - 1; i >= 0; i--) {
      final start =
          QuranRepository.getGlobalAyahNumber(starts[i][0], starts[i][1]);
      if (target >= start) return i + 1;
    }
    return null;
  }
}
