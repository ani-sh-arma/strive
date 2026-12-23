import 'package:drift/drift.dart';

import '../../domain/entities/mobility_entities.dart';
import '../../repositories/mobility_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [MobilityRepository].
class DriftMobilityRepository implements MobilityRepository {
  DriftMobilityRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<JointPainCheckIn>> watchJointCheckIns() {
    return _db.watchTables(
      {_db.jointPainCheckInsTable},
      () async {
        final rows = await (_db.select(_db.jointPainCheckInsTable)
              ..orderBy([(t) => OrderingTerm.desc(t.loggedAtMs)]))
            .get();
        return rows.map(_mapCheckIn).toList(growable: false);
      },
    );
  }

  @override
  Future<void> upsertJointCheckIn(JointPainCheckIn checkIn) async {
    await _db.into(_db.jointPainCheckInsTable).insertOnConflictUpdate(
          JointPainCheckInsTableCompanion.insert(
            id: checkIn.id,
            loggedAtMs: checkIn.loggedAt.toUtc().millisecondsSinceEpoch,
            joint: checkIn.joint.name,
            severity: checkIn.severity.clamp(1, 5),
            notes: Value(checkIn.notes),
          ),
        );
  }

  @override
  Future<void> deleteJointCheckIn(String id) async {
    await (_db.delete(_db.jointPainCheckInsTable)..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Stream<List<MobilityDrillCompletion>> watchDrillCompletions() {
    return _db.watchTables(
      {_db.mobilityDrillCompletionsTable},
      () async {
        final rows = await (_db.select(_db.mobilityDrillCompletionsTable)
              ..orderBy([(t) => OrderingTerm.desc(t.completedAtMs)]))
            .get();
        return rows.map(_mapCompletion).toList(growable: false);
      },
    );
  }

  @override
  Future<void> recordDrillCompletion(
    MobilityDrillCompletion completion,
  ) async {
    await _db.into(_db.mobilityDrillCompletionsTable).insertOnConflictUpdate(
          MobilityDrillCompletionsTableCompanion.insert(
            id: completion.id,
            drillId: completion.drillId,
            completedAtMs: completion.completedAt.toUtc().millisecondsSinceEpoch,
          ),
        );
  }

  @override
  Future<void> deleteDrillCompletion(String id) async {
    await (_db.delete(_db.mobilityDrillCompletionsTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  static JointPainCheckIn _mapCheckIn(JointPainCheckInRow row) {
    return JointPainCheckIn(
      id: row.id,
      loggedAt: DateTime.fromMillisecondsSinceEpoch(row.loggedAtMs, isUtc: true),
      joint: _parseJoint(row.joint),
      severity: row.severity.clamp(1, 5),
      notes: row.notes,
    );
  }

  static MobilityDrillCompletion _mapCompletion(
    MobilityDrillCompletionRow row,
  ) {
    return MobilityDrillCompletion(
      id: row.id,
      drillId: row.drillId,
      completedAt:
          DateTime.fromMillisecondsSinceEpoch(row.completedAtMs, isUtc: true),
    );
  }

  static JointArea _parseJoint(String raw) {
    for (final joint in JointArea.values) {
      if (joint.name == raw) return joint;
    }
    return JointArea.shoulder;
  }
}
