import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/workout_entities.dart';
import '../../repositories/workout_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [WorkoutRepository].
class DriftWorkoutRepository implements WorkoutRepository {
  DriftWorkoutRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Stream<List<WorkoutSession>> watchSessions() {
    return _db.watchTables<List<WorkoutSession>>(
      {_db.workoutSessionsTable, _db.loggedSetsTable},
      _loadAllSessions,
    );
  }

  @override
  Future<List<WorkoutSession>> getSessionsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final startMs = start.millisecondsSinceEpoch;
    final endMs = end.millisecondsSinceEpoch;

    final sessionRows = await (_db.select(_db.workoutSessionsTable)
          ..where(
            (t) =>
                t.startedAtMs.isBiggerOrEqualValue(startMs) &
                t.startedAtMs.isSmallerOrEqualValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAtMs)]))
        .get();

    return _attachSets(sessionRows);
  }

  @override
  Future<WorkoutSession?> getSessionById(String sessionId) async {
    final row = await (_db.select(_db.workoutSessionsTable)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull();
    if (row == null) return null;

    final setRows = await (_db.select(_db.loggedSetsTable)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();

    return _mapSession(row, setRows.map(_mapSet).toList(growable: false));
  }

  @override
  Future<WorkoutSession> startSession({
    required String name,
    String? routineId,
    DateTime? startedAt,
    String? notes,
  }) async {
    final id = _uuid.v4();
    final effectiveStart = startedAt ?? DateTime.now();

    await _db.into(_db.workoutSessionsTable).insert(
          WorkoutSessionsTableCompanion.insert(
            id: id,
            name: name,
            startedAtMs: effectiveStart.millisecondsSinceEpoch,
            routineId: Value(routineId),
            notes: Value(notes),
          ),
        );

    return WorkoutSession(
      id: id,
      name: name,
      startedAt: effectiveStart,
      routineId: routineId,
      notes: notes,
      sets: const [],
    );
  }

  @override
  Future<WorkoutSession> finishSession(
    String sessionId, {
    DateTime? endedAt,
    String? notes,
  }) async {
    final existing = await (_db.select(_db.workoutSessionsTable)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull();
    if (existing == null) {
      throw StateError('Workout session not found: $sessionId');
    }

    final effectiveEnd = endedAt ?? DateTime.now();
    await (_db.update(_db.workoutSessionsTable)
          ..where((t) => t.id.equals(sessionId)))
        .write(
      WorkoutSessionsTableCompanion(
        endedAtMs: Value(effectiveEnd.millisecondsSinceEpoch),
        notes: Value(notes ?? existing.notes),
      ),
    );

    final updated = await getSessionById(sessionId);
    return updated!;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await (_db.delete(_db.workoutSessionsTable)
          ..where((t) => t.id.equals(sessionId)))
        .go();
  }

  @override
  Future<void> upsertSet(LoggedSet set) async {
    await _db.into(_db.loggedSetsTable).insertOnConflictUpdate(
          LoggedSetsTableCompanion.insert(
            id: set.id,
            sessionId: set.sessionId,
            exerciseId: set.exerciseId,
            orderIndex: set.orderIndex,
            setType: set.setType.name,
            weightKg: set.weightKg,
            reps: set.reps,
            rpe: Value(set.rpe),
            isPerArm: Value(set.isPerArm),
            isCompleted: Value(set.isCompleted),
            completedAtMs: Value(set.completedAt?.millisecondsSinceEpoch),
            notes: Value(set.notes),
            supersetGroupId: Value(set.supersetGroupId),
          ),
        );
  }

  @override
  Future<void> deleteSet(String setId) async {
    await (_db.delete(_db.loggedSetsTable)..where((t) => t.id.equals(setId)))
        .go();
  }

  @override
  Stream<List<WorkoutRoutine>> watchRoutines() {
    return _db.watchTables<List<WorkoutRoutine>>(
      {_db.workoutRoutinesTable, _db.routineExercisesTable},
      _loadAllRoutines,
    );
  }

  @override
  Future<void> saveRoutine(WorkoutRoutine routine) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final createdAtMs = routine.createdAt?.millisecondsSinceEpoch ?? nowMs;
    final updatedAtMs = routine.updatedAt?.millisecondsSinceEpoch ?? nowMs;

    await _db.transaction(() async {
      await _db.into(_db.workoutRoutinesTable).insertOnConflictUpdate(
            WorkoutRoutinesTableCompanion.insert(
              id: routine.id,
              name: routine.name,
              description: Value(routine.description),
              colorHex: Value(routine.colorHex),
              createdAtMs: Value(createdAtMs),
              updatedAtMs: Value(updatedAtMs),
            ),
          );

      await (_db.delete(_db.routineExercisesTable)
            ..where((t) => t.routineId.equals(routine.id)))
          .go();

      if (routine.exercises.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.routineExercisesTable,
            [
              for (final slot in routine.exercises)
                RoutineExercisesTableCompanion.insert(
                  routineId: routine.id,
                  exerciseId: slot.exerciseId,
                  orderIndex: slot.orderIndex,
                  targetSets: Value(slot.targetSets),
                  targetRepsMin: Value(slot.targetRepsMin),
                  targetRepsMax: Value(slot.targetRepsMax),
                  restSeconds: Value(slot.restSeconds),
                  targetRpe: Value(slot.targetRpe),
                  notes: Value(slot.notes),
                  supersetGroupId: Value(slot.supersetGroupId),
                ),
            ],
            mode: InsertMode.insertOrReplace,
          );
        });
      }
    });
  }

  @override
  Future<void> deleteRoutine(String routineId) async {
    await (_db.delete(_db.workoutRoutinesTable)
          ..where((t) => t.id.equals(routineId)))
        .go();
  }

  @override
  Future<List<LoggedSet>> getLastLoggedSetsForExercise(String exerciseId) async {
    // Query completed sessions ordered most recent first.
    final completedSessions = await (_db.select(_db.workoutSessionsTable)
          ..where((t) => t.endedAtMs.isNotNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.endedAtMs),
            (t) => OrderingTerm.desc(t.startedAtMs),
          ]))
        .get();

    for (final session in completedSessions) {
      final sets = await (_db.select(_db.loggedSetsTable)
            ..where(
              (t) =>
                  t.sessionId.equals(session.id) &
                  t.exerciseId.equals(exerciseId),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();

      if (sets.isNotEmpty) {
        return sets.map(_mapSet).toList(growable: false);
      }
    }

    return const [];
  }

  @override
  Future<List<LoggedSet>> getCompletedSetsForExercise(
    String exerciseId, {
    int limit = 200,
  }) async {
    final rows = await (_db.select(_db.loggedSetsTable)
          ..where(
            (t) =>
                t.exerciseId.equals(exerciseId) & t.isCompleted.equals(true),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.completedAtMs),
            (t) => OrderingTerm.desc(t.orderIndex),
          ])
          ..limit(limit))
        .get();
    return rows.map(_mapSet).toList(growable: false);
  }

  Future<List<WorkoutSession>> _loadAllSessions() async {
    final sessionRows = await (_db.select(_db.workoutSessionsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.startedAtMs)]))
        .get();
    return _attachSets(sessionRows);
  }

  Future<List<WorkoutSession>> _attachSets(
    List<WorkoutSessionRow> sessionRows,
  ) async {
    if (sessionRows.isEmpty) return const [];

    final sessionIds = sessionRows.map((s) => s.id).toList(growable: false);
    final setRows = await (_db.select(_db.loggedSetsTable)
          ..where((t) => t.sessionId.isIn(sessionIds))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();

    final setsBySession = <String, List<LoggedSet>>{};
    for (final row in setRows) {
      setsBySession.putIfAbsent(row.sessionId, () => []).add(_mapSet(row));
    }

    return [
      for (final row in sessionRows)
        _mapSession(
          row,
          List<LoggedSet>.unmodifiable(setsBySession[row.id] ?? const []),
        ),
    ];
  }

  Future<List<WorkoutRoutine>> _loadAllRoutines() async {
    final routineRows = await (_db.select(_db.workoutRoutinesTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.updatedAtMs),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();

    if (routineRows.isEmpty) return const [];

    final routineIds = routineRows.map((r) => r.id).toList(growable: false);
    final slotRows = await (_db.select(_db.routineExercisesTable)
          ..where((t) => t.routineId.isIn(routineIds))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();

    final slotsByRoutine = <String, List<RoutineExercise>>{};
    for (final row in slotRows) {
      slotsByRoutine.putIfAbsent(row.routineId, () => []).add(
            RoutineExercise(
              exerciseId: row.exerciseId,
              orderIndex: row.orderIndex,
              targetSets: row.targetSets,
              targetRepsMin: row.targetRepsMin,
              targetRepsMax: row.targetRepsMax,
              restSeconds: row.restSeconds,
              targetRpe: row.targetRpe,
              notes: row.notes,
              supersetGroupId: row.supersetGroupId,
            ),
          );
    }

    return [
      for (final row in routineRows)
        WorkoutRoutine(
          id: row.id,
          name: row.name,
          description: row.description,
          colorHex: row.colorHex,
          exercises: List<RoutineExercise>.unmodifiable(
            slotsByRoutine[row.id] ?? const [],
          ),
          createdAt: row.createdAtMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(row.createdAtMs!),
          updatedAt: row.updatedAtMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(row.updatedAtMs!),
        ),
    ];
  }

  static WorkoutSession _mapSession(
    WorkoutSessionRow row,
    List<LoggedSet> sets,
  ) {
    return WorkoutSession(
      id: row.id,
      name: row.name,
      startedAt: DateTime.fromMillisecondsSinceEpoch(row.startedAtMs),
      endedAt: row.endedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.endedAtMs!),
      routineId: row.routineId,
      notes: row.notes,
      sets: sets,
    );
  }

  static LoggedSet _mapSet(LoggedSetRow row) {
    return LoggedSet(
      id: row.id,
      sessionId: row.sessionId,
      exerciseId: row.exerciseId,
      orderIndex: row.orderIndex,
      setType: _parseSetType(row.setType),
      weightKg: row.weightKg,
      reps: row.reps,
      rpe: row.rpe,
      isPerArm: row.isPerArm,
      isCompleted: row.isCompleted,
      completedAt: row.completedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.completedAtMs!),
      notes: row.notes,
      supersetGroupId: row.supersetGroupId,
    );
  }

  static SetType _parseSetType(String raw) {
    for (final value in SetType.values) {
      if (value.name == raw) return value;
    }
    return SetType.working;
  }
}
