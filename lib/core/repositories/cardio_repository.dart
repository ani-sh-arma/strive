import '../domain/entities/cardio_entities.dart';

/// Persistence-agnostic contract for cardio sessions and daily activity/step summaries.
abstract class CardioRepository {
  Stream<List<CardioSession>> watchCardioSessions();

  Future<List<CardioSession>> getCardioSessionsInRange(
    DateTime start,
    DateTime end,
  );

  Future<void> upsertCardioSession(CardioSession session);

  Future<void> deleteCardioSession(String id);

  Stream<List<DailyActivitySummary>> watchDailyActivities();

  Future<void> upsertDailyActivity(DailyActivitySummary summary);

  Future<List<DailyActivitySummary>> getStepsInRange(
    DateTime start,
    DateTime end,
  );
}
