import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../app/app_brand.dart';
import '../../domain/entities/analytics_entities.dart';
import '../../domain/entities/anatomy_entities.dart';
import '../../domain/entities/preferences_entities.dart';
import '../../domain/entities/workout_entities.dart';
import '../../repositories/backup_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../database/app_database.dart';

/// Versioned JSON backup/restore implementation of [BackupRepository].
class JsonBackupRepository implements BackupRepository {
  JsonBackupRepository({
    required this._db,
    required this._preferencesRepository,
  });

  static const int currentBackupVersion = 2;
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
    });

    // 5. Restore user preferences after database transaction succeeds.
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
