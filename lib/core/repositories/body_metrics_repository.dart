import '../domain/entities/body_metrics_entities.dart';

/// Persistence-agnostic contract for body weight logs, circumferences, and progress photo metadata.
abstract class BodyMetricsRepository {
  Stream<List<BodyWeightLog>> watchWeightLogs();

  Future<void> upsertWeightLog(BodyWeightLog log);

  Future<void> deleteWeightLog(String id);

  Stream<List<BodyMeasurementLog>> watchMeasurements();

  Future<void> upsertMeasurement(BodyMeasurementLog log);

  Future<void> deleteMeasurement(String id);

  Stream<List<ProgressPhotoMeta>> watchPhotos();

  Future<void> savePhotoMeta(ProgressPhotoMeta meta);

  Future<void> deletePhotoMeta(String id);
}
