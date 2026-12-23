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

class $NutritionEntriesTableTable extends NutritionEntriesTable
    with TableInfo<$NutritionEntriesTableTable, NutritionEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NutritionEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMsMeta = const VerificationMeta(
    'loggedAtMs',
  );
  @override
  late final GeneratedColumn<int> loggedAtMs = GeneratedColumn<int>(
    'logged_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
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
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loggedAtMs,
    mealType,
    name,
    caloriesKcal,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nutrition_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<NutritionEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('logged_at_ms')) {
      context.handle(
        _loggedAtMsMeta,
        loggedAtMs.isAcceptableOrUnknown(
          data['logged_at_ms']!,
          _loggedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMsMeta);
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_caloriesKcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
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
  NutritionEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NutritionEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      loggedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at_ms'],
      )!,
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $NutritionEntriesTableTable createAlias(String alias) {
    return $NutritionEntriesTableTable(attachedDatabase, alias);
  }
}

class NutritionEntryRow extends DataClass
    implements Insertable<NutritionEntryRow> {
  final String id;
  final int loggedAtMs;
  final String mealType;
  final String name;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final String? notes;
  const NutritionEntryRow({
    required this.id,
    required this.loggedAtMs,
    required this.mealType,
    required this.name,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['logged_at_ms'] = Variable<int>(loggedAtMs);
    map['meal_type'] = Variable<String>(mealType);
    map['name'] = Variable<String>(name);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fat_g'] = Variable<double>(fatG);
    if (!nullToAbsent || fiberG != null) {
      map['fiber_g'] = Variable<double>(fiberG);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  NutritionEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return NutritionEntriesTableCompanion(
      id: Value(id),
      loggedAtMs: Value(loggedAtMs),
      mealType: Value(mealType),
      name: Value(name),
      caloriesKcal: Value(caloriesKcal),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      fiberG: fiberG == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberG),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory NutritionEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NutritionEntryRow(
      id: serializer.fromJson<String>(json['id']),
      loggedAtMs: serializer.fromJson<int>(json['loggedAtMs']),
      mealType: serializer.fromJson<String>(json['mealType']),
      name: serializer.fromJson<String>(json['name']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      fiberG: serializer.fromJson<double?>(json['fiberG']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loggedAtMs': serializer.toJson<int>(loggedAtMs),
      'mealType': serializer.toJson<String>(mealType),
      'name': serializer.toJson<String>(name),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatG': serializer.toJson<double>(fatG),
      'fiberG': serializer.toJson<double?>(fiberG),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  NutritionEntryRow copyWith({
    String? id,
    int? loggedAtMs,
    String? mealType,
    String? name,
    double? caloriesKcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    Value<double?> fiberG = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => NutritionEntryRow(
    id: id ?? this.id,
    loggedAtMs: loggedAtMs ?? this.loggedAtMs,
    mealType: mealType ?? this.mealType,
    name: name ?? this.name,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    fiberG: fiberG.present ? fiberG.value : this.fiberG,
    notes: notes.present ? notes.value : this.notes,
  );
  NutritionEntryRow copyWithCompanion(NutritionEntriesTableCompanion data) {
    return NutritionEntryRow(
      id: data.id.present ? data.id.value : this.id,
      loggedAtMs: data.loggedAtMs.present
          ? data.loggedAtMs.value
          : this.loggedAtMs,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      name: data.name.present ? data.name.value : this.name,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NutritionEntryRow(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loggedAtMs,
    mealType,
    name,
    caloriesKcal,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NutritionEntryRow &&
          other.id == this.id &&
          other.loggedAtMs == this.loggedAtMs &&
          other.mealType == this.mealType &&
          other.name == this.name &&
          other.caloriesKcal == this.caloriesKcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fiberG == this.fiberG &&
          other.notes == this.notes);
}

class NutritionEntriesTableCompanion
    extends UpdateCompanion<NutritionEntryRow> {
  final Value<String> id;
  final Value<int> loggedAtMs;
  final Value<String> mealType;
  final Value<String> name;
  final Value<double> caloriesKcal;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatG;
  final Value<double?> fiberG;
  final Value<String?> notes;
  final Value<int> rowid;
  const NutritionEntriesTableCompanion({
    this.id = const Value.absent(),
    this.loggedAtMs = const Value.absent(),
    this.mealType = const Value.absent(),
    this.name = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NutritionEntriesTableCompanion.insert({
    required String id,
    required int loggedAtMs,
    required String mealType,
    required String name,
    required double caloriesKcal,
    required double proteinG,
    required double carbsG,
    required double fatG,
    this.fiberG = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       loggedAtMs = Value(loggedAtMs),
       mealType = Value(mealType),
       name = Value(name),
       caloriesKcal = Value(caloriesKcal),
       proteinG = Value(proteinG),
       carbsG = Value(carbsG),
       fatG = Value(fatG);
  static Insertable<NutritionEntryRow> custom({
    Expression<String>? id,
    Expression<int>? loggedAtMs,
    Expression<String>? mealType,
    Expression<String>? name,
    Expression<double>? caloriesKcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fiberG,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loggedAtMs != null) 'logged_at_ms': loggedAtMs,
      if (mealType != null) 'meal_type': mealType,
      if (name != null) 'name': name,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NutritionEntriesTableCompanion copyWith({
    Value<String>? id,
    Value<int>? loggedAtMs,
    Value<String>? mealType,
    Value<String>? name,
    Value<double>? caloriesKcal,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatG,
    Value<double?>? fiberG,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return NutritionEntriesTableCompanion(
      id: id ?? this.id,
      loggedAtMs: loggedAtMs ?? this.loggedAtMs,
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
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
    if (loggedAtMs.present) {
      map['logged_at_ms'] = Variable<int>(loggedAtMs.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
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
    return (StringBuffer('NutritionEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyWaterLogsTableTable extends DailyWaterLogsTable
    with TableInfo<$DailyWaterLogsTableTable, DailyWaterLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyWaterLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waterMlMeta = const VerificationMeta(
    'waterMl',
  );
  @override
  late final GeneratedColumn<int> waterMl = GeneratedColumn<int>(
    'water_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [dayKey, waterMl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyWaterLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('water_ml')) {
      context.handle(
        _waterMlMeta,
        waterMl.isAcceptableOrUnknown(data['water_ml']!, _waterMlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dayKey};
  @override
  DailyWaterLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyWaterLogRow(
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      waterMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_ml'],
      )!,
    );
  }

  @override
  $DailyWaterLogsTableTable createAlias(String alias) {
    return $DailyWaterLogsTableTable(attachedDatabase, alias);
  }
}

class DailyWaterLogRow extends DataClass
    implements Insertable<DailyWaterLogRow> {
  final String dayKey;
  final int waterMl;
  const DailyWaterLogRow({required this.dayKey, required this.waterMl});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day_key'] = Variable<String>(dayKey);
    map['water_ml'] = Variable<int>(waterMl);
    return map;
  }

  DailyWaterLogsTableCompanion toCompanion(bool nullToAbsent) {
    return DailyWaterLogsTableCompanion(
      dayKey: Value(dayKey),
      waterMl: Value(waterMl),
    );
  }

  factory DailyWaterLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyWaterLogRow(
      dayKey: serializer.fromJson<String>(json['dayKey']),
      waterMl: serializer.fromJson<int>(json['waterMl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dayKey': serializer.toJson<String>(dayKey),
      'waterMl': serializer.toJson<int>(waterMl),
    };
  }

  DailyWaterLogRow copyWith({String? dayKey, int? waterMl}) => DailyWaterLogRow(
    dayKey: dayKey ?? this.dayKey,
    waterMl: waterMl ?? this.waterMl,
  );
  DailyWaterLogRow copyWithCompanion(DailyWaterLogsTableCompanion data) {
    return DailyWaterLogRow(
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      waterMl: data.waterMl.present ? data.waterMl.value : this.waterMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyWaterLogRow(')
          ..write('dayKey: $dayKey, ')
          ..write('waterMl: $waterMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dayKey, waterMl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyWaterLogRow &&
          other.dayKey == this.dayKey &&
          other.waterMl == this.waterMl);
}

class DailyWaterLogsTableCompanion extends UpdateCompanion<DailyWaterLogRow> {
  final Value<String> dayKey;
  final Value<int> waterMl;
  final Value<int> rowid;
  const DailyWaterLogsTableCompanion({
    this.dayKey = const Value.absent(),
    this.waterMl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyWaterLogsTableCompanion.insert({
    required String dayKey,
    this.waterMl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dayKey = Value(dayKey);
  static Insertable<DailyWaterLogRow> custom({
    Expression<String>? dayKey,
    Expression<int>? waterMl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dayKey != null) 'day_key': dayKey,
      if (waterMl != null) 'water_ml': waterMl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyWaterLogsTableCompanion copyWith({
    Value<String>? dayKey,
    Value<int>? waterMl,
    Value<int>? rowid,
  }) {
    return DailyWaterLogsTableCompanion(
      dayKey: dayKey ?? this.dayKey,
      waterMl: waterMl ?? this.waterMl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (waterMl.present) {
      map['water_ml'] = Variable<int>(waterMl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyWaterLogsTableCompanion(')
          ..write('dayKey: $dayKey, ')
          ..write('waterMl: $waterMl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MacroTargetsTableTable extends MacroTargetsTable
    with TableInfo<$MacroTargetsTableTable, MacroTargetsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MacroTargetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waterMlMeta = const VerificationMeta(
    'waterMl',
  );
  @override
  late final GeneratedColumn<int> waterMl = GeneratedColumn<int>(
    'water_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caloriesKcal,
    proteinG,
    carbsG,
    fatG,
    waterMl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'macro_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MacroTargetsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_caloriesKcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('water_ml')) {
      context.handle(
        _waterMlMeta,
        waterMl.isAcceptableOrUnknown(data['water_ml']!, _waterMlMeta),
      );
    } else if (isInserting) {
      context.missing(_waterMlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MacroTargetsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MacroTargetsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      waterMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_ml'],
      )!,
    );
  }

  @override
  $MacroTargetsTableTable createAlias(String alias) {
    return $MacroTargetsTableTable(attachedDatabase, alias);
  }
}

class MacroTargetsRow extends DataClass implements Insertable<MacroTargetsRow> {
  final String id;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int waterMl;
  const MacroTargetsRow({
    required this.id,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.waterMl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fat_g'] = Variable<double>(fatG);
    map['water_ml'] = Variable<int>(waterMl);
    return map;
  }

  MacroTargetsTableCompanion toCompanion(bool nullToAbsent) {
    return MacroTargetsTableCompanion(
      id: Value(id),
      caloriesKcal: Value(caloriesKcal),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      waterMl: Value(waterMl),
    );
  }

  factory MacroTargetsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MacroTargetsRow(
      id: serializer.fromJson<String>(json['id']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      waterMl: serializer.fromJson<int>(json['waterMl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatG': serializer.toJson<double>(fatG),
      'waterMl': serializer.toJson<int>(waterMl),
    };
  }

  MacroTargetsRow copyWith({
    String? id,
    double? caloriesKcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    int? waterMl,
  }) => MacroTargetsRow(
    id: id ?? this.id,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    waterMl: waterMl ?? this.waterMl,
  );
  MacroTargetsRow copyWithCompanion(MacroTargetsTableCompanion data) {
    return MacroTargetsRow(
      id: data.id.present ? data.id.value : this.id,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      waterMl: data.waterMl.present ? data.waterMl.value : this.waterMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MacroTargetsRow(')
          ..write('id: $id, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('waterMl: $waterMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, caloriesKcal, proteinG, carbsG, fatG, waterMl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MacroTargetsRow &&
          other.id == this.id &&
          other.caloriesKcal == this.caloriesKcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.waterMl == this.waterMl);
}

class MacroTargetsTableCompanion extends UpdateCompanion<MacroTargetsRow> {
  final Value<String> id;
  final Value<double> caloriesKcal;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatG;
  final Value<int> waterMl;
  final Value<int> rowid;
  const MacroTargetsTableCompanion({
    this.id = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.waterMl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MacroTargetsTableCompanion.insert({
    required String id,
    required double caloriesKcal,
    required double proteinG,
    required double carbsG,
    required double fatG,
    required int waterMl,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       caloriesKcal = Value(caloriesKcal),
       proteinG = Value(proteinG),
       carbsG = Value(carbsG),
       fatG = Value(fatG),
       waterMl = Value(waterMl);
  static Insertable<MacroTargetsRow> custom({
    Expression<String>? id,
    Expression<double>? caloriesKcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<int>? waterMl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (waterMl != null) 'water_ml': waterMl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MacroTargetsTableCompanion copyWith({
    Value<String>? id,
    Value<double>? caloriesKcal,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatG,
    Value<int>? waterMl,
    Value<int>? rowid,
  }) {
    return MacroTargetsTableCompanion(
      id: id ?? this.id,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      waterMl: waterMl ?? this.waterMl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (waterMl.present) {
      map['water_ml'] = Variable<int>(waterMl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MacroTargetsTableCompanion(')
          ..write('id: $id, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('waterMl: $waterMl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyWeightLogsTableTable extends BodyWeightLogsTable
    with TableInfo<$BodyWeightLogsTableTable, BodyWeightLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyWeightLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMsMeta = const VerificationMeta(
    'loggedAtMs',
  );
  @override
  late final GeneratedColumn<int> loggedAtMs = GeneratedColumn<int>(
    'logged_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _bodyFatPercentMeta = const VerificationMeta(
    'bodyFatPercent',
  );
  @override
  late final GeneratedColumn<double> bodyFatPercent = GeneratedColumn<double>(
    'body_fat_percent',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loggedAtMs,
    weightKg,
    bodyFatPercent,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_weight_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyWeightLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('logged_at_ms')) {
      context.handle(
        _loggedAtMsMeta,
        loggedAtMs.isAcceptableOrUnknown(
          data['logged_at_ms']!,
          _loggedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMsMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('body_fat_percent')) {
      context.handle(
        _bodyFatPercentMeta,
        bodyFatPercent.isAcceptableOrUnknown(
          data['body_fat_percent']!,
          _bodyFatPercentMeta,
        ),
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
  BodyWeightLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyWeightLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      loggedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at_ms'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      bodyFatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_percent'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $BodyWeightLogsTableTable createAlias(String alias) {
    return $BodyWeightLogsTableTable(attachedDatabase, alias);
  }
}

class BodyWeightLogRow extends DataClass
    implements Insertable<BodyWeightLogRow> {
  final String id;
  final int loggedAtMs;
  final double weightKg;
  final double? bodyFatPercent;
  final String? notes;
  const BodyWeightLogRow({
    required this.id,
    required this.loggedAtMs,
    required this.weightKg,
    this.bodyFatPercent,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['logged_at_ms'] = Variable<int>(loggedAtMs);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || bodyFatPercent != null) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  BodyWeightLogsTableCompanion toCompanion(bool nullToAbsent) {
    return BodyWeightLogsTableCompanion(
      id: Value(id),
      loggedAtMs: Value(loggedAtMs),
      weightKg: Value(weightKg),
      bodyFatPercent: bodyFatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPercent),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory BodyWeightLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyWeightLogRow(
      id: serializer.fromJson<String>(json['id']),
      loggedAtMs: serializer.fromJson<int>(json['loggedAtMs']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      bodyFatPercent: serializer.fromJson<double?>(json['bodyFatPercent']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loggedAtMs': serializer.toJson<int>(loggedAtMs),
      'weightKg': serializer.toJson<double>(weightKg),
      'bodyFatPercent': serializer.toJson<double?>(bodyFatPercent),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  BodyWeightLogRow copyWith({
    String? id,
    int? loggedAtMs,
    double? weightKg,
    Value<double?> bodyFatPercent = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => BodyWeightLogRow(
    id: id ?? this.id,
    loggedAtMs: loggedAtMs ?? this.loggedAtMs,
    weightKg: weightKg ?? this.weightKg,
    bodyFatPercent: bodyFatPercent.present
        ? bodyFatPercent.value
        : this.bodyFatPercent,
    notes: notes.present ? notes.value : this.notes,
  );
  BodyWeightLogRow copyWithCompanion(BodyWeightLogsTableCompanion data) {
    return BodyWeightLogRow(
      id: data.id.present ? data.id.value : this.id,
      loggedAtMs: data.loggedAtMs.present
          ? data.loggedAtMs.value
          : this.loggedAtMs,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      bodyFatPercent: data.bodyFatPercent.present
          ? data.bodyFatPercent.value
          : this.bodyFatPercent,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightLogRow(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, loggedAtMs, weightKg, bodyFatPercent, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyWeightLogRow &&
          other.id == this.id &&
          other.loggedAtMs == this.loggedAtMs &&
          other.weightKg == this.weightKg &&
          other.bodyFatPercent == this.bodyFatPercent &&
          other.notes == this.notes);
}

class BodyWeightLogsTableCompanion extends UpdateCompanion<BodyWeightLogRow> {
  final Value<String> id;
  final Value<int> loggedAtMs;
  final Value<double> weightKg;
  final Value<double?> bodyFatPercent;
  final Value<String?> notes;
  final Value<int> rowid;
  const BodyWeightLogsTableCompanion({
    this.id = const Value.absent(),
    this.loggedAtMs = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyWeightLogsTableCompanion.insert({
    required String id,
    required int loggedAtMs,
    required double weightKg,
    this.bodyFatPercent = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       loggedAtMs = Value(loggedAtMs),
       weightKg = Value(weightKg);
  static Insertable<BodyWeightLogRow> custom({
    Expression<String>? id,
    Expression<int>? loggedAtMs,
    Expression<double>? weightKg,
    Expression<double>? bodyFatPercent,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loggedAtMs != null) 'logged_at_ms': loggedAtMs,
      if (weightKg != null) 'weight_kg': weightKg,
      if (bodyFatPercent != null) 'body_fat_percent': bodyFatPercent,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyWeightLogsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? loggedAtMs,
    Value<double>? weightKg,
    Value<double?>? bodyFatPercent,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return BodyWeightLogsTableCompanion(
      id: id ?? this.id,
      loggedAtMs: loggedAtMs ?? this.loggedAtMs,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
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
    if (loggedAtMs.present) {
      map['logged_at_ms'] = Variable<int>(loggedAtMs.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (bodyFatPercent.present) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent.value);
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
    return (StringBuffer('BodyWeightLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementLogsTableTable extends BodyMeasurementLogsTable
    with TableInfo<$BodyMeasurementLogsTableTable, BodyMeasurementLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMsMeta = const VerificationMeta(
    'loggedAtMs',
  );
  @override
  late final GeneratedColumn<int> loggedAtMs = GeneratedColumn<int>(
    'logged_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shouldersCmMeta = const VerificationMeta(
    'shouldersCm',
  );
  @override
  late final GeneratedColumn<double> shouldersCm = GeneratedColumn<double>(
    'shoulders_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftArmCmMeta = const VerificationMeta(
    'leftArmCm',
  );
  @override
  late final GeneratedColumn<double> leftArmCm = GeneratedColumn<double>(
    'left_arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightArmCmMeta = const VerificationMeta(
    'rightArmCm',
  );
  @override
  late final GeneratedColumn<double> rightArmCm = GeneratedColumn<double>(
    'right_arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftThighCmMeta = const VerificationMeta(
    'leftThighCm',
  );
  @override
  late final GeneratedColumn<double> leftThighCm = GeneratedColumn<double>(
    'left_thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightThighCmMeta = const VerificationMeta(
    'rightThighCm',
  );
  @override
  late final GeneratedColumn<double> rightThighCm = GeneratedColumn<double>(
    'right_thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
    'neck_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calvesCmMeta = const VerificationMeta(
    'calvesCm',
  );
  @override
  late final GeneratedColumn<double> calvesCm = GeneratedColumn<double>(
    'calves_cm',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loggedAtMs,
    waistCm,
    chestCm,
    shouldersCm,
    leftArmCm,
    rightArmCm,
    leftThighCm,
    rightThighCm,
    hipsCm,
    neckCm,
    calvesCm,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurement_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurementLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('logged_at_ms')) {
      context.handle(
        _loggedAtMsMeta,
        loggedAtMs.isAcceptableOrUnknown(
          data['logged_at_ms']!,
          _loggedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMsMeta);
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('shoulders_cm')) {
      context.handle(
        _shouldersCmMeta,
        shouldersCm.isAcceptableOrUnknown(
          data['shoulders_cm']!,
          _shouldersCmMeta,
        ),
      );
    }
    if (data.containsKey('left_arm_cm')) {
      context.handle(
        _leftArmCmMeta,
        leftArmCm.isAcceptableOrUnknown(data['left_arm_cm']!, _leftArmCmMeta),
      );
    }
    if (data.containsKey('right_arm_cm')) {
      context.handle(
        _rightArmCmMeta,
        rightArmCm.isAcceptableOrUnknown(
          data['right_arm_cm']!,
          _rightArmCmMeta,
        ),
      );
    }
    if (data.containsKey('left_thigh_cm')) {
      context.handle(
        _leftThighCmMeta,
        leftThighCm.isAcceptableOrUnknown(
          data['left_thigh_cm']!,
          _leftThighCmMeta,
        ),
      );
    }
    if (data.containsKey('right_thigh_cm')) {
      context.handle(
        _rightThighCmMeta,
        rightThighCm.isAcceptableOrUnknown(
          data['right_thigh_cm']!,
          _rightThighCmMeta,
        ),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('neck_cm')) {
      context.handle(
        _neckCmMeta,
        neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta),
      );
    }
    if (data.containsKey('calves_cm')) {
      context.handle(
        _calvesCmMeta,
        calvesCm.isAcceptableOrUnknown(data['calves_cm']!, _calvesCmMeta),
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
  BodyMeasurementLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurementLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      loggedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at_ms'],
      )!,
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      shouldersCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shoulders_cm'],
      ),
      leftArmCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}left_arm_cm'],
      ),
      rightArmCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}right_arm_cm'],
      ),
      leftThighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}left_thigh_cm'],
      ),
      rightThighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}right_thigh_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      neckCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}neck_cm'],
      ),
      calvesCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calves_cm'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $BodyMeasurementLogsTableTable createAlias(String alias) {
    return $BodyMeasurementLogsTableTable(attachedDatabase, alias);
  }
}

class BodyMeasurementLogRow extends DataClass
    implements Insertable<BodyMeasurementLogRow> {
  final String id;
  final int loggedAtMs;
  final double? waistCm;
  final double? chestCm;
  final double? shouldersCm;
  final double? leftArmCm;
  final double? rightArmCm;
  final double? leftThighCm;
  final double? rightThighCm;
  final double? hipsCm;
  final double? neckCm;
  final double? calvesCm;
  final String? notes;
  const BodyMeasurementLogRow({
    required this.id,
    required this.loggedAtMs,
    this.waistCm,
    this.chestCm,
    this.shouldersCm,
    this.leftArmCm,
    this.rightArmCm,
    this.leftThighCm,
    this.rightThighCm,
    this.hipsCm,
    this.neckCm,
    this.calvesCm,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['logged_at_ms'] = Variable<int>(loggedAtMs);
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || shouldersCm != null) {
      map['shoulders_cm'] = Variable<double>(shouldersCm);
    }
    if (!nullToAbsent || leftArmCm != null) {
      map['left_arm_cm'] = Variable<double>(leftArmCm);
    }
    if (!nullToAbsent || rightArmCm != null) {
      map['right_arm_cm'] = Variable<double>(rightArmCm);
    }
    if (!nullToAbsent || leftThighCm != null) {
      map['left_thigh_cm'] = Variable<double>(leftThighCm);
    }
    if (!nullToAbsent || rightThighCm != null) {
      map['right_thigh_cm'] = Variable<double>(rightThighCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    if (!nullToAbsent || calvesCm != null) {
      map['calves_cm'] = Variable<double>(calvesCm);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  BodyMeasurementLogsTableCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementLogsTableCompanion(
      id: Value(id),
      loggedAtMs: Value(loggedAtMs),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      shouldersCm: shouldersCm == null && nullToAbsent
          ? const Value.absent()
          : Value(shouldersCm),
      leftArmCm: leftArmCm == null && nullToAbsent
          ? const Value.absent()
          : Value(leftArmCm),
      rightArmCm: rightArmCm == null && nullToAbsent
          ? const Value.absent()
          : Value(rightArmCm),
      leftThighCm: leftThighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(leftThighCm),
      rightThighCm: rightThighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(rightThighCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      neckCm: neckCm == null && nullToAbsent
          ? const Value.absent()
          : Value(neckCm),
      calvesCm: calvesCm == null && nullToAbsent
          ? const Value.absent()
          : Value(calvesCm),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory BodyMeasurementLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurementLogRow(
      id: serializer.fromJson<String>(json['id']),
      loggedAtMs: serializer.fromJson<int>(json['loggedAtMs']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      shouldersCm: serializer.fromJson<double?>(json['shouldersCm']),
      leftArmCm: serializer.fromJson<double?>(json['leftArmCm']),
      rightArmCm: serializer.fromJson<double?>(json['rightArmCm']),
      leftThighCm: serializer.fromJson<double?>(json['leftThighCm']),
      rightThighCm: serializer.fromJson<double?>(json['rightThighCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      calvesCm: serializer.fromJson<double?>(json['calvesCm']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loggedAtMs': serializer.toJson<int>(loggedAtMs),
      'waistCm': serializer.toJson<double?>(waistCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'shouldersCm': serializer.toJson<double?>(shouldersCm),
      'leftArmCm': serializer.toJson<double?>(leftArmCm),
      'rightArmCm': serializer.toJson<double?>(rightArmCm),
      'leftThighCm': serializer.toJson<double?>(leftThighCm),
      'rightThighCm': serializer.toJson<double?>(rightThighCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'neckCm': serializer.toJson<double?>(neckCm),
      'calvesCm': serializer.toJson<double?>(calvesCm),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  BodyMeasurementLogRow copyWith({
    String? id,
    int? loggedAtMs,
    Value<double?> waistCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> shouldersCm = const Value.absent(),
    Value<double?> leftArmCm = const Value.absent(),
    Value<double?> rightArmCm = const Value.absent(),
    Value<double?> leftThighCm = const Value.absent(),
    Value<double?> rightThighCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> neckCm = const Value.absent(),
    Value<double?> calvesCm = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => BodyMeasurementLogRow(
    id: id ?? this.id,
    loggedAtMs: loggedAtMs ?? this.loggedAtMs,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    shouldersCm: shouldersCm.present ? shouldersCm.value : this.shouldersCm,
    leftArmCm: leftArmCm.present ? leftArmCm.value : this.leftArmCm,
    rightArmCm: rightArmCm.present ? rightArmCm.value : this.rightArmCm,
    leftThighCm: leftThighCm.present ? leftThighCm.value : this.leftThighCm,
    rightThighCm: rightThighCm.present ? rightThighCm.value : this.rightThighCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    neckCm: neckCm.present ? neckCm.value : this.neckCm,
    calvesCm: calvesCm.present ? calvesCm.value : this.calvesCm,
    notes: notes.present ? notes.value : this.notes,
  );
  BodyMeasurementLogRow copyWithCompanion(
    BodyMeasurementLogsTableCompanion data,
  ) {
    return BodyMeasurementLogRow(
      id: data.id.present ? data.id.value : this.id,
      loggedAtMs: data.loggedAtMs.present
          ? data.loggedAtMs.value
          : this.loggedAtMs,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      shouldersCm: data.shouldersCm.present
          ? data.shouldersCm.value
          : this.shouldersCm,
      leftArmCm: data.leftArmCm.present ? data.leftArmCm.value : this.leftArmCm,
      rightArmCm: data.rightArmCm.present
          ? data.rightArmCm.value
          : this.rightArmCm,
      leftThighCm: data.leftThighCm.present
          ? data.leftThighCm.value
          : this.leftThighCm,
      rightThighCm: data.rightThighCm.present
          ? data.rightThighCm.value
          : this.rightThighCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      calvesCm: data.calvesCm.present ? data.calvesCm.value : this.calvesCm,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementLogRow(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('waistCm: $waistCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('shouldersCm: $shouldersCm, ')
          ..write('leftArmCm: $leftArmCm, ')
          ..write('rightArmCm: $rightArmCm, ')
          ..write('leftThighCm: $leftThighCm, ')
          ..write('rightThighCm: $rightThighCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('calvesCm: $calvesCm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loggedAtMs,
    waistCm,
    chestCm,
    shouldersCm,
    leftArmCm,
    rightArmCm,
    leftThighCm,
    rightThighCm,
    hipsCm,
    neckCm,
    calvesCm,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurementLogRow &&
          other.id == this.id &&
          other.loggedAtMs == this.loggedAtMs &&
          other.waistCm == this.waistCm &&
          other.chestCm == this.chestCm &&
          other.shouldersCm == this.shouldersCm &&
          other.leftArmCm == this.leftArmCm &&
          other.rightArmCm == this.rightArmCm &&
          other.leftThighCm == this.leftThighCm &&
          other.rightThighCm == this.rightThighCm &&
          other.hipsCm == this.hipsCm &&
          other.neckCm == this.neckCm &&
          other.calvesCm == this.calvesCm &&
          other.notes == this.notes);
}

class BodyMeasurementLogsTableCompanion
    extends UpdateCompanion<BodyMeasurementLogRow> {
  final Value<String> id;
  final Value<int> loggedAtMs;
  final Value<double?> waistCm;
  final Value<double?> chestCm;
  final Value<double?> shouldersCm;
  final Value<double?> leftArmCm;
  final Value<double?> rightArmCm;
  final Value<double?> leftThighCm;
  final Value<double?> rightThighCm;
  final Value<double?> hipsCm;
  final Value<double?> neckCm;
  final Value<double?> calvesCm;
  final Value<String?> notes;
  final Value<int> rowid;
  const BodyMeasurementLogsTableCompanion({
    this.id = const Value.absent(),
    this.loggedAtMs = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.shouldersCm = const Value.absent(),
    this.leftArmCm = const Value.absent(),
    this.rightArmCm = const Value.absent(),
    this.leftThighCm = const Value.absent(),
    this.rightThighCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.calvesCm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyMeasurementLogsTableCompanion.insert({
    required String id,
    required int loggedAtMs,
    this.waistCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.shouldersCm = const Value.absent(),
    this.leftArmCm = const Value.absent(),
    this.rightArmCm = const Value.absent(),
    this.leftThighCm = const Value.absent(),
    this.rightThighCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.calvesCm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       loggedAtMs = Value(loggedAtMs);
  static Insertable<BodyMeasurementLogRow> custom({
    Expression<String>? id,
    Expression<int>? loggedAtMs,
    Expression<double>? waistCm,
    Expression<double>? chestCm,
    Expression<double>? shouldersCm,
    Expression<double>? leftArmCm,
    Expression<double>? rightArmCm,
    Expression<double>? leftThighCm,
    Expression<double>? rightThighCm,
    Expression<double>? hipsCm,
    Expression<double>? neckCm,
    Expression<double>? calvesCm,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loggedAtMs != null) 'logged_at_ms': loggedAtMs,
      if (waistCm != null) 'waist_cm': waistCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (shouldersCm != null) 'shoulders_cm': shouldersCm,
      if (leftArmCm != null) 'left_arm_cm': leftArmCm,
      if (rightArmCm != null) 'right_arm_cm': rightArmCm,
      if (leftThighCm != null) 'left_thigh_cm': leftThighCm,
      if (rightThighCm != null) 'right_thigh_cm': rightThighCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (neckCm != null) 'neck_cm': neckCm,
      if (calvesCm != null) 'calves_cm': calvesCm,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyMeasurementLogsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? loggedAtMs,
    Value<double?>? waistCm,
    Value<double?>? chestCm,
    Value<double?>? shouldersCm,
    Value<double?>? leftArmCm,
    Value<double?>? rightArmCm,
    Value<double?>? leftThighCm,
    Value<double?>? rightThighCm,
    Value<double?>? hipsCm,
    Value<double?>? neckCm,
    Value<double?>? calvesCm,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return BodyMeasurementLogsTableCompanion(
      id: id ?? this.id,
      loggedAtMs: loggedAtMs ?? this.loggedAtMs,
      waistCm: waistCm ?? this.waistCm,
      chestCm: chestCm ?? this.chestCm,
      shouldersCm: shouldersCm ?? this.shouldersCm,
      leftArmCm: leftArmCm ?? this.leftArmCm,
      rightArmCm: rightArmCm ?? this.rightArmCm,
      leftThighCm: leftThighCm ?? this.leftThighCm,
      rightThighCm: rightThighCm ?? this.rightThighCm,
      hipsCm: hipsCm ?? this.hipsCm,
      neckCm: neckCm ?? this.neckCm,
      calvesCm: calvesCm ?? this.calvesCm,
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
    if (loggedAtMs.present) {
      map['logged_at_ms'] = Variable<int>(loggedAtMs.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (shouldersCm.present) {
      map['shoulders_cm'] = Variable<double>(shouldersCm.value);
    }
    if (leftArmCm.present) {
      map['left_arm_cm'] = Variable<double>(leftArmCm.value);
    }
    if (rightArmCm.present) {
      map['right_arm_cm'] = Variable<double>(rightArmCm.value);
    }
    if (leftThighCm.present) {
      map['left_thigh_cm'] = Variable<double>(leftThighCm.value);
    }
    if (rightThighCm.present) {
      map['right_thigh_cm'] = Variable<double>(rightThighCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (calvesCm.present) {
      map['calves_cm'] = Variable<double>(calvesCm.value);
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
    return (StringBuffer('BodyMeasurementLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('waistCm: $waistCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('shouldersCm: $shouldersCm, ')
          ..write('leftArmCm: $leftArmCm, ')
          ..write('rightArmCm: $rightArmCm, ')
          ..write('leftThighCm: $leftThighCm, ')
          ..write('rightThighCm: $rightThighCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('calvesCm: $calvesCm, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressPhotosTableTable extends ProgressPhotosTable
    with TableInfo<$ProgressPhotosTableTable, ProgressPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressPhotosTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMsMeta = const VerificationMeta(
    'capturedAtMs',
  );
  @override
  late final GeneratedColumn<int> capturedAtMs = GeneratedColumn<int>(
    'captured_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _poseMeta = const VerificationMeta('pose');
  @override
  late final GeneratedColumn<String> pose = GeneratedColumn<String>(
    'pose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgSnapshotMeta = const VerificationMeta(
    'weightKgSnapshot',
  );
  @override
  late final GeneratedColumn<double> weightKgSnapshot = GeneratedColumn<double>(
    'weight_kg_snapshot',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    capturedAtMs,
    pose,
    localPath,
    weightKgSnapshot,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('captured_at_ms')) {
      context.handle(
        _capturedAtMsMeta,
        capturedAtMs.isAcceptableOrUnknown(
          data['captured_at_ms']!,
          _capturedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMsMeta);
    }
    if (data.containsKey('pose')) {
      context.handle(
        _poseMeta,
        pose.isAcceptableOrUnknown(data['pose']!, _poseMeta),
      );
    } else if (isInserting) {
      context.missing(_poseMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('weight_kg_snapshot')) {
      context.handle(
        _weightKgSnapshotMeta,
        weightKgSnapshot.isAcceptableOrUnknown(
          data['weight_kg_snapshot']!,
          _weightKgSnapshotMeta,
        ),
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
  ProgressPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      capturedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at_ms'],
      )!,
      pose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pose'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      weightKgSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg_snapshot'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $ProgressPhotosTableTable createAlias(String alias) {
    return $ProgressPhotosTableTable(attachedDatabase, alias);
  }
}

class ProgressPhotoRow extends DataClass
    implements Insertable<ProgressPhotoRow> {
  final String id;
  final int capturedAtMs;
  final String pose;
  final String localPath;
  final double? weightKgSnapshot;
  final String? notes;
  const ProgressPhotoRow({
    required this.id,
    required this.capturedAtMs,
    required this.pose,
    required this.localPath,
    this.weightKgSnapshot,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['captured_at_ms'] = Variable<int>(capturedAtMs);
    map['pose'] = Variable<String>(pose);
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || weightKgSnapshot != null) {
      map['weight_kg_snapshot'] = Variable<double>(weightKgSnapshot);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ProgressPhotosTableCompanion toCompanion(bool nullToAbsent) {
    return ProgressPhotosTableCompanion(
      id: Value(id),
      capturedAtMs: Value(capturedAtMs),
      pose: Value(pose),
      localPath: Value(localPath),
      weightKgSnapshot: weightKgSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKgSnapshot),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory ProgressPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      capturedAtMs: serializer.fromJson<int>(json['capturedAtMs']),
      pose: serializer.fromJson<String>(json['pose']),
      localPath: serializer.fromJson<String>(json['localPath']),
      weightKgSnapshot: serializer.fromJson<double?>(json['weightKgSnapshot']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'capturedAtMs': serializer.toJson<int>(capturedAtMs),
      'pose': serializer.toJson<String>(pose),
      'localPath': serializer.toJson<String>(localPath),
      'weightKgSnapshot': serializer.toJson<double?>(weightKgSnapshot),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  ProgressPhotoRow copyWith({
    String? id,
    int? capturedAtMs,
    String? pose,
    String? localPath,
    Value<double?> weightKgSnapshot = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => ProgressPhotoRow(
    id: id ?? this.id,
    capturedAtMs: capturedAtMs ?? this.capturedAtMs,
    pose: pose ?? this.pose,
    localPath: localPath ?? this.localPath,
    weightKgSnapshot: weightKgSnapshot.present
        ? weightKgSnapshot.value
        : this.weightKgSnapshot,
    notes: notes.present ? notes.value : this.notes,
  );
  ProgressPhotoRow copyWithCompanion(ProgressPhotosTableCompanion data) {
    return ProgressPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      capturedAtMs: data.capturedAtMs.present
          ? data.capturedAtMs.value
          : this.capturedAtMs,
      pose: data.pose.present ? data.pose.value : this.pose,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      weightKgSnapshot: data.weightKgSnapshot.present
          ? data.weightKgSnapshot.value
          : this.weightKgSnapshot,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhotoRow(')
          ..write('id: $id, ')
          ..write('capturedAtMs: $capturedAtMs, ')
          ..write('pose: $pose, ')
          ..write('localPath: $localPath, ')
          ..write('weightKgSnapshot: $weightKgSnapshot, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, capturedAtMs, pose, localPath, weightKgSnapshot, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressPhotoRow &&
          other.id == this.id &&
          other.capturedAtMs == this.capturedAtMs &&
          other.pose == this.pose &&
          other.localPath == this.localPath &&
          other.weightKgSnapshot == this.weightKgSnapshot &&
          other.notes == this.notes);
}

class ProgressPhotosTableCompanion extends UpdateCompanion<ProgressPhotoRow> {
  final Value<String> id;
  final Value<int> capturedAtMs;
  final Value<String> pose;
  final Value<String> localPath;
  final Value<double?> weightKgSnapshot;
  final Value<String?> notes;
  final Value<int> rowid;
  const ProgressPhotosTableCompanion({
    this.id = const Value.absent(),
    this.capturedAtMs = const Value.absent(),
    this.pose = const Value.absent(),
    this.localPath = const Value.absent(),
    this.weightKgSnapshot = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressPhotosTableCompanion.insert({
    required String id,
    required int capturedAtMs,
    required String pose,
    required String localPath,
    this.weightKgSnapshot = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       capturedAtMs = Value(capturedAtMs),
       pose = Value(pose),
       localPath = Value(localPath);
  static Insertable<ProgressPhotoRow> custom({
    Expression<String>? id,
    Expression<int>? capturedAtMs,
    Expression<String>? pose,
    Expression<String>? localPath,
    Expression<double>? weightKgSnapshot,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (capturedAtMs != null) 'captured_at_ms': capturedAtMs,
      if (pose != null) 'pose': pose,
      if (localPath != null) 'local_path': localPath,
      if (weightKgSnapshot != null) 'weight_kg_snapshot': weightKgSnapshot,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressPhotosTableCompanion copyWith({
    Value<String>? id,
    Value<int>? capturedAtMs,
    Value<String>? pose,
    Value<String>? localPath,
    Value<double?>? weightKgSnapshot,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return ProgressPhotosTableCompanion(
      id: id ?? this.id,
      capturedAtMs: capturedAtMs ?? this.capturedAtMs,
      pose: pose ?? this.pose,
      localPath: localPath ?? this.localPath,
      weightKgSnapshot: weightKgSnapshot ?? this.weightKgSnapshot,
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
    if (capturedAtMs.present) {
      map['captured_at_ms'] = Variable<int>(capturedAtMs.value);
    }
    if (pose.present) {
      map['pose'] = Variable<String>(pose.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (weightKgSnapshot.present) {
      map['weight_kg_snapshot'] = Variable<double>(weightKgSnapshot.value);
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
    return (StringBuffer('ProgressPhotosTableCompanion(')
          ..write('id: $id, ')
          ..write('capturedAtMs: $capturedAtMs, ')
          ..write('pose: $pose, ')
          ..write('localPath: $localPath, ')
          ..write('weightKgSnapshot: $weightKgSnapshot, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioSessionsTableTable extends CardioSessionsTable
    with TableInfo<$CardioSessionsTableTable, CardioSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modalityMeta = const VerificationMeta(
    'modality',
  );
  @override
  late final GeneratedColumn<String> modality = GeneratedColumn<String>(
    'modality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgHeartRateBpmMeta = const VerificationMeta(
    'avgHeartRateBpm',
  );
  @override
  late final GeneratedColumn<int> avgHeartRateBpm = GeneratedColumn<int>(
    'avg_heart_rate_bpm',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAtMs,
    durationSeconds,
    modality,
    zone,
    distanceKm,
    caloriesKcal,
    avgHeartRateBpm,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardioSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('modality')) {
      context.handle(
        _modalityMeta,
        modality.isAcceptableOrUnknown(data['modality']!, _modalityMeta),
      );
    } else if (isInserting) {
      context.missing(_modalityMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    }
    if (data.containsKey('avg_heart_rate_bpm')) {
      context.handle(
        _avgHeartRateBpmMeta,
        avgHeartRateBpm.isAcceptableOrUnknown(
          data['avg_heart_rate_bpm']!,
          _avgHeartRateBpmMeta,
        ),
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
  CardioSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      modality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modality'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      ),
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      ),
      avgHeartRateBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_heart_rate_bpm'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CardioSessionsTableTable createAlias(String alias) {
    return $CardioSessionsTableTable(attachedDatabase, alias);
  }
}

class CardioSessionRow extends DataClass
    implements Insertable<CardioSessionRow> {
  final String id;
  final int startedAtMs;
  final int durationSeconds;
  final String modality;
  final String zone;
  final double? distanceKm;
  final double? caloriesKcal;
  final int? avgHeartRateBpm;
  final String? notes;
  const CardioSessionRow({
    required this.id,
    required this.startedAtMs,
    required this.durationSeconds,
    required this.modality,
    required this.zone,
    this.distanceKm,
    this.caloriesKcal,
    this.avgHeartRateBpm,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['modality'] = Variable<String>(modality);
    map['zone'] = Variable<String>(zone);
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    if (!nullToAbsent || caloriesKcal != null) {
      map['calories_kcal'] = Variable<double>(caloriesKcal);
    }
    if (!nullToAbsent || avgHeartRateBpm != null) {
      map['avg_heart_rate_bpm'] = Variable<int>(avgHeartRateBpm);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CardioSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return CardioSessionsTableCompanion(
      id: Value(id),
      startedAtMs: Value(startedAtMs),
      durationSeconds: Value(durationSeconds),
      modality: Value(modality),
      zone: Value(zone),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
      caloriesKcal: caloriesKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(caloriesKcal),
      avgHeartRateBpm: avgHeartRateBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(avgHeartRateBpm),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CardioSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioSessionRow(
      id: serializer.fromJson<String>(json['id']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      modality: serializer.fromJson<String>(json['modality']),
      zone: serializer.fromJson<String>(json['zone']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
      caloriesKcal: serializer.fromJson<double?>(json['caloriesKcal']),
      avgHeartRateBpm: serializer.fromJson<int?>(json['avgHeartRateBpm']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'modality': serializer.toJson<String>(modality),
      'zone': serializer.toJson<String>(zone),
      'distanceKm': serializer.toJson<double?>(distanceKm),
      'caloriesKcal': serializer.toJson<double?>(caloriesKcal),
      'avgHeartRateBpm': serializer.toJson<int?>(avgHeartRateBpm),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CardioSessionRow copyWith({
    String? id,
    int? startedAtMs,
    int? durationSeconds,
    String? modality,
    String? zone,
    Value<double?> distanceKm = const Value.absent(),
    Value<double?> caloriesKcal = const Value.absent(),
    Value<int?> avgHeartRateBpm = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => CardioSessionRow(
    id: id ?? this.id,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    modality: modality ?? this.modality,
    zone: zone ?? this.zone,
    distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
    caloriesKcal: caloriesKcal.present ? caloriesKcal.value : this.caloriesKcal,
    avgHeartRateBpm: avgHeartRateBpm.present
        ? avgHeartRateBpm.value
        : this.avgHeartRateBpm,
    notes: notes.present ? notes.value : this.notes,
  );
  CardioSessionRow copyWithCompanion(CardioSessionsTableCompanion data) {
    return CardioSessionRow(
      id: data.id.present ? data.id.value : this.id,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      modality: data.modality.present ? data.modality.value : this.modality,
      zone: data.zone.present ? data.zone.value : this.zone,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      avgHeartRateBpm: data.avgHeartRateBpm.present
          ? data.avgHeartRateBpm.value
          : this.avgHeartRateBpm,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioSessionRow(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('modality: $modality, ')
          ..write('zone: $zone, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('avgHeartRateBpm: $avgHeartRateBpm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAtMs,
    durationSeconds,
    modality,
    zone,
    distanceKm,
    caloriesKcal,
    avgHeartRateBpm,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioSessionRow &&
          other.id == this.id &&
          other.startedAtMs == this.startedAtMs &&
          other.durationSeconds == this.durationSeconds &&
          other.modality == this.modality &&
          other.zone == this.zone &&
          other.distanceKm == this.distanceKm &&
          other.caloriesKcal == this.caloriesKcal &&
          other.avgHeartRateBpm == this.avgHeartRateBpm &&
          other.notes == this.notes);
}

class CardioSessionsTableCompanion extends UpdateCompanion<CardioSessionRow> {
  final Value<String> id;
  final Value<int> startedAtMs;
  final Value<int> durationSeconds;
  final Value<String> modality;
  final Value<String> zone;
  final Value<double?> distanceKm;
  final Value<double?> caloriesKcal;
  final Value<int?> avgHeartRateBpm;
  final Value<String?> notes;
  final Value<int> rowid;
  const CardioSessionsTableCompanion({
    this.id = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.modality = const Value.absent(),
    this.zone = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.avgHeartRateBpm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioSessionsTableCompanion.insert({
    required String id,
    required int startedAtMs,
    required int durationSeconds,
    required String modality,
    required String zone,
    this.distanceKm = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.avgHeartRateBpm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAtMs = Value(startedAtMs),
       durationSeconds = Value(durationSeconds),
       modality = Value(modality),
       zone = Value(zone);
  static Insertable<CardioSessionRow> custom({
    Expression<String>? id,
    Expression<int>? startedAtMs,
    Expression<int>? durationSeconds,
    Expression<String>? modality,
    Expression<String>? zone,
    Expression<double>? distanceKm,
    Expression<double>? caloriesKcal,
    Expression<int>? avgHeartRateBpm,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (modality != null) 'modality': modality,
      if (zone != null) 'zone': zone,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (avgHeartRateBpm != null) 'avg_heart_rate_bpm': avgHeartRateBpm,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioSessionsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? startedAtMs,
    Value<int>? durationSeconds,
    Value<String>? modality,
    Value<String>? zone,
    Value<double?>? distanceKm,
    Value<double?>? caloriesKcal,
    Value<int?>? avgHeartRateBpm,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return CardioSessionsTableCompanion(
      id: id ?? this.id,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      modality: modality ?? this.modality,
      zone: zone ?? this.zone,
      distanceKm: distanceKm ?? this.distanceKm,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      avgHeartRateBpm: avgHeartRateBpm ?? this.avgHeartRateBpm,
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
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (modality.present) {
      map['modality'] = Variable<String>(modality.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (avgHeartRateBpm.present) {
      map['avg_heart_rate_bpm'] = Variable<int>(avgHeartRateBpm.value);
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
    return (StringBuffer('CardioSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('modality: $modality, ')
          ..write('zone: $zone, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('avgHeartRateBpm: $avgHeartRateBpm, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyActivitiesTableTable extends DailyActivitiesTable
    with TableInfo<$DailyActivitiesTableTable, DailyActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyActivitiesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMsMeta = const VerificationMeta('dateMs');
  @override
  late final GeneratedColumn<int> dateMs = GeneratedColumn<int>(
    'date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeCaloriesKcalMeta =
      const VerificationMeta('activeCaloriesKcal');
  @override
  late final GeneratedColumn<double> activeCaloriesKcal =
      GeneratedColumn<double>(
        'active_calories_kcal',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _stepGoalMeta = const VerificationMeta(
    'stepGoal',
  );
  @override
  late final GeneratedColumn<int> stepGoal = GeneratedColumn<int>(
    'step_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10000),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dayKey,
    dateMs,
    steps,
    activeCaloriesKcal,
    stepGoal,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('date_ms')) {
      context.handle(
        _dateMsMeta,
        dateMs.isAcceptableOrUnknown(data['date_ms']!, _dateMsMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMsMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('active_calories_kcal')) {
      context.handle(
        _activeCaloriesKcalMeta,
        activeCaloriesKcal.isAcceptableOrUnknown(
          data['active_calories_kcal']!,
          _activeCaloriesKcalMeta,
        ),
      );
    }
    if (data.containsKey('step_goal')) {
      context.handle(
        _stepGoalMeta,
        stepGoal.isAcceptableOrUnknown(data['step_goal']!, _stepGoalMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dayKey};
  @override
  DailyActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyActivityRow(
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      dateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_ms'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      activeCaloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}active_calories_kcal'],
      )!,
      stepGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_goal'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $DailyActivitiesTableTable createAlias(String alias) {
    return $DailyActivitiesTableTable(attachedDatabase, alias);
  }
}

class DailyActivityRow extends DataClass
    implements Insertable<DailyActivityRow> {
  final String dayKey;
  final int dateMs;
  final int steps;
  final double activeCaloriesKcal;
  final int stepGoal;
  final String source;
  const DailyActivityRow({
    required this.dayKey,
    required this.dateMs,
    required this.steps,
    required this.activeCaloriesKcal,
    required this.stepGoal,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day_key'] = Variable<String>(dayKey);
    map['date_ms'] = Variable<int>(dateMs);
    map['steps'] = Variable<int>(steps);
    map['active_calories_kcal'] = Variable<double>(activeCaloriesKcal);
    map['step_goal'] = Variable<int>(stepGoal);
    map['source'] = Variable<String>(source);
    return map;
  }

  DailyActivitiesTableCompanion toCompanion(bool nullToAbsent) {
    return DailyActivitiesTableCompanion(
      dayKey: Value(dayKey),
      dateMs: Value(dateMs),
      steps: Value(steps),
      activeCaloriesKcal: Value(activeCaloriesKcal),
      stepGoal: Value(stepGoal),
      source: Value(source),
    );
  }

  factory DailyActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyActivityRow(
      dayKey: serializer.fromJson<String>(json['dayKey']),
      dateMs: serializer.fromJson<int>(json['dateMs']),
      steps: serializer.fromJson<int>(json['steps']),
      activeCaloriesKcal: serializer.fromJson<double>(
        json['activeCaloriesKcal'],
      ),
      stepGoal: serializer.fromJson<int>(json['stepGoal']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dayKey': serializer.toJson<String>(dayKey),
      'dateMs': serializer.toJson<int>(dateMs),
      'steps': serializer.toJson<int>(steps),
      'activeCaloriesKcal': serializer.toJson<double>(activeCaloriesKcal),
      'stepGoal': serializer.toJson<int>(stepGoal),
      'source': serializer.toJson<String>(source),
    };
  }

  DailyActivityRow copyWith({
    String? dayKey,
    int? dateMs,
    int? steps,
    double? activeCaloriesKcal,
    int? stepGoal,
    String? source,
  }) => DailyActivityRow(
    dayKey: dayKey ?? this.dayKey,
    dateMs: dateMs ?? this.dateMs,
    steps: steps ?? this.steps,
    activeCaloriesKcal: activeCaloriesKcal ?? this.activeCaloriesKcal,
    stepGoal: stepGoal ?? this.stepGoal,
    source: source ?? this.source,
  );
  DailyActivityRow copyWithCompanion(DailyActivitiesTableCompanion data) {
    return DailyActivityRow(
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      dateMs: data.dateMs.present ? data.dateMs.value : this.dateMs,
      steps: data.steps.present ? data.steps.value : this.steps,
      activeCaloriesKcal: data.activeCaloriesKcal.present
          ? data.activeCaloriesKcal.value
          : this.activeCaloriesKcal,
      stepGoal: data.stepGoal.present ? data.stepGoal.value : this.stepGoal,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivityRow(')
          ..write('dayKey: $dayKey, ')
          ..write('dateMs: $dateMs, ')
          ..write('steps: $steps, ')
          ..write('activeCaloriesKcal: $activeCaloriesKcal, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dayKey, dateMs, steps, activeCaloriesKcal, stepGoal, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyActivityRow &&
          other.dayKey == this.dayKey &&
          other.dateMs == this.dateMs &&
          other.steps == this.steps &&
          other.activeCaloriesKcal == this.activeCaloriesKcal &&
          other.stepGoal == this.stepGoal &&
          other.source == this.source);
}

class DailyActivitiesTableCompanion extends UpdateCompanion<DailyActivityRow> {
  final Value<String> dayKey;
  final Value<int> dateMs;
  final Value<int> steps;
  final Value<double> activeCaloriesKcal;
  final Value<int> stepGoal;
  final Value<String> source;
  final Value<int> rowid;
  const DailyActivitiesTableCompanion({
    this.dayKey = const Value.absent(),
    this.dateMs = const Value.absent(),
    this.steps = const Value.absent(),
    this.activeCaloriesKcal = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyActivitiesTableCompanion.insert({
    required String dayKey,
    required int dateMs,
    this.steps = const Value.absent(),
    this.activeCaloriesKcal = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dayKey = Value(dayKey),
       dateMs = Value(dateMs);
  static Insertable<DailyActivityRow> custom({
    Expression<String>? dayKey,
    Expression<int>? dateMs,
    Expression<int>? steps,
    Expression<double>? activeCaloriesKcal,
    Expression<int>? stepGoal,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dayKey != null) 'day_key': dayKey,
      if (dateMs != null) 'date_ms': dateMs,
      if (steps != null) 'steps': steps,
      if (activeCaloriesKcal != null)
        'active_calories_kcal': activeCaloriesKcal,
      if (stepGoal != null) 'step_goal': stepGoal,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyActivitiesTableCompanion copyWith({
    Value<String>? dayKey,
    Value<int>? dateMs,
    Value<int>? steps,
    Value<double>? activeCaloriesKcal,
    Value<int>? stepGoal,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return DailyActivitiesTableCompanion(
      dayKey: dayKey ?? this.dayKey,
      dateMs: dateMs ?? this.dateMs,
      steps: steps ?? this.steps,
      activeCaloriesKcal: activeCaloriesKcal ?? this.activeCaloriesKcal,
      stepGoal: stepGoal ?? this.stepGoal,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (dateMs.present) {
      map['date_ms'] = Variable<int>(dateMs.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (activeCaloriesKcal.present) {
      map['active_calories_kcal'] = Variable<double>(activeCaloriesKcal.value);
    }
    if (stepGoal.present) {
      map['step_goal'] = Variable<int>(stepGoal.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivitiesTableCompanion(')
          ..write('dayKey: $dayKey, ')
          ..write('dateMs: $dateMs, ')
          ..write('steps: $steps, ')
          ..write('activeCaloriesKcal: $activeCaloriesKcal, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthSnapshotsTableTable extends HealthSnapshotsTable
    with TableInfo<$HealthSnapshotsTableTable, HealthSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthSnapshotsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMsMeta = const VerificationMeta('dateMs');
  @override
  late final GeneratedColumn<int> dateMs = GeneratedColumn<int>(
    'date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sleepTotalHoursMeta = const VerificationMeta(
    'sleepTotalHours',
  );
  @override
  late final GeneratedColumn<double> sleepTotalHours = GeneratedColumn<double>(
    'sleep_total_hours',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepDeepHoursMeta = const VerificationMeta(
    'sleepDeepHours',
  );
  @override
  late final GeneratedColumn<double> sleepDeepHours = GeneratedColumn<double>(
    'sleep_deep_hours',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepRemHoursMeta = const VerificationMeta(
    'sleepRemHours',
  );
  @override
  late final GeneratedColumn<double> sleepRemHours = GeneratedColumn<double>(
    'sleep_rem_hours',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepEfficiencyPercentMeta =
      const VerificationMeta('sleepEfficiencyPercent');
  @override
  late final GeneratedColumn<double> sleepEfficiencyPercent =
      GeneratedColumn<double>(
        'sleep_efficiency_percent',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hrvRmssdMsMeta = const VerificationMeta(
    'hrvRmssdMs',
  );
  @override
  late final GeneratedColumn<double> hrvRmssdMs = GeneratedColumn<double>(
    'hrv_rmssd_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrvRecordedAtMsMeta = const VerificationMeta(
    'hrvRecordedAtMs',
  );
  @override
  late final GeneratedColumn<int> hrvRecordedAtMs = GeneratedColumn<int>(
    'hrv_recorded_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restingHeartRateBpmMeta =
      const VerificationMeta('restingHeartRateBpm');
  @override
  late final GeneratedColumn<int> restingHeartRateBpm = GeneratedColumn<int>(
    'resting_heart_rate_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeEnergyKcalMeta = const VerificationMeta(
    'activeEnergyKcal',
  );
  @override
  late final GeneratedColumn<double> activeEnergyKcal = GeneratedColumn<double>(
    'active_energy_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMsMeta = const VerificationMeta(
    'syncedAtMs',
  );
  @override
  late final GeneratedColumn<int> syncedAtMs = GeneratedColumn<int>(
    'synced_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dateMs,
    sleepTotalHours,
    sleepDeepHours,
    sleepRemHours,
    sleepEfficiencyPercent,
    hrvRmssdMs,
    hrvRecordedAtMs,
    restingHeartRateBpm,
    steps,
    activeEnergyKcal,
    source,
    syncedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date_ms')) {
      context.handle(
        _dateMsMeta,
        dateMs.isAcceptableOrUnknown(data['date_ms']!, _dateMsMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMsMeta);
    }
    if (data.containsKey('sleep_total_hours')) {
      context.handle(
        _sleepTotalHoursMeta,
        sleepTotalHours.isAcceptableOrUnknown(
          data['sleep_total_hours']!,
          _sleepTotalHoursMeta,
        ),
      );
    }
    if (data.containsKey('sleep_deep_hours')) {
      context.handle(
        _sleepDeepHoursMeta,
        sleepDeepHours.isAcceptableOrUnknown(
          data['sleep_deep_hours']!,
          _sleepDeepHoursMeta,
        ),
      );
    }
    if (data.containsKey('sleep_rem_hours')) {
      context.handle(
        _sleepRemHoursMeta,
        sleepRemHours.isAcceptableOrUnknown(
          data['sleep_rem_hours']!,
          _sleepRemHoursMeta,
        ),
      );
    }
    if (data.containsKey('sleep_efficiency_percent')) {
      context.handle(
        _sleepEfficiencyPercentMeta,
        sleepEfficiencyPercent.isAcceptableOrUnknown(
          data['sleep_efficiency_percent']!,
          _sleepEfficiencyPercentMeta,
        ),
      );
    }
    if (data.containsKey('hrv_rmssd_ms')) {
      context.handle(
        _hrvRmssdMsMeta,
        hrvRmssdMs.isAcceptableOrUnknown(
          data['hrv_rmssd_ms']!,
          _hrvRmssdMsMeta,
        ),
      );
    }
    if (data.containsKey('hrv_recorded_at_ms')) {
      context.handle(
        _hrvRecordedAtMsMeta,
        hrvRecordedAtMs.isAcceptableOrUnknown(
          data['hrv_recorded_at_ms']!,
          _hrvRecordedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('resting_heart_rate_bpm')) {
      context.handle(
        _restingHeartRateBpmMeta,
        restingHeartRateBpm.isAcceptableOrUnknown(
          data['resting_heart_rate_bpm']!,
          _restingHeartRateBpmMeta,
        ),
      );
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('active_energy_kcal')) {
      context.handle(
        _activeEnergyKcalMeta,
        activeEnergyKcal.isAcceptableOrUnknown(
          data['active_energy_kcal']!,
          _activeEnergyKcalMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('synced_at_ms')) {
      context.handle(
        _syncedAtMsMeta,
        syncedAtMs.isAcceptableOrUnknown(
          data['synced_at_ms']!,
          _syncedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_ms'],
      )!,
      sleepTotalHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_total_hours'],
      ),
      sleepDeepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_deep_hours'],
      ),
      sleepRemHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_rem_hours'],
      ),
      sleepEfficiencyPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_efficiency_percent'],
      ),
      hrvRmssdMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hrv_rmssd_ms'],
      ),
      hrvRecordedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hrv_recorded_at_ms'],
      ),
      restingHeartRateBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resting_heart_rate_bpm'],
      ),
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      ),
      activeEnergyKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}active_energy_kcal'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      syncedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at_ms'],
      )!,
    );
  }

  @override
  $HealthSnapshotsTableTable createAlias(String alias) {
    return $HealthSnapshotsTableTable(attachedDatabase, alias);
  }
}

class HealthSnapshotRow extends DataClass
    implements Insertable<HealthSnapshotRow> {
  final String id;
  final int dateMs;
  final double? sleepTotalHours;
  final double? sleepDeepHours;
  final double? sleepRemHours;
  final double? sleepEfficiencyPercent;
  final double? hrvRmssdMs;
  final int? hrvRecordedAtMs;
  final int? restingHeartRateBpm;
  final int? steps;
  final double? activeEnergyKcal;
  final String source;
  final int syncedAtMs;
  const HealthSnapshotRow({
    required this.id,
    required this.dateMs,
    this.sleepTotalHours,
    this.sleepDeepHours,
    this.sleepRemHours,
    this.sleepEfficiencyPercent,
    this.hrvRmssdMs,
    this.hrvRecordedAtMs,
    this.restingHeartRateBpm,
    this.steps,
    this.activeEnergyKcal,
    required this.source,
    required this.syncedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date_ms'] = Variable<int>(dateMs);
    if (!nullToAbsent || sleepTotalHours != null) {
      map['sleep_total_hours'] = Variable<double>(sleepTotalHours);
    }
    if (!nullToAbsent || sleepDeepHours != null) {
      map['sleep_deep_hours'] = Variable<double>(sleepDeepHours);
    }
    if (!nullToAbsent || sleepRemHours != null) {
      map['sleep_rem_hours'] = Variable<double>(sleepRemHours);
    }
    if (!nullToAbsent || sleepEfficiencyPercent != null) {
      map['sleep_efficiency_percent'] = Variable<double>(
        sleepEfficiencyPercent,
      );
    }
    if (!nullToAbsent || hrvRmssdMs != null) {
      map['hrv_rmssd_ms'] = Variable<double>(hrvRmssdMs);
    }
    if (!nullToAbsent || hrvRecordedAtMs != null) {
      map['hrv_recorded_at_ms'] = Variable<int>(hrvRecordedAtMs);
    }
    if (!nullToAbsent || restingHeartRateBpm != null) {
      map['resting_heart_rate_bpm'] = Variable<int>(restingHeartRateBpm);
    }
    if (!nullToAbsent || steps != null) {
      map['steps'] = Variable<int>(steps);
    }
    if (!nullToAbsent || activeEnergyKcal != null) {
      map['active_energy_kcal'] = Variable<double>(activeEnergyKcal);
    }
    map['source'] = Variable<String>(source);
    map['synced_at_ms'] = Variable<int>(syncedAtMs);
    return map;
  }

  HealthSnapshotsTableCompanion toCompanion(bool nullToAbsent) {
    return HealthSnapshotsTableCompanion(
      id: Value(id),
      dateMs: Value(dateMs),
      sleepTotalHours: sleepTotalHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepTotalHours),
      sleepDeepHours: sleepDeepHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepDeepHours),
      sleepRemHours: sleepRemHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepRemHours),
      sleepEfficiencyPercent: sleepEfficiencyPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepEfficiencyPercent),
      hrvRmssdMs: hrvRmssdMs == null && nullToAbsent
          ? const Value.absent()
          : Value(hrvRmssdMs),
      hrvRecordedAtMs: hrvRecordedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(hrvRecordedAtMs),
      restingHeartRateBpm: restingHeartRateBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(restingHeartRateBpm),
      steps: steps == null && nullToAbsent
          ? const Value.absent()
          : Value(steps),
      activeEnergyKcal: activeEnergyKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(activeEnergyKcal),
      source: Value(source),
      syncedAtMs: Value(syncedAtMs),
    );
  }

  factory HealthSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthSnapshotRow(
      id: serializer.fromJson<String>(json['id']),
      dateMs: serializer.fromJson<int>(json['dateMs']),
      sleepTotalHours: serializer.fromJson<double?>(json['sleepTotalHours']),
      sleepDeepHours: serializer.fromJson<double?>(json['sleepDeepHours']),
      sleepRemHours: serializer.fromJson<double?>(json['sleepRemHours']),
      sleepEfficiencyPercent: serializer.fromJson<double?>(
        json['sleepEfficiencyPercent'],
      ),
      hrvRmssdMs: serializer.fromJson<double?>(json['hrvRmssdMs']),
      hrvRecordedAtMs: serializer.fromJson<int?>(json['hrvRecordedAtMs']),
      restingHeartRateBpm: serializer.fromJson<int?>(
        json['restingHeartRateBpm'],
      ),
      steps: serializer.fromJson<int?>(json['steps']),
      activeEnergyKcal: serializer.fromJson<double?>(json['activeEnergyKcal']),
      source: serializer.fromJson<String>(json['source']),
      syncedAtMs: serializer.fromJson<int>(json['syncedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dateMs': serializer.toJson<int>(dateMs),
      'sleepTotalHours': serializer.toJson<double?>(sleepTotalHours),
      'sleepDeepHours': serializer.toJson<double?>(sleepDeepHours),
      'sleepRemHours': serializer.toJson<double?>(sleepRemHours),
      'sleepEfficiencyPercent': serializer.toJson<double?>(
        sleepEfficiencyPercent,
      ),
      'hrvRmssdMs': serializer.toJson<double?>(hrvRmssdMs),
      'hrvRecordedAtMs': serializer.toJson<int?>(hrvRecordedAtMs),
      'restingHeartRateBpm': serializer.toJson<int?>(restingHeartRateBpm),
      'steps': serializer.toJson<int?>(steps),
      'activeEnergyKcal': serializer.toJson<double?>(activeEnergyKcal),
      'source': serializer.toJson<String>(source),
      'syncedAtMs': serializer.toJson<int>(syncedAtMs),
    };
  }

  HealthSnapshotRow copyWith({
    String? id,
    int? dateMs,
    Value<double?> sleepTotalHours = const Value.absent(),
    Value<double?> sleepDeepHours = const Value.absent(),
    Value<double?> sleepRemHours = const Value.absent(),
    Value<double?> sleepEfficiencyPercent = const Value.absent(),
    Value<double?> hrvRmssdMs = const Value.absent(),
    Value<int?> hrvRecordedAtMs = const Value.absent(),
    Value<int?> restingHeartRateBpm = const Value.absent(),
    Value<int?> steps = const Value.absent(),
    Value<double?> activeEnergyKcal = const Value.absent(),
    String? source,
    int? syncedAtMs,
  }) => HealthSnapshotRow(
    id: id ?? this.id,
    dateMs: dateMs ?? this.dateMs,
    sleepTotalHours: sleepTotalHours.present
        ? sleepTotalHours.value
        : this.sleepTotalHours,
    sleepDeepHours: sleepDeepHours.present
        ? sleepDeepHours.value
        : this.sleepDeepHours,
    sleepRemHours: sleepRemHours.present
        ? sleepRemHours.value
        : this.sleepRemHours,
    sleepEfficiencyPercent: sleepEfficiencyPercent.present
        ? sleepEfficiencyPercent.value
        : this.sleepEfficiencyPercent,
    hrvRmssdMs: hrvRmssdMs.present ? hrvRmssdMs.value : this.hrvRmssdMs,
    hrvRecordedAtMs: hrvRecordedAtMs.present
        ? hrvRecordedAtMs.value
        : this.hrvRecordedAtMs,
    restingHeartRateBpm: restingHeartRateBpm.present
        ? restingHeartRateBpm.value
        : this.restingHeartRateBpm,
    steps: steps.present ? steps.value : this.steps,
    activeEnergyKcal: activeEnergyKcal.present
        ? activeEnergyKcal.value
        : this.activeEnergyKcal,
    source: source ?? this.source,
    syncedAtMs: syncedAtMs ?? this.syncedAtMs,
  );
  HealthSnapshotRow copyWithCompanion(HealthSnapshotsTableCompanion data) {
    return HealthSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      dateMs: data.dateMs.present ? data.dateMs.value : this.dateMs,
      sleepTotalHours: data.sleepTotalHours.present
          ? data.sleepTotalHours.value
          : this.sleepTotalHours,
      sleepDeepHours: data.sleepDeepHours.present
          ? data.sleepDeepHours.value
          : this.sleepDeepHours,
      sleepRemHours: data.sleepRemHours.present
          ? data.sleepRemHours.value
          : this.sleepRemHours,
      sleepEfficiencyPercent: data.sleepEfficiencyPercent.present
          ? data.sleepEfficiencyPercent.value
          : this.sleepEfficiencyPercent,
      hrvRmssdMs: data.hrvRmssdMs.present
          ? data.hrvRmssdMs.value
          : this.hrvRmssdMs,
      hrvRecordedAtMs: data.hrvRecordedAtMs.present
          ? data.hrvRecordedAtMs.value
          : this.hrvRecordedAtMs,
      restingHeartRateBpm: data.restingHeartRateBpm.present
          ? data.restingHeartRateBpm.value
          : this.restingHeartRateBpm,
      steps: data.steps.present ? data.steps.value : this.steps,
      activeEnergyKcal: data.activeEnergyKcal.present
          ? data.activeEnergyKcal.value
          : this.activeEnergyKcal,
      source: data.source.present ? data.source.value : this.source,
      syncedAtMs: data.syncedAtMs.present
          ? data.syncedAtMs.value
          : this.syncedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthSnapshotRow(')
          ..write('id: $id, ')
          ..write('dateMs: $dateMs, ')
          ..write('sleepTotalHours: $sleepTotalHours, ')
          ..write('sleepDeepHours: $sleepDeepHours, ')
          ..write('sleepRemHours: $sleepRemHours, ')
          ..write('sleepEfficiencyPercent: $sleepEfficiencyPercent, ')
          ..write('hrvRmssdMs: $hrvRmssdMs, ')
          ..write('hrvRecordedAtMs: $hrvRecordedAtMs, ')
          ..write('restingHeartRateBpm: $restingHeartRateBpm, ')
          ..write('steps: $steps, ')
          ..write('activeEnergyKcal: $activeEnergyKcal, ')
          ..write('source: $source, ')
          ..write('syncedAtMs: $syncedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dateMs,
    sleepTotalHours,
    sleepDeepHours,
    sleepRemHours,
    sleepEfficiencyPercent,
    hrvRmssdMs,
    hrvRecordedAtMs,
    restingHeartRateBpm,
    steps,
    activeEnergyKcal,
    source,
    syncedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthSnapshotRow &&
          other.id == this.id &&
          other.dateMs == this.dateMs &&
          other.sleepTotalHours == this.sleepTotalHours &&
          other.sleepDeepHours == this.sleepDeepHours &&
          other.sleepRemHours == this.sleepRemHours &&
          other.sleepEfficiencyPercent == this.sleepEfficiencyPercent &&
          other.hrvRmssdMs == this.hrvRmssdMs &&
          other.hrvRecordedAtMs == this.hrvRecordedAtMs &&
          other.restingHeartRateBpm == this.restingHeartRateBpm &&
          other.steps == this.steps &&
          other.activeEnergyKcal == this.activeEnergyKcal &&
          other.source == this.source &&
          other.syncedAtMs == this.syncedAtMs);
}

class HealthSnapshotsTableCompanion extends UpdateCompanion<HealthSnapshotRow> {
  final Value<String> id;
  final Value<int> dateMs;
  final Value<double?> sleepTotalHours;
  final Value<double?> sleepDeepHours;
  final Value<double?> sleepRemHours;
  final Value<double?> sleepEfficiencyPercent;
  final Value<double?> hrvRmssdMs;
  final Value<int?> hrvRecordedAtMs;
  final Value<int?> restingHeartRateBpm;
  final Value<int?> steps;
  final Value<double?> activeEnergyKcal;
  final Value<String> source;
  final Value<int> syncedAtMs;
  final Value<int> rowid;
  const HealthSnapshotsTableCompanion({
    this.id = const Value.absent(),
    this.dateMs = const Value.absent(),
    this.sleepTotalHours = const Value.absent(),
    this.sleepDeepHours = const Value.absent(),
    this.sleepRemHours = const Value.absent(),
    this.sleepEfficiencyPercent = const Value.absent(),
    this.hrvRmssdMs = const Value.absent(),
    this.hrvRecordedAtMs = const Value.absent(),
    this.restingHeartRateBpm = const Value.absent(),
    this.steps = const Value.absent(),
    this.activeEnergyKcal = const Value.absent(),
    this.source = const Value.absent(),
    this.syncedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthSnapshotsTableCompanion.insert({
    required String id,
    required int dateMs,
    this.sleepTotalHours = const Value.absent(),
    this.sleepDeepHours = const Value.absent(),
    this.sleepRemHours = const Value.absent(),
    this.sleepEfficiencyPercent = const Value.absent(),
    this.hrvRmssdMs = const Value.absent(),
    this.hrvRecordedAtMs = const Value.absent(),
    this.restingHeartRateBpm = const Value.absent(),
    this.steps = const Value.absent(),
    this.activeEnergyKcal = const Value.absent(),
    required String source,
    required int syncedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dateMs = Value(dateMs),
       source = Value(source),
       syncedAtMs = Value(syncedAtMs);
  static Insertable<HealthSnapshotRow> custom({
    Expression<String>? id,
    Expression<int>? dateMs,
    Expression<double>? sleepTotalHours,
    Expression<double>? sleepDeepHours,
    Expression<double>? sleepRemHours,
    Expression<double>? sleepEfficiencyPercent,
    Expression<double>? hrvRmssdMs,
    Expression<int>? hrvRecordedAtMs,
    Expression<int>? restingHeartRateBpm,
    Expression<int>? steps,
    Expression<double>? activeEnergyKcal,
    Expression<String>? source,
    Expression<int>? syncedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateMs != null) 'date_ms': dateMs,
      if (sleepTotalHours != null) 'sleep_total_hours': sleepTotalHours,
      if (sleepDeepHours != null) 'sleep_deep_hours': sleepDeepHours,
      if (sleepRemHours != null) 'sleep_rem_hours': sleepRemHours,
      if (sleepEfficiencyPercent != null)
        'sleep_efficiency_percent': sleepEfficiencyPercent,
      if (hrvRmssdMs != null) 'hrv_rmssd_ms': hrvRmssdMs,
      if (hrvRecordedAtMs != null) 'hrv_recorded_at_ms': hrvRecordedAtMs,
      if (restingHeartRateBpm != null)
        'resting_heart_rate_bpm': restingHeartRateBpm,
      if (steps != null) 'steps': steps,
      if (activeEnergyKcal != null) 'active_energy_kcal': activeEnergyKcal,
      if (source != null) 'source': source,
      if (syncedAtMs != null) 'synced_at_ms': syncedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthSnapshotsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? dateMs,
    Value<double?>? sleepTotalHours,
    Value<double?>? sleepDeepHours,
    Value<double?>? sleepRemHours,
    Value<double?>? sleepEfficiencyPercent,
    Value<double?>? hrvRmssdMs,
    Value<int?>? hrvRecordedAtMs,
    Value<int?>? restingHeartRateBpm,
    Value<int?>? steps,
    Value<double?>? activeEnergyKcal,
    Value<String>? source,
    Value<int>? syncedAtMs,
    Value<int>? rowid,
  }) {
    return HealthSnapshotsTableCompanion(
      id: id ?? this.id,
      dateMs: dateMs ?? this.dateMs,
      sleepTotalHours: sleepTotalHours ?? this.sleepTotalHours,
      sleepDeepHours: sleepDeepHours ?? this.sleepDeepHours,
      sleepRemHours: sleepRemHours ?? this.sleepRemHours,
      sleepEfficiencyPercent:
          sleepEfficiencyPercent ?? this.sleepEfficiencyPercent,
      hrvRmssdMs: hrvRmssdMs ?? this.hrvRmssdMs,
      hrvRecordedAtMs: hrvRecordedAtMs ?? this.hrvRecordedAtMs,
      restingHeartRateBpm: restingHeartRateBpm ?? this.restingHeartRateBpm,
      steps: steps ?? this.steps,
      activeEnergyKcal: activeEnergyKcal ?? this.activeEnergyKcal,
      source: source ?? this.source,
      syncedAtMs: syncedAtMs ?? this.syncedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dateMs.present) {
      map['date_ms'] = Variable<int>(dateMs.value);
    }
    if (sleepTotalHours.present) {
      map['sleep_total_hours'] = Variable<double>(sleepTotalHours.value);
    }
    if (sleepDeepHours.present) {
      map['sleep_deep_hours'] = Variable<double>(sleepDeepHours.value);
    }
    if (sleepRemHours.present) {
      map['sleep_rem_hours'] = Variable<double>(sleepRemHours.value);
    }
    if (sleepEfficiencyPercent.present) {
      map['sleep_efficiency_percent'] = Variable<double>(
        sleepEfficiencyPercent.value,
      );
    }
    if (hrvRmssdMs.present) {
      map['hrv_rmssd_ms'] = Variable<double>(hrvRmssdMs.value);
    }
    if (hrvRecordedAtMs.present) {
      map['hrv_recorded_at_ms'] = Variable<int>(hrvRecordedAtMs.value);
    }
    if (restingHeartRateBpm.present) {
      map['resting_heart_rate_bpm'] = Variable<int>(restingHeartRateBpm.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (activeEnergyKcal.present) {
      map['active_energy_kcal'] = Variable<double>(activeEnergyKcal.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (syncedAtMs.present) {
      map['synced_at_ms'] = Variable<int>(syncedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthSnapshotsTableCompanion(')
          ..write('id: $id, ')
          ..write('dateMs: $dateMs, ')
          ..write('sleepTotalHours: $sleepTotalHours, ')
          ..write('sleepDeepHours: $sleepDeepHours, ')
          ..write('sleepRemHours: $sleepRemHours, ')
          ..write('sleepEfficiencyPercent: $sleepEfficiencyPercent, ')
          ..write('hrvRmssdMs: $hrvRmssdMs, ')
          ..write('hrvRecordedAtMs: $hrvRecordedAtMs, ')
          ..write('restingHeartRateBpm: $restingHeartRateBpm, ')
          ..write('steps: $steps, ')
          ..write('activeEnergyKcal: $activeEnergyKcal, ')
          ..write('source: $source, ')
          ..write('syncedAtMs: $syncedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JointPainCheckInsTableTable extends JointPainCheckInsTable
    with TableInfo<$JointPainCheckInsTableTable, JointPainCheckInRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JointPainCheckInsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMsMeta = const VerificationMeta(
    'loggedAtMs',
  );
  @override
  late final GeneratedColumn<int> loggedAtMs = GeneratedColumn<int>(
    'logged_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jointMeta = const VerificationMeta('joint');
  @override
  late final GeneratedColumn<String> joint = GeneratedColumn<String>(
    'joint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    loggedAtMs,
    joint,
    severity,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'joint_pain_check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<JointPainCheckInRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('logged_at_ms')) {
      context.handle(
        _loggedAtMsMeta,
        loggedAtMs.isAcceptableOrUnknown(
          data['logged_at_ms']!,
          _loggedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMsMeta);
    }
    if (data.containsKey('joint')) {
      context.handle(
        _jointMeta,
        joint.isAcceptableOrUnknown(data['joint']!, _jointMeta),
      );
    } else if (isInserting) {
      context.missing(_jointMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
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
  JointPainCheckInRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JointPainCheckInRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      loggedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at_ms'],
      )!,
      joint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}joint'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $JointPainCheckInsTableTable createAlias(String alias) {
    return $JointPainCheckInsTableTable(attachedDatabase, alias);
  }
}

class JointPainCheckInRow extends DataClass
    implements Insertable<JointPainCheckInRow> {
  final String id;
  final int loggedAtMs;
  final String joint;
  final int severity;
  final String? notes;
  const JointPainCheckInRow({
    required this.id,
    required this.loggedAtMs,
    required this.joint,
    required this.severity,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['logged_at_ms'] = Variable<int>(loggedAtMs);
    map['joint'] = Variable<String>(joint);
    map['severity'] = Variable<int>(severity);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  JointPainCheckInsTableCompanion toCompanion(bool nullToAbsent) {
    return JointPainCheckInsTableCompanion(
      id: Value(id),
      loggedAtMs: Value(loggedAtMs),
      joint: Value(joint),
      severity: Value(severity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory JointPainCheckInRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JointPainCheckInRow(
      id: serializer.fromJson<String>(json['id']),
      loggedAtMs: serializer.fromJson<int>(json['loggedAtMs']),
      joint: serializer.fromJson<String>(json['joint']),
      severity: serializer.fromJson<int>(json['severity']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loggedAtMs': serializer.toJson<int>(loggedAtMs),
      'joint': serializer.toJson<String>(joint),
      'severity': serializer.toJson<int>(severity),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  JointPainCheckInRow copyWith({
    String? id,
    int? loggedAtMs,
    String? joint,
    int? severity,
    Value<String?> notes = const Value.absent(),
  }) => JointPainCheckInRow(
    id: id ?? this.id,
    loggedAtMs: loggedAtMs ?? this.loggedAtMs,
    joint: joint ?? this.joint,
    severity: severity ?? this.severity,
    notes: notes.present ? notes.value : this.notes,
  );
  JointPainCheckInRow copyWithCompanion(JointPainCheckInsTableCompanion data) {
    return JointPainCheckInRow(
      id: data.id.present ? data.id.value : this.id,
      loggedAtMs: data.loggedAtMs.present
          ? data.loggedAtMs.value
          : this.loggedAtMs,
      joint: data.joint.present ? data.joint.value : this.joint,
      severity: data.severity.present ? data.severity.value : this.severity,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JointPainCheckInRow(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('joint: $joint, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, loggedAtMs, joint, severity, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JointPainCheckInRow &&
          other.id == this.id &&
          other.loggedAtMs == this.loggedAtMs &&
          other.joint == this.joint &&
          other.severity == this.severity &&
          other.notes == this.notes);
}

class JointPainCheckInsTableCompanion
    extends UpdateCompanion<JointPainCheckInRow> {
  final Value<String> id;
  final Value<int> loggedAtMs;
  final Value<String> joint;
  final Value<int> severity;
  final Value<String?> notes;
  final Value<int> rowid;
  const JointPainCheckInsTableCompanion({
    this.id = const Value.absent(),
    this.loggedAtMs = const Value.absent(),
    this.joint = const Value.absent(),
    this.severity = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JointPainCheckInsTableCompanion.insert({
    required String id,
    required int loggedAtMs,
    required String joint,
    required int severity,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       loggedAtMs = Value(loggedAtMs),
       joint = Value(joint),
       severity = Value(severity);
  static Insertable<JointPainCheckInRow> custom({
    Expression<String>? id,
    Expression<int>? loggedAtMs,
    Expression<String>? joint,
    Expression<int>? severity,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loggedAtMs != null) 'logged_at_ms': loggedAtMs,
      if (joint != null) 'joint': joint,
      if (severity != null) 'severity': severity,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JointPainCheckInsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? loggedAtMs,
    Value<String>? joint,
    Value<int>? severity,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return JointPainCheckInsTableCompanion(
      id: id ?? this.id,
      loggedAtMs: loggedAtMs ?? this.loggedAtMs,
      joint: joint ?? this.joint,
      severity: severity ?? this.severity,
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
    if (loggedAtMs.present) {
      map['logged_at_ms'] = Variable<int>(loggedAtMs.value);
    }
    if (joint.present) {
      map['joint'] = Variable<String>(joint.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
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
    return (StringBuffer('JointPainCheckInsTableCompanion(')
          ..write('id: $id, ')
          ..write('loggedAtMs: $loggedAtMs, ')
          ..write('joint: $joint, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MobilityDrillCompletionsTableTable extends MobilityDrillCompletionsTable
    with
        TableInfo<
          $MobilityDrillCompletionsTableTable,
          MobilityDrillCompletionRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MobilityDrillCompletionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drillIdMeta = const VerificationMeta(
    'drillId',
  );
  @override
  late final GeneratedColumn<String> drillId = GeneratedColumn<String>(
    'drill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMsMeta = const VerificationMeta(
    'completedAtMs',
  );
  @override
  late final GeneratedColumn<int> completedAtMs = GeneratedColumn<int>(
    'completed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, drillId, completedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mobility_drill_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<MobilityDrillCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('drill_id')) {
      context.handle(
        _drillIdMeta,
        drillId.isAcceptableOrUnknown(data['drill_id']!, _drillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drillIdMeta);
    }
    if (data.containsKey('completed_at_ms')) {
      context.handle(
        _completedAtMsMeta,
        completedAtMs.isAcceptableOrUnknown(
          data['completed_at_ms']!,
          _completedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MobilityDrillCompletionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MobilityDrillCompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      drillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drill_id'],
      )!,
      completedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_ms'],
      )!,
    );
  }

  @override
  $MobilityDrillCompletionsTableTable createAlias(String alias) {
    return $MobilityDrillCompletionsTableTable(attachedDatabase, alias);
  }
}

class MobilityDrillCompletionRow extends DataClass
    implements Insertable<MobilityDrillCompletionRow> {
  final String id;
  final String drillId;
  final int completedAtMs;
  const MobilityDrillCompletionRow({
    required this.id,
    required this.drillId,
    required this.completedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['drill_id'] = Variable<String>(drillId);
    map['completed_at_ms'] = Variable<int>(completedAtMs);
    return map;
  }

  MobilityDrillCompletionsTableCompanion toCompanion(bool nullToAbsent) {
    return MobilityDrillCompletionsTableCompanion(
      id: Value(id),
      drillId: Value(drillId),
      completedAtMs: Value(completedAtMs),
    );
  }

  factory MobilityDrillCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MobilityDrillCompletionRow(
      id: serializer.fromJson<String>(json['id']),
      drillId: serializer.fromJson<String>(json['drillId']),
      completedAtMs: serializer.fromJson<int>(json['completedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'drillId': serializer.toJson<String>(drillId),
      'completedAtMs': serializer.toJson<int>(completedAtMs),
    };
  }

  MobilityDrillCompletionRow copyWith({
    String? id,
    String? drillId,
    int? completedAtMs,
  }) => MobilityDrillCompletionRow(
    id: id ?? this.id,
    drillId: drillId ?? this.drillId,
    completedAtMs: completedAtMs ?? this.completedAtMs,
  );
  MobilityDrillCompletionRow copyWithCompanion(
    MobilityDrillCompletionsTableCompanion data,
  ) {
    return MobilityDrillCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      drillId: data.drillId.present ? data.drillId.value : this.drillId,
      completedAtMs: data.completedAtMs.present
          ? data.completedAtMs.value
          : this.completedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MobilityDrillCompletionRow(')
          ..write('id: $id, ')
          ..write('drillId: $drillId, ')
          ..write('completedAtMs: $completedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, drillId, completedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MobilityDrillCompletionRow &&
          other.id == this.id &&
          other.drillId == this.drillId &&
          other.completedAtMs == this.completedAtMs);
}

class MobilityDrillCompletionsTableCompanion
    extends UpdateCompanion<MobilityDrillCompletionRow> {
  final Value<String> id;
  final Value<String> drillId;
  final Value<int> completedAtMs;
  final Value<int> rowid;
  const MobilityDrillCompletionsTableCompanion({
    this.id = const Value.absent(),
    this.drillId = const Value.absent(),
    this.completedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MobilityDrillCompletionsTableCompanion.insert({
    required String id,
    required String drillId,
    required int completedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       drillId = Value(drillId),
       completedAtMs = Value(completedAtMs);
  static Insertable<MobilityDrillCompletionRow> custom({
    Expression<String>? id,
    Expression<String>? drillId,
    Expression<int>? completedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (drillId != null) 'drill_id': drillId,
      if (completedAtMs != null) 'completed_at_ms': completedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MobilityDrillCompletionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? drillId,
    Value<int>? completedAtMs,
    Value<int>? rowid,
  }) {
    return MobilityDrillCompletionsTableCompanion(
      id: id ?? this.id,
      drillId: drillId ?? this.drillId,
      completedAtMs: completedAtMs ?? this.completedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (drillId.present) {
      map['drill_id'] = Variable<String>(drillId.value);
    }
    if (completedAtMs.present) {
      map['completed_at_ms'] = Variable<int>(completedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MobilityDrillCompletionsTableCompanion(')
          ..write('id: $id, ')
          ..write('drillId: $drillId, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTableTable extends SyncMetadataTable
    with TableInfo<$SyncMetadataTableTable, SyncMetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncMetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $SyncMetadataTableTable createAlias(String alias) {
    return $SyncMetadataTableTable(attachedDatabase, alias);
  }
}

class SyncMetadataRow extends DataClass implements Insertable<SyncMetadataRow> {
  final String key;
  final String valueJson;
  final int updatedAtMs;
  const SyncMetadataRow({
    required this.key,
    required this.valueJson,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  SyncMetadataTableCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataTableCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory SyncMetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataRow(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  SyncMetadataRow copyWith({
    String? key,
    String? valueJson,
    int? updatedAtMs,
  }) => SyncMetadataRow(
    key: key ?? this.key,
    valueJson: valueJson ?? this.valueJson,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  SyncMetadataRow copyWithCompanion(SyncMetadataTableCompanion data) {
    return SyncMetadataRow(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataRow(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataRow &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAtMs == this.updatedAtMs);
}

class SyncMetadataTableCompanion extends UpdateCompanion<SyncMetadataRow> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const SyncMetadataTableCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataTableCompanion.insert({
    required String key,
    required String valueJson,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<SyncMetadataRow> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataTableCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return SyncMetadataTableCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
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
    return (StringBuffer('SyncMetadataTableCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAtMs: $updatedAtMs, ')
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
  late final $NutritionEntriesTableTable nutritionEntriesTable =
      $NutritionEntriesTableTable(this);
  late final $DailyWaterLogsTableTable dailyWaterLogsTable =
      $DailyWaterLogsTableTable(this);
  late final $MacroTargetsTableTable macroTargetsTable =
      $MacroTargetsTableTable(this);
  late final $BodyWeightLogsTableTable bodyWeightLogsTable =
      $BodyWeightLogsTableTable(this);
  late final $BodyMeasurementLogsTableTable bodyMeasurementLogsTable =
      $BodyMeasurementLogsTableTable(this);
  late final $ProgressPhotosTableTable progressPhotosTable =
      $ProgressPhotosTableTable(this);
  late final $CardioSessionsTableTable cardioSessionsTable =
      $CardioSessionsTableTable(this);
  late final $DailyActivitiesTableTable dailyActivitiesTable =
      $DailyActivitiesTableTable(this);
  late final $HealthSnapshotsTableTable healthSnapshotsTable =
      $HealthSnapshotsTableTable(this);
  late final $JointPainCheckInsTableTable jointPainCheckInsTable =
      $JointPainCheckInsTableTable(this);
  late final $MobilityDrillCompletionsTableTable mobilityDrillCompletionsTable =
      $MobilityDrillCompletionsTableTable(this);
  late final $SyncMetadataTableTable syncMetadataTable =
      $SyncMetadataTableTable(this);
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
    nutritionEntriesTable,
    dailyWaterLogsTable,
    macroTargetsTable,
    bodyWeightLogsTable,
    bodyMeasurementLogsTable,
    progressPhotosTable,
    cardioSessionsTable,
    dailyActivitiesTable,
    healthSnapshotsTable,
    jointPainCheckInsTable,
    mobilityDrillCompletionsTable,
    syncMetadataTable,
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
typedef $$NutritionEntriesTableTableCreateCompanionBuilder =
    NutritionEntriesTableCompanion Function({
      required String id,
      required int loggedAtMs,
      required String mealType,
      required String name,
      required double caloriesKcal,
      required double proteinG,
      required double carbsG,
      required double fatG,
      Value<double?> fiberG,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$NutritionEntriesTableTableUpdateCompanionBuilder =
    NutritionEntriesTableCompanion Function({
      Value<String> id,
      Value<int> loggedAtMs,
      Value<String> mealType,
      Value<String> name,
      Value<double> caloriesKcal,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<double?> fiberG,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$NutritionEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $NutritionEntriesTableTable> {
  $$NutritionEntriesTableTableFilterComposer({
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

  ColumnFilters<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NutritionEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NutritionEntriesTableTable> {
  $$NutritionEntriesTableTableOrderingComposer({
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

  ColumnOrderings<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NutritionEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NutritionEntriesTableTable> {
  $$NutritionEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$NutritionEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NutritionEntriesTableTable,
          NutritionEntryRow,
          $$NutritionEntriesTableTableFilterComposer,
          $$NutritionEntriesTableTableOrderingComposer,
          $$NutritionEntriesTableTableAnnotationComposer,
          $$NutritionEntriesTableTableCreateCompanionBuilder,
          $$NutritionEntriesTableTableUpdateCompanionBuilder,
          (
            NutritionEntryRow,
            BaseReferences<
              _$AppDatabase,
              $NutritionEntriesTableTable,
              NutritionEntryRow
            >,
          ),
          NutritionEntryRow,
          PrefetchHooks Function()
        > {
  $$NutritionEntriesTableTableTableManager(
    _$AppDatabase db,
    $NutritionEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NutritionEntriesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NutritionEntriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NutritionEntriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> loggedAtMs = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NutritionEntriesTableCompanion(
                id: id,
                loggedAtMs: loggedAtMs,
                mealType: mealType,
                name: name,
                caloriesKcal: caloriesKcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int loggedAtMs,
                required String mealType,
                required String name,
                required double caloriesKcal,
                required double proteinG,
                required double carbsG,
                required double fatG,
                Value<double?> fiberG = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NutritionEntriesTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                mealType: mealType,
                name: name,
                caloriesKcal: caloriesKcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NutritionEntriesTableTable, NutritionEntryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $NutritionEntriesTableTable,
                    NutritionEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NutritionEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NutritionEntriesTableTable,
      NutritionEntryRow,
      $$NutritionEntriesTableTableFilterComposer,
      $$NutritionEntriesTableTableOrderingComposer,
      $$NutritionEntriesTableTableAnnotationComposer,
      $$NutritionEntriesTableTableCreateCompanionBuilder,
      $$NutritionEntriesTableTableUpdateCompanionBuilder,
      (
        NutritionEntryRow,
        BaseReferences<
          _$AppDatabase,
          $NutritionEntriesTableTable,
          NutritionEntryRow
        >,
      ),
      NutritionEntryRow,
      PrefetchHooks Function()
    >;
typedef $$DailyWaterLogsTableTableCreateCompanionBuilder =
    DailyWaterLogsTableCompanion Function({
      required String dayKey,
      Value<int> waterMl,
      Value<int> rowid,
    });
typedef $$DailyWaterLogsTableTableUpdateCompanionBuilder =
    DailyWaterLogsTableCompanion Function({
      Value<String> dayKey,
      Value<int> waterMl,
      Value<int> rowid,
    });

class $$DailyWaterLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DailyWaterLogsTableTable> {
  $$DailyWaterLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waterMl => $composableBuilder(
    column: $table.waterMl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyWaterLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyWaterLogsTableTable> {
  $$DailyWaterLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waterMl => $composableBuilder(
    column: $table.waterMl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyWaterLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyWaterLogsTableTable> {
  $$DailyWaterLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get waterMl =>
      $composableBuilder(column: $table.waterMl, builder: (column) => column);
}

class $$DailyWaterLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyWaterLogsTableTable,
          DailyWaterLogRow,
          $$DailyWaterLogsTableTableFilterComposer,
          $$DailyWaterLogsTableTableOrderingComposer,
          $$DailyWaterLogsTableTableAnnotationComposer,
          $$DailyWaterLogsTableTableCreateCompanionBuilder,
          $$DailyWaterLogsTableTableUpdateCompanionBuilder,
          (
            DailyWaterLogRow,
            BaseReferences<
              _$AppDatabase,
              $DailyWaterLogsTableTable,
              DailyWaterLogRow
            >,
          ),
          DailyWaterLogRow,
          PrefetchHooks Function()
        > {
  $$DailyWaterLogsTableTableTableManager(
    _$AppDatabase db,
    $DailyWaterLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyWaterLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyWaterLogsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyWaterLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dayKey = const Value.absent(),
                Value<int> waterMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyWaterLogsTableCompanion(
                dayKey: dayKey,
                waterMl: waterMl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dayKey,
                Value<int> waterMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyWaterLogsTableCompanion.insert(
                dayKey: dayKey,
                waterMl: waterMl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyWaterLogsTableTable, DailyWaterLogRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyWaterLogsTableTable,
                    DailyWaterLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyWaterLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyWaterLogsTableTable,
      DailyWaterLogRow,
      $$DailyWaterLogsTableTableFilterComposer,
      $$DailyWaterLogsTableTableOrderingComposer,
      $$DailyWaterLogsTableTableAnnotationComposer,
      $$DailyWaterLogsTableTableCreateCompanionBuilder,
      $$DailyWaterLogsTableTableUpdateCompanionBuilder,
      (
        DailyWaterLogRow,
        BaseReferences<
          _$AppDatabase,
          $DailyWaterLogsTableTable,
          DailyWaterLogRow
        >,
      ),
      DailyWaterLogRow,
      PrefetchHooks Function()
    >;
typedef $$MacroTargetsTableTableCreateCompanionBuilder =
    MacroTargetsTableCompanion Function({
      required String id,
      required double caloriesKcal,
      required double proteinG,
      required double carbsG,
      required double fatG,
      required int waterMl,
      Value<int> rowid,
    });
typedef $$MacroTargetsTableTableUpdateCompanionBuilder =
    MacroTargetsTableCompanion Function({
      Value<String> id,
      Value<double> caloriesKcal,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<int> waterMl,
      Value<int> rowid,
    });

class $$MacroTargetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MacroTargetsTableTable> {
  $$MacroTargetsTableTableFilterComposer({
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

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waterMl => $composableBuilder(
    column: $table.waterMl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MacroTargetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MacroTargetsTableTable> {
  $$MacroTargetsTableTableOrderingComposer({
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

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waterMl => $composableBuilder(
    column: $table.waterMl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MacroTargetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MacroTargetsTableTable> {
  $$MacroTargetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<int> get waterMl =>
      $composableBuilder(column: $table.waterMl, builder: (column) => column);
}

class $$MacroTargetsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MacroTargetsTableTable,
          MacroTargetsRow,
          $$MacroTargetsTableTableFilterComposer,
          $$MacroTargetsTableTableOrderingComposer,
          $$MacroTargetsTableTableAnnotationComposer,
          $$MacroTargetsTableTableCreateCompanionBuilder,
          $$MacroTargetsTableTableUpdateCompanionBuilder,
          (
            MacroTargetsRow,
            BaseReferences<
              _$AppDatabase,
              $MacroTargetsTableTable,
              MacroTargetsRow
            >,
          ),
          MacroTargetsRow,
          PrefetchHooks Function()
        > {
  $$MacroTargetsTableTableTableManager(
    _$AppDatabase db,
    $MacroTargetsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MacroTargetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MacroTargetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MacroTargetsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<int> waterMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MacroTargetsTableCompanion(
                id: id,
                caloriesKcal: caloriesKcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                waterMl: waterMl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required double caloriesKcal,
                required double proteinG,
                required double carbsG,
                required double fatG,
                required int waterMl,
                Value<int> rowid = const Value.absent(),
              }) => MacroTargetsTableCompanion.insert(
                id: id,
                caloriesKcal: caloriesKcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                waterMl: waterMl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MacroTargetsTableTable, MacroTargetsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MacroTargetsTableTable,
                    MacroTargetsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MacroTargetsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MacroTargetsTableTable,
      MacroTargetsRow,
      $$MacroTargetsTableTableFilterComposer,
      $$MacroTargetsTableTableOrderingComposer,
      $$MacroTargetsTableTableAnnotationComposer,
      $$MacroTargetsTableTableCreateCompanionBuilder,
      $$MacroTargetsTableTableUpdateCompanionBuilder,
      (
        MacroTargetsRow,
        BaseReferences<_$AppDatabase, $MacroTargetsTableTable, MacroTargetsRow>,
      ),
      MacroTargetsRow,
      PrefetchHooks Function()
    >;
typedef $$BodyWeightLogsTableTableCreateCompanionBuilder =
    BodyWeightLogsTableCompanion Function({
      required String id,
      required int loggedAtMs,
      required double weightKg,
      Value<double?> bodyFatPercent,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$BodyWeightLogsTableTableUpdateCompanionBuilder =
    BodyWeightLogsTableCompanion Function({
      Value<String> id,
      Value<int> loggedAtMs,
      Value<double> weightKg,
      Value<double?> bodyFatPercent,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$BodyWeightLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BodyWeightLogsTableTable> {
  $$BodyWeightLogsTableTableFilterComposer({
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

  ColumnFilters<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyWeightLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyWeightLogsTableTable> {
  $$BodyWeightLogsTableTableOrderingComposer({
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

  ColumnOrderings<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyWeightLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyWeightLogsTableTable> {
  $$BodyWeightLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$BodyWeightLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyWeightLogsTableTable,
          BodyWeightLogRow,
          $$BodyWeightLogsTableTableFilterComposer,
          $$BodyWeightLogsTableTableOrderingComposer,
          $$BodyWeightLogsTableTableAnnotationComposer,
          $$BodyWeightLogsTableTableCreateCompanionBuilder,
          $$BodyWeightLogsTableTableUpdateCompanionBuilder,
          (
            BodyWeightLogRow,
            BaseReferences<
              _$AppDatabase,
              $BodyWeightLogsTableTable,
              BodyWeightLogRow
            >,
          ),
          BodyWeightLogRow,
          PrefetchHooks Function()
        > {
  $$BodyWeightLogsTableTableTableManager(
    _$AppDatabase db,
    $BodyWeightLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyWeightLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyWeightLogsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BodyWeightLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> loggedAtMs = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightLogsTableCompanion(
                id: id,
                loggedAtMs: loggedAtMs,
                weightKg: weightKg,
                bodyFatPercent: bodyFatPercent,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int loggedAtMs,
                required double weightKg,
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightLogsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                weightKg: weightKg,
                bodyFatPercent: bodyFatPercent,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyWeightLogsTableTable, BodyWeightLogRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyWeightLogsTableTable,
                    BodyWeightLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyWeightLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyWeightLogsTableTable,
      BodyWeightLogRow,
      $$BodyWeightLogsTableTableFilterComposer,
      $$BodyWeightLogsTableTableOrderingComposer,
      $$BodyWeightLogsTableTableAnnotationComposer,
      $$BodyWeightLogsTableTableCreateCompanionBuilder,
      $$BodyWeightLogsTableTableUpdateCompanionBuilder,
      (
        BodyWeightLogRow,
        BaseReferences<
          _$AppDatabase,
          $BodyWeightLogsTableTable,
          BodyWeightLogRow
        >,
      ),
      BodyWeightLogRow,
      PrefetchHooks Function()
    >;
typedef $$BodyMeasurementLogsTableTableCreateCompanionBuilder =
    BodyMeasurementLogsTableCompanion Function({
      required String id,
      required int loggedAtMs,
      Value<double?> waistCm,
      Value<double?> chestCm,
      Value<double?> shouldersCm,
      Value<double?> leftArmCm,
      Value<double?> rightArmCm,
      Value<double?> leftThighCm,
      Value<double?> rightThighCm,
      Value<double?> hipsCm,
      Value<double?> neckCm,
      Value<double?> calvesCm,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$BodyMeasurementLogsTableTableUpdateCompanionBuilder =
    BodyMeasurementLogsTableCompanion Function({
      Value<String> id,
      Value<int> loggedAtMs,
      Value<double?> waistCm,
      Value<double?> chestCm,
      Value<double?> shouldersCm,
      Value<double?> leftArmCm,
      Value<double?> rightArmCm,
      Value<double?> leftThighCm,
      Value<double?> rightThighCm,
      Value<double?> hipsCm,
      Value<double?> neckCm,
      Value<double?> calvesCm,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$BodyMeasurementLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementLogsTableTable> {
  $$BodyMeasurementLogsTableTableFilterComposer({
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

  ColumnFilters<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shouldersCm => $composableBuilder(
    column: $table.shouldersCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get leftArmCm => $composableBuilder(
    column: $table.leftArmCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rightArmCm => $composableBuilder(
    column: $table.rightArmCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get leftThighCm => $composableBuilder(
    column: $table.leftThighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rightThighCm => $composableBuilder(
    column: $table.rightThighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calvesCm => $composableBuilder(
    column: $table.calvesCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementLogsTableTable> {
  $$BodyMeasurementLogsTableTableOrderingComposer({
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

  ColumnOrderings<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shouldersCm => $composableBuilder(
    column: $table.shouldersCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get leftArmCm => $composableBuilder(
    column: $table.leftArmCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rightArmCm => $composableBuilder(
    column: $table.rightArmCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get leftThighCm => $composableBuilder(
    column: $table.leftThighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rightThighCm => $composableBuilder(
    column: $table.rightThighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calvesCm => $composableBuilder(
    column: $table.calvesCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementLogsTableTable> {
  $$BodyMeasurementLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get shouldersCm => $composableBuilder(
    column: $table.shouldersCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get leftArmCm =>
      $composableBuilder(column: $table.leftArmCm, builder: (column) => column);

  GeneratedColumn<double> get rightArmCm => $composableBuilder(
    column: $table.rightArmCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get leftThighCm => $composableBuilder(
    column: $table.leftThighCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rightThighCm => $composableBuilder(
    column: $table.rightThighCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get calvesCm =>
      $composableBuilder(column: $table.calvesCm, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$BodyMeasurementLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementLogsTableTable,
          BodyMeasurementLogRow,
          $$BodyMeasurementLogsTableTableFilterComposer,
          $$BodyMeasurementLogsTableTableOrderingComposer,
          $$BodyMeasurementLogsTableTableAnnotationComposer,
          $$BodyMeasurementLogsTableTableCreateCompanionBuilder,
          $$BodyMeasurementLogsTableTableUpdateCompanionBuilder,
          (
            BodyMeasurementLogRow,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementLogsTableTable,
              BodyMeasurementLogRow
            >,
          ),
          BodyMeasurementLogRow,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementLogsTableTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementLogsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BodyMeasurementLogsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BodyMeasurementLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> loggedAtMs = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> shouldersCm = const Value.absent(),
                Value<double?> leftArmCm = const Value.absent(),
                Value<double?> rightArmCm = const Value.absent(),
                Value<double?> leftThighCm = const Value.absent(),
                Value<double?> rightThighCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> calvesCm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementLogsTableCompanion(
                id: id,
                loggedAtMs: loggedAtMs,
                waistCm: waistCm,
                chestCm: chestCm,
                shouldersCm: shouldersCm,
                leftArmCm: leftArmCm,
                rightArmCm: rightArmCm,
                leftThighCm: leftThighCm,
                rightThighCm: rightThighCm,
                hipsCm: hipsCm,
                neckCm: neckCm,
                calvesCm: calvesCm,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int loggedAtMs,
                Value<double?> waistCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> shouldersCm = const Value.absent(),
                Value<double?> leftArmCm = const Value.absent(),
                Value<double?> rightArmCm = const Value.absent(),
                Value<double?> leftThighCm = const Value.absent(),
                Value<double?> rightThighCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> calvesCm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementLogsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                waistCm: waistCm,
                chestCm: chestCm,
                shouldersCm: shouldersCm,
                leftArmCm: leftArmCm,
                rightArmCm: rightArmCm,
                leftThighCm: leftThighCm,
                rightThighCm: rightThighCm,
                hipsCm: hipsCm,
                neckCm: neckCm,
                calvesCm: calvesCm,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BodyMeasurementLogsTableTable,
                    BodyMeasurementLogRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyMeasurementLogsTableTable,
                    BodyMeasurementLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementLogsTableTable,
      BodyMeasurementLogRow,
      $$BodyMeasurementLogsTableTableFilterComposer,
      $$BodyMeasurementLogsTableTableOrderingComposer,
      $$BodyMeasurementLogsTableTableAnnotationComposer,
      $$BodyMeasurementLogsTableTableCreateCompanionBuilder,
      $$BodyMeasurementLogsTableTableUpdateCompanionBuilder,
      (
        BodyMeasurementLogRow,
        BaseReferences<
          _$AppDatabase,
          $BodyMeasurementLogsTableTable,
          BodyMeasurementLogRow
        >,
      ),
      BodyMeasurementLogRow,
      PrefetchHooks Function()
    >;
typedef $$ProgressPhotosTableTableCreateCompanionBuilder =
    ProgressPhotosTableCompanion Function({
      required String id,
      required int capturedAtMs,
      required String pose,
      required String localPath,
      Value<double?> weightKgSnapshot,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$ProgressPhotosTableTableUpdateCompanionBuilder =
    ProgressPhotosTableCompanion Function({
      Value<String> id,
      Value<int> capturedAtMs,
      Value<String> pose,
      Value<String> localPath,
      Value<double?> weightKgSnapshot,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$ProgressPhotosTableTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTableTable> {
  $$ProgressPhotosTableTableFilterComposer({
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

  ColumnFilters<int> get capturedAtMs => $composableBuilder(
    column: $table.capturedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pose => $composableBuilder(
    column: $table.pose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKgSnapshot => $composableBuilder(
    column: $table.weightKgSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressPhotosTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTableTable> {
  $$ProgressPhotosTableTableOrderingComposer({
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

  ColumnOrderings<int> get capturedAtMs => $composableBuilder(
    column: $table.capturedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pose => $composableBuilder(
    column: $table.pose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKgSnapshot => $composableBuilder(
    column: $table.weightKgSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressPhotosTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTableTable> {
  $$ProgressPhotosTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get capturedAtMs => $composableBuilder(
    column: $table.capturedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pose =>
      $composableBuilder(column: $table.pose, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<double> get weightKgSnapshot => $composableBuilder(
    column: $table.weightKgSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$ProgressPhotosTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressPhotosTableTable,
          ProgressPhotoRow,
          $$ProgressPhotosTableTableFilterComposer,
          $$ProgressPhotosTableTableOrderingComposer,
          $$ProgressPhotosTableTableAnnotationComposer,
          $$ProgressPhotosTableTableCreateCompanionBuilder,
          $$ProgressPhotosTableTableUpdateCompanionBuilder,
          (
            ProgressPhotoRow,
            BaseReferences<
              _$AppDatabase,
              $ProgressPhotosTableTable,
              ProgressPhotoRow
            >,
          ),
          ProgressPhotoRow,
          PrefetchHooks Function()
        > {
  $$ProgressPhotosTableTableTableManager(
    _$AppDatabase db,
    $ProgressPhotosTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressPhotosTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressPhotosTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProgressPhotosTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> capturedAtMs = const Value.absent(),
                Value<String> pose = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<double?> weightKgSnapshot = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressPhotosTableCompanion(
                id: id,
                capturedAtMs: capturedAtMs,
                pose: pose,
                localPath: localPath,
                weightKgSnapshot: weightKgSnapshot,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int capturedAtMs,
                required String pose,
                required String localPath,
                Value<double?> weightKgSnapshot = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressPhotosTableCompanion.insert(
                id: id,
                capturedAtMs: capturedAtMs,
                pose: pose,
                localPath: localPath,
                weightKgSnapshot: weightKgSnapshot,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressPhotosTableTable, ProgressPhotoRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProgressPhotosTableTable,
                    ProgressPhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressPhotosTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressPhotosTableTable,
      ProgressPhotoRow,
      $$ProgressPhotosTableTableFilterComposer,
      $$ProgressPhotosTableTableOrderingComposer,
      $$ProgressPhotosTableTableAnnotationComposer,
      $$ProgressPhotosTableTableCreateCompanionBuilder,
      $$ProgressPhotosTableTableUpdateCompanionBuilder,
      (
        ProgressPhotoRow,
        BaseReferences<
          _$AppDatabase,
          $ProgressPhotosTableTable,
          ProgressPhotoRow
        >,
      ),
      ProgressPhotoRow,
      PrefetchHooks Function()
    >;
typedef $$CardioSessionsTableTableCreateCompanionBuilder =
    CardioSessionsTableCompanion Function({
      required String id,
      required int startedAtMs,
      required int durationSeconds,
      required String modality,
      required String zone,
      Value<double?> distanceKm,
      Value<double?> caloriesKcal,
      Value<int?> avgHeartRateBpm,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$CardioSessionsTableTableUpdateCompanionBuilder =
    CardioSessionsTableCompanion Function({
      Value<String> id,
      Value<int> startedAtMs,
      Value<int> durationSeconds,
      Value<String> modality,
      Value<String> zone,
      Value<double?> distanceKm,
      Value<double?> caloriesKcal,
      Value<int?> avgHeartRateBpm,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$CardioSessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $CardioSessionsTableTable> {
  $$CardioSessionsTableTableFilterComposer({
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

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avgHeartRateBpm => $composableBuilder(
    column: $table.avgHeartRateBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardioSessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CardioSessionsTableTable> {
  $$CardioSessionsTableTableOrderingComposer({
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

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgHeartRateBpm => $composableBuilder(
    column: $table.avgHeartRateBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardioSessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardioSessionsTableTable> {
  $$CardioSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modality =>
      $composableBuilder(column: $table.modality, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get avgHeartRateBpm => $composableBuilder(
    column: $table.avgHeartRateBpm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CardioSessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardioSessionsTableTable,
          CardioSessionRow,
          $$CardioSessionsTableTableFilterComposer,
          $$CardioSessionsTableTableOrderingComposer,
          $$CardioSessionsTableTableAnnotationComposer,
          $$CardioSessionsTableTableCreateCompanionBuilder,
          $$CardioSessionsTableTableUpdateCompanionBuilder,
          (
            CardioSessionRow,
            BaseReferences<
              _$AppDatabase,
              $CardioSessionsTableTable,
              CardioSessionRow
            >,
          ),
          CardioSessionRow,
          PrefetchHooks Function()
        > {
  $$CardioSessionsTableTableTableManager(
    _$AppDatabase db,
    $CardioSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardioSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardioSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CardioSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> modality = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                Value<double?> caloriesKcal = const Value.absent(),
                Value<int?> avgHeartRateBpm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardioSessionsTableCompanion(
                id: id,
                startedAtMs: startedAtMs,
                durationSeconds: durationSeconds,
                modality: modality,
                zone: zone,
                distanceKm: distanceKm,
                caloriesKcal: caloriesKcal,
                avgHeartRateBpm: avgHeartRateBpm,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int startedAtMs,
                required int durationSeconds,
                required String modality,
                required String zone,
                Value<double?> distanceKm = const Value.absent(),
                Value<double?> caloriesKcal = const Value.absent(),
                Value<int?> avgHeartRateBpm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardioSessionsTableCompanion.insert(
                id: id,
                startedAtMs: startedAtMs,
                durationSeconds: durationSeconds,
                modality: modality,
                zone: zone,
                distanceKm: distanceKm,
                caloriesKcal: caloriesKcal,
                avgHeartRateBpm: avgHeartRateBpm,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardioSessionsTableTable, CardioSessionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CardioSessionsTableTable,
                    CardioSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardioSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardioSessionsTableTable,
      CardioSessionRow,
      $$CardioSessionsTableTableFilterComposer,
      $$CardioSessionsTableTableOrderingComposer,
      $$CardioSessionsTableTableAnnotationComposer,
      $$CardioSessionsTableTableCreateCompanionBuilder,
      $$CardioSessionsTableTableUpdateCompanionBuilder,
      (
        CardioSessionRow,
        BaseReferences<
          _$AppDatabase,
          $CardioSessionsTableTable,
          CardioSessionRow
        >,
      ),
      CardioSessionRow,
      PrefetchHooks Function()
    >;
typedef $$DailyActivitiesTableTableCreateCompanionBuilder =
    DailyActivitiesTableCompanion Function({
      required String dayKey,
      required int dateMs,
      Value<int> steps,
      Value<double> activeCaloriesKcal,
      Value<int> stepGoal,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$DailyActivitiesTableTableUpdateCompanionBuilder =
    DailyActivitiesTableCompanion Function({
      Value<String> dayKey,
      Value<int> dateMs,
      Value<int> steps,
      Value<double> activeCaloriesKcal,
      Value<int> stepGoal,
      Value<String> source,
      Value<int> rowid,
    });

class $$DailyActivitiesTableTableFilterComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTableTable> {
  $$DailyActivitiesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateMs => $composableBuilder(
    column: $table.dateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get activeCaloriesKcal => $composableBuilder(
    column: $table.activeCaloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyActivitiesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTableTable> {
  $$DailyActivitiesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateMs => $composableBuilder(
    column: $table.dateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get activeCaloriesKcal => $composableBuilder(
    column: $table.activeCaloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyActivitiesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTableTable> {
  $$DailyActivitiesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get dateMs =>
      $composableBuilder(column: $table.dateMs, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<double> get activeCaloriesKcal => $composableBuilder(
    column: $table.activeCaloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepGoal =>
      $composableBuilder(column: $table.stepGoal, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$DailyActivitiesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyActivitiesTableTable,
          DailyActivityRow,
          $$DailyActivitiesTableTableFilterComposer,
          $$DailyActivitiesTableTableOrderingComposer,
          $$DailyActivitiesTableTableAnnotationComposer,
          $$DailyActivitiesTableTableCreateCompanionBuilder,
          $$DailyActivitiesTableTableUpdateCompanionBuilder,
          (
            DailyActivityRow,
            BaseReferences<
              _$AppDatabase,
              $DailyActivitiesTableTable,
              DailyActivityRow
            >,
          ),
          DailyActivityRow,
          PrefetchHooks Function()
        > {
  $$DailyActivitiesTableTableTableManager(
    _$AppDatabase db,
    $DailyActivitiesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyActivitiesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyActivitiesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyActivitiesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dayKey = const Value.absent(),
                Value<int> dateMs = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<double> activeCaloriesKcal = const Value.absent(),
                Value<int> stepGoal = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyActivitiesTableCompanion(
                dayKey: dayKey,
                dateMs: dateMs,
                steps: steps,
                activeCaloriesKcal: activeCaloriesKcal,
                stepGoal: stepGoal,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dayKey,
                required int dateMs,
                Value<int> steps = const Value.absent(),
                Value<double> activeCaloriesKcal = const Value.absent(),
                Value<int> stepGoal = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyActivitiesTableCompanion.insert(
                dayKey: dayKey,
                dateMs: dateMs,
                steps: steps,
                activeCaloriesKcal: activeCaloriesKcal,
                stepGoal: stepGoal,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyActivitiesTableTable, DailyActivityRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyActivitiesTableTable,
                    DailyActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyActivitiesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyActivitiesTableTable,
      DailyActivityRow,
      $$DailyActivitiesTableTableFilterComposer,
      $$DailyActivitiesTableTableOrderingComposer,
      $$DailyActivitiesTableTableAnnotationComposer,
      $$DailyActivitiesTableTableCreateCompanionBuilder,
      $$DailyActivitiesTableTableUpdateCompanionBuilder,
      (
        DailyActivityRow,
        BaseReferences<
          _$AppDatabase,
          $DailyActivitiesTableTable,
          DailyActivityRow
        >,
      ),
      DailyActivityRow,
      PrefetchHooks Function()
    >;
typedef $$HealthSnapshotsTableTableCreateCompanionBuilder =
    HealthSnapshotsTableCompanion Function({
      required String id,
      required int dateMs,
      Value<double?> sleepTotalHours,
      Value<double?> sleepDeepHours,
      Value<double?> sleepRemHours,
      Value<double?> sleepEfficiencyPercent,
      Value<double?> hrvRmssdMs,
      Value<int?> hrvRecordedAtMs,
      Value<int?> restingHeartRateBpm,
      Value<int?> steps,
      Value<double?> activeEnergyKcal,
      required String source,
      required int syncedAtMs,
      Value<int> rowid,
    });
typedef $$HealthSnapshotsTableTableUpdateCompanionBuilder =
    HealthSnapshotsTableCompanion Function({
      Value<String> id,
      Value<int> dateMs,
      Value<double?> sleepTotalHours,
      Value<double?> sleepDeepHours,
      Value<double?> sleepRemHours,
      Value<double?> sleepEfficiencyPercent,
      Value<double?> hrvRmssdMs,
      Value<int?> hrvRecordedAtMs,
      Value<int?> restingHeartRateBpm,
      Value<int?> steps,
      Value<double?> activeEnergyKcal,
      Value<String> source,
      Value<int> syncedAtMs,
      Value<int> rowid,
    });

class $$HealthSnapshotsTableTableFilterComposer
    extends Composer<_$AppDatabase, $HealthSnapshotsTableTable> {
  $$HealthSnapshotsTableTableFilterComposer({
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

  ColumnFilters<int> get dateMs => $composableBuilder(
    column: $table.dateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepTotalHours => $composableBuilder(
    column: $table.sleepTotalHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepDeepHours => $composableBuilder(
    column: $table.sleepDeepHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepRemHours => $composableBuilder(
    column: $table.sleepRemHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepEfficiencyPercent => $composableBuilder(
    column: $table.sleepEfficiencyPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hrvRmssdMs => $composableBuilder(
    column: $table.hrvRmssdMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrvRecordedAtMs => $composableBuilder(
    column: $table.hrvRecordedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restingHeartRateBpm => $composableBuilder(
    column: $table.restingHeartRateBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get activeEnergyKcal => $composableBuilder(
    column: $table.activeEnergyKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAtMs => $composableBuilder(
    column: $table.syncedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthSnapshotsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthSnapshotsTableTable> {
  $$HealthSnapshotsTableTableOrderingComposer({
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

  ColumnOrderings<int> get dateMs => $composableBuilder(
    column: $table.dateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepTotalHours => $composableBuilder(
    column: $table.sleepTotalHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepDeepHours => $composableBuilder(
    column: $table.sleepDeepHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepRemHours => $composableBuilder(
    column: $table.sleepRemHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepEfficiencyPercent => $composableBuilder(
    column: $table.sleepEfficiencyPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hrvRmssdMs => $composableBuilder(
    column: $table.hrvRmssdMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrvRecordedAtMs => $composableBuilder(
    column: $table.hrvRecordedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restingHeartRateBpm => $composableBuilder(
    column: $table.restingHeartRateBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get activeEnergyKcal => $composableBuilder(
    column: $table.activeEnergyKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAtMs => $composableBuilder(
    column: $table.syncedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthSnapshotsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthSnapshotsTableTable> {
  $$HealthSnapshotsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dateMs =>
      $composableBuilder(column: $table.dateMs, builder: (column) => column);

  GeneratedColumn<double> get sleepTotalHours => $composableBuilder(
    column: $table.sleepTotalHours,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sleepDeepHours => $composableBuilder(
    column: $table.sleepDeepHours,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sleepRemHours => $composableBuilder(
    column: $table.sleepRemHours,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sleepEfficiencyPercent => $composableBuilder(
    column: $table.sleepEfficiencyPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hrvRmssdMs => $composableBuilder(
    column: $table.hrvRmssdMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrvRecordedAtMs => $composableBuilder(
    column: $table.hrvRecordedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restingHeartRateBpm => $composableBuilder(
    column: $table.restingHeartRateBpm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<double> get activeEnergyKcal => $composableBuilder(
    column: $table.activeEnergyKcal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get syncedAtMs => $composableBuilder(
    column: $table.syncedAtMs,
    builder: (column) => column,
  );
}

class $$HealthSnapshotsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthSnapshotsTableTable,
          HealthSnapshotRow,
          $$HealthSnapshotsTableTableFilterComposer,
          $$HealthSnapshotsTableTableOrderingComposer,
          $$HealthSnapshotsTableTableAnnotationComposer,
          $$HealthSnapshotsTableTableCreateCompanionBuilder,
          $$HealthSnapshotsTableTableUpdateCompanionBuilder,
          (
            HealthSnapshotRow,
            BaseReferences<
              _$AppDatabase,
              $HealthSnapshotsTableTable,
              HealthSnapshotRow
            >,
          ),
          HealthSnapshotRow,
          PrefetchHooks Function()
        > {
  $$HealthSnapshotsTableTableTableManager(
    _$AppDatabase db,
    $HealthSnapshotsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthSnapshotsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthSnapshotsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HealthSnapshotsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> dateMs = const Value.absent(),
                Value<double?> sleepTotalHours = const Value.absent(),
                Value<double?> sleepDeepHours = const Value.absent(),
                Value<double?> sleepRemHours = const Value.absent(),
                Value<double?> sleepEfficiencyPercent = const Value.absent(),
                Value<double?> hrvRmssdMs = const Value.absent(),
                Value<int?> hrvRecordedAtMs = const Value.absent(),
                Value<int?> restingHeartRateBpm = const Value.absent(),
                Value<int?> steps = const Value.absent(),
                Value<double?> activeEnergyKcal = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> syncedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthSnapshotsTableCompanion(
                id: id,
                dateMs: dateMs,
                sleepTotalHours: sleepTotalHours,
                sleepDeepHours: sleepDeepHours,
                sleepRemHours: sleepRemHours,
                sleepEfficiencyPercent: sleepEfficiencyPercent,
                hrvRmssdMs: hrvRmssdMs,
                hrvRecordedAtMs: hrvRecordedAtMs,
                restingHeartRateBpm: restingHeartRateBpm,
                steps: steps,
                activeEnergyKcal: activeEnergyKcal,
                source: source,
                syncedAtMs: syncedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int dateMs,
                Value<double?> sleepTotalHours = const Value.absent(),
                Value<double?> sleepDeepHours = const Value.absent(),
                Value<double?> sleepRemHours = const Value.absent(),
                Value<double?> sleepEfficiencyPercent = const Value.absent(),
                Value<double?> hrvRmssdMs = const Value.absent(),
                Value<int?> hrvRecordedAtMs = const Value.absent(),
                Value<int?> restingHeartRateBpm = const Value.absent(),
                Value<int?> steps = const Value.absent(),
                Value<double?> activeEnergyKcal = const Value.absent(),
                required String source,
                required int syncedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => HealthSnapshotsTableCompanion.insert(
                id: id,
                dateMs: dateMs,
                sleepTotalHours: sleepTotalHours,
                sleepDeepHours: sleepDeepHours,
                sleepRemHours: sleepRemHours,
                sleepEfficiencyPercent: sleepEfficiencyPercent,
                hrvRmssdMs: hrvRmssdMs,
                hrvRecordedAtMs: hrvRecordedAtMs,
                restingHeartRateBpm: restingHeartRateBpm,
                steps: steps,
                activeEnergyKcal: activeEnergyKcal,
                source: source,
                syncedAtMs: syncedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthSnapshotsTableTable, HealthSnapshotRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthSnapshotsTableTable,
                    HealthSnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthSnapshotsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthSnapshotsTableTable,
      HealthSnapshotRow,
      $$HealthSnapshotsTableTableFilterComposer,
      $$HealthSnapshotsTableTableOrderingComposer,
      $$HealthSnapshotsTableTableAnnotationComposer,
      $$HealthSnapshotsTableTableCreateCompanionBuilder,
      $$HealthSnapshotsTableTableUpdateCompanionBuilder,
      (
        HealthSnapshotRow,
        BaseReferences<
          _$AppDatabase,
          $HealthSnapshotsTableTable,
          HealthSnapshotRow
        >,
      ),
      HealthSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$JointPainCheckInsTableTableCreateCompanionBuilder =
    JointPainCheckInsTableCompanion Function({
      required String id,
      required int loggedAtMs,
      required String joint,
      required int severity,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$JointPainCheckInsTableTableUpdateCompanionBuilder =
    JointPainCheckInsTableCompanion Function({
      Value<String> id,
      Value<int> loggedAtMs,
      Value<String> joint,
      Value<int> severity,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$JointPainCheckInsTableTableFilterComposer
    extends Composer<_$AppDatabase, $JointPainCheckInsTableTable> {
  $$JointPainCheckInsTableTableFilterComposer({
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

  ColumnFilters<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get joint => $composableBuilder(
    column: $table.joint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JointPainCheckInsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $JointPainCheckInsTableTable> {
  $$JointPainCheckInsTableTableOrderingComposer({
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

  ColumnOrderings<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get joint => $composableBuilder(
    column: $table.joint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JointPainCheckInsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $JointPainCheckInsTableTable> {
  $$JointPainCheckInsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get loggedAtMs => $composableBuilder(
    column: $table.loggedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get joint =>
      $composableBuilder(column: $table.joint, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$JointPainCheckInsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JointPainCheckInsTableTable,
          JointPainCheckInRow,
          $$JointPainCheckInsTableTableFilterComposer,
          $$JointPainCheckInsTableTableOrderingComposer,
          $$JointPainCheckInsTableTableAnnotationComposer,
          $$JointPainCheckInsTableTableCreateCompanionBuilder,
          $$JointPainCheckInsTableTableUpdateCompanionBuilder,
          (
            JointPainCheckInRow,
            BaseReferences<
              _$AppDatabase,
              $JointPainCheckInsTableTable,
              JointPainCheckInRow
            >,
          ),
          JointPainCheckInRow,
          PrefetchHooks Function()
        > {
  $$JointPainCheckInsTableTableTableManager(
    _$AppDatabase db,
    $JointPainCheckInsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JointPainCheckInsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$JointPainCheckInsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$JointPainCheckInsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> loggedAtMs = const Value.absent(),
                Value<String> joint = const Value.absent(),
                Value<int> severity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JointPainCheckInsTableCompanion(
                id: id,
                loggedAtMs: loggedAtMs,
                joint: joint,
                severity: severity,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int loggedAtMs,
                required String joint,
                required int severity,
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JointPainCheckInsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                joint: joint,
                severity: severity,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $JointPainCheckInsTableTable,
                    JointPainCheckInRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $JointPainCheckInsTableTable,
                    JointPainCheckInRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JointPainCheckInsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JointPainCheckInsTableTable,
      JointPainCheckInRow,
      $$JointPainCheckInsTableTableFilterComposer,
      $$JointPainCheckInsTableTableOrderingComposer,
      $$JointPainCheckInsTableTableAnnotationComposer,
      $$JointPainCheckInsTableTableCreateCompanionBuilder,
      $$JointPainCheckInsTableTableUpdateCompanionBuilder,
      (
        JointPainCheckInRow,
        BaseReferences<
          _$AppDatabase,
          $JointPainCheckInsTableTable,
          JointPainCheckInRow
        >,
      ),
      JointPainCheckInRow,
      PrefetchHooks Function()
    >;
typedef $$MobilityDrillCompletionsTableTableCreateCompanionBuilder =
    MobilityDrillCompletionsTableCompanion Function({
      required String id,
      required String drillId,
      required int completedAtMs,
      Value<int> rowid,
    });
typedef $$MobilityDrillCompletionsTableTableUpdateCompanionBuilder =
    MobilityDrillCompletionsTableCompanion Function({
      Value<String> id,
      Value<String> drillId,
      Value<int> completedAtMs,
      Value<int> rowid,
    });

class $$MobilityDrillCompletionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MobilityDrillCompletionsTableTable> {
  $$MobilityDrillCompletionsTableTableFilterComposer({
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

  ColumnFilters<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MobilityDrillCompletionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MobilityDrillCompletionsTableTable> {
  $$MobilityDrillCompletionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MobilityDrillCompletionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MobilityDrillCompletionsTableTable> {
  $$MobilityDrillCompletionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get drillId =>
      $composableBuilder(column: $table.drillId, builder: (column) => column);

  GeneratedColumn<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => column,
  );
}

class $$MobilityDrillCompletionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MobilityDrillCompletionsTableTable,
          MobilityDrillCompletionRow,
          $$MobilityDrillCompletionsTableTableFilterComposer,
          $$MobilityDrillCompletionsTableTableOrderingComposer,
          $$MobilityDrillCompletionsTableTableAnnotationComposer,
          $$MobilityDrillCompletionsTableTableCreateCompanionBuilder,
          $$MobilityDrillCompletionsTableTableUpdateCompanionBuilder,
          (
            MobilityDrillCompletionRow,
            BaseReferences<
              _$AppDatabase,
              $MobilityDrillCompletionsTableTable,
              MobilityDrillCompletionRow
            >,
          ),
          MobilityDrillCompletionRow,
          PrefetchHooks Function()
        > {
  $$MobilityDrillCompletionsTableTableTableManager(
    _$AppDatabase db,
    $MobilityDrillCompletionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MobilityDrillCompletionsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MobilityDrillCompletionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MobilityDrillCompletionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> drillId = const Value.absent(),
                Value<int> completedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MobilityDrillCompletionsTableCompanion(
                id: id,
                drillId: drillId,
                completedAtMs: completedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String drillId,
                required int completedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => MobilityDrillCompletionsTableCompanion.insert(
                id: id,
                drillId: drillId,
                completedAtMs: completedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MobilityDrillCompletionsTableTable,
                    MobilityDrillCompletionRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MobilityDrillCompletionsTableTable,
                    MobilityDrillCompletionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MobilityDrillCompletionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MobilityDrillCompletionsTableTable,
      MobilityDrillCompletionRow,
      $$MobilityDrillCompletionsTableTableFilterComposer,
      $$MobilityDrillCompletionsTableTableOrderingComposer,
      $$MobilityDrillCompletionsTableTableAnnotationComposer,
      $$MobilityDrillCompletionsTableTableCreateCompanionBuilder,
      $$MobilityDrillCompletionsTableTableUpdateCompanionBuilder,
      (
        MobilityDrillCompletionRow,
        BaseReferences<
          _$AppDatabase,
          $MobilityDrillCompletionsTableTable,
          MobilityDrillCompletionRow
        >,
      ),
      MobilityDrillCompletionRow,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableTableCreateCompanionBuilder =
    SyncMetadataTableCompanion Function({
      required String key,
      required String valueJson,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableTableUpdateCompanionBuilder =
    SyncMetadataTableCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$SyncMetadataTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$SyncMetadataTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTableTable,
          SyncMetadataRow,
          $$SyncMetadataTableTableFilterComposer,
          $$SyncMetadataTableTableOrderingComposer,
          $$SyncMetadataTableTableAnnotationComposer,
          $$SyncMetadataTableTableCreateCompanionBuilder,
          $$SyncMetadataTableTableUpdateCompanionBuilder,
          (
            SyncMetadataRow,
            BaseReferences<
              _$AppDatabase,
              $SyncMetadataTableTable,
              SyncMetadataRow
            >,
          ),
          SyncMetadataRow,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableTableManager(
    _$AppDatabase db,
    $SyncMetadataTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataTableCompanion(
                key: key,
                valueJson: valueJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataTableCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTableTable, SyncMetadataRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataTableTable,
                    SyncMetadataRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTableTable,
      SyncMetadataRow,
      $$SyncMetadataTableTableFilterComposer,
      $$SyncMetadataTableTableOrderingComposer,
      $$SyncMetadataTableTableAnnotationComposer,
      $$SyncMetadataTableTableCreateCompanionBuilder,
      $$SyncMetadataTableTableUpdateCompanionBuilder,
      (
        SyncMetadataRow,
        BaseReferences<_$AppDatabase, $SyncMetadataTableTable, SyncMetadataRow>,
      ),
      SyncMetadataRow,
      PrefetchHooks Function()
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
  $$NutritionEntriesTableTableTableManager get nutritionEntriesTable =>
      $$NutritionEntriesTableTableTableManager(_db, _db.nutritionEntriesTable);
  $$DailyWaterLogsTableTableTableManager get dailyWaterLogsTable =>
      $$DailyWaterLogsTableTableTableManager(_db, _db.dailyWaterLogsTable);
  $$MacroTargetsTableTableTableManager get macroTargetsTable =>
      $$MacroTargetsTableTableTableManager(_db, _db.macroTargetsTable);
  $$BodyWeightLogsTableTableTableManager get bodyWeightLogsTable =>
      $$BodyWeightLogsTableTableTableManager(_db, _db.bodyWeightLogsTable);
  $$BodyMeasurementLogsTableTableTableManager get bodyMeasurementLogsTable =>
      $$BodyMeasurementLogsTableTableTableManager(
        _db,
        _db.bodyMeasurementLogsTable,
      );
  $$ProgressPhotosTableTableTableManager get progressPhotosTable =>
      $$ProgressPhotosTableTableTableManager(_db, _db.progressPhotosTable);
  $$CardioSessionsTableTableTableManager get cardioSessionsTable =>
      $$CardioSessionsTableTableTableManager(_db, _db.cardioSessionsTable);
  $$DailyActivitiesTableTableTableManager get dailyActivitiesTable =>
      $$DailyActivitiesTableTableTableManager(_db, _db.dailyActivitiesTable);
  $$HealthSnapshotsTableTableTableManager get healthSnapshotsTable =>
      $$HealthSnapshotsTableTableTableManager(_db, _db.healthSnapshotsTable);
  $$JointPainCheckInsTableTableTableManager get jointPainCheckInsTable =>
      $$JointPainCheckInsTableTableTableManager(
        _db,
        _db.jointPainCheckInsTable,
      );
  $$MobilityDrillCompletionsTableTableTableManager
  get mobilityDrillCompletionsTable =>
      $$MobilityDrillCompletionsTableTableTableManager(
        _db,
        _db.mobilityDrillCompletionsTable,
      );
  $$SyncMetadataTableTableTableManager get syncMetadataTable =>
      $$SyncMetadataTableTableTableManager(_db, _db.syncMetadataTable);
}
