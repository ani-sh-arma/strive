import 'package:drift/drift.dart';

import '../../domain/entities/cardio_entities.dart';
import '../../repositories/cardio_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [CardioRepository].
class DriftCardioRepository implements CardioRepository {
  DriftCardioRepository(this._db);

  final AppDatabase _db;

  static DateTime _utcMidnight(DateTime day) {
    final u = day.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  static String _utcDayKey(DateTime day) {
    final u = day.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Stream<List<CardioSession>> watchCardioSessions() {
    return (_db.select(_db.cardioSessionsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.startedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapSession).toList(growable: false));
  }

  @override
  Future<List<CardioSession>> getCardioSessionsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final startMs = start.toUtc().millisecondsSinceEpoch;
    final endMs = end.toUtc().millisecondsSinceEpoch;

    final rows = await (_db.select(_db.cardioSessionsTable)
          ..where(
            (t) =>
                t.startedAtMs.isBiggerOrEqualValue(startMs) &
                t.startedAtMs.isSmallerOrEqualValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAtMs)]))
        .get();
    return rows.map(_mapSession).toList(growable: false);
  }

  @override
  Future<void> upsertCardioSession(CardioSession session) async {
    await _db.into(_db.cardioSessionsTable).insertOnConflictUpdate(
          CardioSessionsTableCompanion.insert(
            id: session.id,
            startedAtMs: session.startedAt.toUtc().millisecondsSinceEpoch,
            durationSeconds: session.durationSeconds,
            modality: session.modality.name,
            zone: session.zone.name,
            distanceKm: Value(session.distanceKm),
            caloriesKcal: Value(session.caloriesKcal),
            avgHeartRateBpm: Value(session.avgHeartRateBpm),
            notes: Value(session.notes),
          ),
        );
  }

  @override
  Future<void> deleteCardioSession(String id) async {
    await (_db.delete(_db.cardioSessionsTable)..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Stream<List<DailyActivitySummary>> watchDailyActivities() {
    return (_db.select(_db.dailyActivitiesTable)
          ..orderBy([(t) => OrderingTerm.desc(t.dateMs)]))
        .watch()
        .map((rows) => rows.map(_mapActivity).toList(growable: false));
  }

  @override
  Future<void> upsertDailyActivity(DailyActivitySummary summary) async {
    final normalizedDate = _utcMidnight(summary.date);
    final normalizedKey =
        summary.dayKey.trim().isEmpty ? _utcDayKey(normalizedDate) : summary.dayKey;

    await _db.into(_db.dailyActivitiesTable).insertOnConflictUpdate(
          DailyActivitiesTableCompanion.insert(
            dayKey: normalizedKey,
            dateMs: normalizedDate.millisecondsSinceEpoch,
            steps: Value(summary.steps < 0 ? 0 : summary.steps),
            activeCaloriesKcal: Value(
              summary.activeCaloriesKcal < 0 ? 0.0 : summary.activeCaloriesKcal,
            ),
            stepGoal: Value(summary.stepGoal),
            source: Value(summary.source),
          ),
        );
  }

  @override
  Future<List<DailyActivitySummary>> getStepsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final startMs = _utcMidnight(start).millisecondsSinceEpoch;
    final endMs = _utcMidnight(end).millisecondsSinceEpoch;

    final rows = await (_db.select(_db.dailyActivitiesTable)
          ..where(
            (t) =>
                t.dateMs.isBiggerOrEqualValue(startMs) &
                t.dateMs.isSmallerOrEqualValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.dateMs)]))
        .get();
    return rows.map(_mapActivity).toList(growable: false);
  }

  static CardioSession _mapSession(CardioSessionRow row) {
    return CardioSession(
      id: row.id,
      startedAt:
          DateTime.fromMillisecondsSinceEpoch(row.startedAtMs, isUtc: true),
      durationSeconds: row.durationSeconds,
      modality: _parseModality(row.modality),
      zone: _parseZone(row.zone),
      distanceKm: row.distanceKm,
      caloriesKcal: row.caloriesKcal,
      avgHeartRateBpm: row.avgHeartRateBpm,
      notes: row.notes,
    );
  }

  static DailyActivitySummary _mapActivity(DailyActivityRow row) {
    return DailyActivitySummary(
      dayKey: row.dayKey,
      date: DateTime.fromMillisecondsSinceEpoch(row.dateMs, isUtc: true),
      steps: row.steps,
      activeCaloriesKcal: row.activeCaloriesKcal,
      stepGoal: row.stepGoal,
      source: row.source,
    );
  }

  static CardioModality _parseModality(String raw) {
    for (final value in CardioModality.values) {
      if (value.name == raw) return value;
    }
    return CardioModality.other;
  }

  static CardioZone _parseZone(String raw) {
    for (final value in CardioZone.values) {
      if (value.name == raw) return value;
    }
    return CardioZone.zone2Aerobic;
  }
}
