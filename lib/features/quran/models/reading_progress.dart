/// Model progres baca terakhir pengguna.
class ReadingProgress {
  const ReadingProgress({
    required this.surahId,
    required this.surahName,
    required this.verseNumber,
    this.page,
    this.juz,
    required this.readAt,
  });

  final int surahId;
  final String surahName;
  final int verseNumber;
  final int? page;
  final int? juz;
  final DateTime readAt;

  /// Buat dari map (database row).
  factory ReadingProgress.fromMap(Map<String, dynamic> map) => ReadingProgress(
        surahId: map['surahId'] as int,
        surahName: map['surahName'] as String,
        verseNumber: map['verseNumber'] as int,
        page: map['page'] as int?,
        juz: map['juz'] as int?,
        readAt: DateTime.parse(map['readAt'] as String),
      );

  /// Konversi ke map untuk database.
  Map<String, dynamic> toMap() => {
        'surahId': surahId,
        'surahName': surahName,
        'verseNumber': verseNumber,
        'page': page,
        'juz': juz,
        'readAt': readAt.toIso8601String(),
      };
}

/// Model riwayat bacaan (per sesi/per ayat yang dilalui).
class ReadingHistory {
  const ReadingHistory({
    required this.id,
    required this.surahId,
    required this.surahName,
    required this.verseNumber,
    this.page,
    this.juz,
    required this.readAt,
    this.durationSeconds,
  });

  final int id;
  final int surahId;
  final String surahName;
  final int verseNumber;
  final int? page;
  final int? juz;
  final DateTime readAt;
  final int? durationSeconds;

  /// Buat dari map (database row).
  factory ReadingHistory.fromMap(Map<String, dynamic> map) => ReadingHistory(
        id: map['id'] as int,
        surahId: map['surahId'] as int,
        surahName: map['surahName'] as String,
        verseNumber: map['verseNumber'] as int,
        page: map['page'] as int?,
        juz: map['juz'] as int?,
        readAt: DateTime.parse(map['readAt'] as String),
        durationSeconds: map['durationSeconds'] as int?,
      );

  /// Konversi ke map untuk database.
  Map<String, dynamic> toMap() => {
        'id': id,
        'surahId': surahId,
        'surahName': surahName,
        'verseNumber': verseNumber,
        'page': page,
        'juz': juz,
        'readAt': readAt.toIso8601String(),
        'durationSeconds': durationSeconds,
      };
}
