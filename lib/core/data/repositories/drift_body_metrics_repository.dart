import 'package:drift/drift.dart';

import '../../domain/entities/body_metrics_entities.dart';
import '../../repositories/body_metrics_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [BodyMetricsRepository].
class DriftBodyMetricsRepository implements BodyMetricsRepository {
  DriftBodyMetricsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<BodyWeightLog>> watchWeightLogs() {
    return (_db.select(_db.bodyWeightLogsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapWeightLog).toList(growable: false));
  }

  @override
  Future<void> upsertWeightLog(BodyWeightLog log) async {
    await _db.into(_db.bodyWeightLogsTable).insertOnConflictUpdate(
          BodyWeightLogsTableCompanion.insert(
            id: log.id,
            loggedAtMs: log.loggedAt.toUtc().millisecondsSinceEpoch,
            weightKg: log.weightKg,
            bodyFatPercent: Value(log.bodyFatPercent),
            notes: Value(log.notes),
          ),
        );
  }

  @override
  Future<void> deleteWeightLog(String id) async {
    await (_db.delete(_db.bodyWeightLogsTable)..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Stream<List<BodyMeasurementLog>> watchMeasurements() {
    return (_db.select(_db.bodyMeasurementLogsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapMeasurement).toList(growable: false));
  }

  @override
  Future<void> upsertMeasurement(BodyMeasurementLog log) async {
    await _db.into(_db.bodyMeasurementLogsTable).insertOnConflictUpdate(
          BodyMeasurementLogsTableCompanion.insert(
            id: log.id,
            loggedAtMs: log.loggedAt.toUtc().millisecondsSinceEpoch,
            waistCm: Value(log.waistCm),
            chestCm: Value(log.chestCm),
            shouldersCm: Value(log.shouldersCm),
            leftArmCm: Value(log.leftArmCm),
            rightArmCm: Value(log.rightArmCm),
            leftThighCm: Value(log.leftThighCm),
            rightThighCm: Value(log.rightThighCm),
            hipsCm: Value(log.hipsCm),
            neckCm: Value(log.neckCm),
            calvesCm: Value(log.calvesCm),
            notes: Value(log.notes),
          ),
        );
  }

  @override
  Future<void> deleteMeasurement(String id) async {
    await (_db.delete(_db.bodyMeasurementLogsTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Stream<List<ProgressPhotoMeta>> watchPhotos() {
    return (_db.select(_db.progressPhotosTable)
          ..orderBy([(t) => OrderingTerm.desc(t.capturedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapPhoto).toList(growable: false));
  }

  @override
  Future<void> savePhotoMeta(ProgressPhotoMeta meta) async {
    await _db.into(_db.progressPhotosTable).insertOnConflictUpdate(
          ProgressPhotosTableCompanion.insert(
            id: meta.id,
            capturedAtMs: meta.capturedAt.toUtc().millisecondsSinceEpoch,
            pose: meta.pose.name,
            localPath: meta.localPath,
            weightKgSnapshot: Value(meta.weightKgSnapshot),
            notes: Value(meta.notes),
          ),
        );
  }

  @override
  Future<void> deletePhotoMeta(String id) async {
    await (_db.delete(_db.progressPhotosTable)..where((t) => t.id.equals(id)))
        .go();
  }

  static BodyWeightLog _mapWeightLog(BodyWeightLogRow row) {
    return BodyWeightLog(
      id: row.id,
      loggedAt: DateTime.fromMillisecondsSinceEpoch(row.loggedAtMs, isUtc: true),
      weightKg: row.weightKg,
      bodyFatPercent: row.bodyFatPercent,
      notes: row.notes,
    );
  }

  static BodyMeasurementLog _mapMeasurement(BodyMeasurementLogRow row) {
    return BodyMeasurementLog(
      id: row.id,
      loggedAt: DateTime.fromMillisecondsSinceEpoch(row.loggedAtMs, isUtc: true),
      waistCm: row.waistCm,
      chestCm: row.chestCm,
      shouldersCm: row.shouldersCm,
      leftArmCm: row.leftArmCm,
      rightArmCm: row.rightArmCm,
      leftThighCm: row.leftThighCm,
      rightThighCm: row.rightThighCm,
      hipsCm: row.hipsCm,
      neckCm: row.neckCm,
      calvesCm: row.calvesCm,
      notes: row.notes,
    );
  }

  static ProgressPhotoMeta _mapPhoto(ProgressPhotoRow row) {
    return ProgressPhotoMeta(
      id: row.id,
      capturedAt:
          DateTime.fromMillisecondsSinceEpoch(row.capturedAtMs, isUtc: true),
      pose: _parsePose(row.pose),
      localPath: row.localPath,
      weightKgSnapshot: row.weightKgSnapshot,
      notes: row.notes,
    );
  }

  static PhotoPose _parsePose(String raw) {
    for (final value in PhotoPose.values) {
      if (value.name == raw) return value;
    }
    return PhotoPose.front;
  }
}
