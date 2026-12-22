import 'package:drift/drift.dart';

import '../../domain/entities/analytics_entities.dart';
import '../../repositories/gamification_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [GamificationRepository].
class DriftGamificationRepository implements GamificationRepository {
  DriftGamificationRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<XpEvent>> watchXpEvents() {
    return _db
        .watchXpEventRows()
        .map((rows) => rows.map(_mapRow).toList(growable: false));
  }

  @override
  Future<List<XpEvent>> getXpEvents() async {
    final rows = await (_db.select(_db.xpEventsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)]))
        .get();
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<void> addXpEvent(XpEvent event) async {
    await _db.into(_db.xpEventsTable).insertOnConflictUpdate(
          XpEventsTableCompanion.insert(
            id: event.id,
            type: event.type.name,
            amount: event.amount,
            description: event.description,
            createdAtMs: event.createdAt.millisecondsSinceEpoch,
            sessionId: Value(event.sessionId),
          ),
        );
  }

  @override
  Stream<int> watchTotalXp() => _db.watchTotalXpAmount();

  static XpEvent _mapRow(XpEventRow row) {
    return XpEvent(
      id: row.id,
      type: _parseEventType(row.type),
      amount: row.amount,
      description: row.description,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAtMs),
      sessionId: row.sessionId,
    );
  }

  static XpEventType _parseEventType(String raw) {
    for (final value in XpEventType.values) {
      if (value.name == raw) return value;
    }
    return XpEventType.manual;
  }
}
