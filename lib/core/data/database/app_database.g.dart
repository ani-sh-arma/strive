// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MuscleGroupsTableTable extends MuscleGroupsTable
    with TableInfo<$MuscleGroupsTableTable, MuscleGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MuscleGroupsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _shortDescriptionMeta = const VerificationMeta(
    'shortDescription',
  );
  @override
  late final GeneratedColumn<String> shortDescription = GeneratedColumn<String>(
    'short_description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAnteriorDefaultMeta = const VerificationMeta(
    'isAnteriorDefault',
  );
  @override
  late final GeneratedColumn<bool> isAnteriorDefault = GeneratedColumn<bool>(
    'is_anterior_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_anterior_default" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shortDescription,
    sortOrder,
    isAnteriorDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'muscle_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<MuscleGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_description')) {
      context.handle(
        _shortDescriptionMeta,
        shortDescription.isAcceptableOrUnknown(
          data['short_description']!,
          _shortDescriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortDescriptionMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('is_anterior_default')) {
      context.handle(
        _isAnteriorDefaultMeta,
        isAnteriorDefault.isAcceptableOrUnknown(
          data['is_anterior_default']!,
          _isAnteriorDefaultMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MuscleGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MuscleGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_description'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isAnteriorDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_anterior_default'],
      )!,
    );
  }

  @override
  $MuscleGroupsTableTable createAlias(String alias) {
    return $MuscleGroupsTableTable(attachedDatabase, alias);
  }
}

