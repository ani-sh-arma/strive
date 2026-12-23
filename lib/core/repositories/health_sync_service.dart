import '../domain/entities/health_sync_entities.dart';
import '../domain/entities/workout_entities.dart';

/// Persistence-agnostic contract for platform health sync (Apple Health,
/// Health Connect, or offline manual readiness snapshots).
abstract class HealthSyncService {
  HealthPlatform get platform;

  Future<bool> isAvailable();

  Future<HealthSyncStatus> getStatus();

  Stream<HealthSyncStatus> watchSyncStatus();

  Future<bool> requestPermissions();

  Future<HealthReadinessSnapshot?> pullLatestMetrics({DateTime? date});

  Future<void> saveManualSnapshot(HealthReadinessSnapshot snapshot);

  Stream<List<HealthReadinessSnapshot>> watchSnapshots();

  Future<bool> pushWorkoutSession(WorkoutSession session);
}
