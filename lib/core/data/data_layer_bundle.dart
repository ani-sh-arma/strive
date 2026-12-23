import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/anatomy_repository.dart';
import '../repositories/backup_repository.dart';
import '../repositories/body_metrics_repository.dart';
import '../repositories/cardio_repository.dart';
import '../repositories/cloud_sync_adapter.dart';
import '../repositories/gamification_repository.dart';
import '../repositories/health_sync_service.dart';
import '../repositories/mobility_repository.dart';
import '../repositories/nutrition_repository.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/workout_repository.dart';
import 'database/app_database.dart';
import 'repositories/drift_anatomy_repository.dart';
import 'repositories/drift_body_metrics_repository.dart';
import 'repositories/drift_cardio_repository.dart';
import 'repositories/drift_gamification_repository.dart';
import 'repositories/drift_mobility_repository.dart';
import 'repositories/drift_nutrition_repository.dart';
import 'repositories/drift_workout_repository.dart';
import 'repositories/json_backup_repository.dart';
import 'repositories/local_cloud_sync_adapter.dart';
import 'repositories/local_health_sync_service.dart';
import 'repositories/shared_prefs_preferences_repository.dart';
import 'seeds/starter_routines_seed.dart';

/// Composition root bundling all persistence-agnostic repository and service
/// contracts backed by the offline-first Drift SQLite & SharedPreferences layer.
class DataLayerBundle {
  const DataLayerBundle({
    required this.anatomyRepository,
    required this.workoutRepository,
    required this.preferencesRepository,
    required this.gamificationRepository,
    required this.backupRepository,
    required this.nutritionRepository,
    required this.bodyMetricsRepository,
    required this.cardioRepository,
    required this.healthSyncService,
    required this.mobilityRepository,
    required this.cloudSyncAdapter,
    required this.dispose,
  });

  final AnatomyRepository anatomyRepository;
  final WorkoutRepository workoutRepository;
  final PreferencesRepository preferencesRepository;
  final GamificationRepository gamificationRepository;
  final BackupRepository backupRepository;
  final NutritionRepository nutritionRepository;
  final BodyMetricsRepository bodyMetricsRepository;
  final CardioRepository cardioRepository;
  final HealthSyncService healthSyncService;
  final MobilityRepository mobilityRepository;
  final CloudSyncAdapter cloudSyncAdapter;
  final Future<void> Function() dispose;

  /// Opens the persistent local SQLite database and SharedPreferences store,
  /// seeding anatomy taxonomy, exercises, and starter routines on first launch.
  static Future<DataLayerBundle> openLocal() async {
    final db = await AppDatabase.openLocal();
    await DatabaseSeeder.seedIfNeeded(db);
    final prefs = await SharedPreferences.getInstance();
    final preferencesRepository = SharedPrefsPreferencesRepository(prefs);

    return _build(db: db, preferencesRepository: preferencesRepository);
  }

  /// Creates an isolated in-memory database and preferences store seeded with
  /// canonical anatomy data, exercises, and starter routines for testing.
  static Future<DataLayerBundle> openInMemory() async {
    final db = AppDatabase.inMemory();
    await DatabaseSeeder.seedIfNeeded(db);
    final preferencesRepository = SharedPrefsPreferencesRepository.inMemory();

    return _build(db: db, preferencesRepository: preferencesRepository);
  }

  static DataLayerBundle _build({
    required AppDatabase db,
    required SharedPrefsPreferencesRepository preferencesRepository,
  }) {
    final anatomyRepository = DriftAnatomyRepository(db);
    final workoutRepository = DriftWorkoutRepository(db);
    final gamificationRepository = DriftGamificationRepository(db);
    final backupRepository = JsonBackupRepository(
      db: db,
      preferencesRepository: preferencesRepository,
    );
    final nutritionRepository = DriftNutritionRepository(db);
    final bodyMetricsRepository = DriftBodyMetricsRepository(db);
    final cardioRepository = DriftCardioRepository(db);
    final healthSyncService = LocalHealthSyncService(db);
    final mobilityRepository = DriftMobilityRepository(db);
    final cloudSyncAdapter = LocalCloudSyncAdapter(
      db: db,
      backupRepository: backupRepository,
    );

    return DataLayerBundle(
      anatomyRepository: anatomyRepository,
      workoutRepository: workoutRepository,
      preferencesRepository: preferencesRepository,
      gamificationRepository: gamificationRepository,
      backupRepository: backupRepository,
      nutritionRepository: nutritionRepository,
      bodyMetricsRepository: bodyMetricsRepository,
      cardioRepository: cardioRepository,
      healthSyncService: healthSyncService,
      mobilityRepository: mobilityRepository,
      cloudSyncAdapter: cloudSyncAdapter,
      dispose: () async {
        await cloudSyncAdapter.dispose();
        await healthSyncService.dispose();
        await preferencesRepository.dispose();
        await db.close();
      },
    );
  }
}
