/// Batas waktu satu ayat dalam audio surah (milidetik).
///
/// Data ini DIUKUR dari durasi berkas audio aktual yang diputar, bukan
/// perkiraan: `startMs` ayat N = jumlah durasi seluruh berkas ayat
/// sebelumnya. Persis untuk rekaman yang dipakai.
class VerseTimestamp {
  const VerseTimestamp({
    required this.surahId,
    required this.verseNumber,
    required this.startMs,
    required this.endMs,
  });

  final int surahId;
  final int verseNumber;
  final int startMs;
  final int endMs;

  Map<String, dynamic> toJson() => {
        's': surahId,
        'v': verseNumber,
        'start': startMs,
        'end': endMs,
      };

  factory VerseTimestamp.fromJson(Map<String, dynamic> json) => VerseTimestamp(
        surahId: json['s'] as int,
        verseNumber: json['v'] as int,
        startMs: json['start'] as int,
        endMs: json['end'] as int,
      );
}

/// Timeline satu surah: daftar batas ayat + total durasi.
class VerseTimeline {
  const VerseTimeline({required this.verses});

  final List<VerseTimestamp> verses;

  int get totalMs => verses.isEmpty ? 0 : verses.last.endMs;

  /// Bangun dari daftar durasi berkas per ayat (ms), urut ayat 1..N.
  factory VerseTimeline.fromDurations(
    int surahId,
    List<int> durationsMs,
  ) {
    var cursor = 0;
    final list = <VerseTimestamp>[];
    for (var i = 0; i < durationsMs.length; i++) {
      final d = durationsMs[i];
      list.add(VerseTimestamp(
        surahId: surahId,
        verseNumber: i + 1,
        startMs: cursor,
        endMs: cursor + d,
      ));
      cursor += d;
    }
    return VerseTimeline(verses: list);
  }

  /// Ayat yang sedang berbunyi pada [positionMs], atau null bila di luar
  /// bagian yang terukur. Pencarian biner: O(log N).
  int? ayahAt(int positionMs) {
    if (verses.isEmpty || positionMs < 0) return null;
    var lo = 0;
    var hi = verses.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final v = verses[mid];
      if (positionMs < v.startMs) {
        hi = mid - 1;
      } else if (positionMs >= v.endMs) {
        lo = mid + 1;
      } else {
        return v.verseNumber;
      }
    }
    return null;
  }

  List<Map<String, dynamic>> toJson() => [for (final v in verses) v.toJson()];

  factory VerseTimeline.fromJson(List<dynamic> json) => VerseTimeline(
        verses: [
          for (final e in json)
            VerseTimestamp.fromJson(Map<String, dynamic>.from(e)),
        ],
      );
}