class MuscleGroupRow extends DataClass implements Insertable<MuscleGroupRow> {
  final String id;
  final String name;
  final String shortDescription;
  final int sortOrder;
  final bool isAnteriorDefault;
  const MuscleGroupRow({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.sortOrder,
    required this.isAnteriorDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['short_description'] = Variable<String>(shortDescription);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_anterior_default'] = Variable<bool>(isAnteriorDefault);
    return map;
  }

  MuscleGroupsTableCompanion toCompanion(bool nullToAbsent) {
    return MuscleGroupsTableCompanion(
      id: Value(id),
      name: Value(name),
      shortDescription: Value(shortDescription),
      sortOrder: Value(sortOrder),
      isAnteriorDefault: Value(isAnteriorDefault),
    );
  }

  factory MuscleGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MuscleGroupRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shortDescription: serializer.fromJson<String>(json['shortDescription']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isAnteriorDefault: serializer.fromJson<bool>(json['isAnteriorDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shortDescription': serializer.toJson<String>(shortDescription),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isAnteriorDefault': serializer.toJson<bool>(isAnteriorDefault),
    };
  }

  MuscleGroupRow copyWith({
    String? id,
    String? name,
    String? shortDescription,
    int? sortOrder,
    bool? isAnteriorDefault,
  }) => MuscleGroupRow(
    id: id ?? this.id,
    name: name ?? this.name,
    shortDescription: shortDescription ?? this.shortDescription,
    sortOrder: sortOrder ?? this.sortOrder,
    isAnteriorDefault: isAnteriorDefault ?? this.isAnteriorDefault,
  );
  MuscleGroupRow copyWithCompanion(MuscleGroupsTableCompanion data) {
    return MuscleGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shortDescription: data.shortDescription.present
          ? data.shortDescription.value
          : this.shortDescription,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isAnteriorDefault: data.isAnteriorDefault.present
          ? data.isAnteriorDefault.value
          : this.isAnteriorDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MuscleGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isAnteriorDefault: $isAnteriorDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, shortDescription, sortOrder, isAnteriorDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MuscleGroupRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.shortDescription == this.shortDescription &&
          other.sortOrder == this.sortOrder &&
          other.isAnteriorDefault == this.isAnteriorDefault);
}

class MuscleGroupsTableCompanion extends UpdateCompanion<MuscleGroupRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shortDescription;
  final Value<int> sortOrder;
  final Value<bool> isAnteriorDefault;
  final Value<int> rowid;
  const MuscleGroupsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shortDescription = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isAnteriorDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MuscleGroupsTableCompanion.insert({
    required String id,
    required String name,
    required String shortDescription,
    required int sortOrder,
    this.isAnteriorDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shortDescription = Value(shortDescription),
       sortOrder = Value(sortOrder);
  static Insertable<MuscleGroupRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shortDescription,
    Expression<int>? sortOrder,
    Expression<bool>? isAnteriorDefault,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shortDescription != null) 'short_description': shortDescription,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isAnteriorDefault != null) 'is_anterior_default': isAnteriorDefault,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MuscleGroupsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shortDescription,
    Value<int>? sortOrder,
    Value<bool>? isAnteriorDefault,
    Value<int>? rowid,
  }) {
    return MuscleGroupsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shortDescription: shortDescription ?? this.shortDescription,
      sortOrder: sortOrder ?? this.sortOrder,
      isAnteriorDefault: isAnteriorDefault ?? this.isAnteriorDefault,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortDescription.present) {
      map['short_description'] = Variable<String>(shortDescription.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isAnteriorDefault.present) {
      map['is_anterior_default'] = Variable<bool>(isAnteriorDefault.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MuscleGroupsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isAnteriorDefault: $isAnteriorDefault, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubMusclesTableTable extends SubMusclesTable
    with TableInfo<$SubMusclesTableTable, SubMuscleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubMusclesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleGroupIdMeta = const VerificationMeta(
    'muscleGroupId',
  );
  @override
  late final GeneratedColumn<String> muscleGroupId = GeneratedColumn<String>(
    'muscle_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES muscle_groups (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _functionCueMeta = const VerificationMeta(
    'functionCue',
  );
  @override
  late final GeneratedColumn<String> functionCue = GeneratedColumn<String>(
    'function_cue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultWeeklyMinSetsMeta =
      const VerificationMeta('defaultWeeklyMinSets');
  @override
  late final GeneratedColumn<int> defaultWeeklyMinSets = GeneratedColumn<int>(
    'default_weekly_min_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultWeeklyMaxSetsMeta =
      const VerificationMeta('defaultWeeklyMaxSets');
  @override
  late final GeneratedColumn<int> defaultWeeklyMaxSets = GeneratedColumn<int>(
    'default_weekly_max_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recoveryHoursBaseMeta = const VerificationMeta(
    'recoveryHoursBase',
  );
  @override
  late final GeneratedColumn<int> recoveryHoursBase = GeneratedColumn<int>(
    'recovery_hours_base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFrontSideMeta = const VerificationMeta(
    'isFrontSide',
  );
  @override
  late final GeneratedColumn<bool> isFrontSide = GeneratedColumn<bool>(
    'is_front_side',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_front_side" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isBackSideMeta = const VerificationMeta(
    'isBackSide',
  );
  @override
  late final GeneratedColumn<bool> isBackSide = GeneratedColumn<bool>(
    'is_back_side',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_back_side" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    muscleGroupId,
    name,
    functionCue,
    defaultWeeklyMinSets,
    defaultWeeklyMaxSets,
    recoveryHoursBase,
    isFrontSide,
    isBackSide,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sub_muscles';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubMuscleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('muscle_group_id')) {
      context.handle(
        _muscleGroupIdMeta,
        muscleGroupId.isAcceptableOrUnknown(
          data['muscle_group_id']!,
          _muscleGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_muscleGroupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('function_cue')) {
      context.handle(
        _functionCueMeta,
        functionCue.isAcceptableOrUnknown(
          data['function_cue']!,
          _functionCueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_functionCueMeta);
    }
    if (data.containsKey('default_weekly_min_sets')) {
      context.handle(
        _defaultWeeklyMinSetsMeta,
        defaultWeeklyMinSets.isAcceptableOrUnknown(
          data['default_weekly_min_sets']!,
          _defaultWeeklyMinSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultWeeklyMinSetsMeta);
    }
    if (data.containsKey('default_weekly_max_sets')) {
      context.handle(
        _defaultWeeklyMaxSetsMeta,
        defaultWeeklyMaxSets.isAcceptableOrUnknown(
          data['default_weekly_max_sets']!,
          _defaultWeeklyMaxSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultWeeklyMaxSetsMeta);
    }
    if (data.containsKey('recovery_hours_base')) {
      context.handle(
        _recoveryHoursBaseMeta,
        recoveryHoursBase.isAcceptableOrUnknown(
          data['recovery_hours_base']!,
          _recoveryHoursBaseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recoveryHoursBaseMeta);
    }
    if (data.containsKey('is_front_side')) {
      context.handle(
        _isFrontSideMeta,
        isFrontSide.isAcceptableOrUnknown(
          data['is_front_side']!,
          _isFrontSideMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isFrontSideMeta);
    }
    if (data.containsKey('is_back_side')) {
      context.handle(
        _isBackSideMeta,
        isBackSide.isAcceptableOrUnknown(
          data['is_back_side']!,
          _isBackSideMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isBackSideMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubMuscleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubMuscleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      muscleGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      functionCue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}function_cue'],
      )!,
      defaultWeeklyMinSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_weekly_min_sets'],
      )!,
      defaultWeeklyMaxSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_weekly_max_sets'],
      )!,
      recoveryHoursBase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recovery_hours_base'],
      )!,
      isFrontSide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_front_side'],
      )!,
      isBackSide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_back_side'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SubMusclesTableTable createAlias(String alias) {
    return $SubMusclesTableTable(attachedDatabase, alias);
  }
}

class SubMuscleRow extends DataClass implements Insertable<SubMuscleRow> {
  final String id;
  final String muscleGroupId;
  final String name;
  final String functionCue;
  final int defaultWeeklyMinSets;
  final int defaultWeeklyMaxSets;
  final int recoveryHoursBase;
  final bool isFrontSide;
  final bool isBackSide;
  final int sortOrder;
  const SubMuscleRow({
    required this.id,
    required this.muscleGroupId,
    required this.name,
    required this.functionCue,
    required this.defaultWeeklyMinSets,
    required this.defaultWeeklyMaxSets,
    required this.recoveryHoursBase,
    required this.isFrontSide,
    required this.isBackSide,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['muscle_group_id'] = Variable<String>(muscleGroupId);
    map['name'] = Variable<String>(name);
    map['function_cue'] = Variable<String>(functionCue);
    map['default_weekly_min_sets'] = Variable<int>(defaultWeeklyMinSets);
    map['default_weekly_max_sets'] = Variable<int>(defaultWeeklyMaxSets);
    map['recovery_hours_base'] = Variable<int>(recoveryHoursBase);
    map['is_front_side'] = Variable<bool>(isFrontSide);
    map['is_back_side'] = Variable<bool>(isBackSide);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SubMusclesTableCompanion toCompanion(bool nullToAbsent) {
    return SubMusclesTableCompanion(
      id: Value(id),
      muscleGroupId: Value(muscleGroupId),
      name: Value(name),
      functionCue: Value(functionCue),
      defaultWeeklyMinSets: Value(defaultWeeklyMinSets),
      defaultWeeklyMaxSets: Value(defaultWeeklyMaxSets),
      recoveryHoursBase: Value(recoveryHoursBase),
      isFrontSide: Value(isFrontSide),
      isBackSide: Value(isBackSide),
      sortOrder: Value(sortOrder),
    );
  }

  factory SubMuscleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubMuscleRow(
      id: serializer.fromJson<String>(json['id']),
      muscleGroupId: serializer.fromJson<String>(json['muscleGroupId']),
      name: serializer.fromJson<String>(json['name']),
      functionCue: serializer.fromJson<String>(json['functionCue']),
      defaultWeeklyMinSets: serializer.fromJson<int>(
        json['defaultWeeklyMinSets'],
      ),
      defaultWeeklyMaxSets: serializer.fromJson<int>(
        json['defaultWeeklyMaxSets'],
      ),
      recoveryHoursBase: serializer.fromJson<int>(json['recoveryHoursBase']),
      isFrontSide: serializer.fromJson<bool>(json['isFrontSide']),
      isBackSide: serializer.fromJson<bool>(json['isBackSide']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'muscleGroupId': serializer.toJson<String>(muscleGroupId),
      'name': serializer.toJson<String>(name),
      'functionCue': serializer.toJson<String>(functionCue),
      'defaultWeeklyMinSets': serializer.toJson<int>(defaultWeeklyMinSets),
      'defaultWeeklyMaxSets': serializer.toJson<int>(defaultWeeklyMaxSets),
      'recoveryHoursBase': serializer.toJson<int>(recoveryHoursBase),
      'isFrontSide': serializer.toJson<bool>(isFrontSide),
      'isBackSide': serializer.toJson<bool>(isBackSide),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SubMuscleRow copyWith({
    String? id,
    String? muscleGroupId,
    String? name,
    String? functionCue,
    int? defaultWeeklyMinSets,
    int? defaultWeeklyMaxSets,
    int? recoveryHoursBase,
    bool? isFrontSide,
    bool? isBackSide,
    int? sortOrder,
  }) => SubMuscleRow(
    id: id ?? this.id,
    muscleGroupId: muscleGroupId ?? this.muscleGroupId,
    name: name ?? this.name,
    functionCue: functionCue ?? this.functionCue,
    defaultWeeklyMinSets: defaultWeeklyMinSets ?? this.defaultWeeklyMinSets,
    defaultWeeklyMaxSets: defaultWeeklyMaxSets ?? this.defaultWeeklyMaxSets,
    recoveryHoursBase: recoveryHoursBase ?? this.recoveryHoursBase,
    isFrontSide: isFrontSide ?? this.isFrontSide,
    isBackSide: isBackSide ?? this.isBackSide,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SubMuscleRow copyWithCompanion(SubMusclesTableCompanion data) {
    return SubMuscleRow(
      id: data.id.present ? data.id.value : this.id,
      muscleGroupId: data.muscleGroupId.present
          ? data.muscleGroupId.value
          : this.muscleGroupId,
      name: data.name.present ? data.name.value : this.name,
      functionCue: data.functionCue.present
          ? data.functionCue.value
          : this.functionCue,
      defaultWeeklyMinSets: data.defaultWeeklyMinSets.present
          ? data.defaultWeeklyMinSets.value
          : this.defaultWeeklyMinSets,
      defaultWeeklyMaxSets: data.defaultWeeklyMaxSets.present
          ? data.defaultWeeklyMaxSets.value
          : this.defaultWeeklyMaxSets,
      recoveryHoursBase: data.recoveryHoursBase.present
          ? data.recoveryHoursBase.value
          : this.recoveryHoursBase,
      isFrontSide: data.isFrontSide.present
          ? data.isFrontSide.value
          : this.isFrontSide,
      isBackSide: data.isBackSide.present
          ? data.isBackSide.value
          : this.isBackSide,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubMuscleRow(')
          ..write('id: $id, ')
          ..write('muscleGroupId: $muscleGroupId, ')
          ..write('name: $name, ')
          ..write('functionCue: $functionCue, ')
          ..write('defaultWeeklyMinSets: $defaultWeeklyMinSets, ')
          ..write('defaultWeeklyMaxSets: $defaultWeeklyMaxSets, ')
          ..write('recoveryHoursBase: $recoveryHoursBase, ')
          ..write('isFrontSide: $isFrontSide, ')
          ..write('isBackSide: $isBackSide, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    muscleGroupId,
    name,
    functionCue,
    defaultWeeklyMinSets,
    defaultWeeklyMaxSets,
    recoveryHoursBase,
    isFrontSide,
    isBackSide,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubMuscleRow &&
          other.id == this.id &&
          other.muscleGroupId == this.muscleGroupId &&
          other.name == this.name &&
          other.functionCue == this.functionCue &&
          other.defaultWeeklyMinSets == this.defaultWeeklyMinSets &&
          other.defaultWeeklyMaxSets == this.defaultWeeklyMaxSets &&
          other.recoveryHoursBase == this.recoveryHoursBase &&
          other.isFrontSide == this.isFrontSide &&
          other.isBackSide == this.isBackSide &&
          other.sortOrder == this.sortOrder);
}

class SubMusclesTableCompanion extends UpdateCompanion<SubMuscleRow> {
  final Value<String> id;
  final Value<String> muscleGroupId;
  final Value<String> name;
  final Value<String> functionCue;
  final Value<int> defaultWeeklyMinSets;
  final Value<int> defaultWeeklyMaxSets;
  final Value<int> recoveryHoursBase;
  final Value<bool> isFrontSide;
  final Value<bool> isBackSide;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SubMusclesTableCompanion({
    this.id = const Value.absent(),
    this.muscleGroupId = const Value.absent(),
    this.name = const Value.absent(),
    this.functionCue = const Value.absent(),
    this.defaultWeeklyMinSets = const Value.absent(),
    this.defaultWeeklyMaxSets = const Value.absent(),
    this.recoveryHoursBase = const Value.absent(),
    this.isFrontSide = const Value.absent(),
    this.isBackSide = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubMusclesTableCompanion.insert({
    required String id,
    required String muscleGroupId,
    required String name,
    required String functionCue,
    required int defaultWeeklyMinSets,
    required int defaultWeeklyMaxSets,
    required int recoveryHoursBase,
    required bool isFrontSide,
    required bool isBackSide,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       muscleGroupId = Value(muscleGroupId),
       name = Value(name),
       functionCue = Value(functionCue),
       defaultWeeklyMinSets = Value(defaultWeeklyMinSets),
       defaultWeeklyMaxSets = Value(defaultWeeklyMaxSets),
       recoveryHoursBase = Value(recoveryHoursBase),
       isFrontSide = Value(isFrontSide),
       isBackSide = Value(isBackSide);
  static Insertable<SubMuscleRow> custom({
    Expression<String>? id,
    Expression<String>? muscleGroupId,
    Expression<String>? name,
    Expression<String>? functionCue,
    Expression<int>? defaultWeeklyMinSets,
    Expression<int>? defaultWeeklyMaxSets,
    Expression<int>? recoveryHoursBase,
    Expression<bool>? isFrontSide,
    Expression<bool>? isBackSide,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (muscleGroupId != null) 'muscle_group_id': muscleGroupId,
      if (name != null) 'name': name,
      if (functionCue != null) 'function_cue': functionCue,
      if (defaultWeeklyMinSets != null)
        'default_weekly_min_sets': defaultWeeklyMinSets,
      if (defaultWeeklyMaxSets != null)
        'default_weekly_max_sets': defaultWeeklyMaxSets,
      if (recoveryHoursBase != null) 'recovery_hours_base': recoveryHoursBase,
      if (isFrontSide != null) 'is_front_side': isFrontSide,
      if (isBackSide != null) 'is_back_side': isBackSide,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubMusclesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? muscleGroupId,
    Value<String>? name,
    Value<String>? functionCue,
    Value<int>? defaultWeeklyMinSets,
    Value<int>? defaultWeeklyMaxSets,
    Value<int>? recoveryHoursBase,
    Value<bool>? isFrontSide,
    Value<bool>? isBackSide,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SubMusclesTableCompanion(
      id: id ?? this.id,
      muscleGroupId: muscleGroupId ?? this.muscleGroupId,
      name: name ?? this.name,
      functionCue: functionCue ?? this.functionCue,
      defaultWeeklyMinSets: defaultWeeklyMinSets ?? this.defaultWeeklyMinSets,
      defaultWeeklyMaxSets: defaultWeeklyMaxSets ?? this.defaultWeeklyMaxSets,
      recoveryHoursBase: recoveryHoursBase ?? this.recoveryHoursBase,
      isFrontSide: isFrontSide ?? this.isFrontSide,
      isBackSide: isBackSide ?? this.isBackSide,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (muscleGroupId.present) {
      map['muscle_group_id'] = Variable<String>(muscleGroupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (functionCue.present) {
      map['function_cue'] = Variable<String>(functionCue.value);
    }
    if (defaultWeeklyMinSets.present) {
      map['default_weekly_min_sets'] = Variable<int>(
        defaultWeeklyMinSets.value,
      );
    }
    if (defaultWeeklyMaxSets.present) {
      map['default_weekly_max_sets'] = Variable<int>(
        defaultWeeklyMaxSets.value,
      );
    }
    if (recoveryHoursBase.present) {
      map['recovery_hours_base'] = Variable<int>(recoveryHoursBase.value);
    }
    if (isFrontSide.present) {
      map['is_front_side'] = Variable<bool>(isFrontSide.value);
    }
    if (isBackSide.present) {
      map['is_back_side'] = Variable<bool>(isBackSide.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubMusclesTableCompanion(')
          ..write('id: $id, ')
          ..write('muscleGroupId: $muscleGroupId, ')
          ..write('name: $name, ')
          ..write('functionCue: $functionCue, ')
          ..write('defaultWeeklyMinSets: $defaultWeeklyMinSets, ')
          ..write('defaultWeeklyMaxSets: $defaultWeeklyMaxSets, ')
          ..write('recoveryHoursBase: $recoveryHoursBase, ')
          ..write('isFrontSide: $isFrontSide, ')
          ..write('isBackSide: $isBackSide, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTableTable extends ExercisesTable
    with TableInfo<$ExercisesTableTable, ExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _movementPatternMeta = const VerificationMeta(
    'movementPattern',
  );
  @override
  late final GeneratedColumn<String> movementPattern = GeneratedColumn<String>(
    'movement_pattern',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isUnilateralMeta = const VerificationMeta(
    'isUnilateral',
  );
  @override
  late final GeneratedColumn<bool> isUnilateral = GeneratedColumn<bool>(
    'is_unilateral',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unilateral" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBodyweightMeta = const VerificationMeta(
    'isBodyweight',
  );
  @override
  late final GeneratedColumn<bool> isBodyweight = GeneratedColumn<bool>(
    'is_bodyweight',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bodyweight" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    movementPattern,
    equipment,
    instructions,
    isUnilateral,
    isBodyweight,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('movement_pattern')) {
      context.handle(
        _movementPatternMeta,
        movementPattern.isAcceptableOrUnknown(
          data['movement_pattern']!,
          _movementPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementPatternMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('is_unilateral')) {
      context.handle(
        _isUnilateralMeta,
        isUnilateral.isAcceptableOrUnknown(
          data['is_unilateral']!,
          _isUnilateralMeta,
        ),
      );
    }
    if (data.containsKey('is_bodyweight')) {
      context.handle(
        _isBodyweightMeta,
        isBodyweight.isAcceptableOrUnknown(
          data['is_bodyweight']!,
          _isBodyweightMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      movementPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_pattern'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      isUnilateral: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unilateral'],
      )!,
      isBodyweight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bodyweight'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $ExercisesTableTable createAlias(String alias) {
    return $ExercisesTableTable(attachedDatabase, alias);
  }
}

class ExerciseRow extends DataClass implements Insertable<ExerciseRow> {
  final String id;
  final String name;
  final String movementPattern;
  final String equipment;
  final String instructions;
  final bool isUnilateral;
  final bool isBodyweight;
  final bool isCustom;
  const ExerciseRow({
    required this.id,
    required this.name,
    required this.movementPattern,
    required this.equipment,
    required this.instructions,
    required this.isUnilateral,
    required this.isBodyweight,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['movement_pattern'] = Variable<String>(movementPattern);
    map['equipment'] = Variable<String>(equipment);
    map['instructions'] = Variable<String>(instructions);
    map['is_unilateral'] = Variable<bool>(isUnilateral);
    map['is_bodyweight'] = Variable<bool>(isBodyweight);
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  ExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return ExercisesTableCompanion(
      id: Value(id),
      name: Value(name),
      movementPattern: Value(movementPattern),
      equipment: Value(equipment),
      instructions: Value(instructions),
      isUnilateral: Value(isUnilateral),
      isBodyweight: Value(isBodyweight),
      isCustom: Value(isCustom),
    );
  }

  factory ExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      movementPattern: serializer.fromJson<String>(json['movementPattern']),
      equipment: serializer.fromJson<String>(json['equipment']),
      instructions: serializer.fromJson<String>(json['instructions']),
      isUnilateral: serializer.fromJson<bool>(json['isUnilateral']),
      isBodyweight: serializer.fromJson<bool>(json['isBodyweight']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'movementPattern': serializer.toJson<String>(movementPattern),
      'equipment': serializer.toJson<String>(equipment),
      'instructions': serializer.toJson<String>(instructions),
      'isUnilateral': serializer.toJson<bool>(isUnilateral),
      'isBodyweight': serializer.toJson<bool>(isBodyweight),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  ExerciseRow copyWith({
    String? id,
    String? name,
    String? movementPattern,
    String? equipment,
    String? instructions,
    bool? isUnilateral,
    bool? isBodyweight,
    bool? isCustom,
  }) => ExerciseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    movementPattern: movementPattern ?? this.movementPattern,
    equipment: equipment ?? this.equipment,
    instructions: instructions ?? this.instructions,
    isUnilateral: isUnilateral ?? this.isUnilateral,
    isBodyweight: isBodyweight ?? this.isBodyweight,
    isCustom: isCustom ?? this.isCustom,
  );
  ExerciseRow copyWithCompanion(ExercisesTableCompanion data) {
    return ExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      movementPattern: data.movementPattern.present
          ? data.movementPattern.value
          : this.movementPattern,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      isUnilateral: data.isUnilateral.present
          ? data.isUnilateral.value
          : this.isUnilateral,
      isBodyweight: data.isBodyweight.present
          ? data.isBodyweight.value
          : this.isBodyweight,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('movementPattern: $movementPattern, ')
          ..write('equipment: $equipment, ')
          ..write('instructions: $instructions, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('isBodyweight: $isBodyweight, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    movementPattern,
    equipment,
    instructions,
    isUnilateral,
    isBodyweight,
    isCustom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.movementPattern == this.movementPattern &&
          other.equipment == this.equipment &&
          other.instructions == this.instructions &&
          other.isUnilateral == this.isUnilateral &&
          other.isBodyweight == this.isBodyweight &&
          other.isCustom == this.isCustom);
}

class ExercisesTableCompanion extends UpdateCompanion<ExerciseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> movementPattern;
  final Value<String> equipment;
  final Value<String> instructions;
  final Value<bool> isUnilateral;
  final Value<bool> isBodyweight;
  final Value<bool> isCustom;
  final Value<int> rowid;
  const ExercisesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.movementPattern = const Value.absent(),
    this.equipment = const Value.absent(),
    this.instructions = const Value.absent(),
    this.isUnilateral = const Value.absent(),
    this.isBodyweight = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesTableCompanion.insert({
    required String id,
    required String name,
    required String movementPattern,
    required String equipment,
    this.instructions = const Value.absent(),
    this.isUnilateral = const Value.absent(),
    this.isBodyweight = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       movementPattern = Value(movementPattern),
       equipment = Value(equipment);
  static Insertable<ExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? movementPattern,
    Expression<String>? equipment,
    Expression<String>? instructions,
    Expression<bool>? isUnilateral,
    Expression<bool>? isBodyweight,
    Expression<bool>? isCustom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (movementPattern != null) 'movement_pattern': movementPattern,
      if (equipment != null) 'equipment': equipment,
      if (instructions != null) 'instructions': instructions,
      if (isUnilateral != null) 'is_unilateral': isUnilateral,
      if (isBodyweight != null) 'is_bodyweight': isBodyweight,
      if (isCustom != null) 'is_custom': isCustom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? movementPattern,
    Value<String>? equipment,
    Value<String>? instructions,
    Value<bool>? isUnilateral,
    Value<bool>? isBodyweight,
    Value<bool>? isCustom,
    Value<int>? rowid,
  }) {
    return ExercisesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      movementPattern: movementPattern ?? this.movementPattern,
      equipment: equipment ?? this.equipment,
      instructions: instructions ?? this.instructions,
      isUnilateral: isUnilateral ?? this.isUnilateral,
      isBodyweight: isBodyweight ?? this.isBodyweight,
      isCustom: isCustom ?? this.isCustom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (movementPattern.present) {
      map['movement_pattern'] = Variable<String>(movementPattern.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (isUnilateral.present) {
      map['is_unilateral'] = Variable<bool>(isUnilateral.value);
    }
    if (isBodyweight.present) {
      map['is_bodyweight'] = Variable<bool>(isBodyweight.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('movementPattern: $movementPattern, ')
          ..write('equipment: $equipment, ')
          ..write('instructions: $instructions, ')
          ..write('isUnilateral: $isUnilateral, ')
          ..write('isBodyweight: $isBodyweight, ')
          ..write('isCustom: $isCustom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseMuscleWeightsTableTable extends ExerciseMuscleWeightsTable
    with TableInfo<$ExerciseMuscleWeightsTableTable, ExerciseMuscleWeightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseMuscleWeightsTableTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _subMuscleIdMeta = const VerificationMeta(
    'subMuscleId',
  );
  @override
  late final GeneratedColumn<String> subMuscleId = GeneratedColumn<String>(
    'sub_muscle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sub_muscles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weightFactorMeta = const VerificationMeta(
    'weightFactor',
  );
  @override
  late final GeneratedColumn<double> weightFactor = GeneratedColumn<double>(
    'weight_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    exerciseId,
    subMuscleId,
    weightFactor,
    role,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_muscle_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseMuscleWeightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sub_muscle_id')) {
      context.handle(
        _subMuscleIdMeta,
        subMuscleId.isAcceptableOrUnknown(
          data['sub_muscle_id']!,
          _subMuscleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subMuscleIdMeta);
    }
    if (data.containsKey('weight_factor')) {
      context.handle(
        _weightFactorMeta,
        weightFactor.isAcceptableOrUnknown(
          data['weight_factor']!,
          _weightFactorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightFactorMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId, subMuscleId};
  @override
  ExerciseMuscleWeightRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseMuscleWeightRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      subMuscleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sub_muscle_id'],
      )!,
      weightFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_factor'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  $ExerciseMuscleWeightsTableTable createAlias(String alias) {
    return $ExerciseMuscleWeightsTableTable(attachedDatabase, alias);
  }
}

class ExerciseMuscleWeightRow extends DataClass
    implements Insertable<ExerciseMuscleWeightRow> {
  final String exerciseId;
  final String subMuscleId;
  final double weightFactor;
  final String role;
  const ExerciseMuscleWeightRow({
    required this.exerciseId,
    required this.subMuscleId,
    required this.weightFactor,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sub_muscle_id'] = Variable<String>(subMuscleId);
    map['weight_factor'] = Variable<double>(weightFactor);
    map['role'] = Variable<String>(role);
    return map;
  }

  ExerciseMuscleWeightsTableCompanion toCompanion(bool nullToAbsent) {
    return ExerciseMuscleWeightsTableCompanion(
      exerciseId: Value(exerciseId),
      subMuscleId: Value(subMuscleId),
      weightFactor: Value(weightFactor),
      role: Value(role),
    );
  }

  factory ExerciseMuscleWeightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseMuscleWeightRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      subMuscleId: serializer.fromJson<String>(json['subMuscleId']),
      weightFactor: serializer.fromJson<double>(json['weightFactor']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'subMuscleId': serializer.toJson<String>(subMuscleId),
      'weightFactor': serializer.toJson<double>(weightFactor),
      'role': serializer.toJson<String>(role),
    };
  }

  ExerciseMuscleWeightRow copyWith({
    String? exerciseId,
    String? subMuscleId,
    double? weightFactor,
    String? role,
  }) => ExerciseMuscleWeightRow(
    exerciseId: exerciseId ?? this.exerciseId,
    subMuscleId: subMuscleId ?? this.subMuscleId,
    weightFactor: weightFactor ?? this.weightFactor,
    role: role ?? this.role,
  );
  ExerciseMuscleWeightRow copyWithCompanion(
    ExerciseMuscleWeightsTableCompanion data,
  ) {
    return ExerciseMuscleWeightRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      subMuscleId: data.subMuscleId.present
          ? data.subMuscleId.value
          : this.subMuscleId,
      weightFactor: data.weightFactor.present
          ? data.weightFactor.value
          : this.weightFactor,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseMuscleWeightRow(')
          ..write('exerciseId: $exerciseId, ')
          ..write('subMuscleId: $subMuscleId, ')
          ..write('weightFactor: $weightFactor, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exerciseId, subMuscleId, weightFactor, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseMuscleWeightRow &&
          other.exerciseId == this.exerciseId &&
          other.subMuscleId == this.subMuscleId &&
          other.weightFactor == this.weightFactor &&
          other.role == this.role);
}

class ExerciseMuscleWeightsTableCompanion
    extends UpdateCompanion<ExerciseMuscleWeightRow> {
  final Value<String> exerciseId;
  final Value<String> subMuscleId;
  final Value<double> weightFactor;
  final Value<String> role;
  final Value<int> rowid;
  const ExerciseMuscleWeightsTableCompanion({
    this.exerciseId = const Value.absent(),
    this.subMuscleId = const Value.absent(),
    this.weightFactor = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseMuscleWeightsTableCompanion.insert({
    required String exerciseId,
    required String subMuscleId,
    required double weightFactor,
    required String role,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       subMuscleId = Value(subMuscleId),
       weightFactor = Value(weightFactor),
       role = Value(role);
  static Insertable<ExerciseMuscleWeightRow> custom({
    Expression<String>? exerciseId,
    Expression<String>? subMuscleId,
    Expression<double>? weightFactor,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (subMuscleId != null) 'sub_muscle_id': subMuscleId,
      if (weightFactor != null) 'weight_factor': weightFactor,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseMuscleWeightsTableCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? subMuscleId,
    Value<double>? weightFactor,
    Value<String>? role,
    Value<int>? rowid,
  }) {
    return ExerciseMuscleWeightsTableCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      subMuscleId: subMuscleId ?? this.subMuscleId,
      weightFactor: weightFactor ?? this.weightFactor,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (subMuscleId.present) {
      map['sub_muscle_id'] = Variable<String>(subMuscleId.value);
    }
    if (weightFactor.present) {
      map['weight_factor'] = Variable<double>(weightFactor.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseMuscleWeightsTableCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('subMuscleId: $subMuscleId, ')
          ..write('weightFactor: $weightFactor, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutRoutinesTableTable extends WorkoutRoutinesTable
    with TableInfo<$WorkoutRoutinesTableTable, WorkoutRoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutRoutinesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    colorHex,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      ),
    );
  }

  @override
  $WorkoutRoutinesTableTable createAlias(String alias) {
    return $WorkoutRoutinesTableTable(attachedDatabase, alias);
  }
}

class WorkoutRoutineRow extends DataClass
    implements Insertable<WorkoutRoutineRow> {
  final String id;
  final String name;
  final String description;
  final String? colorHex;
  final int? createdAtMs;
  final int? updatedAtMs;
  const WorkoutRoutineRow({
    required this.id,
    required this.name,
    required this.description,
    this.colorHex,
    this.createdAtMs,
    this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<String>(colorHex);
    }
    if (!nullToAbsent || createdAtMs != null) {
      map['created_at_ms'] = Variable<int>(createdAtMs);
    }
    if (!nullToAbsent || updatedAtMs != null) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs);
    }
    return map;
  }

  WorkoutRoutinesTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutRoutinesTableCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      createdAtMs: createdAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAtMs),
      updatedAtMs: updatedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtMs),
    );
  }

  factory WorkoutRoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRoutineRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      colorHex: serializer.fromJson<String?>(json['colorHex']),
      createdAtMs: serializer.fromJson<int?>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int?>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'colorHex': serializer.toJson<String?>(colorHex),
      'createdAtMs': serializer.toJson<int?>(createdAtMs),
      'updatedAtMs': serializer.toJson<int?>(updatedAtMs),
    };
  }

  WorkoutRoutineRow copyWith({
    String? id,
    String? name,
    String? description,
    Value<String?> colorHex = const Value.absent(),
    Value<int?> createdAtMs = const Value.absent(),
    Value<int?> updatedAtMs = const Value.absent(),
  }) => WorkoutRoutineRow(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    createdAtMs: createdAtMs.present ? createdAtMs.value : this.createdAtMs,
    updatedAtMs: updatedAtMs.present ? updatedAtMs.value : this.updatedAtMs,
  );
  WorkoutRoutineRow copyWithCompanion(WorkoutRoutinesTableCompanion data) {
    return WorkoutRoutineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRoutineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, colorHex, createdAtMs, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRoutineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.colorHex == this.colorHex &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class WorkoutRoutinesTableCompanion extends UpdateCompanion<WorkoutRoutineRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> colorHex;
  final Value<int?> createdAtMs;
  final Value<int?> updatedAtMs;
  final Value<int> rowid;
  const WorkoutRoutinesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutRoutinesTableCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<WorkoutRoutineRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? colorHex,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (colorHex != null) 'color_hex': colorHex,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutRoutinesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? colorHex,
    Value<int?>? createdAtMs,
    Value<int?>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return WorkoutRoutinesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRoutinesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineExercisesTableTable extends RoutineExercisesTable
    with TableInfo<$RoutineExercisesTableTable, RoutineExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineExercisesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_routines (id) ON DELETE CASCADE',
    ),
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _targetRepsMinMeta = const VerificationMeta(
    'targetRepsMin',
  );
  @override
  late final GeneratedColumn<int> targetRepsMin = GeneratedColumn<int>(
    'target_reps_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _targetRepsMaxMeta = const VerificationMeta(
    'targetRepsMax',
  );
  @override
  late final GeneratedColumn<int> targetRepsMax = GeneratedColumn<int>(
    'target_reps_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12),
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _targetRpeMeta = const VerificationMeta(
    'targetRpe',
  );
  @override
  late final GeneratedColumn<double> targetRpe = GeneratedColumn<double>(
    'target_rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersetGroupIdMeta = const VerificationMeta(
    'supersetGroupId',
  );
  @override
  late final GeneratedColumn<String> supersetGroupId = GeneratedColumn<String>(
    'superset_group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    exerciseId,
    orderIndex,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    restSeconds,
    targetRpe,
    notes,
    supersetGroupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    }
    if (data.containsKey('target_reps_min')) {
      context.handle(
        _targetRepsMinMeta,
        targetRepsMin.isAcceptableOrUnknown(
          data['target_reps_min']!,
          _targetRepsMinMeta,
        ),
      );
    }
    if (data.containsKey('target_reps_max')) {
      context.handle(
        _targetRepsMaxMeta,
        targetRepsMax.isAcceptableOrUnknown(
          data['target_reps_max']!,
          _targetRepsMaxMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('target_rpe')) {
      context.handle(
        _targetRpeMeta,
        targetRpe.isAcceptableOrUnknown(data['target_rpe']!, _targetRpeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('superset_group_id')) {
      context.handle(
        _supersetGroupIdMeta,
        supersetGroupId.isAcceptableOrUnknown(
          data['superset_group_id']!,
          _supersetGroupIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, orderIndex};
  @override
  RoutineExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineExerciseRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetRepsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_min'],
      )!,
      targetRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_max'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      targetRpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_rpe'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      supersetGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}superset_group_id'],
      ),
    );
  }

  @override
  $RoutineExercisesTableTable createAlias(String alias) {
    return $RoutineExercisesTableTable(attachedDatabase, alias);
  }
}

class RoutineExerciseRow extends DataClass
    implements Insertable<RoutineExerciseRow> {
  final String routineId;
  final String exerciseId;
  final int orderIndex;
  final int targetSets;
  final int targetRepsMin;
  final int targetRepsMax;
  final int restSeconds;
  final double? targetRpe;
  final String? notes;
  final String? supersetGroupId;
  const RoutineExerciseRow({
    required this.routineId,
    required this.exerciseId,
    required this.orderIndex,
    required this.targetSets,
    required this.targetRepsMin,
    required this.targetRepsMax,
    required this.restSeconds,
    this.targetRpe,
    this.notes,
    this.supersetGroupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<String>(routineId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['order_index'] = Variable<int>(orderIndex);
    map['target_sets'] = Variable<int>(targetSets);
    map['target_reps_min'] = Variable<int>(targetRepsMin);
    map['target_reps_max'] = Variable<int>(targetRepsMax);
    map['rest_seconds'] = Variable<int>(restSeconds);
    if (!nullToAbsent || targetRpe != null) {
      map['target_rpe'] = Variable<double>(targetRpe);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || supersetGroupId != null) {
      map['superset_group_id'] = Variable<String>(supersetGroupId);
    }
    return map;
  }

  RoutineExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return RoutineExercisesTableCompanion(
      routineId: Value(routineId),
      exerciseId: Value(exerciseId),
      orderIndex: Value(orderIndex),
      targetSets: Value(targetSets),
      targetRepsMin: Value(targetRepsMin),
      targetRepsMax: Value(targetRepsMax),
      restSeconds: Value(restSeconds),
      targetRpe: targetRpe == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRpe),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      supersetGroupId: supersetGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(supersetGroupId),
    );
  }

  factory RoutineExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineExerciseRow(
      routineId: serializer.fromJson<String>(json['routineId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      targetSets: serializer.fromJson<int>(json['targetSets']),
      targetRepsMin: serializer.fromJson<int>(json['targetRepsMin']),
      targetRepsMax: serializer.fromJson<int>(json['targetRepsMax']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      targetRpe: serializer.fromJson<double?>(json['targetRpe']),
      notes: serializer.fromJson<String?>(json['notes']),
      supersetGroupId: serializer.fromJson<String?>(json['supersetGroupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<String>(routineId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'targetSets': serializer.toJson<int>(targetSets),
      'targetRepsMin': serializer.toJson<int>(targetRepsMin),
      'targetRepsMax': serializer.toJson<int>(targetRepsMax),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'targetRpe': serializer.toJson<double?>(targetRpe),
      'notes': serializer.toJson<String?>(notes),
      'supersetGroupId': serializer.toJson<String?>(supersetGroupId),
    };
  }

  RoutineExerciseRow copyWith({
    String? routineId,
    String? exerciseId,
    int? orderIndex,
    int? targetSets,
    int? targetRepsMin,
    int? targetRepsMax,
    int? restSeconds,
    Value<double?> targetRpe = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> supersetGroupId = const Value.absent(),
  }) => RoutineExerciseRow(
    routineId: routineId ?? this.routineId,
    exerciseId: exerciseId ?? this.exerciseId,
    orderIndex: orderIndex ?? this.orderIndex,
    targetSets: targetSets ?? this.targetSets,
    targetRepsMin: targetRepsMin ?? this.targetRepsMin,
    targetRepsMax: targetRepsMax ?? this.targetRepsMax,
    restSeconds: restSeconds ?? this.restSeconds,
    targetRpe: targetRpe.present ? targetRpe.value : this.targetRpe,
    notes: notes.present ? notes.value : this.notes,
    supersetGroupId: supersetGroupId.present
        ? supersetGroupId.value
        : this.supersetGroupId,
  );
  RoutineExerciseRow copyWithCompanion(RoutineExercisesTableCompanion data) {
    return RoutineExerciseRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetRepsMin: data.targetRepsMin.present
          ? data.targetRepsMin.value
          : this.targetRepsMin,
      targetRepsMax: data.targetRepsMax.present
          ? data.targetRepsMax.value
          : this.targetRepsMax,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      targetRpe: data.targetRpe.present ? data.targetRpe.value : this.targetRpe,
      notes: data.notes.present ? data.notes.value : this.notes,
      supersetGroupId: data.supersetGroupId.present
          ? data.supersetGroupId.value
          : this.supersetGroupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExerciseRow(')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('targetRpe: $targetRpe, ')
          ..write('notes: $notes, ')
          ..write('supersetGroupId: $supersetGroupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    routineId,
    exerciseId,
    orderIndex,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    restSeconds,
    targetRpe,
    notes,
    supersetGroupId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineExerciseRow &&
          other.routineId == this.routineId &&
          other.exerciseId == this.exerciseId &&
          other.orderIndex == this.orderIndex &&
          other.targetSets == this.targetSets &&
          other.targetRepsMin == this.targetRepsMin &&
          other.targetRepsMax == this.targetRepsMax &&
          other.restSeconds == this.restSeconds &&
          other.targetRpe == this.targetRpe &&
          other.notes == this.notes &&
          other.supersetGroupId == this.supersetGroupId);
}

class RoutineExercisesTableCompanion
    extends UpdateCompanion<RoutineExerciseRow> {
  final Value<String> routineId;
  final Value<String> exerciseId;
  final Value<int> orderIndex;
  final Value<int> targetSets;
  final Value<int> targetRepsMin;
  final Value<int> targetRepsMax;
  final Value<int> restSeconds;
  final Value<double?> targetRpe;
  final Value<String?> notes;
  final Value<String?> supersetGroupId;
  final Value<int> rowid;
  const RoutineExercisesTableCompanion({
    this.routineId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.targetRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.supersetGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineExercisesTableCompanion.insert({
    required String routineId,
    required String exerciseId,
    required int orderIndex,
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.targetRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.supersetGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       exerciseId = Value(exerciseId),
       orderIndex = Value(orderIndex);
  static Insertable<RoutineExerciseRow> custom({
    Expression<String>? routineId,
    Expression<String>? exerciseId,
    Expression<int>? orderIndex,
    Expression<int>? targetSets,
    Expression<int>? targetRepsMin,
    Expression<int>? targetRepsMax,
    Expression<int>? restSeconds,
    Expression<double>? targetRpe,
    Expression<String>? notes,
    Expression<String>? supersetGroupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetRepsMin != null) 'target_reps_min': targetRepsMin,
      if (targetRepsMax != null) 'target_reps_max': targetRepsMax,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (targetRpe != null) 'target_rpe': targetRpe,
      if (notes != null) 'notes': notes,
      if (supersetGroupId != null) 'superset_group_id': supersetGroupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineExercisesTableCompanion copyWith({
    Value<String>? routineId,
    Value<String>? exerciseId,
    Value<int>? orderIndex,
    Value<int>? targetSets,
    Value<int>? targetRepsMin,
    Value<int>? targetRepsMax,
    Value<int>? restSeconds,
    Value<double?>? targetRpe,
    Value<String?>? notes,
    Value<String?>? supersetGroupId,
    Value<int>? rowid,
  }) {
    return RoutineExercisesTableCompanion(
      routineId: routineId ?? this.routineId,
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      targetSets: targetSets ?? this.targetSets,
      targetRepsMin: targetRepsMin ?? this.targetRepsMin,
      targetRepsMax: targetRepsMax ?? this.targetRepsMax,
      restSeconds: restSeconds ?? this.restSeconds,
      targetRpe: targetRpe ?? this.targetRpe,
      notes: notes ?? this.notes,
      supersetGroupId: supersetGroupId ?? this.supersetGroupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetRepsMin.present) {
      map['target_reps_min'] = Variable<int>(targetRepsMin.value);
    }
    if (targetRepsMax.present) {
      map['target_reps_max'] = Variable<int>(targetRepsMax.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (targetRpe.present) {
      map['target_rpe'] = Variable<double>(targetRpe.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (supersetGroupId.present) {
      map['superset_group_id'] = Variable<String>(supersetGroupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesTableCompanion(')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('targetRpe: $targetRpe, ')
          ..write('notes: $notes, ')
          ..write('supersetGroupId: $supersetGroupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTableTable extends WorkoutSessionsTable
    with TableInfo<$WorkoutSessionsTableTable, WorkoutSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMsMeta = const VerificationMeta(
    'endedAtMs',
  );
  @override
  late final GeneratedColumn<int> endedAtMs = GeneratedColumn<int>(
    'ended_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_routines (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startedAtMs,
    endedAtMs,
    routineId,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('ended_at_ms')) {
      context.handle(
        _endedAtMsMeta,
        endedAtMs.isAcceptableOrUnknown(data['ended_at_ms']!, _endedAtMsMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      endedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_ms'],
      ),
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutSessionsTableTable createAlias(String alias) {
    return $WorkoutSessionsTableTable(attachedDatabase, alias);
  }
}

class WorkoutSessionRow extends DataClass
    implements Insertable<WorkoutSessionRow> {
  final String id;
  final String name;
  final int startedAtMs;
  final int? endedAtMs;
  final String? routineId;
  final String? notes;
  const WorkoutSessionRow({
    required this.id,
    required this.name,
    required this.startedAtMs,
    this.endedAtMs,
    this.routineId,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    if (!nullToAbsent || endedAtMs != null) {
      map['ended_at_ms'] = Variable<int>(endedAtMs);
    }
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsTableCompanion(
      id: Value(id),
      name: Value(name),
      startedAtMs: Value(startedAtMs),
      endedAtMs: endedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtMs),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      endedAtMs: serializer.fromJson<int?>(json['endedAtMs']),
      routineId: serializer.fromJson<String?>(json['routineId']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'endedAtMs': serializer.toJson<int?>(endedAtMs),
      'routineId': serializer.toJson<String?>(routineId),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSessionRow copyWith({
    String? id,
    String? name,
    int? startedAtMs,
    Value<int?> endedAtMs = const Value.absent(),
    Value<String?> routineId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutSessionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    endedAtMs: endedAtMs.present ? endedAtMs.value : this.endedAtMs,
    routineId: routineId.present ? routineId.value : this.routineId,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutSessionRow copyWithCompanion(WorkoutSessionsTableCompanion data) {
    return WorkoutSessionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      endedAtMs: data.endedAtMs.present ? data.endedAtMs.value : this.endedAtMs,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('routineId: $routineId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, startedAtMs, endedAtMs, routineId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.startedAtMs == this.startedAtMs &&
          other.endedAtMs == this.endedAtMs &&
          other.routineId == this.routineId &&
          other.notes == this.notes);
}

class WorkoutSessionsTableCompanion extends UpdateCompanion<WorkoutSessionRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> startedAtMs;
  final Value<int?> endedAtMs;
  final Value<String?> routineId;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSessionsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.endedAtMs = const Value.absent(),
    this.routineId = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsTableCompanion.insert({
    required String id,
    required String name,
    required int startedAtMs,
    this.endedAtMs = const Value.absent(),
    this.routineId = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       startedAtMs = Value(startedAtMs);
  static Insertable<WorkoutSessionRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? startedAtMs,
    Expression<int>? endedAtMs,
    Expression<String>? routineId,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (endedAtMs != null) 'ended_at_ms': endedAtMs,
      if (routineId != null) 'routine_id': routineId,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? startedAtMs,
    Value<int?>? endedAtMs,
    Value<String?>? routineId,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      endedAtMs: endedAtMs ?? this.endedAtMs,
      routineId: routineId ?? this.routineId,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (endedAtMs.present) {
      map['ended_at_ms'] = Variable<int>(endedAtMs.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('routineId: $routineId, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoggedSetsTableTable extends LoggedSetsTable
    with TableInfo<$LoggedSetsTableTable, LoggedSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoggedSetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setTypeMeta = const VerificationMeta(
    'setType',
  );
  @override
  late final GeneratedColumn<String> setType = GeneratedColumn<String>(
    'set_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPerArmMeta = const VerificationMeta(
    'isPerArm',
  );
  @override
  late final GeneratedColumn<bool> isPerArm = GeneratedColumn<bool>(
    'is_per_arm',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_per_arm" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMsMeta = const VerificationMeta(
    'completedAtMs',
  );
  @override
  late final GeneratedColumn<int> completedAtMs = GeneratedColumn<int>(
    'completed_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersetGroupIdMeta = const VerificationMeta(
    'supersetGroupId',
  );
  @override
  late final GeneratedColumn<String> supersetGroupId = GeneratedColumn<String>(
    'superset_group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    orderIndex,
    setType,
    weightKg,
    reps,
    rpe,
    isPerArm,
    isCompleted,
    completedAtMs,
    notes,
    supersetGroupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'logged_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoggedSetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('set_type')) {
      context.handle(
        _setTypeMeta,
        setType.isAcceptableOrUnknown(data['set_type']!, _setTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_setTypeMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('is_per_arm')) {
      context.handle(
        _isPerArmMeta,
        isPerArm.isAcceptableOrUnknown(data['is_per_arm']!, _isPerArmMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at_ms')) {
      context.handle(
        _completedAtMsMeta,
        completedAtMs.isAcceptableOrUnknown(
          data['completed_at_ms']!,
          _completedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('superset_group_id')) {
      context.handle(
        _supersetGroupIdMeta,
        supersetGroupId.isAcceptableOrUnknown(
          data['superset_group_id']!,
          _supersetGroupIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoggedSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoggedSetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      setType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_type'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      isPerArm: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_per_arm'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_ms'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      supersetGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}superset_group_id'],
      ),
    );
  }

  @override
  $LoggedSetsTableTable createAlias(String alias) {
    return $LoggedSetsTableTable(attachedDatabase, alias);
  }
}

class LoggedSetRow extends DataClass implements Insertable<LoggedSetRow> {
  final String id;
  final String sessionId;
  final String exerciseId;
  final int orderIndex;
  final String setType;
  final double weightKg;
  final int reps;
  final double? rpe;
  final bool isPerArm;
  final bool isCompleted;
  final int? completedAtMs;
  final String? notes;
  final String? supersetGroupId;
  const LoggedSetRow({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.orderIndex,
    required this.setType,
    required this.weightKg,
    required this.reps,
    this.rpe,
    required this.isPerArm,
    required this.isCompleted,
    this.completedAtMs,
    this.notes,
    this.supersetGroupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['order_index'] = Variable<int>(orderIndex);
    map['set_type'] = Variable<String>(setType);
    map['weight_kg'] = Variable<double>(weightKg);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['is_per_arm'] = Variable<bool>(isPerArm);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAtMs != null) {
      map['completed_at_ms'] = Variable<int>(completedAtMs);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || supersetGroupId != null) {
      map['superset_group_id'] = Variable<String>(supersetGroupId);
    }
    return map;
  }

  LoggedSetsTableCompanion toCompanion(bool nullToAbsent) {
    return LoggedSetsTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      orderIndex: Value(orderIndex),
      setType: Value(setType),
      weightKg: Value(weightKg),
      reps: Value(reps),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      isPerArm: Value(isPerArm),
      isCompleted: Value(isCompleted),
      completedAtMs: completedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMs),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      supersetGroupId: supersetGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(supersetGroupId),
    );
  }

  factory LoggedSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoggedSetRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      setType: serializer.fromJson<String>(json['setType']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      reps: serializer.fromJson<int>(json['reps']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      isPerArm: serializer.fromJson<bool>(json['isPerArm']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAtMs: serializer.fromJson<int?>(json['completedAtMs']),
      notes: serializer.fromJson<String?>(json['notes']),
      supersetGroupId: serializer.fromJson<String?>(json['supersetGroupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'setType': serializer.toJson<String>(setType),
      'weightKg': serializer.toJson<double>(weightKg),
      'reps': serializer.toJson<int>(reps),
      'rpe': serializer.toJson<double?>(rpe),
      'isPerArm': serializer.toJson<bool>(isPerArm),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAtMs': serializer.toJson<int?>(completedAtMs),
      'notes': serializer.toJson<String?>(notes),
      'supersetGroupId': serializer.toJson<String?>(supersetGroupId),
    };
  }

  LoggedSetRow copyWith({
    String? id,
    String? sessionId,
    String? exerciseId,
    int? orderIndex,
    String? setType,
    double? weightKg,
    int? reps,
    Value<double?> rpe = const Value.absent(),
    bool? isPerArm,
    bool? isCompleted,
    Value<int?> completedAtMs = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> supersetGroupId = const Value.absent(),
  }) => LoggedSetRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    orderIndex: orderIndex ?? this.orderIndex,
    setType: setType ?? this.setType,
    weightKg: weightKg ?? this.weightKg,
    reps: reps ?? this.reps,
    rpe: rpe.present ? rpe.value : this.rpe,
    isPerArm: isPerArm ?? this.isPerArm,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAtMs: completedAtMs.present
        ? completedAtMs.value
        : this.completedAtMs,
    notes: notes.present ? notes.value : this.notes,
    supersetGroupId: supersetGroupId.present
        ? supersetGroupId.value
        : this.supersetGroupId,
  );
  LoggedSetRow copyWithCompanion(LoggedSetsTableCompanion data) {
    return LoggedSetRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      setType: data.setType.present ? data.setType.value : this.setType,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      isPerArm: data.isPerArm.present ? data.isPerArm.value : this.isPerArm,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAtMs: data.completedAtMs.present
          ? data.completedAtMs.value
          : this.completedAtMs,
      notes: data.notes.present ? data.notes.value : this.notes,
      supersetGroupId: data.supersetGroupId.present
          ? data.supersetGroupId.value
          : this.supersetGroupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('setType: $setType, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('rpe: $rpe, ')
          ..write('isPerArm: $isPerArm, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('notes: $notes, ')
          ..write('supersetGroupId: $supersetGroupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    exerciseId,
    orderIndex,
    setType,
    weightKg,
    reps,
    rpe,
    isPerArm,
    isCompleted,
    completedAtMs,
    notes,
    supersetGroupId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoggedSetRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.orderIndex == this.orderIndex &&
          other.setType == this.setType &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.rpe == this.rpe &&
          other.isPerArm == this.isPerArm &&
          other.isCompleted == this.isCompleted &&
          other.completedAtMs == this.completedAtMs &&
          other.notes == this.notes &&
          other.supersetGroupId == this.supersetGroupId);
}

class LoggedSetsTableCompanion extends UpdateCompanion<LoggedSetRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<int> orderIndex;
  final Value<String> setType;
  final Value<double> weightKg;
  final Value<int> reps;
  final Value<double?> rpe;
  final Value<bool> isPerArm;
  final Value<bool> isCompleted;
  final Value<int?> completedAtMs;
  final Value<String?> notes;
  final Value<String?> supersetGroupId;
  final Value<int> rowid;
  const LoggedSetsTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.setType = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.rpe = const Value.absent(),
    this.isPerArm = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAtMs = const Value.absent(),
    this.notes = const Value.absent(),
    this.supersetGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoggedSetsTableCompanion.insert({
    required String id,
    required String sessionId,
    required String exerciseId,
    required int orderIndex,
    required String setType,
    required double weightKg,
    required int reps,
    this.rpe = const Value.absent(),
    this.isPerArm = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAtMs = const Value.absent(),
    this.notes = const Value.absent(),
    this.supersetGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       orderIndex = Value(orderIndex),
       setType = Value(setType),
       weightKg = Value(weightKg),
       reps = Value(reps);
  static Insertable<LoggedSetRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<int>? orderIndex,
    Expression<String>? setType,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<double>? rpe,
    Expression<bool>? isPerArm,
    Expression<bool>? isCompleted,
    Expression<int>? completedAtMs,
    Expression<String>? notes,
    Expression<String>? supersetGroupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (setType != null) 'set_type': setType,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (rpe != null) 'rpe': rpe,
      if (isPerArm != null) 'is_per_arm': isPerArm,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAtMs != null) 'completed_at_ms': completedAtMs,
      if (notes != null) 'notes': notes,
      if (supersetGroupId != null) 'superset_group_id': supersetGroupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoggedSetsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? exerciseId,
    Value<int>? orderIndex,
    Value<String>? setType,
    Value<double>? weightKg,
    Value<int>? reps,
    Value<double?>? rpe,
    Value<bool>? isPerArm,
    Value<bool>? isCompleted,
    Value<int?>? completedAtMs,
    Value<String?>? notes,
    Value<String?>? supersetGroupId,
    Value<int>? rowid,
  }) {
    return LoggedSetsTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      setType: setType ?? this.setType,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      rpe: rpe ?? this.rpe,
      isPerArm: isPerArm ?? this.isPerArm,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAtMs: completedAtMs ?? this.completedAtMs,
      notes: notes ?? this.notes,
      supersetGroupId: supersetGroupId ?? this.supersetGroupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(setType.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (isPerArm.present) {
      map['is_per_arm'] = Variable<bool>(isPerArm.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAtMs.present) {
      map['completed_at_ms'] = Variable<int>(completedAtMs.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (supersetGroupId.present) {
      map['superset_group_id'] = Variable<String>(supersetGroupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetsTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('setType: $setType, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('rpe: $rpe, ')
          ..write('isPerArm: $isPerArm, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('notes: $notes, ')
          ..write('supersetGroupId: $supersetGroupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTableTable extends XpEventsTable
    with TableInfo<$XpEventsTableTable, XpEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    amount,
    description,
    createdAtMs,
    sessionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
    );
  }

  @override
  $XpEventsTableTable createAlias(String alias) {
    return $XpEventsTableTable(attachedDatabase, alias);
  }
}

class XpEventRow extends DataClass implements Insertable<XpEventRow> {
  final String id;
  final String type;
  final int amount;
  final String description;
  final int createdAtMs;
  final String? sessionId;
  const XpEventRow({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAtMs,
    this.sessionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['description'] = Variable<String>(description);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    return map;
  }

  XpEventsTableCompanion toCompanion(bool nullToAbsent) {
    return XpEventsTableCompanion(
      id: Value(id),
      type: Value(type),
      amount: Value(amount),
      description: Value(description),
      createdAtMs: Value(createdAtMs),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
    );
  }

  factory XpEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEventRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'description': serializer.toJson<String>(description),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'sessionId': serializer.toJson<String?>(sessionId),
    };
  }

  XpEventRow copyWith({
    String? id,
    String? type,
    int? amount,
    String? description,
    int? createdAtMs,
    Value<String?> sessionId = const Value.absent(),
  }) => XpEventRow(
    id: id ?? this.id,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
  );
  XpEventRow copyWithCompanion(XpEventsTableCompanion data) {
    return XpEventRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEventRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, amount, description, createdAtMs, sessionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEventRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.createdAtMs == this.createdAtMs &&
          other.sessionId == this.sessionId);
}

class XpEventsTableCompanion extends UpdateCompanion<XpEventRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<int> amount;
  final Value<String> description;
  final Value<int> createdAtMs;
  final Value<String?> sessionId;
  final Value<int> rowid;
  const XpEventsTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  XpEventsTableCompanion.insert({
    required String id,
    required String type,
    required int amount,
    required String description,
    required int createdAtMs,
    this.sessionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       amount = Value(amount),
       description = Value(description),
       createdAtMs = Value(createdAtMs);
  static Insertable<XpEventRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<String>? description,
    Expression<int>? createdAtMs,
    Expression<String>? sessionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (sessionId != null) 'session_id': sessionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  XpEventsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<int>? amount,
    Value<String>? description,
    Value<int>? createdAtMs,
    Value<String?>? sessionId,
    Value<int>? rowid,
  }) {
    return XpEventsTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      sessionId: sessionId ?? this.sessionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('sessionId: $sessionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MuscleGroupsTableTable muscleGroupsTable =
      $MuscleGroupsTableTable(this);
  late final $SubMusclesTableTable subMusclesTable = $SubMusclesTableTable(
    this,
  );
  late final $ExercisesTableTable exercisesTable = $ExercisesTableTable(this);
  late final $ExerciseMuscleWeightsTableTable exerciseMuscleWeightsTable =
      $ExerciseMuscleWeightsTableTable(this);
  late final $WorkoutRoutinesTableTable workoutRoutinesTable =
      $WorkoutRoutinesTableTable(this);
  late final $RoutineExercisesTableTable routineExercisesTable =
      $RoutineExercisesTableTable(this);
  late final $WorkoutSessionsTableTable workoutSessionsTable =
      $WorkoutSessionsTableTable(this);
  late final $LoggedSetsTableTable loggedSetsTable = $LoggedSetsTableTable(
    this,
  );
  late final $XpEventsTableTable xpEventsTable = $XpEventsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    muscleGroupsTable,
    subMusclesTable,
    exercisesTable,
    exerciseMuscleWeightsTable,
    workoutRoutinesTable,
    routineExercisesTable,
    workoutSessionsTable,
    loggedSetsTable,
    xpEventsTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'muscle_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sub_muscles', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_muscle_weights', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sub_muscles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_muscle_weights', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('logged_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('logged_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('xp_events', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$MuscleGroupsTableTableCreateCompanionBuilder =
    MuscleGroupsTableCompanion Function({
      required String id,
      required String name,
      required String shortDescription,
      required int sortOrder,
      Value<bool> isAnteriorDefault,
      Value<int> rowid,
    });
typedef $$MuscleGroupsTableTableUpdateCompanionBuilder =
    MuscleGroupsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> shortDescription,
      Value<int> sortOrder,
      Value<bool> isAnteriorDefault,
      Value<int> rowid,
    });

final class $$MuscleGroupsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $MuscleGroupsTableTable, MuscleGroupRow> {
  $$MuscleGroupsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SubMusclesTableTable, List<SubMuscleRow>>
  _subMusclesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subMusclesTable,
    aliasName: 'muscle_groups__id__sub_muscles__muscle_group_id',
  );

  $$SubMusclesTableTableProcessedTableManager get subMusclesTableRefs {
    final manager = $$SubMusclesTableTableTableManager(
      $_db,
      $_db.subMusclesTable,
    ).filter((f) => f.muscleGroupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _subMusclesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MuscleGroupsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MuscleGroupsTableTable> {
  $$MuscleGroupsTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAnteriorDefault => $composableBuilder(
    column: $table.isAnteriorDefault,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> subMusclesTableRefs(
    Expression<bool> Function($$SubMusclesTableTableFilterComposer f) f,
  ) {
    final $$SubMusclesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subMusclesTable,
      getReferencedColumn: (t) => t.muscleGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubMusclesTableTableFilterComposer(
            $db: $db,
            $table: $db.subMusclesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MuscleGroupsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MuscleGroupsTableTable> {
  $$MuscleGroupsTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAnteriorDefault => $composableBuilder(
    column: $table.isAnteriorDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MuscleGroupsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MuscleGroupsTableTable> {
  $$MuscleGroupsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isAnteriorDefault => $composableBuilder(
    column: $table.isAnteriorDefault,
    builder: (column) => column,
  );

  Expression<T> subMusclesTableRefs<T extends Object>(
    Expression<T> Function($$SubMusclesTableTableAnnotationComposer a) f,
  ) {
    final $$SubMusclesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subMusclesTable,
      getReferencedColumn: (t) => t.muscleGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubMusclesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.subMusclesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MuscleGroupsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MuscleGroupsTableTable,
          MuscleGroupRow,
          $$MuscleGroupsTableTableFilterComposer,
          $$MuscleGroupsTableTableOrderingComposer,
          $$MuscleGroupsTableTableAnnotationComposer,
          $$MuscleGroupsTableTableCreateCompanionBuilder,
          $$MuscleGroupsTableTableUpdateCompanionBuilder,
          (MuscleGroupRow, $$MuscleGroupsTableTableReferences),
          MuscleGroupRow,
          PrefetchHooks Function({bool subMusclesTableRefs})
        > {
  $$MuscleGroupsTableTableTableManager(
    _$AppDatabase db,
    $MuscleGroupsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MuscleGroupsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MuscleGroupsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MuscleGroupsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortDescription = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isAnteriorDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MuscleGroupsTableCompanion(
                id: id,
                name: name,
                shortDescription: shortDescription,
                sortOrder: sortOrder,
                isAnteriorDefault: isAnteriorDefault,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shortDescription,
                required int sortOrder,
                Value<bool> isAnteriorDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MuscleGroupsTableCompanion.insert(
                id: id,
                name: name,
                shortDescription: shortDescription,
                sortOrder: sortOrder,
                isAnteriorDefault: isAnteriorDefault,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MuscleGroupsTableTable, MuscleGroupRow>(table),
                  $$MuscleGroupsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({subMusclesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (subMusclesTableRefs) db.subMusclesTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (subMusclesTableRefs)
                    await $_getPrefetchedDataByColumns<
                      MuscleGroupRow,
                      $MuscleGroupsTableTable,
                      SubMuscleRow,
                      $SubMusclesTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$MuscleGroupsTableTableReferences
                          ._subMusclesTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MuscleGroupsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).subMusclesTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'muscle_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MuscleGroupsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MuscleGroupsTableTable,
      MuscleGroupRow,
      $$MuscleGroupsTableTableFilterComposer,
      $$MuscleGroupsTableTableOrderingComposer,
      $$MuscleGroupsTableTableAnnotationComposer,
      $$MuscleGroupsTableTableCreateCompanionBuilder,
      $$MuscleGroupsTableTableUpdateCompanionBuilder,
      (MuscleGroupRow, $$MuscleGroupsTableTableReferences),
      MuscleGroupRow,
      PrefetchHooks Function({bool subMusclesTableRefs})
    >;
typedef $$SubMusclesTableTableCreateCompanionBuilder =
    SubMusclesTableCompanion Function({
      required String id,
      required String muscleGroupId,
      required String name,
      required String functionCue,
      required int defaultWeeklyMinSets,
      required int defaultWeeklyMaxSets,
      required int recoveryHoursBase,
      required bool isFrontSide,
      required bool isBackSide,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SubMusclesTableTableUpdateCompanionBuilder =
    SubMusclesTableCompanion Function({
      Value<String> id,
      Value<String> muscleGroupId,
      Value<String> name,
      Value<String> functionCue,
      Value<int> defaultWeeklyMinSets,
      Value<int> defaultWeeklyMaxSets,
      Value<int> recoveryHoursBase,
      Value<bool> isFrontSide,
      Value<bool> isBackSide,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SubMusclesTableTableReferences
    extends BaseReferences<_$AppDatabase, $SubMusclesTableTable, SubMuscleRow> {
  $$SubMusclesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MuscleGroupsTableTable _muscleGroupIdTable(_$AppDatabase db) => db
      .muscleGroupsTable
      .createAlias('sub_muscles__muscle_group_id__muscle_groups__id');

  $$MuscleGroupsTableTableProcessedTableManager get muscleGroupId {
    final $_column = $_itemColumn<String>('muscle_group_id')!;

    final manager = $$MuscleGroupsTableTableTableManager(
      $_db,
      $_db.muscleGroupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_muscleGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ExerciseMuscleWeightsTableTable,
    List<ExerciseMuscleWeightRow>
  >
  _exerciseMuscleWeightsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.exerciseMuscleWeightsTable,
        aliasName: 'sub_muscles__id__exercise_muscle_weights__sub_muscle_id',
      );

  $$ExerciseMuscleWeightsTableTableProcessedTableManager
  get exerciseMuscleWeightsTableRefs {
    final manager = $$ExerciseMuscleWeightsTableTableTableManager(
      $_db,
      $_db.exerciseMuscleWeightsTable,
    ).filter((f) => f.subMuscleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exerciseMuscleWeightsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubMusclesTableTableFilterComposer
    extends Composer<_$AppDatabase, $SubMusclesTableTable> {
  $$SubMusclesTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get functionCue => $composableBuilder(
    column: $table.functionCue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultWeeklyMinSets => $composableBuilder(
    column: $table.defaultWeeklyMinSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultWeeklyMaxSets => $composableBuilder(
    column: $table.defaultWeeklyMaxSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recoveryHoursBase => $composableBuilder(
    column: $table.recoveryHoursBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFrontSide => $composableBuilder(
    column: $table.isFrontSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBackSide => $composableBuilder(
    column: $table.isBackSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MuscleGroupsTableTableFilterComposer get muscleGroupId {
    final $$MuscleGroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.muscleGroupId,
      referencedTable: $db.muscleGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MuscleGroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.muscleGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> exerciseMuscleWeightsTableRefs(
    Expression<bool> Function($$ExerciseMuscleWeightsTableTableFilterComposer f)
    f,
  ) {
    final $$ExerciseMuscleWeightsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseMuscleWeightsTable,
          getReferencedColumn: (t) => t.subMuscleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseMuscleWeightsTableTableFilterComposer(
                $db: $db,
                $table: $db.exerciseMuscleWeightsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SubMusclesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SubMusclesTableTable> {
  $$SubMusclesTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get functionCue => $composableBuilder(
    column: $table.functionCue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultWeeklyMinSets => $composableBuilder(
    column: $table.defaultWeeklyMinSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultWeeklyMaxSets => $composableBuilder(
    column: $table.defaultWeeklyMaxSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recoveryHoursBase => $composableBuilder(
    column: $table.recoveryHoursBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFrontSide => $composableBuilder(
    column: $table.isFrontSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBackSide => $composableBuilder(
    column: $table.isBackSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MuscleGroupsTableTableOrderingComposer get muscleGroupId {
    final $$MuscleGroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.muscleGroupId,
      referencedTable: $db.muscleGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MuscleGroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.muscleGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubMusclesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubMusclesTableTable> {
  $$SubMusclesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get functionCue => $composableBuilder(
    column: $table.functionCue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultWeeklyMinSets => $composableBuilder(
    column: $table.defaultWeeklyMinSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultWeeklyMaxSets => $composableBuilder(
    column: $table.defaultWeeklyMaxSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recoveryHoursBase => $composableBuilder(
    column: $table.recoveryHoursBase,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFrontSide => $composableBuilder(
    column: $table.isFrontSide,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBackSide => $composableBuilder(
    column: $table.isBackSide,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MuscleGroupsTableTableAnnotationComposer get muscleGroupId {
    final $$MuscleGroupsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.muscleGroupId,
          referencedTable: $db.muscleGroupsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MuscleGroupsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.muscleGroupsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> exerciseMuscleWeightsTableRefs<T extends Object>(
    Expression<T> Function(
      $$ExerciseMuscleWeightsTableTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ExerciseMuscleWeightsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseMuscleWeightsTable,
          getReferencedColumn: (t) => t.subMuscleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseMuscleWeightsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseMuscleWeightsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SubMusclesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubMusclesTableTable,
          SubMuscleRow,
          $$SubMusclesTableTableFilterComposer,
          $$SubMusclesTableTableOrderingComposer,
          $$SubMusclesTableTableAnnotationComposer,
          $$SubMusclesTableTableCreateCompanionBuilder,
          $$SubMusclesTableTableUpdateCompanionBuilder,
          (SubMuscleRow, $$SubMusclesTableTableReferences),
          SubMuscleRow,
          PrefetchHooks Function({
            bool muscleGroupId,
            bool exerciseMuscleWeightsTableRefs,
          })
        > {
  $$SubMusclesTableTableTableManager(
    _$AppDatabase db,
    $SubMusclesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubMusclesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubMusclesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubMusclesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> muscleGroupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> functionCue = const Value.absent(),
                Value<int> defaultWeeklyMinSets = const Value.absent(),
                Value<int> defaultWeeklyMaxSets = const Value.absent(),
                Value<int> recoveryHoursBase = const Value.absent(),
                Value<bool> isFrontSide = const Value.absent(),
                Value<bool> isBackSide = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubMusclesTableCompanion(
                id: id,
                muscleGroupId: muscleGroupId,
                name: name,
                functionCue: functionCue,
                defaultWeeklyMinSets: defaultWeeklyMinSets,
                defaultWeeklyMaxSets: defaultWeeklyMaxSets,
                recoveryHoursBase: recoveryHoursBase,
                isFrontSide: isFrontSide,
                isBackSide: isBackSide,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String muscleGroupId,
                required String name,
                required String functionCue,
                required int defaultWeeklyMinSets,
                required int defaultWeeklyMaxSets,
                required int recoveryHoursBase,
                required bool isFrontSide,
                required bool isBackSide,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubMusclesTableCompanion.insert(
                id: id,
                muscleGroupId: muscleGroupId,
                name: name,
                functionCue: functionCue,
                defaultWeeklyMinSets: defaultWeeklyMinSets,
                defaultWeeklyMaxSets: defaultWeeklyMaxSets,
                recoveryHoursBase: recoveryHoursBase,
                isFrontSide: isFrontSide,
                isBackSide: isBackSide,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubMusclesTableTable, SubMuscleRow>(table),
                  $$SubMusclesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                muscleGroupId = false,
                exerciseMuscleWeightsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exerciseMuscleWeightsTableRefs)
                      db.exerciseMuscleWeightsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (muscleGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.muscleGroupId,
                            referencedTable: $$SubMusclesTableTableReferences
                                ._muscleGroupIdTable(db),
                            referencedColumn: $$SubMusclesTableTableReferences
                                ._muscleGroupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exerciseMuscleWeightsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          SubMuscleRow,
                          $SubMusclesTableTable,
                          ExerciseMuscleWeightRow,
                          $ExerciseMuscleWeightsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubMusclesTableTableReferences
                              ._exerciseMuscleWeightsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubMusclesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseMuscleWeightsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sub_muscle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubMusclesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubMusclesTableTable,
      SubMuscleRow,
      $$SubMusclesTableTableFilterComposer,
      $$SubMusclesTableTableOrderingComposer,
      $$SubMusclesTableTableAnnotationComposer,
      $$SubMusclesTableTableCreateCompanionBuilder,
      $$SubMusclesTableTableUpdateCompanionBuilder,
      (SubMuscleRow, $$SubMusclesTableTableReferences),
      SubMuscleRow,
      PrefetchHooks Function({
        bool muscleGroupId,
        bool exerciseMuscleWeightsTableRefs,
      })
    >;
typedef $$ExercisesTableTableCreateCompanionBuilder =
    ExercisesTableCompanion Function({
      required String id,
      required String name,
      required String movementPattern,
      required String equipment,
      Value<String> instructions,
      Value<bool> isUnilateral,
      Value<bool> isBodyweight,
      Value<bool> isCustom,
      Value<int> rowid,
    });
typedef $$ExercisesTableTableUpdateCompanionBuilder =
    ExercisesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> movementPattern,
      Value<String> equipment,
      Value<String> instructions,
      Value<bool> isUnilateral,
      Value<bool> isBodyweight,
      Value<bool> isCustom,
      Value<int> rowid,
    });

final class $$ExercisesTableTableReferences
    extends BaseReferences<_$AppDatabase, $ExercisesTableTable, ExerciseRow> {
  $$ExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ExerciseMuscleWeightsTableTable,
    List<ExerciseMuscleWeightRow>
  >
  _exerciseMuscleWeightsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.exerciseMuscleWeightsTable,
        aliasName: 'exercises__id__exercise_muscle_weights__exercise_id',
      );

  $$ExerciseMuscleWeightsTableTableProcessedTableManager
  get exerciseMuscleWeightsTableRefs {
    final manager = $$ExerciseMuscleWeightsTableTableTableManager(
      $_db,
      $_db.exerciseMuscleWeightsTable,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exerciseMuscleWeightsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RoutineExercisesTableTable,
    List<RoutineExerciseRow>
  >
  _routineExercisesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.routineExercisesTable,
        aliasName: 'exercises__id__routine_exercises__exercise_id',
      );

  $$RoutineExercisesTableTableProcessedTableManager
  get routineExercisesTableRefs {
    final manager = $$RoutineExercisesTableTableTableManager(
      $_db,
      $_db.routineExercisesTable,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoggedSetsTableTable, List<LoggedSetRow>>
  _loggedSetsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loggedSetsTable,
    aliasName: 'exercises__id__logged_sets__exercise_id',
  );

  $$LoggedSetsTableTableProcessedTableManager get loggedSetsTableRefs {
    final manager = $$LoggedSetsTableTableTableManager(
      $_db,
      $_db.loggedSetsTable,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _loggedSetsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementPattern => $composableBuilder(
    column: $table.movementPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnilateral => $composableBuilder(
    column: $table.isUnilateral,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBodyweight => $composableBuilder(
    column: $table.isBodyweight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> exerciseMuscleWeightsTableRefs(
    Expression<bool> Function($$ExerciseMuscleWeightsTableTableFilterComposer f)
    f,
  ) {
    final $$ExerciseMuscleWeightsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseMuscleWeightsTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseMuscleWeightsTableTableFilterComposer(
                $db: $db,
                $table: $db.exerciseMuscleWeightsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> routineExercisesTableRefs(
    Expression<bool> Function($$RoutineExercisesTableTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> loggedSetsTableRefs(
    Expression<bool> Function($$LoggedSetsTableTableFilterComposer f) f,
  ) {
    final $$LoggedSetsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSetsTable,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableTableFilterComposer(
            $db: $db,
            $table: $db.loggedSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementPattern => $composableBuilder(
    column: $table.movementPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnilateral => $composableBuilder(
    column: $table.isUnilateral,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBodyweight => $composableBuilder(
    column: $table.isBodyweight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get movementPattern => $composableBuilder(
    column: $table.movementPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUnilateral => $composableBuilder(
    column: $table.isUnilateral,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBodyweight => $composableBuilder(
    column: $table.isBodyweight,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  Expression<T> exerciseMuscleWeightsTableRefs<T extends Object>(
    Expression<T> Function(
      $$ExerciseMuscleWeightsTableTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ExerciseMuscleWeightsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseMuscleWeightsTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseMuscleWeightsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseMuscleWeightsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> routineExercisesTableRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> loggedSetsTableRefs<T extends Object>(
    Expression<T> Function($$LoggedSetsTableTableAnnotationComposer a) f,
  ) {
    final $$LoggedSetsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSetsTable,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loggedSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTableTable,
          ExerciseRow,
          $$ExercisesTableTableFilterComposer,
          $$ExercisesTableTableOrderingComposer,
          $$ExercisesTableTableAnnotationComposer,
          $$ExercisesTableTableCreateCompanionBuilder,
          $$ExercisesTableTableUpdateCompanionBuilder,
          (ExerciseRow, $$ExercisesTableTableReferences),
          ExerciseRow,
          PrefetchHooks Function({
            bool exerciseMuscleWeightsTableRefs,
            bool routineExercisesTableRefs,
            bool loggedSetsTableRefs,
          })
        > {
  $$ExercisesTableTableTableManager(
    _$AppDatabase db,
    $ExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> movementPattern = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<bool> isUnilateral = const Value.absent(),
                Value<bool> isBodyweight = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesTableCompanion(
                id: id,
                name: name,
                movementPattern: movementPattern,
                equipment: equipment,
                instructions: instructions,
                isUnilateral: isUnilateral,
                isBodyweight: isBodyweight,
                isCustom: isCustom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String movementPattern,
                required String equipment,
                Value<String> instructions = const Value.absent(),
                Value<bool> isUnilateral = const Value.absent(),
                Value<bool> isBodyweight = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesTableCompanion.insert(
                id: id,
                name: name,
                movementPattern: movementPattern,
                equipment: equipment,
                instructions: instructions,
                isUnilateral: isUnilateral,
                isBodyweight: isBodyweight,
                isCustom: isCustom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTableTable, ExerciseRow>(table),
                  $$ExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                exerciseMuscleWeightsTableRefs = false,
                routineExercisesTableRefs = false,
                loggedSetsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exerciseMuscleWeightsTableRefs)
                      db.exerciseMuscleWeightsTable,
                    if (routineExercisesTableRefs) db.routineExercisesTable,
                    if (loggedSetsTableRefs) db.loggedSetsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exerciseMuscleWeightsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExerciseRow,
                          $ExercisesTableTable,
                          ExerciseMuscleWeightRow,
                          $ExerciseMuscleWeightsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableTableReferences
                              ._exerciseMuscleWeightsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseMuscleWeightsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (routineExercisesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExerciseRow,
                          $ExercisesTableTable,
                          RoutineExerciseRow,
                          $RoutineExercisesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableTableReferences
                              ._routineExercisesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).routineExercisesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (loggedSetsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExerciseRow,
                          $ExercisesTableTable,
                          LoggedSetRow,
                          $LoggedSetsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableTableReferences
                              ._loggedSetsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).loggedSetsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTableTable,
      ExerciseRow,
      $$ExercisesTableTableFilterComposer,
      $$ExercisesTableTableOrderingComposer,
      $$ExercisesTableTableAnnotationComposer,
      $$ExercisesTableTableCreateCompanionBuilder,
      $$ExercisesTableTableUpdateCompanionBuilder,
      (ExerciseRow, $$ExercisesTableTableReferences),
      ExerciseRow,
      PrefetchHooks Function({
        bool exerciseMuscleWeightsTableRefs,
        bool routineExercisesTableRefs,
        bool loggedSetsTableRefs,
      })
    >;
typedef $$ExerciseMuscleWeightsTableTableCreateCompanionBuilder =
    ExerciseMuscleWeightsTableCompanion Function({
      required String exerciseId,
      required String subMuscleId,
      required double weightFactor,
      required String role,
      Value<int> rowid,
    });
typedef $$ExerciseMuscleWeightsTableTableUpdateCompanionBuilder =
    ExerciseMuscleWeightsTableCompanion Function({
      Value<String> exerciseId,
      Value<String> subMuscleId,
      Value<double> weightFactor,
      Value<String> role,
      Value<int> rowid,
    });

final class $$ExerciseMuscleWeightsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExerciseMuscleWeightsTableTable,
          ExerciseMuscleWeightRow
        > {
  $$ExerciseMuscleWeightsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExercisesTableTable _exerciseIdTable(_$AppDatabase db) => db
      .exercisesTable
      .createAlias('exercise_muscle_weights__exercise_id__exercises__id');

  $$ExercisesTableTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableTableManager(
      $_db,
      $_db.exercisesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubMusclesTableTable _subMuscleIdTable(_$AppDatabase db) => db
      .subMusclesTable
      .createAlias('exercise_muscle_weights__sub_muscle_id__sub_muscles__id');

  $$SubMusclesTableTableProcessedTableManager get subMuscleId {
    final $_column = $_itemColumn<String>('sub_muscle_id')!;

    final manager = $$SubMusclesTableTableTableManager(
      $_db,
      $_db.subMusclesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subMuscleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExerciseMuscleWeightsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseMuscleWeightsTableTable> {
  $$ExerciseMuscleWeightsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get weightFactor => $composableBuilder(
    column: $table.weightFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  $$ExercisesTableTableFilterComposer get exerciseId {
    final $$ExercisesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableFilterComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubMusclesTableTableFilterComposer get subMuscleId {
    final $$SubMusclesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subMuscleId,
      referencedTable: $db.subMusclesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubMusclesTableTableFilterComposer(
            $db: $db,
            $table: $db.subMusclesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseMuscleWeightsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseMuscleWeightsTableTable> {
  $$ExerciseMuscleWeightsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get weightFactor => $composableBuilder(
    column: $table.weightFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExercisesTableTableOrderingComposer get exerciseId {
    final $$ExercisesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableOrderingComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubMusclesTableTableOrderingComposer get subMuscleId {
    final $$SubMusclesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subMuscleId,
      referencedTable: $db.subMusclesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubMusclesTableTableOrderingComposer(
            $db: $db,
            $table: $db.subMusclesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseMuscleWeightsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseMuscleWeightsTableTable> {
  $$ExerciseMuscleWeightsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get weightFactor => $composableBuilder(
    column: $table.weightFactor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  $$ExercisesTableTableAnnotationComposer get exerciseId {
    final $$ExercisesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubMusclesTableTableAnnotationComposer get subMuscleId {
    final $$SubMusclesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subMuscleId,
      referencedTable: $db.subMusclesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubMusclesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.subMusclesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseMuscleWeightsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseMuscleWeightsTableTable,
          ExerciseMuscleWeightRow,
          $$ExerciseMuscleWeightsTableTableFilterComposer,
          $$ExerciseMuscleWeightsTableTableOrderingComposer,
          $$ExerciseMuscleWeightsTableTableAnnotationComposer,
          $$ExerciseMuscleWeightsTableTableCreateCompanionBuilder,
          $$ExerciseMuscleWeightsTableTableUpdateCompanionBuilder,
          (
            ExerciseMuscleWeightRow,
            $$ExerciseMuscleWeightsTableTableReferences,
          ),
          ExerciseMuscleWeightRow,
          PrefetchHooks Function({bool exerciseId, bool subMuscleId})
        > {
  $$ExerciseMuscleWeightsTableTableTableManager(
    _$AppDatabase db,
    $ExerciseMuscleWeightsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseMuscleWeightsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExerciseMuscleWeightsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExerciseMuscleWeightsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<String> subMuscleId = const Value.absent(),
                Value<double> weightFactor = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseMuscleWeightsTableCompanion(
                exerciseId: exerciseId,
                subMuscleId: subMuscleId,
                weightFactor: weightFactor,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required String subMuscleId,
                required double weightFactor,
                required String role,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseMuscleWeightsTableCompanion.insert(
                exerciseId: exerciseId,
                subMuscleId: subMuscleId,
                weightFactor: weightFactor,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExerciseMuscleWeightsTableTable,
                    ExerciseMuscleWeightRow
                  >(table),
                  $$ExerciseMuscleWeightsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseId = false, subMuscleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable:
                            $$ExerciseMuscleWeightsTableTableReferences
                                ._exerciseIdTable(db),
                        referencedColumn:
                            $$ExerciseMuscleWeightsTableTableReferences
                                ._exerciseIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (subMuscleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.subMuscleId,
                        referencedTable:
                            $$ExerciseMuscleWeightsTableTableReferences
                                ._subMuscleIdTable(db),
                        referencedColumn:
                            $$ExerciseMuscleWeightsTableTableReferences
                                ._subMuscleIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseMuscleWeightsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseMuscleWeightsTableTable,
      ExerciseMuscleWeightRow,
      $$ExerciseMuscleWeightsTableTableFilterComposer,
      $$ExerciseMuscleWeightsTableTableOrderingComposer,
      $$ExerciseMuscleWeightsTableTableAnnotationComposer,
      $$ExerciseMuscleWeightsTableTableCreateCompanionBuilder,
      $$ExerciseMuscleWeightsTableTableUpdateCompanionBuilder,
      (ExerciseMuscleWeightRow, $$ExerciseMuscleWeightsTableTableReferences),
      ExerciseMuscleWeightRow,
      PrefetchHooks Function({bool exerciseId, bool subMuscleId})
    >;
typedef $$WorkoutRoutinesTableTableCreateCompanionBuilder =
    WorkoutRoutinesTableCompanion Function({
      required String id,
      required String name,
      Value<String> description,
      Value<String?> colorHex,
      Value<int?> createdAtMs,
      Value<int?> updatedAtMs,
      Value<int> rowid,
    });
typedef $$WorkoutRoutinesTableTableUpdateCompanionBuilder =
    WorkoutRoutinesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String?> colorHex,
      Value<int?> createdAtMs,
      Value<int?> updatedAtMs,
      Value<int> rowid,
    });

final class $$WorkoutRoutinesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutRoutinesTableTable,
          WorkoutRoutineRow
        > {
  $$WorkoutRoutinesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $RoutineExercisesTableTable,
    List<RoutineExerciseRow>
  >
  _routineExercisesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.routineExercisesTable,
        aliasName: 'workout_routines__id__routine_exercises__routine_id',
      );

  $$RoutineExercisesTableTableProcessedTableManager
  get routineExercisesTableRefs {
    final manager = $$RoutineExercisesTableTableTableManager(
      $_db,
      $_db.routineExercisesTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $WorkoutSessionsTableTable,
    List<WorkoutSessionRow>
  >
  _workoutSessionsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutSessionsTable,
        aliasName: 'workout_routines__id__workout_sessions__routine_id',
      );

  $$WorkoutSessionsTableTableProcessedTableManager
  get workoutSessionsTableRefs {
    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSessionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutRoutinesTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTableTable> {
  $$WorkoutRoutinesTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineExercisesTableRefs(
    Expression<bool> Function($$RoutineExercisesTableTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> workoutSessionsTableRefs(
    Expression<bool> Function($$WorkoutSessionsTableTableFilterComposer f) f,
  ) {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutRoutinesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTableTable> {
  $$WorkoutRoutinesTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutRoutinesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTableTable> {
  $$WorkoutRoutinesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  Expression<T> routineExercisesTableRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> workoutSessionsTableRefs<T extends Object>(
    Expression<T> Function($$WorkoutSessionsTableTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutRoutinesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutRoutinesTableTable,
          WorkoutRoutineRow,
          $$WorkoutRoutinesTableTableFilterComposer,
          $$WorkoutRoutinesTableTableOrderingComposer,
          $$WorkoutRoutinesTableTableAnnotationComposer,
          $$WorkoutRoutinesTableTableCreateCompanionBuilder,
          $$WorkoutRoutinesTableTableUpdateCompanionBuilder,
          (WorkoutRoutineRow, $$WorkoutRoutinesTableTableReferences),
          WorkoutRoutineRow,
          PrefetchHooks Function({
            bool routineExercisesTableRefs,
            bool workoutSessionsTableRefs,
          })
        > {
  $$WorkoutRoutinesTableTableTableManager(
    _$AppDatabase db,
    $WorkoutRoutinesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutRoutinesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutRoutinesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutRoutinesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<int?> createdAtMs = const Value.absent(),
                Value<int?> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRoutinesTableCompanion(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> colorHex = const Value.absent(),
                Value<int?> createdAtMs = const Value.absent(),
                Value<int?> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRoutinesTableCompanion.insert(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutRoutinesTableTable, WorkoutRoutineRow>(
                    table,
                  ),
                  $$WorkoutRoutinesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineExercisesTableRefs = false,
                workoutSessionsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineExercisesTableRefs) db.routineExercisesTable,
                    if (workoutSessionsTableRefs) db.workoutSessionsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineExercisesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRoutineRow,
                          $WorkoutRoutinesTableTable,
                          RoutineExerciseRow,
                          $RoutineExercisesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutRoutinesTableTableReferences
                              ._routineExercisesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutRoutinesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).routineExercisesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (workoutSessionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRoutineRow,
                          $WorkoutRoutinesTableTable,
                          WorkoutSessionRow,
                          $WorkoutSessionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutRoutinesTableTableReferences
                              ._workoutSessionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutRoutinesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSessionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutRoutinesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutRoutinesTableTable,
      WorkoutRoutineRow,
      $$WorkoutRoutinesTableTableFilterComposer,
      $$WorkoutRoutinesTableTableOrderingComposer,
      $$WorkoutRoutinesTableTableAnnotationComposer,
      $$WorkoutRoutinesTableTableCreateCompanionBuilder,
      $$WorkoutRoutinesTableTableUpdateCompanionBuilder,
      (WorkoutRoutineRow, $$WorkoutRoutinesTableTableReferences),
      WorkoutRoutineRow,
      PrefetchHooks Function({
        bool routineExercisesTableRefs,
        bool workoutSessionsTableRefs,
      })
    >;
typedef $$RoutineExercisesTableTableCreateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      required String routineId,
      required String exerciseId,
      required int orderIndex,
      Value<int> targetSets,
      Value<int> targetRepsMin,
      Value<int> targetRepsMax,
      Value<int> restSeconds,
      Value<double?> targetRpe,
      Value<String?> notes,
      Value<String?> supersetGroupId,
      Value<int> rowid,
    });
typedef $$RoutineExercisesTableTableUpdateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      Value<String> routineId,
      Value<String> exerciseId,
      Value<int> orderIndex,
      Value<int> targetSets,
      Value<int> targetRepsMin,
      Value<int> targetRepsMax,
      Value<int> restSeconds,
      Value<double?> targetRpe,
      Value<String?> notes,
      Value<String?> supersetGroupId,
      Value<int> rowid,
    });

final class $$RoutineExercisesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RoutineExercisesTableTable,
          RoutineExerciseRow
        > {
  $$RoutineExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutRoutinesTableTable _routineIdTable(_$AppDatabase db) => db
      .workoutRoutinesTable
      .createAlias('routine_exercises__routine_id__workout_routines__id');

  $$WorkoutRoutinesTableTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$WorkoutRoutinesTableTableTableManager(
      $_db,
      $_db.workoutRoutinesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTableTable _exerciseIdTable(_$AppDatabase db) => db
      .exercisesTable
      .createAlias('routine_exercises__exercise_id__exercises__id');

  $$ExercisesTableTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableTableManager(
      $_db,
      $_db.exercisesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineExercisesTableTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetRpe => $composableBuilder(
    column: $table.targetRpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutRoutinesTableTableFilterComposer get routineId {
    final $$WorkoutRoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.workoutRoutinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutRoutinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableFilterComposer get exerciseId {
    final $$ExercisesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableFilterComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetRpe => $composableBuilder(
    column: $table.targetRpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutRoutinesTableTableOrderingComposer get routineId {
    final $$WorkoutRoutinesTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.workoutRoutinesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutRoutinesTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutRoutinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableOrderingComposer get exerciseId {
    final $$ExercisesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableOrderingComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetRpe =>
      $composableBuilder(column: $table.targetRpe, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => column,
  );

  $$WorkoutRoutinesTableTableAnnotationComposer get routineId {
    final $$WorkoutRoutinesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.workoutRoutinesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutRoutinesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutRoutinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableAnnotationComposer get exerciseId {
    final $$ExercisesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineExercisesTableTable,
          RoutineExerciseRow,
          $$RoutineExercisesTableTableFilterComposer,
          $$RoutineExercisesTableTableOrderingComposer,
          $$RoutineExercisesTableTableAnnotationComposer,
          $$RoutineExercisesTableTableCreateCompanionBuilder,
          $$RoutineExercisesTableTableUpdateCompanionBuilder,
          (RoutineExerciseRow, $$RoutineExercisesTableTableReferences),
          RoutineExerciseRow,
          PrefetchHooks Function({bool routineId, bool exerciseId})
        > {
  $$RoutineExercisesTableTableTableManager(
    _$AppDatabase db,
    $RoutineExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineExercisesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RoutineExercisesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineExercisesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> routineId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int> targetRepsMin = const Value.absent(),
                Value<int> targetRepsMax = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<double?> targetRpe = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> supersetGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineExercisesTableCompanion(
                routineId: routineId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                targetSets: targetSets,
                targetRepsMin: targetRepsMin,
                targetRepsMax: targetRepsMax,
                restSeconds: restSeconds,
                targetRpe: targetRpe,
                notes: notes,
                supersetGroupId: supersetGroupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routineId,
                required String exerciseId,
                required int orderIndex,
                Value<int> targetSets = const Value.absent(),
                Value<int> targetRepsMin = const Value.absent(),
                Value<int> targetRepsMax = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<double?> targetRpe = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> supersetGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineExercisesTableCompanion.insert(
                routineId: routineId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                targetSets: targetSets,
                targetRepsMin: targetRepsMin,
                targetRepsMax: targetRepsMax,
                restSeconds: restSeconds,
                targetRpe: targetRpe,
                notes: notes,
                supersetGroupId: supersetGroupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineExercisesTableTable, RoutineExerciseRow>(
                    table,
                  ),
                  $$RoutineExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, exerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineExercisesTableTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineExercisesTableTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$RoutineExercisesTableTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$RoutineExercisesTableTableReferences
                            ._exerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineExercisesTableTable,
      RoutineExerciseRow,
      $$RoutineExercisesTableTableFilterComposer,
      $$RoutineExercisesTableTableOrderingComposer,
      $$RoutineExercisesTableTableAnnotationComposer,
      $$RoutineExercisesTableTableCreateCompanionBuilder,
      $$RoutineExercisesTableTableUpdateCompanionBuilder,
      (RoutineExerciseRow, $$RoutineExercisesTableTableReferences),
      RoutineExerciseRow,
      PrefetchHooks Function({bool routineId, bool exerciseId})
    >;
typedef $$WorkoutSessionsTableTableCreateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      required String id,
      required String name,
      required int startedAtMs,
      Value<int?> endedAtMs,
      Value<String?> routineId,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableTableUpdateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> startedAtMs,
      Value<int?> endedAtMs,
      Value<String?> routineId,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionRow
        > {
  $$WorkoutSessionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutRoutinesTableTable _routineIdTable(_$AppDatabase db) => db
      .workoutRoutinesTable
      .createAlias('workout_sessions__routine_id__workout_routines__id');

  $$WorkoutRoutinesTableTableProcessedTableManager? get routineId {
    final $_column = $_itemColumn<String>('routine_id');
    if ($_column == null) return null;
    final manager = $$WorkoutRoutinesTableTableTableManager(
      $_db,
      $_db.workoutRoutinesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoggedSetsTableTable, List<LoggedSetRow>>
  _loggedSetsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loggedSetsTable,
    aliasName: 'workout_sessions__id__logged_sets__session_id',
  );

  $$LoggedSetsTableTableProcessedTableManager get loggedSetsTableRefs {
    final manager = $$LoggedSetsTableTableTableManager(
      $_db,
      $_db.loggedSetsTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _loggedSetsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$XpEventsTableTable, List<XpEventRow>>
  _xpEventsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.xpEventsTable,
    aliasName: 'workout_sessions__id__xp_events__session_id',
  );

  $$XpEventsTableTableProcessedTableManager get xpEventsTableRefs {
    final manager = $$XpEventsTableTableTableManager(
      $_db,
      $_db.xpEventsTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_xpEventsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutRoutinesTableTableFilterComposer get routineId {
    final $$WorkoutRoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.workoutRoutinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutRoutinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loggedSetsTableRefs(
    Expression<bool> Function($$LoggedSetsTableTableFilterComposer f) f,
  ) {
    final $$LoggedSetsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSetsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableTableFilterComposer(
            $db: $db,
            $table: $db.loggedSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> xpEventsTableRefs(
    Expression<bool> Function($$XpEventsTableTableFilterComposer f) f,
  ) {
    final $$XpEventsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.xpEventsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XpEventsTableTableFilterComposer(
            $db: $db,
            $table: $db.xpEventsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutRoutinesTableTableOrderingComposer get routineId {
    final $$WorkoutRoutinesTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.workoutRoutinesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutRoutinesTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutRoutinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtMs =>
      $composableBuilder(column: $table.endedAtMs, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$WorkoutRoutinesTableTableAnnotationComposer get routineId {
    final $$WorkoutRoutinesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.workoutRoutinesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutRoutinesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutRoutinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> loggedSetsTableRefs<T extends Object>(
    Expression<T> Function($$LoggedSetsTableTableAnnotationComposer a) f,
  ) {
    final $$LoggedSetsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSetsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loggedSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> xpEventsTableRefs<T extends Object>(
    Expression<T> Function($$XpEventsTableTableAnnotationComposer a) f,
  ) {
    final $$XpEventsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.xpEventsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XpEventsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.xpEventsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionRow,
          $$WorkoutSessionsTableTableFilterComposer,
          $$WorkoutSessionsTableTableOrderingComposer,
          $$WorkoutSessionsTableTableAnnotationComposer,
          $$WorkoutSessionsTableTableCreateCompanionBuilder,
          $$WorkoutSessionsTableTableUpdateCompanionBuilder,
          (WorkoutSessionRow, $$WorkoutSessionsTableTableReferences),
          WorkoutSessionRow,
          PrefetchHooks Function({
            bool routineId,
            bool loggedSetsTableRefs,
            bool xpEventsTableRefs,
          })
        > {
  $$WorkoutSessionsTableTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int?> endedAtMs = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsTableCompanion(
                id: id,
                name: name,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                routineId: routineId,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int startedAtMs,
                Value<int?> endedAtMs = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsTableCompanion.insert(
                id: id,
                name: name,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                routineId: routineId,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTableTable, WorkoutSessionRow>(
                    table,
                  ),
                  $$WorkoutSessionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineId = false,
                loggedSetsTableRefs = false,
                xpEventsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (loggedSetsTableRefs) db.loggedSetsTable,
                    if (xpEventsTableRefs) db.xpEventsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routineId,
                            referencedTable:
                                $$WorkoutSessionsTableTableReferences
                                    ._routineIdTable(db),
                            referencedColumn:
                                $$WorkoutSessionsTableTableReferences
                                    ._routineIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (loggedSetsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutSessionRow,
                          $WorkoutSessionsTableTable,
                          LoggedSetRow,
                          $LoggedSetsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableTableReferences
                              ._loggedSetsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).loggedSetsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (xpEventsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutSessionRow,
                          $WorkoutSessionsTableTable,
                          XpEventRow,
                          $XpEventsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableTableReferences
                              ._xpEventsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).xpEventsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTableTable,
      WorkoutSessionRow,
      $$WorkoutSessionsTableTableFilterComposer,
      $$WorkoutSessionsTableTableOrderingComposer,
      $$WorkoutSessionsTableTableAnnotationComposer,
      $$WorkoutSessionsTableTableCreateCompanionBuilder,
      $$WorkoutSessionsTableTableUpdateCompanionBuilder,
      (WorkoutSessionRow, $$WorkoutSessionsTableTableReferences),
      WorkoutSessionRow,
      PrefetchHooks Function({
        bool routineId,
        bool loggedSetsTableRefs,
        bool xpEventsTableRefs,
      })
    >;
typedef $$LoggedSetsTableTableCreateCompanionBuilder =
    LoggedSetsTableCompanion Function({
      required String id,
      required String sessionId,
      required String exerciseId,
      required int orderIndex,
      required String setType,
      required double weightKg,
      required int reps,
      Value<double?> rpe,
      Value<bool> isPerArm,
      Value<bool> isCompleted,
      Value<int?> completedAtMs,
      Value<String?> notes,
      Value<String?> supersetGroupId,
      Value<int> rowid,
    });
typedef $$LoggedSetsTableTableUpdateCompanionBuilder =
    LoggedSetsTableCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> exerciseId,
      Value<int> orderIndex,
      Value<String> setType,
      Value<double> weightKg,
      Value<int> reps,
      Value<double?> rpe,
      Value<bool> isPerArm,
      Value<bool> isCompleted,
      Value<int?> completedAtMs,
      Value<String?> notes,
      Value<String?> supersetGroupId,
      Value<int> rowid,
    });

final class $$LoggedSetsTableTableReferences
    extends BaseReferences<_$AppDatabase, $LoggedSetsTableTable, LoggedSetRow> {
  $$LoggedSetsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTableTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessionsTable
      .createAlias('logged_sets__session_id__workout_sessions__id');

  $$WorkoutSessionsTableTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTableTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercisesTable.createAlias('logged_sets__exercise_id__exercises__id');

  $$ExercisesTableTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableTableManager(
      $_db,
      $_db.exercisesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoggedSetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LoggedSetsTableTable> {
  $$LoggedSetsTableTableFilterComposer({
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

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPerArm => $composableBuilder(
    column: $table.isPerArm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableFilterComposer get exerciseId {
    final $$ExercisesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableFilterComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LoggedSetsTableTable> {
  $$LoggedSetsTableTableOrderingComposer({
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

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPerArm => $composableBuilder(
    column: $table.isPerArm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableOrderingComposer get exerciseId {
    final $$ExercisesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableOrderingComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoggedSetsTableTable> {
  $$LoggedSetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<bool> get isPerArm =>
      $composableBuilder(column: $table.isPerArm, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get supersetGroupId => $composableBuilder(
    column: $table.supersetGroupId,
    builder: (column) => column,
  );

  $$WorkoutSessionsTableTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableAnnotationComposer get exerciseId {
    final $$ExercisesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoggedSetsTableTable,
          LoggedSetRow,
          $$LoggedSetsTableTableFilterComposer,
          $$LoggedSetsTableTableOrderingComposer,
          $$LoggedSetsTableTableAnnotationComposer,
          $$LoggedSetsTableTableCreateCompanionBuilder,
          $$LoggedSetsTableTableUpdateCompanionBuilder,
          (LoggedSetRow, $$LoggedSetsTableTableReferences),
          LoggedSetRow,
          PrefetchHooks Function({bool sessionId, bool exerciseId})
        > {
  $$LoggedSetsTableTableTableManager(
    _$AppDatabase db,
    $LoggedSetsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoggedSetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoggedSetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoggedSetsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> setType = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<bool> isPerArm = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int?> completedAtMs = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> supersetGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoggedSetsTableCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                setType: setType,
                weightKg: weightKg,
                reps: reps,
                rpe: rpe,
                isPerArm: isPerArm,
                isCompleted: isCompleted,
                completedAtMs: completedAtMs,
                notes: notes,
                supersetGroupId: supersetGroupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String exerciseId,
                required int orderIndex,
                required String setType,
                required double weightKg,
                required int reps,
                Value<double?> rpe = const Value.absent(),
                Value<bool> isPerArm = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int?> completedAtMs = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> supersetGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoggedSetsTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                setType: setType,
                weightKg: weightKg,
                reps: reps,
                rpe: rpe,
                isPerArm: isPerArm,
                isCompleted: isCompleted,
                completedAtMs: completedAtMs,
                notes: notes,
                supersetGroupId: supersetGroupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoggedSetsTableTable, LoggedSetRow>(table),
                  $$LoggedSetsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, exerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$LoggedSetsTableTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$LoggedSetsTableTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$LoggedSetsTableTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$LoggedSetsTableTableReferences
                            ._exerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LoggedSetsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoggedSetsTableTable,
      LoggedSetRow,
      $$LoggedSetsTableTableFilterComposer,
      $$LoggedSetsTableTableOrderingComposer,
      $$LoggedSetsTableTableAnnotationComposer,
      $$LoggedSetsTableTableCreateCompanionBuilder,
      $$LoggedSetsTableTableUpdateCompanionBuilder,
      (LoggedSetRow, $$LoggedSetsTableTableReferences),
      LoggedSetRow,
      PrefetchHooks Function({bool sessionId, bool exerciseId})
    >;
typedef $$XpEventsTableTableCreateCompanionBuilder =
    XpEventsTableCompanion Function({
      required String id,
      required String type,
      required int amount,
      required String description,
      required int createdAtMs,
      Value<String?> sessionId,
      Value<int> rowid,
    });
typedef $$XpEventsTableTableUpdateCompanionBuilder =
    XpEventsTableCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<int> amount,
      Value<String> description,
      Value<int> createdAtMs,
      Value<String?> sessionId,
      Value<int> rowid,
    });

final class $$XpEventsTableTableReferences
    extends BaseReferences<_$AppDatabase, $XpEventsTableTable, XpEventRow> {
  $$XpEventsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTableTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessionsTable
      .createAlias('xp_events__session_id__workout_sessions__id');

  $$WorkoutSessionsTableTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$XpEventsTableTableFilterComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XpEventsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$XpEventsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  $$WorkoutSessionsTableTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$XpEventsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XpEventsTableTable,
          XpEventRow,
          $$XpEventsTableTableFilterComposer,
          $$XpEventsTableTableOrderingComposer,
          $$XpEventsTableTableAnnotationComposer,
          $$XpEventsTableTableCreateCompanionBuilder,
          $$XpEventsTableTableUpdateCompanionBuilder,
          (XpEventRow, $$XpEventsTableTableReferences),
          XpEventRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$XpEventsTableTableTableManager(_$AppDatabase db, $XpEventsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpEventsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpEventsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XpEventsTableCompanion(
                id: id,
                type: type,
                amount: amount,
                description: description,
                createdAtMs: createdAtMs,
                sessionId: sessionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required int amount,
                required String description,
                required int createdAtMs,
                Value<String?> sessionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XpEventsTableCompanion.insert(
                id: id,
                type: type,
                amount: amount,
                description: description,
                createdAtMs: createdAtMs,
                sessionId: sessionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpEventsTableTable, XpEventRow>(table),
                  $$XpEventsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$XpEventsTableTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$XpEventsTableTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$XpEventsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XpEventsTableTable,
      XpEventRow,
      $$XpEventsTableTableFilterComposer,
      $$XpEventsTableTableOrderingComposer,
      $$XpEventsTableTableAnnotationComposer,
      $$XpEventsTableTableCreateCompanionBuilder,
      $$XpEventsTableTableUpdateCompanionBuilder,
      (XpEventRow, $$XpEventsTableTableReferences),
      XpEventRow,
      PrefetchHooks Function({bool sessionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MuscleGroupsTableTableTableManager get muscleGroupsTable =>
      $$MuscleGroupsTableTableTableManager(_db, _db.muscleGroupsTable);
  $$SubMusclesTableTableTableManager get subMusclesTable =>
      $$SubMusclesTableTableTableManager(_db, _db.subMusclesTable);
  $$ExercisesTableTableTableManager get exercisesTable =>
      $$ExercisesTableTableTableManager(_db, _db.exercisesTable);
  $$ExerciseMuscleWeightsTableTableTableManager
  get exerciseMuscleWeightsTable =>
      $$ExerciseMuscleWeightsTableTableTableManager(
        _db,
        _db.exerciseMuscleWeightsTable,
      );
  $$WorkoutRoutinesTableTableTableManager get workoutRoutinesTable =>
      $$WorkoutRoutinesTableTableTableManager(_db, _db.workoutRoutinesTable);
  $$RoutineExercisesTableTableTableManager get routineExercisesTable =>
      $$RoutineExercisesTableTableTableManager(_db, _db.routineExercisesTable);
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(_db, _db.workoutSessionsTable);
  $$LoggedSetsTableTableTableManager get loggedSetsTable =>
      $$LoggedSetsTableTableTableManager(_db, _db.loggedSetsTable);
  $$XpEventsTableTableTableManager get xpEventsTable =>
      $$XpEventsTableTableTableManager(_db, _db.xpEventsTable);
}
