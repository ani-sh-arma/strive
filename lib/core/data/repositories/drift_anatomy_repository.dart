import 'package:drift/drift.dart';

import '../../domain/anatomy_ids.dart';
import '../../domain/entities/anatomy_entities.dart';
import '../../repositories/anatomy_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [AnatomyRepository].
class DriftAnatomyRepository implements AnatomyRepository {
  DriftAnatomyRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<MuscleGroup>> watchMuscleGroups() {
    return _db.watchTables<List<MuscleGroup>>(
      {_db.muscleGroupsTable, _db.subMusclesTable},
      getMuscleGroups,
    );
  }

  @override
  Future<List<MuscleGroup>> getMuscleGroups() async {
    final groupRows = await (_db.select(_db.muscleGroupsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final subRows = await (_db.select(_db.subMusclesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final subsByGroup = <String, List<SubMuscle>>{};
    for (final row in subRows) {
      subsByGroup.putIfAbsent(row.muscleGroupId, () => []).add(_mapSub(row));
    }

    return [
      for (final row in groupRows)
        MuscleGroup(
          id: row.id,
          name: row.name,
          shortDescription: row.shortDescription,
          sortOrder: row.sortOrder,
          isAnteriorDefault: row.isAnteriorDefault,
          subMuscles: List<SubMuscle>.unmodifiable(
            subsByGroup[row.id] ?? const [],
          ),
        ),
    ];
  }

  @override
  Future<List<SubMuscle>> getSubMuscles({String? muscleGroupId}) async {
    final query = _db.select(_db.subMusclesTable)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    if (muscleGroupId != null) {
      query.where((t) => t.muscleGroupId.equals(muscleGroupId));
    }
    final rows = await query.get();
    return rows.map(_mapSub).toList(growable: false);
  }

  @override
  Stream<List<Exercise>> watchExercises() {
    return _db.watchTables<List<Exercise>>(
      {_db.exercisesTable, _db.exerciseMuscleWeightsTable},
      _loadAllExercises,
    );
  }

  @override
  Future<List<Exercise>> searchExercises(
    String query, {
    String? muscleGroupId,
    String? subMuscleId,
    EquipmentType? equipment,
  }) async {
    final all = await _loadAllExercises();
    final normalizedQuery = query.trim().toLowerCase();
    final groupSubIds = muscleGroupId == null
        ? null
        : (AnatomyIds.groupToSubMuscles[muscleGroupId] ?? const []).toSet();

    return all.where((exercise) {
      if (equipment != null && exercise.equipment != equipment) {
        return false;
      }
      if (subMuscleId != null &&
          !exercise.muscleWeights.any((w) => w.subMuscleId == subMuscleId)) {
        return false;
      }
      if (groupSubIds != null &&
          !exercise.muscleWeights
              .any((w) => groupSubIds.contains(w.subMuscleId))) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final nameMatch = exercise.name.toLowerCase().contains(normalizedQuery);
        final cueMatch =
            exercise.instructions.toLowerCase().contains(normalizedQuery);
        if (!nameMatch && !cueMatch) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Future<List<Exercise>> getExercisesForSubMuscle(
    String subMuscleId, {
    bool primaryOnly = false,
  }) async {
    final all = await _loadAllExercises();
    final matched = <({Exercise exercise, double score})>[];

    for (final exercise in all) {
      for (final weight in exercise.muscleWeights) {
        if (weight.subMuscleId != subMuscleId) continue;
        if (primaryOnly && weight.role != MuscleRole.primary) continue;
        final score =
            weight.weightFactor + (weight.role == MuscleRole.primary ? 1.0 : 0.0);
        matched.add((exercise: exercise, score: score));
        break;
      }
    }

    matched.sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      if (scoreCmp != 0) return scoreCmp;
      return a.exercise.name.compareTo(b.exercise.name);
    });
    return matched.map((m) => m.exercise).toList(growable: false);
  }

  @override
  Future<void> upsertCustomExercise(Exercise exercise) async {
    await _db.transaction(() async {
      await _db.into(_db.exercisesTable).insertOnConflictUpdate(
            ExercisesTableCompanion.insert(
              id: exercise.id,
              name: exercise.name,
              movementPattern: exercise.movementPattern.name,
              equipment: exercise.equipment.name,
              instructions: Value(exercise.instructions),
              isUnilateral: Value(exercise.isUnilateral),
              isBodyweight: Value(exercise.isBodyweight),
              isCustom: const Value(true),
            ),
          );

      await (_db.delete(_db.exerciseMuscleWeightsTable)
            ..where((t) => t.exerciseId.equals(exercise.id)))
          .go();

      if (exercise.muscleWeights.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.exerciseMuscleWeightsTable,
            [
              for (final w in exercise.muscleWeights)
                ExerciseMuscleWeightsTableCompanion.insert(
                  exerciseId: exercise.id,
                  subMuscleId: w.subMuscleId,
                  weightFactor: w.weightFactor,
                  role: w.role.name,
                ),
            ],
            mode: InsertMode.insertOrReplace,
          );
        });
      }
    });
  }

  Future<List<Exercise>> _loadAllExercises() async {
    final exerciseRows = await (_db.select(_db.exercisesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final weightRows = await _db.select(_db.exerciseMuscleWeightsTable).get();

    final weightsByExercise = <String, List<ExerciseMuscleWeight>>{};
    for (final row in weightRows) {
      weightsByExercise.putIfAbsent(row.exerciseId, () => []).add(
            ExerciseMuscleWeight(
              subMuscleId: row.subMuscleId,
              weightFactor: row.weightFactor,
              role: _parseEnum(
                MuscleRole.values,
                row.role,
                MuscleRole.secondary,
              ),
            ),
          );
    }

    return [
      for (final row in exerciseRows)
        Exercise(
          id: row.id,
          name: row.name,
          movementPattern: _parseEnum(
            MovementPattern.values,
            row.movementPattern,
            MovementPattern.isolation,
          ),
          equipment: _parseEnum(
            EquipmentType.values,
            row.equipment,
            EquipmentType.other,
          ),
          muscleWeights: List<ExerciseMuscleWeight>.unmodifiable(
            _sortWeights(weightsByExercise[row.id] ?? const []),
          ),
          instructions: row.instructions,
          isUnilateral: row.isUnilateral,
          isBodyweight: row.isBodyweight,
          isCustom: row.isCustom,
        ),
    ];
  }

  static List<ExerciseMuscleWeight> _sortWeights(
    List<ExerciseMuscleWeight> list,
  ) {
    final copy = List<ExerciseMuscleWeight>.from(list);
    copy.sort((a, b) {
      if (a.role != b.role) {
        return a.role == MuscleRole.primary ? -1 : 1;
      }
      final weightCmp = b.weightFactor.compareTo(a.weightFactor);
      if (weightCmp != 0) return weightCmp;
      return a.subMuscleId.compareTo(b.subMuscleId);
    });
    return copy;
  }

  static SubMuscle _mapSub(SubMuscleRow row) => SubMuscle(
        id: row.id,
        muscleGroupId: row.muscleGroupId,
        name: row.name,
        functionCue: row.functionCue,
        defaultWeeklyMinSets: row.defaultWeeklyMinSets,
        defaultWeeklyMaxSets: row.defaultWeeklyMaxSets,
        recoveryHoursBase: row.recoveryHoursBase,
        isFrontSide: row.isFrontSide,
        isBackSide: row.isBackSide,
        sortOrder: row.sortOrder,
      );

  static T _parseEnum<T extends Enum>(
    List<T> values,
    String raw,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }
}
