import '../domain/entities/workout_entities.dart';

/// Persistence-agnostic contract for workout sessions, sets, and routines.
abstract interface class WorkoutRepository {
  Stream<List<WorkoutSession>> watchSessions();

  Future<List<WorkoutSession>> getSessionsInRange(
    DateTime start,
    DateTime end,
  );

  Future<WorkoutSession?> getSessionById(String sessionId);

  Future<WorkoutSession> startSession({
    required String name,
    String? routineId,
    DateTime? startedAt,
    String? notes,
  });

  Future<WorkoutSession> finishSession(
    String sessionId, {
    DateTime? endedAt,
    String? notes,
  });

  Future<void> deleteSession(String sessionId);

  Future<void> upsertSet(LoggedSet set);

  Future<void> deleteSet(String setId);

  Stream<List<WorkoutRoutine>> watchRoutines();

  Future<void> saveRoutine(WorkoutRoutine routine);

  Future<void> deleteRoutine(String routineId);

  Future<List<LoggedSet>> getLastLoggedSetsForExercise(String exerciseId);

  /// Returns completed logged sets for [exerciseId] ordered newest first.
  Future<List<LoggedSet>> getCompletedSetsForExercise(
    String exerciseId, {
    int limit = 200,
  });
}
