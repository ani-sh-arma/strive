import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/entities/body_metrics_entities.dart';
import '../../core/domain/entities/cardio_entities.dart';
import '../../core/domain/entities/health_sync_entities.dart';
import '../../core/domain/entities/nutrition_entities.dart';
import '../../core/repositories/body_metrics_repository.dart';
import '../../core/repositories/cardio_repository.dart';
import '../../core/repositories/health_sync_service.dart';
import '../../core/repositories/nutrition_repository.dart';

// -----------------------------------------------------------------------------
// Phase 3 Repository & Service Providers (overridden at root in main.dart)
// -----------------------------------------------------------------------------
final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  throw UnimplementedError(
    'nutritionRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final bodyMetricsRepositoryProvider = Provider<BodyMetricsRepository>((ref) {
  throw UnimplementedError(
    'bodyMetricsRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final cardioRepositoryProvider = Provider<CardioRepository>((ref) {
  throw UnimplementedError(
    'cardioRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final healthSyncServiceProvider = Provider<HealthSyncService>((ref) {
  throw UnimplementedError(
    'healthSyncServiceProvider must be overridden inside ProviderScope.',
  );
});

// -----------------------------------------------------------------------------
// Reactive Phase 3 Stream Providers
// -----------------------------------------------------------------------------
final macroTargetsProvider = StreamProvider<MacroTargets>((ref) {
  return ref.watch(nutritionRepositoryProvider).watchMacroTargets();
});

final allNutritionEntriesProvider = StreamProvider<List<NutritionEntry>>((ref) {
  return ref.watch(nutritionRepositoryProvider).watchAllEntries();
});

final bodyWeightLogsProvider = StreamProvider<List<BodyWeightLog>>((ref) {
  return ref.watch(bodyMetricsRepositoryProvider).watchWeightLogs();
});

final bodyMeasurementsProvider =
    StreamProvider<List<BodyMeasurementLog>>((ref) {
  return ref.watch(bodyMetricsRepositoryProvider).watchMeasurements();
});

final progressPhotosProvider = StreamProvider<List<ProgressPhotoMeta>>((ref) {
  return ref.watch(bodyMetricsRepositoryProvider).watchPhotos();
});

final cardioSessionsProvider = StreamProvider<List<CardioSession>>((ref) {
  return ref.watch(cardioRepositoryProvider).watchCardioSessions();
});

final dailyActivitiesProvider =
    StreamProvider<List<DailyActivitySummary>>((ref) {
  return ref.watch(cardioRepositoryProvider).watchDailyActivities();
});

final healthSnapshotsProvider =
    StreamProvider<List<HealthReadinessSnapshot>>((ref) {
  return ref.watch(healthSyncServiceProvider).watchSnapshots();
});

final healthSyncStatusProvider = StreamProvider<HealthSyncStatus>((ref) {
  return ref.watch(healthSyncServiceProvider).watchSyncStatus();
});
