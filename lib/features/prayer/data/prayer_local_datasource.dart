import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/prayer_log.dart';

part 'prayer_local_datasource.g.dart';

/// Tabel riwayat tandaan sholat.
///
/// Unique constraint: satu sholat pada satu tanggal hanya boleh ada satu baris.
@TableIndex(
  name: 'prayer_logs_date_prayer_unique',
  unique: true,
  columns: {#date, #prayerName},
)
@DataClassName('PrayerLogRow')
class PrayerLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get prayerName => text()();
  TextColumn get prayerTime => text().withDefault(const Constant(''))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('unmarked'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

@DriftDatabase(tables: [PrayerLogs])
class PrayerLocalDatabase extends _$PrayerLocalDatabase {
  PrayerLocalDatabase() : super(_openConnection());

  /// Untuk pengujian.
  PrayerLocalDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createUniqueIndex();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await _createUniqueIndex();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Unique constraint: satu sholat per tanggal tidak boleh duplikat.
  Future<void> _createUniqueIndex() => customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS prayer_logs_date_prayer_unique '
        'ON prayer_logs (date, prayer_name)',
      );
}

LazyDatabase _openConnection() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'istiqamah_prayer.db'));
      return NativeDatabase.createInBackground(file);
    });

/// Akses data lokal tabel `prayer_logs` (offline, tanpa jaringan).
class PrayerLocalDatasource {
  PrayerLocalDatasource([PrayerLocalDatabase? database])
      : _db = database ?? PrayerLocalDatabase();

  /// Instensi yang dipakai seluruh aplikasi.
  ///
  /// Alasannya sama seperti di [ReadingLocalDatasource]: drift memperingatkan
  /// kalau kelas database dibuat lebih dari sekali untuk berkas yang sama,
  /// karena itu bisa merusak data lewat balapan antar koneksi.
  static final PrayerLocalDatasource instance = PrayerLocalDatasource();

  final PrayerLocalDatabase _db;

  PrayerLocalDatabase get database => _db;

  /// Semua tandaan pada satu tanggal (`yyyy-MM-dd`).
  Future<List<PrayerLog>> logsForDate(String date) async {
    final rows = await (_db.select(_db.prayerLogs)
          ..where((t) => t.date.equals(date))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map(_toModel).toList();
  }

  /// Tandaan pada rentang tanggal inklusif.
  Future<List<PrayerLog>> logsInRange(String from, String to) async {
    final rows = await (_db.select(_db.prayerLogs)
          ..where((t) =>
              t.date.isBiggerOrEqualValue(from) &
              t.date.isSmallerOrEqualValue(to))
          ..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    return rows.map(_toModel).toList();
  }

  /// Semua tandaan (untuk statistik).
  Future<List<PrayerLog>> allLogs() async {
    final rows = await (_db.select(_db.prayerLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    return rows.map(_toModel).toList();
  }

  /// Simpan/timpa tandaan sholat pada tanggal tersebut.
  ///
  /// Unique constraint `(date, prayerName)` menjamin tidak ada duplikat.
  Future<void> upsertLog({
    required String date,
    required String prayerName,
    String prayerTime = '',
    required PrayerStatus status,
    DateTime? completedAt,
  }) async {
    final completed = status == PrayerStatus.completed;
    await _db.into(_db.prayerLogs).insert(
          PrayerLogsCompanion.insert(
            date: date,
            prayerName: prayerName,
            prayerTime: Value(prayerTime),
            completed: Value(completed),
            status: Value(status.dbValue),
            completedAt: Value(completedAt),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteLog(int id) =>
      (_db.delete(_db.prayerLogs)..where((t) => t.id.equals(id))).go();

  Future<void> deleteForDate(String date) =>
      (_db.delete(_db.prayerLogs)..where((t) => t.date.equals(date))).go();

  /// Hapus seluruh riwayat tandaan sholat.
  ///
  /// Dipakai saat akun dihapus. Lihat
  /// `ReadingLocalDatasource.deleteAllSyncedData` untuk penjelasan kenapa
  /// berkas audio dan setelan sengaja tidak ikut terhapus.
  Future<void> deleteAllLogs() async {
    await _db.delete(_db.prayerLogs).go();
  }

  Future<void> close() => _db.close();

  PrayerLog _toModel(PrayerLogRow r) => PrayerLog(
        id: r.id,
        date: r.date,
        prayerName: r.prayerName,
        prayerTime: r.prayerTime,
        completed: r.completed,
        completedAt: r.completedAt,
        status: PrayerStatusLabels.fromDb(r.status),
      );
}
