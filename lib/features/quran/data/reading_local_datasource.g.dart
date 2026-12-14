// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_local_datasource.dart';

// ignore_for_file: type=lint
class $ReadingProgressTableTable extends ReadingProgressTable
    with TableInfo<$ReadingProgressTableTable, ReadingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _surahNameMeta =
      const VerificationMeta('surahName');
  @override
  late final GeneratedColumn<String> surahName = GeneratedColumn<String>(
      'surah_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _verseNumberMeta =
      const VerificationMeta('verseNumber');
  @override
  late final GeneratedColumn<int> verseNumber = GeneratedColumn<int>(
      'verse_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
      'page', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _juzMeta = const VerificationMeta('juz');
  @override
  late final GeneratedColumn<int> juz = GeneratedColumn<int>(
      'juz', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
      'read_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [surahId, surahName, verseNumber, page, juz, readAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress_table';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingProgressRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    }
    if (data.containsKey('surah_name')) {
      context.handle(_surahNameMeta,
          surahName.isAcceptableOrUnknown(data['surah_name']!, _surahNameMeta));
    } else if (isInserting) {
      context.missing(_surahNameMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
          _verseNumberMeta,
          verseNumber.isAcceptableOrUnknown(
              data['verse_number']!, _verseNumberMeta));
    } else if (isInserting) {
      context.missing(_verseNumberMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
          _pageMeta, page.isAcceptableOrUnknown(data['page']!, _pageMeta));
    }
    if (data.containsKey('juz')) {
      context.handle(
          _juzMeta, juz.isAcceptableOrUnknown(data['juz']!, _juzMeta));
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta,
          readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surahId};
  @override
  ReadingProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressRow(
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      surahName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}surah_name'])!,
      verseNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_number'])!,
      page: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page']),
      juz: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}juz']),
      readAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}read_at'])!,
    );
  }

  @override
  $ReadingProgressTableTable createAlias(String alias) {
    return $ReadingProgressTableTable(attachedDatabase, alias);
  }
}

