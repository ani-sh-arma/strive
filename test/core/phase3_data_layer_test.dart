import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/data/database/app_database.dart';
import 'package:myoforge/core/data/repositories/drift_body_metrics_repository.dart';
import 'package:myoforge/core/data/repositories/drift_cardio_repository.dart';
import 'package:myoforge/core/data/repositories/drift_nutrition_repository.dart';
import 'package:myoforge/core/data/repositories/drift_workout_repository.dart';
import 'package:myoforge/core/data/repositories/json_backup_repository.dart';
import 'package:myoforge/core/data/repositories/local_health_sync_service.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/health_sync_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 3 domain entities', () {
    test('DailyNutritionSummary computes progress and protein target accurately',
        () {
      final day = DateTime.utc(2026, 12, 23);
      final entry = NutritionEntry(
        id: 'n1',
        loggedAt: DateTime.utc(2026, 12, 23, 8, 30),
        mealType: MealType.breakfast,
        name: 'Greek Yogurt & Oats',
        caloriesKcal: 600,
        proteinG: 45,
        carbsG: 65,
        fatG: 15,
        fiberG: 8,
      );

      final summary = DailyNutritionSummary(
        day: day,
        entries: [entry],
        totalCaloriesKcal: 1800,
        totalProteinG: 160,
        totalCarbsG: 190,
        totalFatG: 55,
        waterMl: 3300,
        targets: MacroTargets.defaults,
      );

      expect(MacroTargets.defaults.caloriesKcal, 2400);
      expect(MacroTargets.defaults.proteinG, 170);
      expect(MacroTargets.defaults.carbsG, 260);
      expect(MacroTargets.defaults.fatG, 75);
      expect(MacroTargets.defaults.waterMl, 3000);

      expect(summary.remainingCaloriesKcal, 600);
      expect(summary.caloriesProgress, closeTo(0.75, 0.0001));
      expect(summary.proteinProgress, closeTo(160 / 170, 0.0001));
      expect(summary.waterProgress, closeTo(1.1, 0.0001));
      expect(summary.hitProteinTarget, isTrue);

      final zeroTarget = summary.copyWith(
        targets: const MacroTargets(
          caloriesKcal: 0,
          proteinG: 0,
          carbsG: 0,
          fatG: 0,
          waterMl: 0,
        ),
      );
      expect(zeroTarget.caloriesProgress, 0.0);
      expect(zeroTarget.proteinProgress, 0.0);
      expect(zeroTarget.waterProgress, 0.0);

      expect(
        summary,
        equals(summary.copyWith(entries: [entry])),
      );
      expect(
        summary.hashCode,
        equals(summary.copyWith(entries: [entry]).hashCode),
      );
    });

    test('CardioSession computes paceSecondsPerKm safely', () {
      final run = CardioSession(
        id: 'c1',
        startedAt: DateTime.utc(2026, 12, 23, 6),
        durationSeconds: 1500,
        modality: CardioModality.run,
        zone: CardioZone.zone2Aerobic,
        distanceKm: 5.0,
      );
      expect(run.paceSecondsPerKm, closeTo(300.0, 0.0001));
      expect(CardioZone.zone2Aerobic.shortLabel, 'Z2');
      expect(run.copyWith(clearDistanceKm: true).paceSecondsPerKm, isNull);
    });

    test('XpEventType includes Phase 3 event categories', () {
      expect(
        XpEventType.values,
        containsAll([
          XpEventType.cardioSession,
          XpEventType.proteinGoal,
          XpEventType.stepGoal,
        ]),
      );
    });
  });

  group('Drift schema v2 -> v3 migration', () {
    test('preserves v2 data (including supersetGroupId) and creates 9 Phase 3 tables',
        () async {
      final migratedDb = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
              CREATE TABLE muscle_groups (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                short_description TEXT NOT NULL,
                sort_order INTEGER NOT NULL,
                is_anterior_default INTEGER NOT NULL DEFAULT 1
              );
              CREATE TABLE sub_muscles (
                id TEXT PRIMARY KEY NOT NULL,
                muscle_group_id TEXT NOT NULL REFERENCES muscle_groups(id) ON DELETE CASCADE,
                name TEXT NOT NULL,
                function_cue TEXT NOT NULL,
                default_weekly_min_sets INTEGER NOT NULL,
                default_weekly_max_sets INTEGER NOT NULL,
                recovery_hours_base INTEGER NOT NULL,
                is_front_side INTEGER NOT NULL,
                is_back_side INTEGER NOT NULL,
                sort_order INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE exercises (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                movement_pattern TEXT NOT NULL,
                equipment TEXT NOT NULL,
                instructions TEXT NOT NULL DEFAULT '',
                is_unilateral INTEGER NOT NULL DEFAULT 0,
                is_bodyweight INTEGER NOT NULL DEFAULT 0,
                is_custom INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE exercise_muscle_weights (
                exercise_id TEXT NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
                sub_muscle_id TEXT NOT NULL REFERENCES sub_muscles(id) ON DELETE CASCADE,
                weight_factor REAL NOT NULL,
                role TEXT NOT NULL,
                PRIMARY KEY (exercise_id, sub_muscle_id)
              );
              CREATE TABLE workout_routines (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                description TEXT NOT NULL DEFAULT '',
                color_hex TEXT,
                created_at_ms INTEGER,
                updated_at_ms INTEGER
              );
              CREATE TABLE routine_exercises (
                routine_id TEXT NOT NULL REFERENCES workout_routines(id) ON DELETE CASCADE,
                exercise_id TEXT NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
                order_index INTEGER NOT NULL,
                target_sets INTEGER NOT NULL DEFAULT 3,
                target_reps_min INTEGER NOT NULL DEFAULT 8,
                target_reps_max INTEGER NOT NULL DEFAULT 12,
                rest_seconds INTEGER NOT NULL DEFAULT 90,
                target_rpe REAL,
                notes TEXT,
                superset_group_id TEXT,
                PRIMARY KEY (routine_id, order_index)
              );
              CREATE TABLE workout_sessions (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                started_at_ms INTEGER NOT NULL,
                ended_at_ms INTEGER,
                routine_id TEXT REFERENCES workout_routines(id) ON DELETE SET NULL,
                notes TEXT
              );
              CREATE TABLE logged_sets (
                id TEXT PRIMARY KEY NOT NULL,
                session_id TEXT NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
                exercise_id TEXT NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
                order_index INTEGER NOT NULL,
                set_type TEXT NOT NULL,
                weight_kg REAL NOT NULL,
                reps INTEGER NOT NULL,
                rpe REAL,
                is_per_arm INTEGER NOT NULL DEFAULT 0,
                is_completed INTEGER NOT NULL DEFAULT 0,
                completed_at_ms INTEGER,
                notes TEXT,
                superset_group_id TEXT
              );
              CREATE TABLE xp_events (
                id TEXT PRIMARY KEY NOT NULL,
                type TEXT NOT NULL,
                amount INTEGER NOT NULL,
                description TEXT NOT NULL,
                created_at_ms INTEGER NOT NULL,
                session_id TEXT REFERENCES workout_sessions(id) ON DELETE SET NULL
              );
              PRAGMA user_version = 2;
            ''');

            rawDb.execute(
              "INSERT INTO exercises (id, name, movement_pattern, equipment) VALUES ('ex_bench', 'Bench Press', 'horizontalPush', 'barbell');",
            );
            rawDb.execute(
              "INSERT INTO workout_routines (id, name) VALUES ('r_v2', 'V2 Superset Split');",
            );
            rawDb.execute(
              "INSERT INTO routine_exercises (routine_id, exercise_id, order_index, superset_group_id) VALUES ('r_v2', 'ex_bench', 0, 'ss_v2');",
            );
            rawDb.execute(
              "INSERT INTO workout_sessions (id, name, started_at_ms, ended_at_ms, routine_id) VALUES ('s_v2', 'V2 Push', 1700000000000, 1700003600000, 'r_v2');",
            );
            rawDb.execute(
              "INSERT INTO logged_sets (id, session_id, exercise_id, order_index, set_type, weight_kg, reps, is_completed, completed_at_ms, superset_group_id) VALUES ('set_v2', 's_v2', 'ex_bench', 0, 'working', 95.0, 6, 1, 1700001000000, 'ss_v2');",
            );
            rawDb.execute(
              "INSERT INTO xp_events (id, type, amount, description, created_at_ms, session_id) VALUES ('xp_v2', 'workoutCompleted', 150, 'V2 Push done', 1700003600000, 's_v2');",
            );
          },
        ),
      );
      addTearDown(migratedDb.close);

      // Verify v2 data survived untouched.
      final workoutRepo = DriftWorkoutRepository(migratedDb);
      final routines = await workoutRepo.watchRoutines().first;
      expect(routines.single.id, 'r_v2');
      expect(routines.single.exercises.single.supersetGroupId, 'ss_v2');

      final session = await workoutRepo.getSessionById('s_v2');
      expect(session, isNotNull);
      expect(session!.sets.single.weightKg, 95.0);
      expect(session.sets.single.supersetGroupId, 'ss_v2');

      final xpRows = await migratedDb.select(migratedDb.xpEventsTable).get();
      expect(xpRows.single.id, 'xp_v2');
      expect(xpRows.single.amount, 150);

      // Verify all 9 new Phase 3 tables exist and work cleanly.
      final nutritionRepo = DriftNutritionRepository(migratedDb);
      final bodyRepo = DriftBodyMetricsRepository(migratedDb);
      final cardioRepo = DriftCardioRepository(migratedDb);
      final healthService = LocalHealthSyncService(migratedDb);
      addTearDown(healthService.dispose);

      final day = DateTime.utc(2026, 12, 23);
      await nutritionRepo.upsertEntry(NutritionEntry(
        id: 'ne1',
        loggedAt: day.add(const Duration(hours: 9)),
        mealType: MealType.breakfast,
        name: 'Eggs',
        caloriesKcal: 350,
        proteinG: 28,
        carbsG: 4,
        fatG: 24,
      ));
      await nutritionRepo.addWaterMl(day, 500);
      await nutritionRepo.updateMacroTargets(
        const MacroTargets(caloriesKcal: 2600, proteinG: 185, waterMl: 3500),
      );

      await bodyRepo.upsertWeightLog(BodyWeightLog(
        id: 'bw1',
        loggedAt: day,
        weightKg: 78.4,
      ));
      await bodyRepo.upsertMeasurement(BodyMeasurementLog(
        id: 'bm1',
        loggedAt: day,
        waistCm: 80.5,
      ));
      await bodyRepo.savePhotoMeta(ProgressPhotoMeta(
        id: 'pp1',
        capturedAt: day,
        pose: PhotoPose.front,
        localPath: '/photos/front_1.jpg',
      ));

      await cardioRepo.upsertCardioSession(CardioSession(
        id: 'cs1',
        startedAt: day,
        durationSeconds: 1800,
        modality: CardioModality.cycle,
        zone: CardioZone.zone2Aerobic,
      ));
      await cardioRepo.upsertDailyActivity(DailyActivitySummary(
        dayKey: '2026-12-23',
        date: day,
        steps: 9400,
        activeCaloriesKcal: 420,
      ));
      await healthService.saveManualSnapshot(HealthReadinessSnapshot(
        id: 'hs1',
        date: day,
        restingHeartRateBpm: 54,
        source: HealthPlatform.manualOnly,
        syncedAt: day.add(const Duration(hours: 7)),
      ));

      expect((await nutritionRepo.watchAllEntries().first).length, 1);
      expect(await nutritionRepo.watchWaterMlForDay(day).first, 500);
      expect((await nutritionRepo.getMacroTargets()).proteinG, 185);
      expect((await bodyRepo.watchWeightLogs().first).length, 1);
      expect((await bodyRepo.watchMeasurements().first).length, 1);
      expect((await bodyRepo.watchPhotos().first).length, 1);
      expect((await cardioRepo.watchCardioSessions().first).length, 1);
      expect((await cardioRepo.watchDailyActivities().first).length, 1);
      expect((await healthService.watchSnapshots().first).length, 1);
    });
  });

  group('Phase 3 repositories CRUD & reactive streams', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('NutritionRepository handles entries by day/range, water, and targets',
        () async {
      final repo = bundle.nutritionRepository;
      final day1 = DateTime.utc(2026, 12, 22);
      final day2 = DateTime.utc(2026, 12, 23);

      expect(await repo.getMacroTargets(), MacroTargets.defaults);
      expect(await repo.watchWaterMlForDay(day1).first, 0);

      final e1 = NutritionEntry(
        id: 'e1',
        loggedAt: DateTime.utc(2026, 12, 22, 12, 0),
        mealType: MealType.lunch,
        name: 'Chicken Rice Bowl',
        caloriesKcal: 720,
        proteinG: 54,
        carbsG: 78,
        fatG: 18,
        fiberG: 6,
        notes: 'Post workout',
      );
      final e2 = NutritionEntry(
        id: 'e2',
        loggedAt: DateTime.utc(2026, 12, 23, 19, 30),
        mealType: MealType.dinner,
        name: 'Salmon & Potatoes',
        caloriesKcal: 680,
        proteinG: 46,
        carbsG: 52,
        fatG: 28,
      );

      await repo.upsertEntry(e1);
      await repo.upsertEntry(e2);

      expect(await repo.watchEntriesForDay(day1).first, [e1]);
      expect(await repo.watchEntriesForDay(day2).first, [e2]);
      expect(await repo.watchAllEntries().first, [e2, e1]);

      final range = await repo.getEntriesInRange(
        DateTime.utc(2026, 12, 22, 0),
        DateTime.utc(2026, 12, 23, 23, 59),
      );
      expect(range, [e1, e2]);

      await repo.deleteEntry(e1.id);
      expect(await repo.watchEntriesForDay(day1).first, isEmpty);

      // Hydration add / clamp / set
      expect(await repo.addWaterMl(day1, 500), 500);
      expect(await repo.addWaterMl(day1, 250), 750);
      expect(await repo.addWaterMl(day1, -1000), 0);
      await repo.setWaterMl(day1, 2200);
      expect(await repo.watchWaterMlForDay(day1).first, 2200);

      // Macro targets update
      const customTargets = MacroTargets(
        caloriesKcal: 2800,
        proteinG: 190,
        carbsG: 310,
        fatG: 85,
        waterMl: 3500,
      );
      await repo.updateMacroTargets(customTargets);
      expect(await repo.watchMacroTargets().first, customTargets);
    });

    test('BodyMetricsRepository handles weight logs, measurements, and photos',
        () async {
      final repo = bundle.bodyMetricsRepository;
      final t1 = DateTime.utc(2026, 12, 20, 7);
      final t2 = DateTime.utc(2026, 12, 23, 7);

      final w1 = BodyWeightLog(
        id: 'w1',
        loggedAt: t1,
        weightKg: 79.2,
        bodyFatPercent: 14.5,
      );
      final w2 = BodyWeightLog(
        id: 'w2',
        loggedAt: t2,
        weightKg: 78.6,
        notes: 'Fasted morning',
      );
      await repo.upsertWeightLog(w1);
      await repo.upsertWeightLog(w2);
      expect(await repo.watchWeightLogs().first, [w2, w1]);
      await repo.deleteWeightLog('w1');
      expect(await repo.watchWeightLogs().first, [w2]);

      final m1 = BodyMeasurementLog(
        id: 'm1',
        loggedAt: t2,
        waistCm: 80.0,
        chestCm: 104.5,
        shouldersCm: 124.0,
        leftArmCm: 38.2,
        rightArmCm: 38.5,
        leftThighCm: 58.0,
        rightThighCm: 58.3,
        hipsCm: 97.0,
        neckCm: 39.0,
        calvesCm: 38.8,
        notes: 'Morning cold',
      );
      await repo.upsertMeasurement(m1);
      expect(await repo.watchMeasurements().first, [m1]);
      await repo.deleteMeasurement('m1');
      expect(await repo.watchMeasurements().first, isEmpty);

      final p1 = ProgressPhotoMeta(
        id: 'p1',
        capturedAt: t2,
        pose: PhotoPose.sideRight,
        localPath: '/app/photos/20261223_sr.jpg',
        weightKgSnapshot: 78.6,
        notes: 'Natural lighting',
      );
      await repo.savePhotoMeta(p1);
      expect(await repo.watchPhotos().first, [p1]);
      await repo.deletePhotoMeta('p1');
      expect(await repo.watchPhotos().first, isEmpty);
    });

    test('CardioRepository handles sessions, daily activities, and step range',
        () async {
      final repo = bundle.cardioRepository;
      final d1 = DateTime.utc(2026, 12, 20);
      final d2 = DateTime.utc(2026, 12, 22);
      final d3 = DateTime.utc(2026, 12, 23);

      final c1 = CardioSession(
        id: 'c1',
        startedAt: d1.add(const Duration(hours: 6)),
        durationSeconds: 1800,
        modality: CardioModality.run,
        zone: CardioZone.zone2Aerobic,
        distanceKm: 5.5,
        caloriesKcal: 390,
        avgHeartRateBpm: 142,
      );
      final c2 = CardioSession(
        id: 'c2',
        startedAt: d3.add(const Duration(hours: 17)),
        durationSeconds: 900,
        modality: CardioModality.hiit,
        zone: CardioZone.zone5Hiit,
        caloriesKcal: 210,
        avgHeartRateBpm: 176,
      );

      await repo.upsertCardioSession(c1);
      await repo.upsertCardioSession(c2);
      expect(await repo.watchCardioSessions().first, [c2, c1]);

      final rangeSessions = await repo.getCardioSessionsInRange(
        DateTime.utc(2026, 12, 21),
        DateTime.utc(2026, 12, 24),
      );
      expect(rangeSessions, [c2]);

      await repo.deleteCardioSession('c1');
      expect(await repo.watchCardioSessions().first, [c2]);

      final a1 = DailyActivitySummary(
        dayKey: '2026-12-20',
        date: d1,
        steps: 8500,
        activeCaloriesKcal: 380,
      );
      final a2 = DailyActivitySummary(
        dayKey: '2026-12-22',
        date: d2,
        steps: 12450,
        activeCaloriesKcal: 610,
        stepGoal: 12000,
        source: 'healthConnect',
      );
      await repo.upsertDailyActivity(a1);
      await repo.upsertDailyActivity(a2);

      expect(await repo.watchDailyActivities().first, [a2, a1]);
      final stepsInRange = await repo.getStepsInRange(
        DateTime.utc(2026, 12, 21),
        DateTime.utc(2026, 12, 23),
      );
      expect(stepsInRange, [a2]);
    });

    test('LocalHealthSyncService manages status stream, snapshots, and push hook',
        () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      WorkoutSession? pushed;
      final service = LocalHealthSyncService(
        db,
        platformOverride: HealthPlatform.manualOnly,
        onWorkoutPushed: (session) => pushed = session,
      );
      addTearDown(service.dispose);
      final cardioRepo = DriftCardioRepository(db);

      expect(service.platform, HealthPlatform.manualOnly);
      expect(await service.isAvailable(), isFalse);
      final statuses = <HealthSyncStatus>[];
      final sub = service.watchSyncStatus().listen(statuses.add);
      await Future<void>.delayed(Duration.zero);

      expect(statuses.first.permissionState, HealthPermissionState.unavailable);
      expect(await service.requestPermissions(), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(statuses.last.lastError, isNotNull);

      final day = DateTime.utc(2026, 12, 23);
      final snapshot = HealthReadinessSnapshot(
        id: 'snap1',
        date: day,
        sleep: const SleepSummary(
          totalHours: 7.5,
          deepHours: 1.6,
          remHours: 1.9,
          efficiencyPercent: 91.0,
        ),
        hrv: HrvReading(
          rmssdMs: 68.5,
          recordedAt: DateTime.utc(2026, 12, 23, 6, 15),
        ),
        restingHeartRateBpm: 52,
        steps: 10850,
        activeEnergyKcal: 540,
        source: HealthPlatform.manualOnly,
        syncedAt: DateTime.utc(2026, 12, 23, 7, 0),
      );

      await service.saveManualSnapshot(snapshot);
      await Future<void>.delayed(Duration.zero);

      expect(await service.pullLatestMetrics(), snapshot);
      expect(await service.pullLatestMetrics(date: day), snapshot);
      expect(
        await service.pullLatestMetrics(date: DateTime.utc(2026, 12, 20)),
        isNull,
      );
      expect(await service.watchSnapshots().first, [snapshot]);
      expect(statuses.last.lastSyncedAt, snapshot.syncedAt);
      expect(statuses.last.lastError, isNull);

      // Snapshot steps/energy synced into daily_activities table.
      final syncedActivity = await cardioRepo.getStepsInRange(day, day);
      expect(syncedActivity.length, 1);
      expect(syncedActivity.single.steps, 10850);
      expect(syncedActivity.single.activeCaloriesKcal, 540);

      final dummySession = WorkoutSession(
        id: 'ws_push',
        name: 'Upper',
        startedAt: day,
      );
      expect(await service.pushWorkoutSession(dummySession), isFalse);
      expect(pushed, dummySession);

      await sub.cancel();
    });

    test('phase3_providers wire reactively via ProviderContainer overrides',
        () async {
      final container = ProviderContainer(
        overrides: [
          nutritionRepositoryProvider
              .overrideWithValue(bundle.nutritionRepository),
          bodyMetricsRepositoryProvider
              .overrideWithValue(bundle.bodyMetricsRepository),
          cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
          healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(macroTargetsProvider.future),
        MacroTargets.defaults,
      );
      expect(await container.read(allNutritionEntriesProvider.future), isEmpty);
      expect(await container.read(bodyWeightLogsProvider.future), isEmpty);
      expect(await container.read(bodyMeasurementsProvider.future), isEmpty);
      expect(await container.read(progressPhotosProvider.future), isEmpty);
      expect(await container.read(cardioSessionsProvider.future), isEmpty);
      expect(await container.read(dailyActivitiesProvider.future), isEmpty);
      expect(await container.read(healthSnapshotsProvider.future), isEmpty);
      final syncStatus = await container.read(healthSyncStatusProvider.future);
      expect(syncStatus.platform, bundle.healthSyncService.platform);
    });
  });

  group('JsonBackupRepository v1/v2 compatibility & v3 full roundtrip', () {
    test('imports v1 legacy myoforge backup cleanly into v3 DB', () async {
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);

      final v1Json = jsonEncode({
        'app': 'myoforge',
        'backupVersion': 1,
        'routines': [
          {
            'id': 'v1_r',
            'name': 'V1 Routine',
            'exercises': [
              {
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'targetSets': 3,
              },
            ],
          },
        ],
        'sessions': [
          {
            'id': 'v1_s',
            'name': 'V1 Session',
            'startedAtMs': 1700000000000,
            'endedAtMs': 1700003600000,
            'routineId': 'v1_r',
            'sets': [
              {
                'id': 'v1_set',
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'setType': 'working',
                'weightKg': 85.0,
                'reps': 8,
                'isCompleted': true,
              },
            ],
          },
        ],
      });

      await target.backupRepository.importFromJson(v1Json);

      final session = await target.workoutRepository.getSessionById('v1_s');
      expect(session, isNotNull);
      expect(session!.sets.single.weightKg, 85.0);
      expect(await target.nutritionRepository.watchAllEntries().first, isEmpty);
      expect(await target.bodyMetricsRepository.watchWeightLogs().first, isEmpty);
      expect(await target.cardioRepository.watchCardioSessions().first, isEmpty);
      expect(await target.healthSyncService.watchSnapshots().first, isEmpty);
    });

    test('imports v2 strive backup cleanly into v3 DB with Phase 3 empty',
        () async {
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);

      final v2Json = jsonEncode({
        'app': 'strive',
        'backupVersion': 2,
        'routines': [
          {
            'id': 'v2_r',
            'name': 'V2 Split',
            'exercises': [
              {
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'supersetGroupId': 'ss_a',
              },
            ],
          },
        ],
        'sessions': [
          {
            'id': 'v2_s',
            'name': 'V2 Session',
            'startedAtMs': 1700000000000,
            'endedAtMs': 1700003600000,
            'routineId': 'v2_r',
            'sets': [
              {
                'id': 'v2_set',
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'setType': 'working',
                'weightKg': 92.5,
                'reps': 6,
                'isCompleted': true,
                'supersetGroupId': 'ss_a',
              },
            ],
          },
        ],
      });

      await target.backupRepository.importFromJson(v2Json);

      final session = await target.workoutRepository.getSessionById('v2_s');
      expect(session!.sets.single.supersetGroupId, 'ss_a');
      expect(
        await target.nutritionRepository.getMacroTargets(),
        MacroTargets.defaults,
      );
      expect(await target.cardioRepository.watchDailyActivities().first, isEmpty);
    });

    test('exports and imports v4 payload with all Phase 1, 2 & 3 data intact',
        () async {
      expect(JsonBackupRepository.currentBackupVersion, 4);

      final source = await DataLayerBundle.openInMemory();
      addTearDown(source.dispose);

      final day = DateTime.utc(2026, 12, 23);

      // Phase 1 & 2 data
      await source.anatomyRepository.upsertCustomExercise(
        const Exercise(
          id: 'ex_custom_p3',
          name: 'Custom P3 Pull',
          movementPattern: MovementPattern.horizontalPull,
          equipment: EquipmentType.cable,
          muscleWeights: [
            ExerciseMuscleWeight(
              subMuscleId: AnatomyIds.midBack,
              weightFactor: 1.0,
              role: MuscleRole.primary,
            ),
          ],
          instructions: 'Squeeze shoulder blades.',
          isCustom: true,
        ),
      );
      await source.workoutRepository.saveRoutine(
        const WorkoutRoutine(
          id: 'r_p3',
          name: 'P3 Routine',
          exercises: [
            RoutineExercise(
              exerciseId: 'ex_custom_p3',
              orderIndex: 0,
              supersetGroupId: 'ss_p3',
            ),
          ],
        ),
      );
      final session = await source.workoutRepository.startSession(
        name: 'P3 Session',
        routineId: 'r_p3',
        startedAt: day.add(const Duration(hours: 10)),
      );
      await source.workoutRepository.upsertSet(LoggedSet(
        id: 'set_p3',
        sessionId: session.id,
        exerciseId: 'ex_custom_p3',
        orderIndex: 0,
        setType: SetType.working,
        weightKg: 60.0,
        reps: 12,
        isCompleted: true,
        supersetGroupId: 'ss_p3',
      ));
      await source.gamificationRepository.addXpEvent(XpEvent(
        id: 'xp_cardio',
        type: XpEventType.cardioSession,
        amount: 75,
        description: 'Zone 2 30m run',
        createdAt: day.add(const Duration(hours: 11)),
        sessionId: session.id,
      ));
      const prefs = UserPreferences(
        weightUnit: WeightUnit.lb,
        energyUnit: EnergyUnit.kj,
        prefer2dHeatmap: true,
      );
      await source.preferencesRepository.updatePreferences(prefs);

      // Phase 3 data
      const targets = MacroTargets(
        caloriesKcal: 2750,
        proteinG: 185,
        carbsG: 300,
        fatG: 80,
        waterMl: 3400,
      );
      await source.nutritionRepository.updateMacroTargets(targets);
      final nutritionEntry = NutritionEntry(
        id: 'ne_p3',
        loggedAt: day.add(const Duration(hours: 8)),
        mealType: MealType.breakfast,
        name: 'Oatmeal & Whey',
        caloriesKcal: 580,
        proteinG: 44,
        carbsG: 72,
        fatG: 11,
        fiberG: 9,
        notes: 'Cinnamon',
      );
      await source.nutritionRepository.upsertEntry(nutritionEntry);
      await source.nutritionRepository.setWaterMl(day, 2650);

      final weightLog = BodyWeightLog(
        id: 'bw_p3',
        loggedAt: day.add(const Duration(hours: 6)),
        weightKg: 78.2,
        bodyFatPercent: 13.8,
        notes: 'Morning weigh-in',
      );
      await source.bodyMetricsRepository.upsertWeightLog(weightLog);
      final measurement = BodyMeasurementLog(
        id: 'bm_p3',
        loggedAt: day.add(const Duration(hours: 6, minutes: 5)),
        waistCm: 79.5,
        chestCm: 105.0,
        shouldersCm: 125.0,
        leftArmCm: 38.5,
        rightArmCm: 38.6,
        leftThighCm: 58.2,
        rightThighCm: 58.4,
        hipsCm: 96.5,
        neckCm: 39.2,
        calvesCm: 39.0,
        notes: 'Baseline',
      );
      await source.bodyMetricsRepository.upsertMeasurement(measurement);
      final photo = ProgressPhotoMeta(
        id: 'pp_p3',
        capturedAt: day.add(const Duration(hours: 6, minutes: 10)),
        pose: PhotoPose.back,
        localPath: '/vault/back_20261223.jpg',
        weightKgSnapshot: 78.2,
        notes: 'Relaxed',
      );
      await source.bodyMetricsRepository.savePhotoMeta(photo);

      final cardio = CardioSession(
        id: 'cs_p3',
        startedAt: day.add(const Duration(hours: 17)),
        durationSeconds: 1800,
        modality: CardioModality.run,
        zone: CardioZone.zone2Aerobic,
        distanceKm: 6.0,
        caloriesKcal: 430,
        avgHeartRateBpm: 145,
        notes: 'Easy aerobic',
      );
      await source.cardioRepository.upsertCardioSession(cardio);
      final activity = DailyActivitySummary(
        dayKey: '2026-12-23',
        date: day,
        steps: 11200,
        activeCaloriesKcal: 560,
        stepGoal: 10000,
        source: 'healthConnect',
      );
      await source.cardioRepository.upsertDailyActivity(activity);

      final snapshot = HealthReadinessSnapshot(
        id: 'hs_p3',
        date: day,
        sleep: const SleepSummary(
          totalHours: 8.1,
          deepHours: 1.7,
          remHours: 2.1,
          efficiencyPercent: 93.0,
        ),
        hrv: HrvReading(
          rmssdMs: 74.2,
          recordedAt: day.add(const Duration(hours: 5, minutes: 50)),
        ),
        restingHeartRateBpm: 50,
        steps: 11200,
        activeEnergyKcal: 560,
        source: HealthPlatform.healthConnect,
        syncedAt: day.add(const Duration(hours: 6, minutes: 30)),
      );
      await source.healthSyncService.saveManualSnapshot(snapshot);

      // Export & validate JSON structure
      final jsonStr = await source.backupRepository.exportAllToJson();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['app'], 'strive');
      expect(decoded['backupVersion'], 4);

      // Import into fresh target bundle
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);
      await target.backupRepository.importFromJson(jsonStr);

      // Verify Phase 1 & 2
      expect(
        (await target.anatomyRepository.searchExercises('Custom P3 Pull')).length,
        1,
      );
      final restoredRoutine =
          (await target.workoutRepository.watchRoutines().first)
              .firstWhere((r) => r.id == 'r_p3');
      expect(restoredRoutine.exercises.single.supersetGroupId, 'ss_p3');
      final restoredSession =
          await target.workoutRepository.getSessionById(session.id);
      expect(restoredSession!.sets.single.supersetGroupId, 'ss_p3');
      final restoredXp = await target.gamificationRepository.getXpEvents();
      expect(restoredXp.single.type, XpEventType.cardioSession);
      expect(await target.preferencesRepository.getPreferences(), prefs);

      // Verify Phase 3
      expect(await target.nutritionRepository.getMacroTargets(), targets);
      expect(
        await target.nutritionRepository.watchEntriesForDay(day).first,
        [nutritionEntry],
      );
      expect(await target.nutritionRepository.watchWaterMlForDay(day).first, 2650);
      expect(
        await target.bodyMetricsRepository.watchWeightLogs().first,
        [weightLog],
      );
      expect(
        await target.bodyMetricsRepository.watchMeasurements().first,
        [measurement],
      );
      expect(await target.bodyMetricsRepository.watchPhotos().first, [photo]);
      expect(
        await target.cardioRepository.watchCardioSessions().first,
        [cardio],
      );
      expect(
        await target.cardioRepository.watchDailyActivities().first,
        [activity],
      );
      expect(
        await target.healthSyncService.watchSnapshots().first,
        [snapshot],
      );
    });
  });
}
