import 'package:flutter/material.dart';

/// Status tandaan sholat yang dilakukan sendiri oleh pengguna.
enum PrayerStatus {
  /// Belum ditandai apa pun.
  unmarked,

  /// Pengguna menandai sudah sholat.
  completed,

  /// Pengguna membatalkan tandaannya.
  cancelled,
}

extension PrayerStatusLabels on PrayerStatus {
  String get label => switch (this) {
        PrayerStatus.unmarked => 'Belum ditandai',
        PrayerStatus.completed => 'Sudah sholat',
        PrayerStatus.cancelled => 'Dibatalkan',
      };

  String get buttonLabel => switch (this) {
        PrayerStatus.unmarked => 'Tandai Sudah Sholat',
        PrayerStatus.completed => 'Sudah Sholat',
        PrayerStatus.cancelled => 'Tandai Sudah Sholat',
      };

  String get dbValue => switch (this) {
        PrayerStatus.unmarked => 'unmarked',
        PrayerStatus.completed => 'completed',
        PrayerStatus.cancelled => 'cancelled',
      };

  static PrayerStatus fromDb(String? value) => switch (value) {
        'completed' => PrayerStatus.completed,
        'cancelled' => PrayerStatus.cancelled,
        _ => PrayerStatus.unmarked,
      };
}

/// Satu baris tandaan sholat (satu sholat pada satu tanggal).
class PrayerLog {
  const PrayerLog({
    this.id,
    required this.date,
    required this.prayerName,
    this.prayerTime = '',
    this.completed = false,
    this.completedAt,
    this.status = PrayerStatus.unmarked,
  });

  final int? id;

  /// Tanggal dalam format `yyyy-MM-dd`.
  final String date;

  /// Nama sholat: Subuh, Dzuhur, Ashar, Maghrib, Isya.
  final String prayerName;

  /// Waktu sholat `HH:mm` (bisa kosong bila jadwal belum tersimpan).
  final String prayerTime;

  final bool completed;
  final DateTime? completedAt;
  final PrayerStatus status;

  bool get isDone => status == PrayerStatus.completed;

  PrayerLog copyWith({
    int? id,
    String? date,
    String? prayerName,
    String? prayerTime,
    bool? completed,
    DateTime? completedAt,
    PrayerStatus? status,
  }) =>
      PrayerLog(
        id: id ?? this.id,
        date: date ?? this.date,
        prayerName: prayerName ?? this.prayerName,
        prayerTime: prayerTime ?? this.prayerTime,
        completed: completed ?? this.completed,
        completedAt: completedAt ?? this.completedAt,
        status: status ?? this.status,
      );
}

/// Daftar sholat wajib dan pembantu tampilannya.
class PrayerNames {
  static const all = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
  static const total = 5;

  /// Key waktu pada respons API Aladhan.
  static const apiKeys = {
    'Subuh': 'Fajr',
    'Dzuhur': 'Dhuhr',
    'Ashar': 'Asr',
    'Maghrib': 'Maghrib',
    'Isya': 'Isha',
  };

  static IconData icon(String name) => switch (name) {
        'Subuh' => Icons.wb_sunny_outlined,
        'Dzuhur' => Icons.wb_sunny,
        'Ashar' => Icons.wb_cloudy,
        'Maghrib' => Icons.wb_twilight,
        'Isya' => Icons.nights_stay,
        _ => Icons.mosque_outlined,
      };
}
