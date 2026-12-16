import 'package:intl/intl.dart';

import '../models/prayer_log.dart';
import 'prayer_local_datasource.dart';

/// Hasil progres sholat pada satu hari.
class DayProgress {
  const DayProgress(
      {required this.date, required this.completed, required this.total});

  final String date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
  int get percent => (fraction * 100).round();
}

/// Statistik ringkas.
class PrayerStatistics {
  const PrayerStatistics({
    required this.today,
    required this.week,
    required this.month,
    required this.monthPercent,
  });

  final DayProgress today;
  final DayProgress week;
  final DayProgress month;
  final int monthPercent;
}

/// Repository fitur tandai sholat. Sepenuhnya bekerja offline.
class PrayerRepository {
  PrayerRepository({PrayerLocalDatasource? datasource})
      : _datasource = datasource ?? PrayerLocalDatasource.instance;

  final PrayerLocalDatasource _datasource;

  PrayerLocalDatasource get datasource => _datasource;

  static String formatDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// Lima sholat wajib beserta waktu hari ini dari cache/payload jadwal.
  static Map<String, String> extractTimes(Map<String, dynamic>? timings) {
    if (timings == null) return {};
    final out = <String, String>{};
    for (final name in PrayerNames.all) {
      final raw = timings[PrayerNames.apiKeys[name]];
      if (raw is String) {
        final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
        if (m != null) {
          out[name] = '${m.group(1)!.padLeft(2, '0')}:${m.group(2)!}';
        }
      }
    }
    return out;
  }

  /// Status kelima sholat pada [date]. Baris yang belum ada berarti 'belum ditandai'.
  Future<Map<String, PrayerLog>> statusForDate(DateTime date) async {
    final key = formatDate(date);
    final logs = await _datasource.logsForDate(key);
    final byName = {for (final l in logs) l.prayerName: l};
    return {
      for (final name in PrayerNames.all)
        name: byName[name] ??
            PrayerLog(
                date: key, prayerName: name, status: PrayerStatus.unmarked),
    };
  }

  /// Tandai sudah sholat (dilakukan manual oleh pengguna, tidak otomatis).
  Future<PrayerLog> markCompleted({
    required DateTime date,
    required String prayerName,
    String prayerTime = '',
  }) async {
    final key = formatDate(date);
    final now = DateTime.now();
    await _datasource.upsertLog(
      date: key,
      prayerName: prayerName,
      prayerTime: prayerTime,
      status: PrayerStatus.completed,
      completedAt: now,
    );
    return PrayerLog(
      date: key,
      prayerName: prayerName,
      prayerTime: prayerTime,
      completed: true,
      completedAt: now,
      status: PrayerStatus.completed,
    );
  }

  /// Batalkan tandaan (pengguna salah menekan tombol).
  Future<PrayerLog> cancelMark({
    required DateTime date,
    required String prayerName,
    String prayerTime = '',
  }) async {
    final key = formatDate(date);
    await _datasource.upsertLog(
      date: key,
      prayerName: prayerName,
      prayerTime: prayerTime,
      status: PrayerStatus.cancelled,
      completedAt: null,
    );
    return PrayerLog(
      date: key,
      prayerName: prayerName,
      prayerTime: prayerTime,
      completed: false,
      status: PrayerStatus.cancelled,
    );
  }

  /// Progres hari ini: 2/5 dst.
  Future<DayProgress> todayProgress() => progressFor(DateTime.now());

  Future<DayProgress> progressFor(DateTime date) async {
    final status = await statusForDate(date);
    final done = status.values.where((s) => s.isDone).length;
    return DayProgress(
      date: formatDate(date),
      completed: done,
      total: PrayerNames.total,
    );
  }

  /// Riwayat per tanggal, terbaru di atas.
  Future<Map<String, Map<String, PrayerLog>>> history({
    required DateTime from,
    required DateTime to,
  }) async {
    final logs =
        await _datasource.logsInRange(formatDate(from), formatDate(to));
    final result = <String, Map<String, PrayerLog>>{};

    // Pastikan semua tanggal pada rentang tampil walau belum ada tandaan.
    var cursor = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    while (!cursor.isAfter(end)) {
      final key = formatDate(cursor);
      result[key] = {
        for (final name in PrayerNames.all)
          name: PrayerLog(
              date: key, prayerName: name, status: PrayerStatus.unmarked),
      };
      cursor = cursor.add(const Duration(days: 1));
    }

    for (final log in logs) {
      result[log.date]?[log.prayerName] = log;
    }
    return result;
  }

  /// Jumlah sholat selesai per hari dalam minggu berjalan (Senin..Minggu).
  ///
  /// Hari yang belum terlewat diberi total 0 supaya batangnya tidak tampak
  /// "gagal" padahal waktunya belum tiba.
  Future<List<DayProgress>> weeklyBars() async {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final senin = hariIni.subtract(Duration(days: hariIni.weekday - 1));
    final logs = await _datasource.logsInRange(
      formatDate(senin),
      formatDate(hariIni),
    );

    final selesaiPerHari = <String, int>{};
    for (final log in logs) {
      if (log.isDone) {
        selesaiPerHari[log.date] = (selesaiPerHari[log.date] ?? 0) + 1;
      }
    }

    return List.generate(7, (i) {
      final tanggal = DateTime(senin.year, senin.month, senin.day + i);
      final sudahLewat = !tanggal.isAfter(hariIni);
      return DayProgress(
        date: formatDate(tanggal),
        completed: sudahLewat ? (selesaiPerHari[formatDate(tanggal)] ?? 0) : 0,
        total: sudahLewat ? PrayerNames.total : 0,
      );
    });
  }

  /// Statistik hari ini, minggu ini, dan bulan ini.
  Future<PrayerStatistics> statistics() async {
    final now = DateTime.now();
    final today = await progressFor(now);

    // Minggu: Senin..Minggu (7 hari × 5 sholat = 35)
    final weekday = now.weekday; // 1 = Senin
    final weekStart = DateTime(now.year, now.month, now.day - (weekday - 1));
    final weekEnd =
        DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    final weekLogs = await _datasource.logsInRange(
      formatDate(weekStart),
      formatDate(weekEnd.isAfter(now) ? now : weekEnd),
    );
    final weekCompleted = weekLogs.where((l) => l.isDone).length;
    // Pembagi harus hari yang SUDAH lewat, bukan seluruh periode. Dulu
    // pembaginya 7 hari penuh sementara pembilang hanya sampai hari ini, jadi
    // Senin yang 5/5 lengkap tetap tampil "5 / 35" = 14%.
    final weekTotal = weekday * PrayerNames.total;

    // Bulan berjalan (hari dalam bulan × 5 sholat).
    final monthStart = DateTime(now.year, now.month, 1);
    final monthLogs = await _datasource.logsInRange(
      formatDate(monthStart),
      formatDate(now),
    );
    final monthCompleted = monthLogs.where((l) => l.isDone).length;
    // Sama seperti minggu: hanya hari yang sudah terlewat.
    final monthTotal = now.day * PrayerNames.total;

    return PrayerStatistics(
      today: today,
      week: DayProgress(
        date: 'week',
        completed: weekCompleted,
        total: weekTotal,
      ),
      month: DayProgress(
        date: 'month',
        completed: monthCompleted,
        total: monthTotal,
      ),
      monthPercent:
          monthTotal == 0 ? 0 : ((monthCompleted / monthTotal) * 100).round(),
    );
  }
}
