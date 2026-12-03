// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_database.dart';

// ignore_for_file: type=lint
class $CustomExercisesTable extends CustomExercises
    with TableInfo<$CustomExercisesTable, CustomExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseGroupMeta = const VerificationMeta(
    'exerciseGroup',
  );
  @override
  late final GeneratedColumn<String> exerciseGroup = GeneratedColumn<String>(
    'exercise_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackingTypeMeta = const VerificationMeta(
    'trackingType',
  );
  @override
  late final GeneratedColumn<String> trackingType = GeneratedColumn<String>(
    'tracking_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseSyncState, String>
  syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExerciseSyncState>($CustomExercisesTable.$convertersyncState);
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    exerciseId,
    name,
    exerciseGroup,
    trackingType,
    equipment,
    note,
    createdAt,
    deletedAt,
    revision,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('exercise_group')) {
      context.handle(
        _exerciseGroupMeta,
        exerciseGroup.isAcceptableOrUnknown(
          data['exercise_group']!,
          _exerciseGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseGroupMeta);
    }
    if (data.containsKey('tracking_type')) {
      context.handle(
        _trackingTypeMeta,
        trackingType.isAcceptableOrUnknown(
          data['tracking_type']!,
          _trackingTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackingTypeMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid, exerciseId};
  @override
  CustomExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomExerciseRow(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      exerciseGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_group'],
      )!,
      trackingType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_type'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      syncState: $CustomExercisesTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
    );
  }

  @override
  $CustomExercisesTable createAlias(String alias) {
    return $CustomExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExerciseSyncState, String, String>
  $convertersyncState = const EnumNameConverter<ExerciseSyncState>(
    ExerciseSyncState.values,
  );
}

class CustomExerciseRow extends DataClass
    implements Insertable<CustomExerciseRow> {
  final String uid;
  final String exerciseId;
  final String name;
  final String exerciseGroup;
  final String trackingType;
  final String? equipment;
  final String? note;
  final int createdAt;
  final int? deletedAt;
  final int revision;
  final ExerciseSyncState syncState;
  const CustomExerciseRow({
    required this.uid,
    required this.exerciseId,
    required this.name,
    required this.exerciseGroup,
    required this.trackingType,
    this.equipment,
    this.note,
    required this.createdAt,
    this.deletedAt,
    required this.revision,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['name'] = Variable<String>(name);
    map['exercise_group'] = Variable<String>(exerciseGroup);
    map['tracking_type'] = Variable<String>(trackingType);
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['revision'] = Variable<int>(revision);
    {
      map['sync_state'] = Variable<String>(
        $CustomExercisesTable.$convertersyncState.toSql(syncState),
      );
    }
    return map;
  }

  CustomExercisesCompanion toCompanion(bool nullToAbsent) {
    return CustomExercisesCompanion(
      uid: Value(uid),
      exerciseId: Value(exerciseId),
      name: Value(name),
      exerciseGroup: Value(exerciseGroup),
      trackingType: Value(trackingType),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      revision: Value(revision),
      syncState: Value(syncState),
    );
  }

  factory CustomExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomExerciseRow(
      uid: serializer.fromJson<String>(json['uid']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      name: serializer.fromJson<String>(json['name']),
      exerciseGroup: serializer.fromJson<String>(json['exerciseGroup']),
      trackingType: serializer.fromJson<String>(json['trackingType']),
      equipment: serializer.fromJson<String?>(json['equipment']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      revision: serializer.fromJson<int>(json['revision']),
      syncState: $CustomExercisesTable.$convertersyncState.fromJson(
        serializer.fromJson<String>(json['syncState']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'name': serializer.toJson<String>(name),
      'exerciseGroup': serializer.toJson<String>(exerciseGroup),
      'trackingType': serializer.toJson<String>(trackingType),
      'equipment': serializer.toJson<String?>(equipment),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'revision': serializer.toJson<int>(revision),
      'syncState': serializer.toJson<String>(
        $CustomExercisesTable.$convertersyncState.toJson(syncState),
      ),
    };
  }

  CustomExerciseRow copyWith({
    String? uid,
    String? exerciseId,
    String? name,
    String? exerciseGroup,
    String? trackingType,
    Value<String?> equipment = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? createdAt,
    Value<int?> deletedAt = const Value.absent(),
    int? revision,
    ExerciseSyncState? syncState,
  }) => CustomExerciseRow(
    uid: uid ?? this.uid,
    exerciseId: exerciseId ?? this.exerciseId,
    name: name ?? this.name,
    exerciseGroup: exerciseGroup ?? this.exerciseGroup,
    trackingType: trackingType ?? this.trackingType,
    equipment: equipment.present ? equipment.value : this.equipment,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    revision: revision ?? this.revision,
    syncState: syncState ?? this.syncState,
  );
  CustomExerciseRow copyWithCompanion(CustomExercisesCompanion data) {
    return CustomExerciseRow(
      uid: data.uid.present ? data.uid.value : this.uid,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      name: data.name.present ? data.name.value : this.name,
      exerciseGroup: data.exerciseGroup.present
          ? data.exerciseGroup.value
          : this.exerciseGroup,
      trackingType: data.trackingType.present
          ? data.trackingType.value
          : this.trackingType,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      revision: data.revision.present ? data.revision.value : this.revision,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomExerciseRow(')
          ..write('uid: $uid, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('exerciseGroup: $exerciseGroup, ')
          ..write('trackingType: $trackingType, ')
          ..write('equipment: $equipment, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('revision: $revision, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    exerciseId,
    name,
    exerciseGroup,
    trackingType,
    equipment,
    note,
    createdAt,
    deletedAt,
    revision,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomExerciseRow &&
          other.uid == this.uid &&
          other.exerciseId == this.exerciseId &&
          other.name == this.name &&
          other.exerciseGroup == this.exerciseGroup &&
          other.trackingType == this.trackingType &&
          other.equipment == this.equipment &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt &&
          other.revision == this.revision &&
          other.syncState == this.syncState);
}

class CustomExercisesCompanion extends UpdateCompanion<CustomExerciseRow> {
  final Value<String> uid;
  final Value<String> exerciseId;
  final Value<String> name;
  final Value<String> exerciseGroup;
  final Value<String> trackingType;
  final Value<String?> equipment;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int?> deletedAt;
  final Value<int> revision;
  final Value<ExerciseSyncState> syncState;
  final Value<int> rowid;
  const CustomExercisesCompanion({
    this.uid = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.name = const Value.absent(),
    this.exerciseGroup = const Value.absent(),
    this.trackingType = const Value.absent(),
    this.equipment = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomExercisesCompanion.insert({
    required String uid,
    required String exerciseId,
    required String name,
    required String exerciseGroup,
    required String trackingType,
    this.equipment = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
    this.deletedAt = const Value.absent(),
    required int revision,
    required ExerciseSyncState syncState,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       exerciseId = Value(exerciseId),
       name = Value(name),
       exerciseGroup = Value(exerciseGroup),
       trackingType = Value(trackingType),
       createdAt = Value(createdAt),
       revision = Value(revision),
       syncState = Value(syncState);
  static Insertable<CustomExerciseRow> custom({
    Expression<String>? uid,
    Expression<String>? exerciseId,
    Expression<String>? name,
    Expression<String>? exerciseGroup,
    Expression<String>? trackingType,
    Expression<String>? equipment,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? deletedAt,
    Expression<int>? revision,
    Expression<String>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (name != null) 'name': name,
      if (exerciseGroup != null) 'exercise_group': exerciseGroup,
      if (trackingType != null) 'tracking_type': trackingType,
      if (equipment != null) 'equipment': equipment,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (revision != null) 'revision': revision,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomExercisesCompanion copyWith({
    Value<String>? uid,
    Value<String>? exerciseId,
    Value<String>? name,
    Value<String>? exerciseGroup,
    Value<String>? trackingType,
    Value<String?>? equipment,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int?>? deletedAt,
    Value<int>? revision,
    Value<ExerciseSyncState>? syncState,
    Value<int>? rowid,
  }) {
    return CustomExercisesCompanion(
      uid: uid ?? this.uid,
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      exerciseGroup: exerciseGroup ?? this.exerciseGroup,
      trackingType: trackingType ?? this.trackingType,
      equipment: equipment ?? this.equipment,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      revision: revision ?? this.revision,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (exerciseGroup.present) {
      map['exercise_group'] = Variable<String>(exerciseGroup.value);
    }
    if (trackingType.present) {
      map['tracking_type'] = Variable<String>(trackingType.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $CustomExercisesTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomExercisesCompanion(')
          ..write('uid: $uid, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('exerciseGroup: $exerciseGroup, ')
          ..write('trackingType: $trackingType, ')
          ..write('equipment: $equipment, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('revision: $revision, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TrainingDatabase extends GeneratedDatabase {
  _$TrainingDatabase(QueryExecutor e) : super(e);
  $TrainingDatabaseManager get managers => $TrainingDatabaseManager(this);
  late final $CustomExercisesTable customExercises = $CustomExercisesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [customExercises];
}

typedef $$CustomExercisesTableCreateCompanionBuilder =
    CustomExercisesCompanion Function({
      required String uid,
      required String exerciseId,
      required String name,
      required String exerciseGroup,
      required String trackingType,
      Value<String?> equipment,
      Value<String?> note,
      required int createdAt,
      Value<int?> deletedAt,
      required int revision,
      required ExerciseSyncState syncState,
      Value<int> rowid,
    });
typedef $$CustomExercisesTableUpdateCompanionBuilder =
    CustomExercisesCompanion Function({
      Value<String> uid,
      Value<String> exerciseId,
      Value<String> name,
      Value<String> exerciseGroup,
      Value<String> trackingType,
      Value<String?> equipment,
      Value<String?> note,
      Value<int> createdAt,
      Value<int?> deletedAt,
      Value<int> revision,
      Value<ExerciseSyncState> syncState,
      Value<int> rowid,
    });

class $$CustomExercisesTableFilterComposer
    extends Composer<_$TrainingDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseGroup => $composableBuilder(
    column: $table.exerciseGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseSyncState, ExerciseSyncState, String>
  get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$CustomExercisesTableOrderingComposer
    extends Composer<_$TrainingDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseGroup => $composableBuilder(
    column: $table.exerciseGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomExercisesTableAnnotationComposer
    extends Composer<_$TrainingDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get exerciseGroup => $composableBuilder(
    column: $table.exerciseGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExerciseSyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$CustomExercisesTableTableManager
    extends
        RootTableManager<
          _$TrainingDatabase,
          $CustomExercisesTable,
          CustomExerciseRow,
          $$CustomExercisesTableFilterComposer,
          $$CustomExercisesTableOrderingComposer,
          $$CustomExercisesTableAnnotationComposer,
          $$CustomExercisesTableCreateCompanionBuilder,
          $$CustomExercisesTableUpdateCompanionBuilder,
          (
            CustomExerciseRow,
            BaseReferences<
              _$TrainingDatabase,
              $CustomExercisesTable,
              CustomExerciseRow
            >,
          ),
          CustomExerciseRow,
          PrefetchHooks Function()
        > {
  $$CustomExercisesTableTableManager(
    _$TrainingDatabase db,
    $CustomExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> exerciseGroup = const Value.absent(),
                Value<String> trackingType = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<ExerciseSyncState> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion(
                uid: uid,
                exerciseId: exerciseId,
                name: name,
                exerciseGroup: exerciseGroup,
                trackingType: trackingType,
                equipment: equipment,
                note: note,
                createdAt: createdAt,
                deletedAt: deletedAt,
                revision: revision,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String exerciseId,
                required String name,
                required String exerciseGroup,
                required String trackingType,
                Value<String?> equipment = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAt,
                Value<int?> deletedAt = const Value.absent(),
                required int revision,
                required ExerciseSyncState syncState,
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion.insert(
                uid: uid,
                exerciseId: exerciseId,
                name: name,
                exerciseGroup: exerciseGroup,
                trackingType: trackingType,
                equipment: equipment,
                note: note,
                createdAt: createdAt,
                deletedAt: deletedAt,
                revision: revision,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomExercisesTable, CustomExerciseRow>(table),
                  BaseReferences<
                    _$TrainingDatabase,
                    $CustomExercisesTable,
                    CustomExerciseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$TrainingDatabase,
      $CustomExercisesTable,
      CustomExerciseRow,
      $$CustomExercisesTableFilterComposer,
      $$CustomExercisesTableOrderingComposer,
      $$CustomExercisesTableAnnotationComposer,
      $$CustomExercisesTableCreateCompanionBuilder,
      $$CustomExercisesTableUpdateCompanionBuilder,
      (
        CustomExerciseRow,
        BaseReferences<
          _$TrainingDatabase,
          $CustomExercisesTable,
          CustomExerciseRow
        >,
      ),
      CustomExerciseRow,
      PrefetchHooks Function()
    >;

class $TrainingDatabaseManager {
  final _$TrainingDatabase _db;
  $TrainingDatabaseManager(this._db);
  $$CustomExercisesTableTableManager get customExercises =>
      $$CustomExercisesTableTableManager(_db, _db.customExercises);
}
