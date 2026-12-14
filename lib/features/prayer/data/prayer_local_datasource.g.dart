// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_local_datasource.dart';

// ignore_for_file: type=lint
class $PrayerLogsTable extends PrayerLogs
    with TableInfo<$PrayerLogsTable, PrayerLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _prayerNameMeta =
      const VerificationMeta('prayerName');
  @override
  late final GeneratedColumn<String> prayerName = GeneratedColumn<String>(
      'prayer_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _prayerTimeMeta =
      const VerificationMeta('prayerTime');
  @override
  late final GeneratedColumn<String> prayerTime = GeneratedColumn<String>(
      'prayer_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('unmarked'));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, prayerName, prayerTime, completed, status, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_logs';
  @override
  VerificationContext validateIntegrity(Insertable<PrayerLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('prayer_name')) {
      context.handle(
          _prayerNameMeta,
          prayerName.isAcceptableOrUnknown(
              data['prayer_name']!, _prayerNameMeta));
    } else if (isInserting) {
      context.missing(_prayerNameMeta);
    }
    if (data.containsKey('prayer_time')) {
      context.handle(
          _prayerTimeMeta,
          prayerTime.isAcceptableOrUnknown(
              data['prayer_time']!, _prayerTimeMeta));
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      prayerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_name'])!,
      prayerTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_time'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
    );
  }

  @override
  $PrayerLogsTable createAlias(String alias) {
    return $PrayerLogsTable(attachedDatabase, alias);
  }
}

class PrayerLogRow extends DataClass implements Insertable<PrayerLogRow> {
  final int id;
  final String date;
  final String prayerName;
  final String prayerTime;
  final bool completed;
  final String status;
  final DateTime? completedAt;
  const PrayerLogRow(
      {required this.id,
      required this.date,
      required this.prayerName,
      required this.prayerTime,
      required this.completed,
      required this.status,
      this.completedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['prayer_name'] = Variable<String>(prayerName);
    map['prayer_time'] = Variable<String>(prayerTime);
    map['completed'] = Variable<bool>(completed);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  PrayerLogsCompanion toCompanion(bool nullToAbsent) {
    return PrayerLogsCompanion(
      id: Value(id),
      date: Value(date),
      prayerName: Value(prayerName),
      prayerTime: Value(prayerTime),
      completed: Value(completed),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory PrayerLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerLogRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      prayerName: serializer.fromJson<String>(json['prayerName']),
      prayerTime: serializer.fromJson<String>(json['prayerTime']),
      completed: serializer.fromJson<bool>(json['completed']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'prayerName': serializer.toJson<String>(prayerName),
      'prayerTime': serializer.toJson<String>(prayerTime),
      'completed': serializer.toJson<bool>(completed),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  PrayerLogRow copyWith(
          {int? id,
          String? date,
          String? prayerName,
          String? prayerTime,
          bool? completed,
          String? status,
          Value<DateTime?> completedAt = const Value.absent()}) =>
      PrayerLogRow(
        id: id ?? this.id,
        date: date ?? this.date,
        prayerName: prayerName ?? this.prayerName,
        prayerTime: prayerTime ?? this.prayerTime,
        completed: completed ?? this.completed,
        status: status ?? this.status,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
      );
  PrayerLogRow copyWithCompanion(PrayerLogsCompanion data) {
    return PrayerLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      prayerName:
          data.prayerName.present ? data.prayerName.value : this.prayerName,
      prayerTime:
          data.prayerTime.present ? data.prayerTime.value : this.prayerTime,
      completed: data.completed.present ? data.completed.value : this.completed,
      status: data.status.present ? data.status.value : this.status,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('prayerName: $prayerName, ')
          ..write('prayerTime: $prayerTime, ')
          ..write('completed: $completed, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, date, prayerName, prayerTime, completed, status, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.prayerName == this.prayerName &&
          other.prayerTime == this.prayerTime &&
          other.completed == this.completed &&
          other.status == this.status &&
          other.completedAt == this.completedAt);
}

class PrayerLogsCompanion extends UpdateCompanion<PrayerLogRow> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> prayerName;
  final Value<String> prayerTime;
  final Value<bool> completed;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  const PrayerLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.prayerName = const Value.absent(),
    this.prayerTime = const Value.absent(),
    this.completed = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  PrayerLogsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String prayerName,
    this.prayerTime = const Value.absent(),
    this.completed = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  })  : date = Value(date),
        prayerName = Value(prayerName);
  static Insertable<PrayerLogRow> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? prayerName,
    Expression<String>? prayerTime,
    Expression<bool>? completed,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (prayerName != null) 'prayer_name': prayerName,
      if (prayerTime != null) 'prayer_time': prayerTime,
      if (completed != null) 'completed': completed,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  PrayerLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? date,
      Value<String>? prayerName,
      Value<String>? prayerTime,
      Value<bool>? completed,
      Value<String>? status,
      Value<DateTime?>? completedAt}) {
    return PrayerLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      prayerName: prayerName ?? this.prayerName,
      prayerTime: prayerTime ?? this.prayerTime,
      completed: completed ?? this.completed,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (prayerName.present) {
      map['prayer_name'] = Variable<String>(prayerName.value);
    }
    if (prayerTime.present) {
      map['prayer_time'] = Variable<String>(prayerTime.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('prayerName: $prayerName, ')
          ..write('prayerTime: $prayerTime, ')
          ..write('completed: $completed, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$PrayerLocalDatabase extends GeneratedDatabase {
  _$PrayerLocalDatabase(QueryExecutor e) : super(e);
  $PrayerLocalDatabaseManager get managers => $PrayerLocalDatabaseManager(this);
  late final $PrayerLogsTable prayerLogs = $PrayerLogsTable(this);
  late final Index prayerLogsDatePrayerUnique = Index(
      'prayer_logs_date_prayer_unique',
      'CREATE UNIQUE INDEX prayer_logs_date_prayer_unique ON prayer_logs (date, prayer_name)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [prayerLogs, prayerLogsDatePrayerUnique];
}

typedef $$PrayerLogsTableCreateCompanionBuilder = PrayerLogsCompanion Function({
  Value<int> id,
  required String date,
  required String prayerName,
  Value<String> prayerTime,
  Value<bool> completed,
  Value<String> status,
  Value<DateTime?> completedAt,
});
typedef $$PrayerLogsTableUpdateCompanionBuilder = PrayerLogsCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> prayerName,
  Value<String> prayerTime,
  Value<bool> completed,
  Value<String> status,
  Value<DateTime?> completedAt,
});

class $$PrayerLogsTableFilterComposer
    extends Composer<_$PrayerLocalDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prayerTime => $composableBuilder(
      column: $table.prayerTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));
}

class $$PrayerLogsTableOrderingComposer
    extends Composer<_$PrayerLocalDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prayerTime => $composableBuilder(
      column: $table.prayerTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));
}

