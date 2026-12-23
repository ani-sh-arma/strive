import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../app/app_brand.dart';
import '../../domain/entities/analytics_entities.dart';
import '../../domain/entities/anatomy_entities.dart';
import '../../domain/entities/body_metrics_entities.dart';
import '../../domain/entities/cardio_entities.dart';
import '../../domain/entities/health_sync_entities.dart';
import '../../domain/entities/mobility_entities.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../../domain/entities/preferences_entities.dart';
import '../../domain/entities/workout_entities.dart';
import '../../repositories/backup_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../database/app_database.dart';
import 'drift_nutrition_repository.dart';

/// Versioned JSON backup/restore implementation of [BackupRepository].
class JsonBackupRepository implements BackupRepository {
  JsonBackupRepository({
    required this._db,
    required this._preferencesRepository,
  });

  static const int currentBackupVersion = 4;
  static const Set<String> _supportedAppIds = {'strive', 'myoforge'};

  final AppDatabase _db;
  final PreferencesRepository _preferencesRepository;

  @override
  Future<String> exportAllToJson() async {
    final preferences = await _preferencesRepository.getPreferences();

    final customExerciseRows = await (_db.select(_db.exercisesTable)
          ..where((t) => t.isCustom.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final customIds = customExerciseRows.map((e) => e.id).toList();
    final customWeightsRows = customIds.isEmpty
        ? const <ExerciseMuscleWeightRow>[]
        : await (_db.select(_db.exerciseMuscleWeightsTable)
              ..where((t) => t.exerciseId.isIn(customIds)))
            .get();

    final weightsByExercise = <String, List<ExerciseMuscleWeightRow>>{};
    for (final row in customWeightsRows) {
      weightsByExercise.putIfAbsent(row.exerciseId, () => []).add(row);
    }

    final routineRows = await (_db.select(_db.workoutRoutinesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final routineSlotRows = await (_db.select(_db.routineExercisesTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.routineId),
            (t) => OrderingTerm.asc(t.orderIndex),
          ]))
        .get();
    final slotsByRoutine = <String, List<RoutineExerciseRow>>{};
    for (final row in routineSlotRows) {
      slotsByRoutine.putIfAbsent(row.routineId, () => []).add(row);
    }

    final sessionRows = await (_db.select(_db.workoutSessionsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.startedAtMs)]))
        .get();
    final setRows = await (_db.select(_db.loggedSetsTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sessionId),
            (t) => OrderingTerm.asc(t.orderIndex),
          ]))
        .get();
    final setsBySession = <String, List<LoggedSetRow>>{};
    for (final row in setRows) {
      setsBySession.putIfAbsent(row.sessionId, () => []).add(row);
    }

    final xpRows = await (_db.select(_db.xpEventsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
        .get();

    // Phase 3 datasets.
    final macroTargetRow = await (_db.select(_db.macroTargetsTable)
          ..where((t) => t.id.equals(DriftNutritionRepository.defaultTargetsId)))
        .getSingleOrNull();
    final nutritionRows = await (_db.select(_db.nutritionEntriesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .get();
    final waterRows = await (_db.select(_db.dailyWaterLogsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.dayKey)]))
        .get();
    final weightRows = await (_db.select(_db.bodyWeightLogsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .get();
    final measurementRows = await (_db.select(_db.bodyMeasurementLogsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .get();
    final photoRows = await (_db.select(_db.progressPhotosTable)
          ..orderBy([(t) => OrderingTerm.asc(t.capturedAtMs)]))
        .get();
    final cardioRows = await (_db.select(_db.cardioSessionsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.startedAtMs)]))
        .get();
    final activityRows = await (_db.select(_db.dailyActivitiesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.dateMs)]))
        .get();
    final healthRows = await (_db.select(_db.healthSnapshotsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.dateMs)]))
        .get();

    // Phase 4 datasets.
    final jointCheckInRows = await (_db.select(_db.jointPainCheckInsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .get();
    final drillCompletionRows =
        await (_db.select(_db.mobilityDrillCompletionsTable)
              ..orderBy([(t) => OrderingTerm.asc(t.completedAtMs)]))
            .get();

    final payload = <String, dynamic>{
      'app': AppBrand.backupAppId,
      'backupVersion': currentBackupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': preferences.toJson(),
      'customExercises': [
        for (final ex in customExerciseRows)
          {
            'id': ex.id,
            'name': ex.name,
            'movementPattern': ex.movementPattern,
            'equipment': ex.equipment,
            'instructions': ex.instructions,
            'isUnilateral': ex.isUnilateral,
            'isBodyweight': ex.isBodyweight,
            'muscleWeights': [
              for (final w in weightsByExercise[ex.id] ?? const [])
                {
                  'subMuscleId': w.subMuscleId,
                  'weightFactor': w.weightFactor,
                  'role': w.role,
                },
            ],
          },
      ],
      'routines': [
        for (final routine in routineRows)
          {
            'id': routine.id,
            'name': routine.name,
            'description': routine.description,
            'colorHex': routine.colorHex,
            'createdAtMs': routine.createdAtMs,
            'updatedAtMs': routine.updatedAtMs,
            'exercises': [
              for (final slot in slotsByRoutine[routine.id] ?? const [])
                {
                  'exerciseId': slot.exerciseId,
                  'orderIndex': slot.orderIndex,
                  'targetSets': slot.targetSets,
                  'targetRepsMin': slot.targetRepsMin,
                  'targetRepsMax': slot.targetRepsMax,
                  'restSeconds': slot.restSeconds,
                  'targetRpe': slot.targetRpe,
                  'notes': slot.notes,
                  'supersetGroupId': slot.supersetGroupId,
                },
            ],
          },
      ],
      'sessions': [
        for (final session in sessionRows)
          {
            'id': session.id,
            'name': session.name,
            'startedAtMs': session.startedAtMs,
            'endedAtMs': session.endedAtMs,
            'routineId': session.routineId,
            'notes': session.notes,
            'sets': [
              for (final set in setsBySession[session.id] ?? const [])
                {
                  'id': set.id,
                  'exerciseId': set.exerciseId,
                  'orderIndex': set.orderIndex,
                  'setType': set.setType,
                  'weightKg': set.weightKg,
                  'reps': set.reps,
                  'rpe': set.rpe,
                  'isPerArm': set.isPerArm,
                  'isCompleted': set.isCompleted,
                  'completedAtMs': set.completedAtMs,
                  'notes': set.notes,
                  'supersetGroupId': set.supersetGroupId,
                },
            ],
          },
      ],
      'xpEvents': [
        for (final xp in xpRows)
          {
            'id': xp.id,
            'type': xp.type,
            'amount': xp.amount,
            'description': xp.description,
            'createdAtMs': xp.createdAtMs,
            'sessionId': xp.sessionId,
          },
      ],
      'macroTargets': macroTargetRow == null
          ? null
          : {
              'id': macroTargetRow.id,
              'caloriesKcal': macroTargetRow.caloriesKcal,
              'proteinG': macroTargetRow.proteinG,
              'carbsG': macroTargetRow.carbsG,
              'fatG': macroTargetRow.fatG,
              'waterMl': macroTargetRow.waterMl,
            },
      'nutritionEntries': [
        for (final entry in nutritionRows)
          {
            'id': entry.id,
            'loggedAtMs': entry.loggedAtMs,
            'mealType': entry.mealType,
            'name': entry.name,
            'caloriesKcal': entry.caloriesKcal,
            'proteinG': entry.proteinG,
            'carbsG': entry.carbsG,
            'fatG': entry.fatG,
            'fiberG': entry.fiberG,
            'notes': entry.notes,
          },
      ],
      'waterLogs': [
        for (final row in waterRows)
          {
            'dayKey': row.dayKey,
            'waterMl': row.waterMl,
          },
      ],
      'bodyWeightLogs': [
        for (final row in weightRows)
          {
            'id': row.id,
            'loggedAtMs': row.loggedAtMs,
            'weightKg': row.weightKg,
            'bodyFatPercent': row.bodyFatPercent,
            'notes': row.notes,
          },
      ],
      'bodyMeasurements': [
        for (final row in measurementRows)
          {
            'id': row.id,
            'loggedAtMs': row.loggedAtMs,
            'waistCm': row.waistCm,
            'chestCm': row.chestCm,
            'shouldersCm': row.shouldersCm,
            'leftArmCm': row.leftArmCm,
            'rightArmCm': row.rightArmCm,
            'leftThighCm': row.leftThighCm,
            'rightThighCm': row.rightThighCm,
            'hipsCm': row.hipsCm,
            'neckCm': row.neckCm,
            'calvesCm': row.calvesCm,
            'notes': row.notes,
          },
      ],
      'progressPhotos': [
        for (final row in photoRows)
          {
            'id': row.id,
            'capturedAtMs': row.capturedAtMs,
            'pose': row.pose,
            'localPath': row.localPath,
            'weightKgSnapshot': row.weightKgSnapshot,
            'notes': row.notes,
          },
      ],
      'cardioSessions': [
        for (final row in cardioRows)
          {
            'id': row.id,
            'startedAtMs': row.startedAtMs,
            'durationSeconds': row.durationSeconds,
            'modality': row.modality,
            'zone': row.zone,
            'distanceKm': row.distanceKm,
            'caloriesKcal': row.caloriesKcal,
            'avgHeartRateBpm': row.avgHeartRateBpm,
            'notes': row.notes,
          },
      ],
      'dailyActivities': [
        for (final row in activityRows)
          {
            'dayKey': row.dayKey,
            'dateMs': row.dateMs,
            'steps': row.steps,
            'activeCaloriesKcal': row.activeCaloriesKcal,
            'stepGoal': row.stepGoal,
            'source': row.source,
          },
      ],
      'healthSnapshots': [
        for (final row in healthRows)
          {
            'id': row.id,
            'dateMs': row.dateMs,
            'sleepTotalHours': row.sleepTotalHours,
            'sleepDeepHours': row.sleepDeepHours,
            'sleepRemHours': row.sleepRemHours,
            'sleepEfficiencyPercent': row.sleepEfficiencyPercent,
            'hrvRmssdMs': row.hrvRmssdMs,
            'hrvRecordedAtMs': row.hrvRecordedAtMs,
            'restingHeartRateBpm': row.restingHeartRateBpm,
            'steps': row.steps,
            'activeEnergyKcal': row.activeEnergyKcal,
            'source': row.source,
            'syncedAtMs': row.syncedAtMs,
          },
      ],
      'jointPainCheckIns': [
        for (final row in jointCheckInRows)
          {
            'id': row.id,
            'loggedAtMs': row.loggedAtMs,
            'joint': row.joint,
            'severity': row.severity,
            'notes': row.notes,
          },
      ],
      'mobilityDrillCompletions': [
        for (final row in drillCompletionRows)
          {
            'id': row.id,
            'drillId': row.drillId,
            'completedAtMs': row.completedAtMs,
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<void> importFromJson(String jsonPayload) async {
    final decoded = jsonDecode(jsonPayload);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup payload must be a JSON object.');
    }

    final appId = decoded['app'];
    if (appId is String && !_supportedAppIds.contains(appId)) {
      throw FormatException('Unsupported backup app id: $appId');
    }

    final version = (decoded['backupVersion'] as num?)?.toInt();
    if (version == null || version > currentBackupVersion || version < 1) {
      throw FormatException('Unsupported backup version: $version');
    }

    final customExercises = _asListOfMaps(decoded['customExercises']);
    final routines = _asListOfMaps(decoded['routines']);
    final sessions = _asListOfMaps(decoded['sessions']);
    final xpEvents = _asListOfMaps(decoded['xpEvents']);
    final rawPrefs = decoded['preferences'];

    // Phase 3 payloads default gracefully to empty/null for v1 and v2 imports.
    final rawMacroTargets = decoded['macroTargets'];
    final nutritionEntries = _asListOfMaps(decoded['nutritionEntries']);
    final waterLogs = _asListOfMaps(decoded['waterLogs']);
    final bodyWeightLogs = _asListOfMaps(decoded['bodyWeightLogs']);
    final bodyMeasurements = _asListOfMaps(decoded['bodyMeasurements']);
    final progressPhotos = _asListOfMaps(decoded['progressPhotos']);
    final cardioSessions = _asListOfMaps(decoded['cardioSessions']);
    final dailyActivities = _asListOfMaps(decoded['dailyActivities']);
    final healthSnapshots = _asListOfMaps(decoded['healthSnapshots']);

    // Phase 4 payloads default gracefully to empty for v1, v2, and v3 imports.
    final jointPainCheckIns = _asListOfMaps(decoded['jointPainCheckIns']);
    final mobilityDrillCompletions =
        _asListOfMaps(decoded['mobilityDrillCompletions']);

    await _db.transaction(() async {
      // Clear user-owned tables in FK-safe order while keeping built-in seeds.
      await _db.delete(_db.xpEventsTable).go();
      await _db.delete(_db.loggedSetsTable).go();
      await _db.delete(_db.workoutSessionsTable).go();
      await _db.delete(_db.routineExercisesTable).go();
      await _db.delete(_db.workoutRoutinesTable).go();
      await (_db.delete(_db.exercisesTable)
            ..where((t) => t.isCustom.equals(true)))
          .go();

      await _db.delete(_db.nutritionEntriesTable).go();
      await _db.delete(_db.dailyWaterLogsTable).go();
      await _db.delete(_db.macroTargetsTable).go();
      await _db.delete(_db.bodyWeightLogsTable).go();
      await _db.delete(_db.bodyMeasurementLogsTable).go();
      await _db.delete(_db.progressPhotosTable).go();
      await _db.delete(_db.cardioSessionsTable).go();
      await _db.delete(_db.dailyActivitiesTable).go();
      await _db.delete(_db.healthSnapshotsTable).go();

      await _db.delete(_db.jointPainCheckInsTable).go();
      await _db.delete(_db.mobilityDrillCompletionsTable).go();

      // Lookup canonical sub-muscles for FK-safe weight import.
      final validSubMuscleIds =
          (await _db.select(_db.subMusclesTable).get()).map((s) => s.id).toSet();

      // 1. Restore custom exercises.
      for (final ex in customExercises) {
        final id = ex['id'] as String?;
        final name = ex['name'] as String?;
        if (id == null || name == null) continue;

        await _db.into(_db.exercisesTable).insertOnConflictUpdate(
              ExercisesTableCompanion.insert(
                id: id,
                name: name,
                movementPattern: _validEnumName(
                  MovementPattern.values,
                  ex['movementPattern'],
                  MovementPattern.isolation.name,
                ),
                equipment: _validEnumName(
                  EquipmentType.values,
                  ex['equipment'],
                  EquipmentType.other.name,
                ),
                instructions: Value(ex['instructions'] as String? ?? ''),
                isUnilateral: Value(ex['isUnilateral'] as bool? ?? false),
                isBodyweight: Value(ex['isBodyweight'] as bool? ?? false),
                isCustom: const Value(true),
              ),
            );

        final weights = _asListOfMaps(ex['muscleWeights']);
        for (final w in weights) {
          final subId = w['subMuscleId'] as String?;
          final factor = (w['weightFactor'] as num?)?.toDouble();
          if (subId == null ||
              factor == null ||
              !validSubMuscleIds.contains(subId)) {
            continue;
          }
          await _db
              .into(_db.exerciseMuscleWeightsTable)
              .insertOnConflictUpdate(
                ExerciseMuscleWeightsTableCompanion.insert(
                  exerciseId: id,
                  subMuscleId: subId,
                  weightFactor: factor,
                  role: _validEnumName(
                    MuscleRole.values,
                    w['role'],
                    MuscleRole.secondary.name,
                  ),
                ),
              );
        }
      }

      // Refresh valid exercise IDs after custom exercise restore.
      final validExerciseIds =
          (await _db.select(_db.exercisesTable).get()).map((e) => e.id).toSet();

      // 2. Restore routines & slots.
      final validRoutineIds = <String>{};
      for (final routine in routines) {
        final id = routine['id'] as String?;
        final name = routine['name'] as String?;
        if (id == null || name == null) continue;

        await _db.into(_db.workoutRoutinesTable).insertOnConflictUpdate(
              WorkoutRoutinesTableCompanion.insert(
                id: id,
                name: name,
                description: Value(routine['description'] as String? ?? ''),
                colorHex: Value(routine['colorHex'] as String?),
                createdAtMs: Value((routine['createdAtMs'] as num?)?.toInt()),
                updatedAtMs: Value((routine['updatedAtMs'] as num?)?.toInt()),
              ),
            );
        validRoutineIds.add(id);

        final slots = _asListOfMaps(routine['exercises']);
        for (final slot in slots) {
          final exerciseId = slot['exerciseId'] as String?;
          final orderIndex = (slot['orderIndex'] as num?)?.toInt();
          if (exerciseId == null ||
              orderIndex == null ||
              !validExerciseIds.contains(exerciseId)) {
            continue;
          }
          await _db.into(_db.routineExercisesTable).insertOnConflictUpdate(
                RoutineExercisesTableCompanion.insert(
                  routineId: id,
                  exerciseId: exerciseId,
                  orderIndex: orderIndex,
                  targetSets: Value((slot['targetSets'] as num?)?.toInt() ?? 3),
                  targetRepsMin:
                      Value((slot['targetRepsMin'] as num?)?.toInt() ?? 8),
                  targetRepsMax:
                      Value((slot['targetRepsMax'] as num?)?.toInt() ?? 12),
                  restSeconds:
                      Value((slot['restSeconds'] as num?)?.toInt() ?? 90),
                  targetRpe: Value((slot['targetRpe'] as num?)?.toDouble()),
                  notes: Value(slot['notes'] as String?),
                  supersetGroupId: Value(slot['supersetGroupId'] as String?),
                ),
              );
        }
      }

      // 3. Restore workout sessions & logged sets.
      final validSessionIds = <String>{};
      for (final session in sessions) {
        final id = session['id'] as String?;
        final name = session['name'] as String?;
        final startedAtMs = (session['startedAtMs'] as num?)?.toInt();
        if (id == null || name == null || startedAtMs == null) continue;

        final rawRoutineId = session['routineId'] as String?;
        final safeRoutineId =
            rawRoutineId != null && validRoutineIds.contains(rawRoutineId)
                ? rawRoutineId
                : null;

        await _db.into(_db.workoutSessionsTable).insertOnConflictUpdate(
              WorkoutSessionsTableCompanion.insert(
                id: id,
                name: name,
                startedAtMs: startedAtMs,
                endedAtMs: Value((session['endedAtMs'] as num?)?.toInt()),
                routineId: Value(safeRoutineId),
                notes: Value(session['notes'] as String?),
              ),
            );
        validSessionIds.add(id);

        final sets = _asListOfMaps(session['sets']);
        for (final set in sets) {
          final setId = set['id'] as String?;
          final exerciseId = set['exerciseId'] as String?;
          final orderIndex = (set['orderIndex'] as num?)?.toInt();
          final weightKg = (set['weightKg'] as num?)?.toDouble();
          final reps = (set['reps'] as num?)?.toInt();
          if (setId == null ||
              exerciseId == null ||
              orderIndex == null ||
              weightKg == null ||
              reps == null ||
              !validExerciseIds.contains(exerciseId)) {
            continue;
          }

          await _db.into(_db.loggedSetsTable).insertOnConflictUpdate(
                LoggedSetsTableCompanion.insert(
                  id: setId,
                  sessionId: id,
                  exerciseId: exerciseId,
                  orderIndex: orderIndex,
                  setType: _validEnumName(
                    SetType.values,
                    set['setType'],
                    SetType.working.name,
                  ),
                  weightKg: weightKg,
                  reps: reps,
                  rpe: Value((set['rpe'] as num?)?.toDouble()),
                  isPerArm: Value(set['isPerArm'] as bool? ?? false),
                  isCompleted: Value(set['isCompleted'] as bool? ?? false),
                  completedAtMs: Value((set['completedAtMs'] as num?)?.toInt()),
                  notes: Value(set['notes'] as String?),
                  supersetGroupId: Value(set['supersetGroupId'] as String?),
                ),
              );
        }
      }

      // 4. Restore XP ledger events.
      for (final xp in xpEvents) {
        final id = xp['id'] as String?;
        final amount = (xp['amount'] as num?)?.toInt();
        final description = xp['description'] as String?;
        final createdAtMs = (xp['createdAtMs'] as num?)?.toInt();
        if (id == null ||
            amount == null ||
            description == null ||
            createdAtMs == null) {
          continue;
        }

        final rawSessionId = xp['sessionId'] as String?;
        final safeSessionId =
            rawSessionId != null && validSessionIds.contains(rawSessionId)
                ? rawSessionId
                : null;

        await _db.into(_db.xpEventsTable).insertOnConflictUpdate(
              XpEventsTableCompanion.insert(
                id: id,
                type: _validEnumName(
                  XpEventType.values,
                  xp['type'],
                  XpEventType.manual.name,
                ),
                amount: amount,
                description: description,
                createdAtMs: createdAtMs,
                sessionId: Value(safeSessionId),
              ),
            );
      }

      // 5. Restore Phase 3: Macro targets.
      if (rawMacroTargets is Map<String, dynamic>) {
        final calories = (rawMacroTargets['caloriesKcal'] as num?)?.toDouble();
        final protein = (rawMacroTargets['proteinG'] as num?)?.toDouble();
        final carbs = (rawMacroTargets['carbsG'] as num?)?.toDouble();
        final fat = (rawMacroTargets['fatG'] as num?)?.toDouble();
        final water = (rawMacroTargets['waterMl'] as num?)?.toInt();
        if (calories != null &&
            protein != null &&
            carbs != null &&
            fat != null &&
            water != null) {
          await _db.into(_db.macroTargetsTable).insertOnConflictUpdate(
                MacroTargetsTableCompanion.insert(
                  id: DriftNutritionRepository.defaultTargetsId,
                  caloriesKcal: calories,
                  proteinG: protein,
                  carbsG: carbs,
                  fatG: fat,
                  waterMl: water,
                ),
              );
        }
      }

      // 6. Restore Phase 3: Nutrition entries.
      for (final entry in nutritionEntries) {
        final id = entry['id'] as String?;
        final loggedAtMs = (entry['loggedAtMs'] as num?)?.toInt();
        final name = entry['name'] as String?;
        final caloriesKcal = (entry['caloriesKcal'] as num?)?.toDouble();
        final proteinG = (entry['proteinG'] as num?)?.toDouble();
        final carbsG = (entry['carbsG'] as num?)?.toDouble();
        final fatG = (entry['fatG'] as num?)?.toDouble();
        if (id == null ||
            loggedAtMs == null ||
            name == null ||
            caloriesKcal == null ||
            proteinG == null ||
            carbsG == null ||
            fatG == null) {
          continue;
        }
        await _db.into(_db.nutritionEntriesTable).insertOnConflictUpdate(
              NutritionEntriesTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                mealType: _validEnumName(
                  MealType.values,
                  entry['mealType'],
                  MealType.snack.name,
                ),
                name: name,
                caloriesKcal: caloriesKcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: Value((entry['fiberG'] as num?)?.toDouble()),
                notes: Value(entry['notes'] as String?),
              ),
            );
      }

      // 7. Restore Phase 3: Water logs.
      for (final row in waterLogs) {
        final dayKey = row['dayKey'] as String?;
        final waterMl = (row['waterMl'] as num?)?.toInt();
        if (dayKey == null || waterMl == null) continue;
        await _db.into(_db.dailyWaterLogsTable).insertOnConflictUpdate(
              DailyWaterLogsTableCompanion.insert(
                dayKey: dayKey,
                waterMl: Value(waterMl),
              ),
            );
      }

      // 8. Restore Phase 3: Body weight logs.
      for (final row in bodyWeightLogs) {
        final id = row['id'] as String?;
        final loggedAtMs = (row['loggedAtMs'] as num?)?.toInt();
        final weightKg = (row['weightKg'] as num?)?.toDouble();
        if (id == null || loggedAtMs == null || weightKg == null) continue;
        await _db.into(_db.bodyWeightLogsTable).insertOnConflictUpdate(
              BodyWeightLogsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                weightKg: weightKg,
                bodyFatPercent:
                    Value((row['bodyFatPercent'] as num?)?.toDouble()),
                notes: Value(row['notes'] as String?),
              ),
            );
      }

      // 9. Restore Phase 3: Body measurements.
      for (final row in bodyMeasurements) {
        final id = row['id'] as String?;
        final loggedAtMs = (row['loggedAtMs'] as num?)?.toInt();
        if (id == null || loggedAtMs == null) continue;
        await _db.into(_db.bodyMeasurementLogsTable).insertOnConflictUpdate(
              BodyMeasurementLogsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                waistCm: Value((row['waistCm'] as num?)?.toDouble()),
                chestCm: Value((row['chestCm'] as num?)?.toDouble()),
                shouldersCm: Value((row['shouldersCm'] as num?)?.toDouble()),
                leftArmCm: Value((row['leftArmCm'] as num?)?.toDouble()),
                rightArmCm: Value((row['rightArmCm'] as num?)?.toDouble()),
                leftThighCm: Value((row['leftThighCm'] as num?)?.toDouble()),
                rightThighCm: Value((row['rightThighCm'] as num?)?.toDouble()),
                hipsCm: Value((row['hipsCm'] as num?)?.toDouble()),
                neckCm: Value((row['neckCm'] as num?)?.toDouble()),
                calvesCm: Value((row['calvesCm'] as num?)?.toDouble()),
                notes: Value(row['notes'] as String?),
              ),
            );
      }

      // 10. Restore Phase 3: Progress photos metadata.
      for (final row in progressPhotos) {
        final id = row['id'] as String?;
        final capturedAtMs = (row['capturedAtMs'] as num?)?.toInt();
        final localPath = row['localPath'] as String?;
        if (id == null || capturedAtMs == null || localPath == null) continue;
        await _db.into(_db.progressPhotosTable).insertOnConflictUpdate(
              ProgressPhotosTableCompanion.insert(
                id: id,
                capturedAtMs: capturedAtMs,
                pose: _validEnumName(
                  PhotoPose.values,
                  row['pose'],
                  PhotoPose.front.name,
                ),
                localPath: localPath,
                weightKgSnapshot:
                    Value((row['weightKgSnapshot'] as num?)?.toDouble()),
                notes: Value(row['notes'] as String?),
              ),
            );
      }

      // 11. Restore Phase 3: Cardio sessions.
      for (final row in cardioSessions) {
        final id = row['id'] as String?;
        final startedAtMs = (row['startedAtMs'] as num?)?.toInt();
        final durationSeconds = (row['durationSeconds'] as num?)?.toInt();
        if (id == null || startedAtMs == null || durationSeconds == null) {
          continue;
        }
        await _db.into(_db.cardioSessionsTable).insertOnConflictUpdate(
              CardioSessionsTableCompanion.insert(
                id: id,
                startedAtMs: startedAtMs,
                durationSeconds: durationSeconds,
                modality: _validEnumName(
                  CardioModality.values,
                  row['modality'],
                  CardioModality.other.name,
                ),
                zone: _validEnumName(
                  CardioZone.values,
                  row['zone'],
                  CardioZone.zone2Aerobic.name,
                ),
                distanceKm: Value((row['distanceKm'] as num?)?.toDouble()),
                caloriesKcal: Value((row['caloriesKcal'] as num?)?.toDouble()),
                avgHeartRateBpm:
                    Value((row['avgHeartRateBpm'] as num?)?.toInt()),
                notes: Value(row['notes'] as String?),
              ),
            );
      }

      // 12. Restore Phase 3: Daily activities.
      for (final row in dailyActivities) {
        final dayKey = row['dayKey'] as String?;
        final dateMs = (row['dateMs'] as num?)?.toInt();
        if (dayKey == null || dateMs == null) continue;
        await _db.into(_db.dailyActivitiesTable).insertOnConflictUpdate(
              DailyActivitiesTableCompanion.insert(
                dayKey: dayKey,
                dateMs: dateMs,
                steps: Value((row['steps'] as num?)?.toInt() ?? 0),
                activeCaloriesKcal: Value(
                  (row['activeCaloriesKcal'] as num?)?.toDouble() ?? 0.0,
                ),
                stepGoal: Value((row['stepGoal'] as num?)?.toInt() ?? 10000),
                source: Value(row['source'] as String? ?? 'manual'),
              ),
            );
      }

      // 13. Restore Phase 3: Health snapshots.
      for (final row in healthSnapshots) {
        final id = row['id'] as String?;
        final dateMs = (row['dateMs'] as num?)?.toInt();
        final syncedAtMs = (row['syncedAtMs'] as num?)?.toInt();
        if (id == null || dateMs == null || syncedAtMs == null) continue;
        await _db.into(_db.healthSnapshotsTable).insertOnConflictUpdate(
              HealthSnapshotsTableCompanion.insert(
                id: id,
                dateMs: dateMs,
                sleepTotalHours:
                    Value((row['sleepTotalHours'] as num?)?.toDouble()),
                sleepDeepHours:
                    Value((row['sleepDeepHours'] as num?)?.toDouble()),
                sleepRemHours:
                    Value((row['sleepRemHours'] as num?)?.toDouble()),
                sleepEfficiencyPercent:
                    Value((row['sleepEfficiencyPercent'] as num?)?.toDouble()),
                hrvRmssdMs: Value((row['hrvRmssdMs'] as num?)?.toDouble()),
                hrvRecordedAtMs:
                    Value((row['hrvRecordedAtMs'] as num?)?.toInt()),
                restingHeartRateBpm:
                    Value((row['restingHeartRateBpm'] as num?)?.toInt()),
                steps: Value((row['steps'] as num?)?.toInt()),
                activeEnergyKcal:
                    Value((row['activeEnergyKcal'] as num?)?.toDouble()),
                source: _validEnumName(
                  HealthPlatform.values,
                  row['source'],
                  HealthPlatform.manualOnly.name,
                ),
                syncedAtMs: syncedAtMs,
              ),
            );
      }

      // 14. Restore Phase 4: Joint pain check-ins.
      for (final row in jointPainCheckIns) {
        final id = row['id'] as String?;
        final loggedAtMs = (row['loggedAtMs'] as num?)?.toInt();
        final severity = (row['severity'] as num?)?.toInt();
        if (id == null || loggedAtMs == null || severity == null) continue;
        await _db.into(_db.jointPainCheckInsTable).insertOnConflictUpdate(
              JointPainCheckInsTableCompanion.insert(
                id: id,
                loggedAtMs: loggedAtMs,
                joint: _validEnumName(
                  JointArea.values,
                  row['joint'],
                  JointArea.shoulder.name,
                ),
                severity: severity.clamp(1, 5),
                notes: Value(row['notes'] as String?),
              ),
            );
      }

      // 15. Restore Phase 4: Mobility drill completions.
      for (final row in mobilityDrillCompletions) {
        final id = row['id'] as String?;
        final drillId = row['drillId'] as String?;
        final completedAtMs = (row['completedAtMs'] as num?)?.toInt();
        if (id == null || drillId == null || completedAtMs == null) continue;
        await _db
            .into(_db.mobilityDrillCompletionsTable)
            .insertOnConflictUpdate(
              MobilityDrillCompletionsTableCompanion.insert(
                id: id,
                drillId: drillId,
                completedAtMs: completedAtMs,
              ),
            );
      }
    });

    // 16. Restore user preferences after database transaction succeeds.
    if (rawPrefs is Map<String, dynamic>) {
      await _preferencesRepository.updatePreferences(
        UserPreferences.fromJson(rawPrefs),
      );
    }
  }

  static List<Map<String, dynamic>> _asListOfMaps(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  static String _validEnumName<T extends Enum>(
    List<T> values,
    Object? raw,
    String fallback,
  ) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value.name;
      }
    }
    return fallback;
  }
}