class ReadingProgressRow extends DataClass
    implements Insertable<ReadingProgressRow> {
  final int surahId;
  final String surahName;
  final int verseNumber;
  final int? page;
  final int? juz;
  final DateTime readAt;
  const ReadingProgressRow(
      {required this.surahId,
      required this.surahName,
      required this.verseNumber,
      this.page,
      this.juz,
      required this.readAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah_id'] = Variable<int>(surahId);
    map['surah_name'] = Variable<String>(surahName);
    map['verse_number'] = Variable<int>(verseNumber);
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    if (!nullToAbsent || juz != null) {
      map['juz'] = Variable<int>(juz);
    }
    map['read_at'] = Variable<DateTime>(readAt);
    return map;
  }

  ReadingProgressTableCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressTableCompanion(
      surahId: Value(surahId),
      surahName: Value(surahName),
      verseNumber: Value(verseNumber),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      juz: juz == null && nullToAbsent ? const Value.absent() : Value(juz),
      readAt: Value(readAt),
    );
  }

  factory ReadingProgressRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressRow(
      surahId: serializer.fromJson<int>(json['surahId']),
      surahName: serializer.fromJson<String>(json['surahName']),
      verseNumber: serializer.fromJson<int>(json['verseNumber']),
      page: serializer.fromJson<int?>(json['page']),
      juz: serializer.fromJson<int?>(json['juz']),
      readAt: serializer.fromJson<DateTime>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surahId': serializer.toJson<int>(surahId),
      'surahName': serializer.toJson<String>(surahName),
      'verseNumber': serializer.toJson<int>(verseNumber),
      'page': serializer.toJson<int?>(page),
      'juz': serializer.toJson<int?>(juz),
      'readAt': serializer.toJson<DateTime>(readAt),
    };
  }

  ReadingProgressRow copyWith(
          {int? surahId,
          String? surahName,
          int? verseNumber,
          Value<int?> page = const Value.absent(),
          Value<int?> juz = const Value.absent(),
          DateTime? readAt}) =>
      ReadingProgressRow(
        surahId: surahId ?? this.surahId,
        surahName: surahName ?? this.surahName,
        verseNumber: verseNumber ?? this.verseNumber,
        page: page.present ? page.value : this.page,
        juz: juz.present ? juz.value : this.juz,
        readAt: readAt ?? this.readAt,
      );
  ReadingProgressRow copyWithCompanion(ReadingProgressTableCompanion data) {
    return ReadingProgressRow(
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      surahName: data.surahName.present ? data.surahName.value : this.surahName,
      verseNumber:
          data.verseNumber.present ? data.verseNumber.value : this.verseNumber,
      page: data.page.present ? data.page.value : this.page,
      juz: data.juz.present ? data.juz.value : this.juz,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressRow(')
          ..write('surahId: $surahId, ')
          ..write('surahName: $surahName, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('page: $page, ')
          ..write('juz: $juz, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(surahId, surahName, verseNumber, page, juz, readAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressRow &&
          other.surahId == this.surahId &&
          other.surahName == this.surahName &&
          other.verseNumber == this.verseNumber &&
          other.page == this.page &&
          other.juz == this.juz &&
          other.readAt == this.readAt);
}

class ReadingProgressTableCompanion
    extends UpdateCompanion<ReadingProgressRow> {
  final Value<int> surahId;
  final Value<String> surahName;
  final Value<int> verseNumber;
  final Value<int?> page;
  final Value<int?> juz;
  final Value<DateTime> readAt;
  const ReadingProgressTableCompanion({
    this.surahId = const Value.absent(),
    this.surahName = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.page = const Value.absent(),
    this.juz = const Value.absent(),
    this.readAt = const Value.absent(),
  });
  ReadingProgressTableCompanion.insert({
    this.surahId = const Value.absent(),
    required String surahName,
    required int verseNumber,
    this.page = const Value.absent(),
    this.juz = const Value.absent(),
    required DateTime readAt,
  })  : surahName = Value(surahName),
        verseNumber = Value(verseNumber),
        readAt = Value(readAt);
  static Insertable<ReadingProgressRow> custom({
    Expression<int>? surahId,
    Expression<String>? surahName,
    Expression<int>? verseNumber,
    Expression<int>? page,
    Expression<int>? juz,
    Expression<DateTime>? readAt,
  }) {
    return RawValuesInsertable({
      if (surahId != null) 'surah_id': surahId,
      if (surahName != null) 'surah_name': surahName,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (page != null) 'page': page,
      if (juz != null) 'juz': juz,
      if (readAt != null) 'read_at': readAt,
    });
  }

  ReadingProgressTableCompanion copyWith(
      {Value<int>? surahId,
      Value<String>? surahName,
      Value<int>? verseNumber,
      Value<int?>? page,
      Value<int?>? juz,
      Value<DateTime>? readAt}) {
    return ReadingProgressTableCompanion(
      surahId: surahId ?? this.surahId,
      surahName: surahName ?? this.surahName,
      verseNumber: verseNumber ?? this.verseNumber,
      page: page ?? this.page,
      juz: juz ?? this.juz,
      readAt: readAt ?? this.readAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (surahName.present) {
      map['surah_name'] = Variable<String>(surahName.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<int>(verseNumber.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (juz.present) {
      map['juz'] = Variable<int>(juz.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressTableCompanion(')
          ..write('surahId: $surahId, ')
          ..write('surahName: $surahName, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('page: $page, ')
          ..write('juz: $juz, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingHistoryTableTable extends ReadingHistoryTable
    with TableInfo<$ReadingHistoryTableTable, ReadingHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingHistoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _surahNameMeta =
      const VerificationMeta('surahName');
  @override
  late final GeneratedColumn<String> surahName = GeneratedColumn<String>(
      'surah_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _verseNumberMeta =
      const VerificationMeta('verseNumber');
  @override
  late final GeneratedColumn<int> verseNumber = GeneratedColumn<int>(
      'verse_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
      'page', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _juzMeta = const VerificationMeta('juz');
  @override
  late final GeneratedColumn<int> juz = GeneratedColumn<int>(
      'juz', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
      'read_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _durationSecondsMeta =
      const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
      'duration_seconds', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, surahId, surahName, verseNumber, page, juz, readAt, durationSeconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_history_table';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingHistoryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('surah_name')) {
      context.handle(_surahNameMeta,
          surahName.isAcceptableOrUnknown(data['surah_name']!, _surahNameMeta));
    } else if (isInserting) {
      context.missing(_surahNameMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
          _verseNumberMeta,
          verseNumber.isAcceptableOrUnknown(
              data['verse_number']!, _verseNumberMeta));
    } else if (isInserting) {
      context.missing(_verseNumberMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
          _pageMeta, page.isAcceptableOrUnknown(data['page']!, _pageMeta));
    }
    if (data.containsKey('juz')) {
      context.handle(
          _juzMeta, juz.isAcceptableOrUnknown(data['juz']!, _juzMeta));
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta,
          readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
          _durationSecondsMeta,
          durationSeconds.isAcceptableOrUnknown(
              data['duration_seconds']!, _durationSecondsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingHistoryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      surahName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}surah_name'])!,
      verseNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_number'])!,
      page: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page']),
      juz: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}juz']),
      readAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}read_at'])!,
      durationSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_seconds']),
    );
  }

  @override
  $ReadingHistoryTableTable createAlias(String alias) {
    return $ReadingHistoryTableTable(attachedDatabase, alias);
  }
}

class ReadingHistoryRow extends DataClass
    implements Insertable<ReadingHistoryRow> {
  final int id;
  final int surahId;
  final String surahName;
  final int verseNumber;
  final int? page;
  final int? juz;
  final DateTime readAt;
  final int? durationSeconds;
  const ReadingHistoryRow(
      {required this.id,
      required this.surahId,
      required this.surahName,
      required this.verseNumber,
      this.page,
      this.juz,
      required this.readAt,
      this.durationSeconds});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['surah_name'] = Variable<String>(surahName);
    map['verse_number'] = Variable<int>(verseNumber);
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    if (!nullToAbsent || juz != null) {
      map['juz'] = Variable<int>(juz);
    }
    map['read_at'] = Variable<DateTime>(readAt);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    return map;
  }

  ReadingHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return ReadingHistoryTableCompanion(
      id: Value(id),
      surahId: Value(surahId),
      surahName: Value(surahName),
      verseNumber: Value(verseNumber),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      juz: juz == null && nullToAbsent ? const Value.absent() : Value(juz),
      readAt: Value(readAt),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
    );
  }

  factory ReadingHistoryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      surahName: serializer.fromJson<String>(json['surahName']),
      verseNumber: serializer.fromJson<int>(json['verseNumber']),
      page: serializer.fromJson<int?>(json['page']),
      juz: serializer.fromJson<int?>(json['juz']),
      readAt: serializer.fromJson<DateTime>(json['readAt']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'surahName': serializer.toJson<String>(surahName),
      'verseNumber': serializer.toJson<int>(verseNumber),
      'page': serializer.toJson<int?>(page),
      'juz': serializer.toJson<int?>(juz),
      'readAt': serializer.toJson<DateTime>(readAt),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
    };
  }

  ReadingHistoryRow copyWith(
          {int? id,
          int? surahId,
          String? surahName,
          int? verseNumber,
          Value<int?> page = const Value.absent(),
          Value<int?> juz = const Value.absent(),
          DateTime? readAt,
          Value<int?> durationSeconds = const Value.absent()}) =>
      ReadingHistoryRow(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        surahName: surahName ?? this.surahName,
        verseNumber: verseNumber ?? this.verseNumber,
        page: page.present ? page.value : this.page,
        juz: juz.present ? juz.value : this.juz,
        readAt: readAt ?? this.readAt,
        durationSeconds: durationSeconds.present
            ? durationSeconds.value
            : this.durationSeconds,
      );
  ReadingHistoryRow copyWithCompanion(ReadingHistoryTableCompanion data) {
    return ReadingHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      surahName: data.surahName.present ? data.surahName.value : this.surahName,
      verseNumber:
          data.verseNumber.present ? data.verseNumber.value : this.verseNumber,
      page: data.page.present ? data.page.value : this.page,
      juz: data.juz.present ? data.juz.value : this.juz,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryRow(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('surahName: $surahName, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('page: $page, ')
          ..write('juz: $juz, ')
          ..write('readAt: $readAt, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, surahId, surahName, verseNumber, page, juz, readAt, durationSeconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingHistoryRow &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.surahName == this.surahName &&
          other.verseNumber == this.verseNumber &&
          other.page == this.page &&
          other.juz == this.juz &&
          other.readAt == this.readAt &&
          other.durationSeconds == this.durationSeconds);
}

class ReadingHistoryTableCompanion extends UpdateCompanion<ReadingHistoryRow> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<String> surahName;
  final Value<int> verseNumber;
  final Value<int?> page;
  final Value<int?> juz;
  final Value<DateTime> readAt;
  final Value<int?> durationSeconds;
  const ReadingHistoryTableCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.surahName = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.page = const Value.absent(),
    this.juz = const Value.absent(),
    this.readAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
  });
  ReadingHistoryTableCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required String surahName,
    required int verseNumber,
    this.page = const Value.absent(),
    this.juz = const Value.absent(),
    required DateTime readAt,
    this.durationSeconds = const Value.absent(),
  })  : surahId = Value(surahId),
        surahName = Value(surahName),
        verseNumber = Value(verseNumber),
        readAt = Value(readAt);
  static Insertable<ReadingHistoryRow> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<String>? surahName,
    Expression<int>? verseNumber,
    Expression<int>? page,
    Expression<int>? juz,
    Expression<DateTime>? readAt,
    Expression<int>? durationSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (surahName != null) 'surah_name': surahName,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (page != null) 'page': page,
      if (juz != null) 'juz': juz,
      if (readAt != null) 'read_at': readAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
    });
  }

  ReadingHistoryTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<String>? surahName,
      Value<int>? verseNumber,
      Value<int?>? page,
      Value<int?>? juz,
      Value<DateTime>? readAt,
      Value<int?>? durationSeconds}) {
    return ReadingHistoryTableCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      surahName: surahName ?? this.surahName,
      verseNumber: verseNumber ?? this.verseNumber,
      page: page ?? this.page,
      juz: juz ?? this.juz,
      readAt: readAt ?? this.readAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (surahName.present) {
      map['surah_name'] = Variable<String>(surahName.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<int>(verseNumber.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (juz.present) {
      map['juz'] = Variable<int>(juz.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('surahName: $surahName, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('page: $page, ')
          ..write('juz: $juz, ')
          ..write('readAt: $readAt, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }
}

class $BookmarkTableTable extends BookmarkTable
    with TableInfo<$BookmarkTableTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarkTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _verseNumberMeta =
      const VerificationMeta('verseNumber');
  @override
  late final GeneratedColumn<int> verseNumber = GeneratedColumn<int>(
      'verse_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [surahId, verseNumber, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmark_table';
  @override
  VerificationContext validateIntegrity(Insertable<BookmarkRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
          _verseNumberMeta,
          verseNumber.isAcceptableOrUnknown(
              data['verse_number']!, _verseNumberMeta));
    } else if (isInserting) {
      context.missing(_verseNumberMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surahId, verseNumber};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      verseNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_number'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookmarkTableTable createAlias(String alias) {
    return $BookmarkTableTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final int surahId;
  final int verseNumber;
  final DateTime createdAt;
  const BookmarkRow(
      {required this.surahId,
      required this.verseNumber,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah_id'] = Variable<int>(surahId);
    map['verse_number'] = Variable<int>(verseNumber);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarkTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarkTableCompanion(
      surahId: Value(surahId),
      verseNumber: Value(verseNumber),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      surahId: serializer.fromJson<int>(json['surahId']),
      verseNumber: serializer.fromJson<int>(json['verseNumber']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surahId': serializer.toJson<int>(surahId),
      'verseNumber': serializer.toJson<int>(verseNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkRow copyWith({int? surahId, int? verseNumber, DateTime? createdAt}) =>
      BookmarkRow(
        surahId: surahId ?? this.surahId,
        verseNumber: verseNumber ?? this.verseNumber,
        createdAt: createdAt ?? this.createdAt,
      );
  BookmarkRow copyWithCompanion(BookmarkTableCompanion data) {
    return BookmarkRow(
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      verseNumber:
          data.verseNumber.present ? data.verseNumber.value : this.verseNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('surahId: $surahId, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(surahId, verseNumber, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.surahId == this.surahId &&
          other.verseNumber == this.verseNumber &&
          other.createdAt == this.createdAt);
}

class BookmarkTableCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<int> surahId;
  final Value<int> verseNumber;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookmarkTableCompanion({
    this.surahId = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarkTableCompanion.insert({
    required int surahId,
    required int verseNumber,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : surahId = Value(surahId),
        verseNumber = Value(verseNumber),
        createdAt = Value(createdAt);
  static Insertable<BookmarkRow> custom({
    Expression<int>? surahId,
    Expression<int>? verseNumber,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surahId != null) 'surah_id': surahId,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarkTableCompanion copyWith(
      {Value<int>? surahId,
      Value<int>? verseNumber,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return BookmarkTableCompanion(
      surahId: surahId ?? this.surahId,
      verseNumber: verseNumber ?? this.verseNumber,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<int>(verseNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkTableCompanion(')
          ..write('surahId: $surahId, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ReadingLocalDatabase extends GeneratedDatabase {
  _$ReadingLocalDatabase(QueryExecutor e) : super(e);
  $ReadingLocalDatabaseManager get managers =>
      $ReadingLocalDatabaseManager(this);
  late final $ReadingProgressTableTable readingProgressTable =
      $ReadingProgressTableTable(this);
  late final $ReadingHistoryTableTable readingHistoryTable =
      $ReadingHistoryTableTable(this);
  late final $BookmarkTableTable bookmarkTable = $BookmarkTableTable(this);
  late final Index readingHistorySurahVerseReadatIdx = Index(
      'reading_history_surah_verse_readat_idx',
      'CREATE INDEX reading_history_surah_verse_readat_idx ON reading_history_table (surah_id, verse_number, read_at)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        readingProgressTable,
        readingHistoryTable,
        bookmarkTable,
        readingHistorySurahVerseReadatIdx
      ];
}

typedef $$ReadingProgressTableTableCreateCompanionBuilder
    = ReadingProgressTableCompanion Function({
  Value<int> surahId,
  required String surahName,
  required int verseNumber,
  Value<int?> page,
  Value<int?> juz,
  required DateTime readAt,
});
typedef $$ReadingProgressTableTableUpdateCompanionBuilder
    = ReadingProgressTableCompanion Function({
  Value<int> surahId,
  Value<String> surahName,
  Value<int> verseNumber,
  Value<int?> page,
  Value<int?> juz,
  Value<DateTime> readAt,
});

class $$ReadingProgressTableTableFilterComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get surahName => $composableBuilder(
      column: $table.surahName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get page => $composableBuilder(
      column: $table.page, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get juz => $composableBuilder(
      column: $table.juz, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnFilters(column));
}

class $$ReadingProgressTableTableOrderingComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahName => $composableBuilder(
      column: $table.surahName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get page => $composableBuilder(
      column: $table.page, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get juz => $composableBuilder(
      column: $table.juz, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnOrderings(column));
}

class $$ReadingProgressTableTableAnnotationComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingProgressTableTable> {
  $$ReadingProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<String> get surahName =>
      $composableBuilder(column: $table.surahName, builder: (column) => column);

  GeneratedColumn<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get juz =>
      $composableBuilder(column: $table.juz, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $$ReadingProgressTableTableTableManager extends RootTableManager<
    _$ReadingLocalDatabase,
    $ReadingProgressTableTable,
    ReadingProgressRow,
    $$ReadingProgressTableTableFilterComposer,
    $$ReadingProgressTableTableOrderingComposer,
    $$ReadingProgressTableTableAnnotationComposer,
    $$ReadingProgressTableTableCreateCompanionBuilder,
    $$ReadingProgressTableTableUpdateCompanionBuilder,
    (
      ReadingProgressRow,
      BaseReferences<_$ReadingLocalDatabase, $ReadingProgressTableTable,
          ReadingProgressRow>
    ),
    ReadingProgressRow,
    PrefetchHooks Function()> {
  $$ReadingProgressTableTableTableManager(
      _$ReadingLocalDatabase db, $ReadingProgressTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> surahId = const Value.absent(),
            Value<String> surahName = const Value.absent(),
            Value<int> verseNumber = const Value.absent(),
            Value<int?> page = const Value.absent(),
            Value<int?> juz = const Value.absent(),
            Value<DateTime> readAt = const Value.absent(),
          }) =>
              ReadingProgressTableCompanion(
            surahId: surahId,
            surahName: surahName,
            verseNumber: verseNumber,
            page: page,
            juz: juz,
            readAt: readAt,
          ),
          createCompanionCallback: ({
            Value<int> surahId = const Value.absent(),
            required String surahName,
            required int verseNumber,
            Value<int?> page = const Value.absent(),
            Value<int?> juz = const Value.absent(),
            required DateTime readAt,
          }) =>
              ReadingProgressTableCompanion.insert(
            surahId: surahId,
            surahName: surahName,
            verseNumber: verseNumber,
            page: page,
            juz: juz,
            readAt: readAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReadingProgressTableTableProcessedTableManager
    = ProcessedTableManager<
        _$ReadingLocalDatabase,
        $ReadingProgressTableTable,
        ReadingProgressRow,
        $$ReadingProgressTableTableFilterComposer,
        $$ReadingProgressTableTableOrderingComposer,
        $$ReadingProgressTableTableAnnotationComposer,
        $$ReadingProgressTableTableCreateCompanionBuilder,
        $$ReadingProgressTableTableUpdateCompanionBuilder,
        (
          ReadingProgressRow,
          BaseReferences<_$ReadingLocalDatabase, $ReadingProgressTableTable,
              ReadingProgressRow>
        ),
        ReadingProgressRow,
        PrefetchHooks Function()>;
typedef $$ReadingHistoryTableTableCreateCompanionBuilder
    = ReadingHistoryTableCompanion Function({
  Value<int> id,
  required int surahId,
  required String surahName,
  required int verseNumber,
  Value<int?> page,
  Value<int?> juz,
  required DateTime readAt,
  Value<int?> durationSeconds,
});
typedef $$ReadingHistoryTableTableUpdateCompanionBuilder
    = ReadingHistoryTableCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<String> surahName,
  Value<int> verseNumber,
  Value<int?> page,
  Value<int?> juz,
  Value<DateTime> readAt,
  Value<int?> durationSeconds,
});

class $$ReadingHistoryTableTableFilterComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingHistoryTableTable> {
  $$ReadingHistoryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get surahName => $composableBuilder(
      column: $table.surahName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get page => $composableBuilder(
      column: $table.page, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get juz => $composableBuilder(
      column: $table.juz, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnFilters(column));
}

class $$ReadingHistoryTableTableOrderingComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingHistoryTableTable> {
  $$ReadingHistoryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahName => $composableBuilder(
      column: $table.surahName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get page => $composableBuilder(
      column: $table.page, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get juz => $composableBuilder(
      column: $table.juz, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnOrderings(column));
}

class $$ReadingHistoryTableTableAnnotationComposer
    extends Composer<_$ReadingLocalDatabase, $ReadingHistoryTableTable> {
  $$ReadingHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<String> get surahName =>
      $composableBuilder(column: $table.surahName, builder: (column) => column);

  GeneratedColumn<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get juz =>
      $composableBuilder(column: $table.juz, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds, builder: (column) => column);
}

class $$ReadingHistoryTableTableTableManager extends RootTableManager<
    _$ReadingLocalDatabase,
    $ReadingHistoryTableTable,
    ReadingHistoryRow,
    $$ReadingHistoryTableTableFilterComposer,
    $$ReadingHistoryTableTableOrderingComposer,
    $$ReadingHistoryTableTableAnnotationComposer,
    $$ReadingHistoryTableTableCreateCompanionBuilder,
    $$ReadingHistoryTableTableUpdateCompanionBuilder,
    (
      ReadingHistoryRow,
      BaseReferences<_$ReadingLocalDatabase, $ReadingHistoryTableTable,
          ReadingHistoryRow>
    ),
    ReadingHistoryRow,
    PrefetchHooks Function()> {
  $$ReadingHistoryTableTableTableManager(
      _$ReadingLocalDatabase db, $ReadingHistoryTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingHistoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingHistoryTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingHistoryTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<String> surahName = const Value.absent(),
            Value<int> verseNumber = const Value.absent(),
            Value<int?> page = const Value.absent(),
            Value<int?> juz = const Value.absent(),
            Value<DateTime> readAt = const Value.absent(),
            Value<int?> durationSeconds = const Value.absent(),
          }) =>
              ReadingHistoryTableCompanion(
            id: id,
            surahId: surahId,
            surahName: surahName,
            verseNumber: verseNumber,
            page: page,
            juz: juz,
            readAt: readAt,
            durationSeconds: durationSeconds,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required String surahName,
            required int verseNumber,
            Value<int?> page = const Value.absent(),
            Value<int?> juz = const Value.absent(),
            required DateTime readAt,
            Value<int?> durationSeconds = const Value.absent(),
          }) =>
              ReadingHistoryTableCompanion.insert(
            id: id,
            surahId: surahId,
            surahName: surahName,
            verseNumber: verseNumber,
            page: page,
            juz: juz,
            readAt: readAt,
            durationSeconds: durationSeconds,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReadingHistoryTableTableProcessedTableManager = ProcessedTableManager<
    _$ReadingLocalDatabase,
    $ReadingHistoryTableTable,
    ReadingHistoryRow,
    $$ReadingHistoryTableTableFilterComposer,
    $$ReadingHistoryTableTableOrderingComposer,
    $$ReadingHistoryTableTableAnnotationComposer,
    $$ReadingHistoryTableTableCreateCompanionBuilder,
    $$ReadingHistoryTableTableUpdateCompanionBuilder,
    (
      ReadingHistoryRow,
      BaseReferences<_$ReadingLocalDatabase, $ReadingHistoryTableTable,
          ReadingHistoryRow>
    ),
    ReadingHistoryRow,
    PrefetchHooks Function()>;
typedef $$BookmarkTableTableCreateCompanionBuilder = BookmarkTableCompanion
    Function({
  required int surahId,
  required int verseNumber,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$BookmarkTableTableUpdateCompanionBuilder = BookmarkTableCompanion
    Function({
  Value<int> surahId,
  Value<int> verseNumber,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$BookmarkTableTableFilterComposer
    extends Composer<_$ReadingLocalDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$BookmarkTableTableOrderingComposer
    extends Composer<_$ReadingLocalDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$BookmarkTableTableAnnotationComposer
    extends Composer<_$ReadingLocalDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get verseNumber => $composableBuilder(
      column: $table.verseNumber, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarkTableTableTableManager extends RootTableManager<
    _$ReadingLocalDatabase,
    $BookmarkTableTable,
    BookmarkRow,
    $$BookmarkTableTableFilterComposer,
    $$BookmarkTableTableOrderingComposer,
    $$BookmarkTableTableAnnotationComposer,
    $$BookmarkTableTableCreateCompanionBuilder,
    $$BookmarkTableTableUpdateCompanionBuilder,
    (
      BookmarkRow,
      BaseReferences<_$ReadingLocalDatabase, $BookmarkTableTable, BookmarkRow>
    ),
    BookmarkRow,
    PrefetchHooks Function()> {
  $$BookmarkTableTableTableManager(
      _$ReadingLocalDatabase db, $BookmarkTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarkTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarkTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarkTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> surahId = const Value.absent(),
            Value<int> verseNumber = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BookmarkTableCompanion(
            surahId: surahId,
            verseNumber: verseNumber,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int surahId,
            required int verseNumber,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BookmarkTableCompanion.insert(
            surahId: surahId,
            verseNumber: verseNumber,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BookmarkTableTableProcessedTableManager = ProcessedTableManager<
    _$ReadingLocalDatabase,
    $BookmarkTableTable,
    BookmarkRow,
    $$BookmarkTableTableFilterComposer,
    $$BookmarkTableTableOrderingComposer,
    $$BookmarkTableTableAnnotationComposer,
    $$BookmarkTableTableCreateCompanionBuilder,
    $$BookmarkTableTableUpdateCompanionBuilder,
    (
      BookmarkRow,
      BaseReferences<_$ReadingLocalDatabase, $BookmarkTableTable, BookmarkRow>
    ),
    BookmarkRow,
    PrefetchHooks Function()>;

class $ReadingLocalDatabaseManager {
  final _$ReadingLocalDatabase _db;
  $ReadingLocalDatabaseManager(this._db);
  $$ReadingProgressTableTableTableManager get readingProgressTable =>
      $$ReadingProgressTableTableTableManager(_db, _db.readingProgressTable);
  $$ReadingHistoryTableTableTableManager get readingHistoryTable =>
      $$ReadingHistoryTableTableTableManager(_db, _db.readingHistoryTable);
  $$BookmarkTableTableTableManager get bookmarkTable =>
      $$BookmarkTableTableTableManager(_db, _db.bookmarkTable);
}