class $$PrayerLogsTableAnnotationComposer
    extends Composer<_$PrayerLocalDatabase, $PrayerLogsTable> {
  $$PrayerLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => column);

  GeneratedColumn<String> get prayerTime => $composableBuilder(
      column: $table.prayerTime, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);
}

class $$PrayerLogsTableTableManager extends RootTableManager<
    _$PrayerLocalDatabase,
    $PrayerLogsTable,
    PrayerLogRow,
    $$PrayerLogsTableFilterComposer,
    $$PrayerLogsTableOrderingComposer,
    $$PrayerLogsTableAnnotationComposer,
    $$PrayerLogsTableCreateCompanionBuilder,
    $$PrayerLogsTableUpdateCompanionBuilder,
    (
      PrayerLogRow,
      BaseReferences<_$PrayerLocalDatabase, $PrayerLogsTable, PrayerLogRow>
    ),
    PrayerLogRow,
    PrefetchHooks Function()> {
  $$PrayerLogsTableTableManager(
      _$PrayerLocalDatabase db, $PrayerLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> prayerName = const Value.absent(),
            Value<String> prayerTime = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
          }) =>
              PrayerLogsCompanion(
            id: id,
            date: date,
            prayerName: prayerName,
            prayerTime: prayerTime,
            completed: completed,
            status: status,
            completedAt: completedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String date,
            required String prayerName,
            Value<String> prayerTime = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
          }) =>
              PrayerLogsCompanion.insert(
            id: id,
            date: date,
            prayerName: prayerName,
            prayerTime: prayerTime,
            completed: completed,
            status: status,
            completedAt: completedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PrayerLogsTableProcessedTableManager = ProcessedTableManager<
    _$PrayerLocalDatabase,
    $PrayerLogsTable,
    PrayerLogRow,
    $$PrayerLogsTableFilterComposer,
    $$PrayerLogsTableOrderingComposer,
    $$PrayerLogsTableAnnotationComposer,
    $$PrayerLogsTableCreateCompanionBuilder,
    $$PrayerLogsTableUpdateCompanionBuilder,
    (
      PrayerLogRow,
      BaseReferences<_$PrayerLocalDatabase, $PrayerLogsTable, PrayerLogRow>
    ),
    PrayerLogRow,
    PrefetchHooks Function()>;

class $PrayerLocalDatabaseManager {
  final _$PrayerLocalDatabase _db;
  $PrayerLocalDatabaseManager(this._db);
  $$PrayerLogsTableTableManager get prayerLogs =>
      $$PrayerLogsTableTableManager(_db, _db.prayerLogs);
}
