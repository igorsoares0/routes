// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RunRoutesTable extends RunRoutes
    with TableInfo<$RunRoutesTable, RunRoute> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, json, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'run_routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunRoute> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunRoute map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunRoute(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $RunRoutesTable createAlias(String alias) {
    return $RunRoutesTable(attachedDatabase, alias);
  }
}

class RunRoute extends DataClass implements Insertable<RunRoute> {
  final String id;
  final String json;
  final DateTime savedAt;
  const RunRoute({required this.id, required this.json, required this.savedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  RunRoutesCompanion toCompanion(bool nullToAbsent) {
    return RunRoutesCompanion(
      id: Value(id),
      json: Value(json),
      savedAt: Value(savedAt),
    );
  }

  factory RunRoute.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunRoute(
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  RunRoute copyWith({String? id, String? json, DateTime? savedAt}) => RunRoute(
    id: id ?? this.id,
    json: json ?? this.json,
    savedAt: savedAt ?? this.savedAt,
  );
  RunRoute copyWithCompanion(RunRoutesCompanion data) {
    return RunRoute(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunRoute(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunRoute &&
          other.id == this.id &&
          other.json == this.json &&
          other.savedAt == this.savedAt);
}

class RunRoutesCompanion extends UpdateCompanion<RunRoute> {
  final Value<String> id;
  final Value<String> json;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const RunRoutesCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RunRoutesCompanion.insert({
    required String id,
    required String json,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       json = Value(json),
       savedAt = Value(savedAt);
  static Insertable<RunRoute> custom({
    Expression<String>? id,
    Expression<String>? json,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RunRoutesCompanion copyWith({
    Value<String>? id,
    Value<String>? json,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return RunRoutesCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunRoutesCompanion(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxItemsTable extends OutboxItems
    with TableInfo<$OutboxItemsTable, OutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>(
        'client_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    changeId,
    type,
    routeId,
    stopId,
    data,
    clientUpdatedAt,
    photoPath,
    photoKey,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxItem(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated_at'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $OutboxItemsTable createAlias(String alias) {
    return $OutboxItemsTable(attachedDatabase, alias);
  }
}

class OutboxItem extends DataClass implements Insertable<OutboxItem> {
  final int seq;
  final String changeId;
  final String type;
  final String routeId;
  final String? stopId;
  final String data;
  final DateTime clientUpdatedAt;
  final String? photoPath;
  final String? photoKey;
  final int attempts;
  const OutboxItem({
    required this.seq,
    required this.changeId,
    required this.type,
    required this.routeId,
    this.stopId,
    required this.data,
    required this.clientUpdatedAt,
    this.photoPath,
    this.photoKey,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['change_id'] = Variable<String>(changeId);
    map['type'] = Variable<String>(type);
    map['route_id'] = Variable<String>(routeId);
    if (!nullToAbsent || stopId != null) {
      map['stop_id'] = Variable<String>(stopId);
    }
    map['data'] = Variable<String>(data);
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  OutboxItemsCompanion toCompanion(bool nullToAbsent) {
    return OutboxItemsCompanion(
      seq: Value(seq),
      changeId: Value(changeId),
      type: Value(type),
      routeId: Value(routeId),
      stopId: stopId == null && nullToAbsent
          ? const Value.absent()
          : Value(stopId),
      data: Value(data),
      clientUpdatedAt: Value(clientUpdatedAt),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
      attempts: Value(attempts),
    );
  }

  factory OutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxItem(
      seq: serializer.fromJson<int>(json['seq']),
      changeId: serializer.fromJson<String>(json['changeId']),
      type: serializer.fromJson<String>(json['type']),
      routeId: serializer.fromJson<String>(json['routeId']),
      stopId: serializer.fromJson<String?>(json['stopId']),
      data: serializer.fromJson<String>(json['data']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'changeId': serializer.toJson<String>(changeId),
      'type': serializer.toJson<String>(type),
      'routeId': serializer.toJson<String>(routeId),
      'stopId': serializer.toJson<String?>(stopId),
      'data': serializer.toJson<String>(data),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoKey': serializer.toJson<String?>(photoKey),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  OutboxItem copyWith({
    int? seq,
    String? changeId,
    String? type,
    String? routeId,
    Value<String?> stopId = const Value.absent(),
    String? data,
    DateTime? clientUpdatedAt,
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoKey = const Value.absent(),
    int? attempts,
  }) => OutboxItem(
    seq: seq ?? this.seq,
    changeId: changeId ?? this.changeId,
    type: type ?? this.type,
    routeId: routeId ?? this.routeId,
    stopId: stopId.present ? stopId.value : this.stopId,
    data: data ?? this.data,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    attempts: attempts ?? this.attempts,
  );
  OutboxItem copyWithCompanion(OutboxItemsCompanion data) {
    return OutboxItem(
      seq: data.seq.present ? data.seq.value : this.seq,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      type: data.type.present ? data.type.value : this.type,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      data: data.data.present ? data.data.value : this.data,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItem(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('type: $type, ')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('data: $data, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoKey: $photoKey, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    changeId,
    type,
    routeId,
    stopId,
    data,
    clientUpdatedAt,
    photoPath,
    photoKey,
    attempts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxItem &&
          other.seq == this.seq &&
          other.changeId == this.changeId &&
          other.type == this.type &&
          other.routeId == this.routeId &&
          other.stopId == this.stopId &&
          other.data == this.data &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.photoPath == this.photoPath &&
          other.photoKey == this.photoKey &&
          other.attempts == this.attempts);
}

class OutboxItemsCompanion extends UpdateCompanion<OutboxItem> {
  final Value<int> seq;
  final Value<String> changeId;
  final Value<String> type;
  final Value<String> routeId;
  final Value<String?> stopId;
  final Value<String> data;
  final Value<DateTime> clientUpdatedAt;
  final Value<String?> photoPath;
  final Value<String?> photoKey;
  final Value<int> attempts;
  const OutboxItemsCompanion({
    this.seq = const Value.absent(),
    this.changeId = const Value.absent(),
    this.type = const Value.absent(),
    this.routeId = const Value.absent(),
    this.stopId = const Value.absent(),
    this.data = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.attempts = const Value.absent(),
  });
  OutboxItemsCompanion.insert({
    this.seq = const Value.absent(),
    required String changeId,
    required String type,
    required String routeId,
    this.stopId = const Value.absent(),
    required String data,
    required DateTime clientUpdatedAt,
    this.photoPath = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.attempts = const Value.absent(),
  }) : changeId = Value(changeId),
       type = Value(type),
       routeId = Value(routeId),
       data = Value(data),
       clientUpdatedAt = Value(clientUpdatedAt);
  static Insertable<OutboxItem> custom({
    Expression<int>? seq,
    Expression<String>? changeId,
    Expression<String>? type,
    Expression<String>? routeId,
    Expression<String>? stopId,
    Expression<String>? data,
    Expression<DateTime>? clientUpdatedAt,
    Expression<String>? photoPath,
    Expression<String>? photoKey,
    Expression<int>? attempts,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (changeId != null) 'change_id': changeId,
      if (type != null) 'type': type,
      if (routeId != null) 'route_id': routeId,
      if (stopId != null) 'stop_id': stopId,
      if (data != null) 'data': data,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoKey != null) 'photo_key': photoKey,
      if (attempts != null) 'attempts': attempts,
    });
  }

  OutboxItemsCompanion copyWith({
    Value<int>? seq,
    Value<String>? changeId,
    Value<String>? type,
    Value<String>? routeId,
    Value<String?>? stopId,
    Value<String>? data,
    Value<DateTime>? clientUpdatedAt,
    Value<String?>? photoPath,
    Value<String?>? photoKey,
    Value<int>? attempts,
  }) {
    return OutboxItemsCompanion(
      seq: seq ?? this.seq,
      changeId: changeId ?? this.changeId,
      type: type ?? this.type,
      routeId: routeId ?? this.routeId,
      stopId: stopId ?? this.stopId,
      data: data ?? this.data,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      photoPath: photoPath ?? this.photoPath,
      photoKey: photoKey ?? this.photoKey,
      attempts: attempts ?? this.attempts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItemsCompanion(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('type: $type, ')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('data: $data, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoKey: $photoKey, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RunRoutesTable runRoutes = $RunRoutesTable(this);
  late final $OutboxItemsTable outboxItems = $OutboxItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [runRoutes, outboxItems];
}

typedef $$RunRoutesTableCreateCompanionBuilder = RunRoutesCompanion Function({
  required String id,
  required String json,
  required DateTime savedAt,
  Value<int> rowid,
});
typedef $$RunRoutesTableUpdateCompanionBuilder = RunRoutesCompanion Function({
  Value<String> id,
  Value<String> json,
  Value<DateTime> savedAt,
  Value<int> rowid,
});

class $$RunRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $RunRoutesTable> {
  $$RunRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RunRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $RunRoutesTable> {
  $$RunRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RunRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunRoutesTable> {
  $$RunRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$RunRoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunRoutesTable,
          RunRoute,
          $$RunRoutesTableFilterComposer,
          $$RunRoutesTableOrderingComposer,
          $$RunRoutesTableAnnotationComposer,
          $$RunRoutesTableCreateCompanionBuilder,
          $$RunRoutesTableUpdateCompanionBuilder,
          (RunRoute, BaseReferences<_$AppDatabase, $RunRoutesTable, RunRoute>),
          RunRoute,
          PrefetchHooks Function()
        > {
  $$RunRoutesTableTableManager(_$AppDatabase db, $RunRoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RunRoutesCompanion(
                id: id,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String json,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => RunRoutesCompanion.insert(
                id: id,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunRoutesTable, RunRoute>(table),
                  BaseReferences<_$AppDatabase, $RunRoutesTable, RunRoute>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RunRoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunRoutesTable,
      RunRoute,
      $$RunRoutesTableFilterComposer,
      $$RunRoutesTableOrderingComposer,
      $$RunRoutesTableAnnotationComposer,
      $$RunRoutesTableCreateCompanionBuilder,
      $$RunRoutesTableUpdateCompanionBuilder,
      (RunRoute, BaseReferences<_$AppDatabase, $RunRoutesTable, RunRoute>),
      RunRoute,
      PrefetchHooks Function()
    >;
typedef $$OutboxItemsTableCreateCompanionBuilder =
    OutboxItemsCompanion Function({
      Value<int> seq,
      required String changeId,
      required String type,
      required String routeId,
      Value<String?> stopId,
      required String data,
      required DateTime clientUpdatedAt,
      Value<String?> photoPath,
      Value<String?> photoKey,
      Value<int> attempts,
    });
typedef $$OutboxItemsTableUpdateCompanionBuilder =
    OutboxItemsCompanion Function({
      Value<int> seq,
      Value<String> changeId,
      Value<String> type,
      Value<String> routeId,
      Value<String?> stopId,
      Value<String> data,
      Value<DateTime> clientUpdatedAt,
      Value<String?> photoPath,
      Value<String?> photoKey,
      Value<int> attempts,
    });

class $$OutboxItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $$OutboxItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxItemsTable,
          OutboxItem,
          $$OutboxItemsTableFilterComposer,
          $$OutboxItemsTableOrderingComposer,
          $$OutboxItemsTableAnnotationComposer,
          $$OutboxItemsTableCreateCompanionBuilder,
          $$OutboxItemsTableUpdateCompanionBuilder,
          (
            OutboxItem,
            BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>,
          ),
          OutboxItem,
          PrefetchHooks Function()
        > {
  $$OutboxItemsTableTableManager(_$AppDatabase db, $OutboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> changeId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String?> stopId = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<DateTime> clientUpdatedAt = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => OutboxItemsCompanion(
                seq: seq,
                changeId: changeId,
                type: type,
                routeId: routeId,
                stopId: stopId,
                data: data,
                clientUpdatedAt: clientUpdatedAt,
                photoPath: photoPath,
                photoKey: photoKey,
                attempts: attempts,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String changeId,
                required String type,
                required String routeId,
                Value<String?> stopId = const Value.absent(),
                required String data,
                required DateTime clientUpdatedAt,
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => OutboxItemsCompanion.insert(
                seq: seq,
                changeId: changeId,
                type: type,
                routeId: routeId,
                stopId: stopId,
                data: data,
                clientUpdatedAt: clientUpdatedAt,
                photoPath: photoPath,
                photoKey: photoKey,
                attempts: attempts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxItemsTable, OutboxItem>(table),
                  BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxItemsTable,
      OutboxItem,
      $$OutboxItemsTableFilterComposer,
      $$OutboxItemsTableOrderingComposer,
      $$OutboxItemsTableAnnotationComposer,
      $$OutboxItemsTableCreateCompanionBuilder,
      $$OutboxItemsTableUpdateCompanionBuilder,
      (
        OutboxItem,
        BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>,
      ),
      OutboxItem,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RunRoutesTableTableManager get runRoutes =>
      $$RunRoutesTableTableManager(_db, _db.runRoutes);
  $$OutboxItemsTableTableManager get outboxItems =>
      $$OutboxItemsTableTableManager(_db, _db.outboxItems);
}
