import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/data/database/app_database.dart';
import 'package:myoforge/core/data/repositories/drift_body_metrics_repository.dart';
import 'package:myoforge/core/data/repositories/drift_cardio_repository.dart';
import 'package:myoforge/core/data/repositories/drift_mobility_repository.dart';
import 'package:myoforge/core/data/repositories/drift_nutrition_repository.dart';
import 'package:myoforge/core/data/repositories/drift_workout_repository.dart';
import 'package:myoforge/core/data/repositories/json_backup_repository.dart';
import 'package:myoforge/core/data/repositories/local_cloud_sync_adapter.dart';
import 'package:myoforge/core/data/repositories/shared_prefs_preferences_repository.dart';
import 'package:myoforge/core/data_supabase/supabase_data_layer_bundle.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/cloud_sync_entities.dart';
import 'package:myoforge/core/domain/entities/health_sync_entities.dart';
import 'package:myoforge/core/domain/entities/mobility_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/quest_entities.dart';
import 'package:myoforge/core/domain/entities/share_export_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 4 domain entities', () {
    test('XpEventType includes Phase 4 event categories', () {
      expect(
        XpEventType.values,
        containsAll([
          XpEventType.mobilitySession,
          XpEventType.weeklyQuest,
        ]),
      );
    });

    test('WeeklyQuest computes progress, completion, and deterministic claim ID',
        () {
      const quest = WeeklyQuest(
        id: 'zero_gap',
        weekKey: '2026-W52',
        title: 'Zero blind spots',
        description: 'Hit all 28 sub-muscles this week.',
        category: WeeklyQuestCategory.coverage,
        currentValue: 14,
        targetValue: 28,
        unitLabel: 'sub-muscles',
        xpReward: 250,
        isClaimed: false,
      );

      expect(quest.progress, closeTo(0.5, 0.0001));
      expect(quest.isCompleted, isFalse);
      expect(quest.claimEventId, 'quest_2026-W52_zero_gap');

      final done = quest.copyWith(currentValue: 30, isClaimed: true);
      expect(done.progress, 1.0);
      expect(done.isCompleted, isTrue);
      expect(done.isClaimed, isTrue);
      expect(quest, equals(quest.copyWith()));
      expect(quest.hashCode, equals(quest.copyWith().hashCode));
    });

    test('CoachShareSummary roundtrips cleanly through JSON', () {
      final summary = CoachShareSummary(
        appName: 'STRIVE',
        generatedAt: DateTime.utc(2026, 12, 23, 18, 0),
        rankTierName: 'Platinum',
        level: 24,
        totalXp: 11250,
        streakWeeks: 7,
        weeklyCoverageScore: 93,
        liveBalanceScore: 88,
        weeklyWorkingSets: 64,
        weeklyVolumeKg: 42500.5,
        zeroSetSubMuscles: const ['soleus', 'rear_delt'],
        imbalanceHeadlines: const ['Push slightly ahead of Pull'],
        topMasteryGroups: const {'back': 18, 'chest': 16},
        dailyReadinessScore: 84,
        proteinStreakDays: 5,
        latestWeightKg: 78.4,
      );

      final json = summary.toJson();
      final decoded = CoachShareSummary.fromJson(json);
      expect(decoded, equals(summary));
      expect(decoded.hashCode, equals(summary.hashCode));
      expect(decoded.copyWith(clearLatestWeightKg: true).latestWeightKg, isNull);
    });

    test('Mobility entities preserve equality, copyWith, and enum labels', () {
      expect(JointArea.lowerBack.displayName, 'Lower back');
      expect(DrillCategory.correctivePrehab.displayName, 'Corrective prehab');

      const drill = MobilityDrill(
        id: 'drill_facepull_band',
        name: 'Band Pull-Apart',
        category: DrillCategory.correctivePrehab,
        durationSeconds: 60,
        targetMuscleGroupIds: [AnatomyIds.shoulders, AnatomyIds.back],
        targetJoints: [JointArea.shoulder],
        addressesImbalanceIds: ['push_to_pull'],
        cues: 'Retract scapulae slowly.',
        repsHint: '2 × 15',
      );
      expect(drill, equals(drill.copyWith()));
      expect(drill.hashCode, equals(drill.copyWith().hashCode));
      expect(drill.copyWith(clearRepsHint: true).repsHint, isNull);

      const ramp = WarmupRampSet(
        stepNumber: 1,
        percentOfWorkingWeight: 0.5,
        weightKg: 50.0,
        reps: 5,
        restSeconds: 60,
        purpose: 'Groove pattern',
      );
      const protocol = WarmupProtocol(
        title: 'Push Prep',
        estimatedMinutes: 8,
        drills: [drill],
        rampSets: [ramp],
        safetyNotes: ['Keep wrists stacked'],
      );
      expect(protocol, equals(protocol.copyWith()));
      expect(protocol.hashCode, equals(protocol.copyWith().hashCode));

      final checkIn = JointPainCheckIn(
        id: 'jp_1',
        loggedAt: DateTime.utc(2026, 12, 23),
        joint: JointArea.knee,
        severity: 2,
        notes: 'Mild warmth on deep squats',
      );
      expect(checkIn.copyWith(clearNotes: true).notes, isNull);
      expect(
        () => JointPainCheckIn(
          id: 'bad',
          loggedAt: DateTime.utc(2026, 12, 23),
          joint: JointArea.knee,
          severity: 6,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('Cloud sync entities roundtrip through JSON', () {
      final cursor = SyncCursor(
        cursorToken: 'v4_seq3',
        lastSyncedAt: DateTime.utc(2026, 12, 23, 12),
        schemaVersion: 4,
        deviceId: 'phone-1',
      );
      expect(SyncCursor.fromJson(cursor.toJson()), equals(cursor));

      final conflict = SyncConflict(
        id: 'conflict_sessions',
        entityType: 'sessions',
        entityId: 'collection:sessions',
        localSummary: '2 local record(s)',
        remoteSummary: '3 remote record(s)',
        localUpdatedAt: DateTime.utc(2026, 12, 23, 10),
        remoteUpdatedAt: DateTime.utc(2026, 12, 23, 11),
      );
      expect(SyncConflict.fromJson(conflict.toJson()), equals(conflict));

      const config = CloudSyncConfig(
        enabled: true,
        backendName: 'Supabase',
        projectUrl: 'https://example.supabase.co',
        userEmail: 'athlete@strive.app',
        autoSyncOnFinish: true,
      );
      expect(CloudSyncConfig.fromJson(config.toJson()), equals(config));
    });
  });

  group('Drift schema v3 -> v4 migration', () {
    test('preserves all v1-v3 data and creates 3 Phase 4 tables', () async {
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
              CREATE TABLE nutrition_entries (
                id TEXT PRIMARY KEY NOT NULL,
                logged_at_ms INTEGER NOT NULL,
                meal_type TEXT NOT NULL,
                name TEXT NOT NULL,
                calories_kcal REAL NOT NULL,
                protein_g REAL NOT NULL,
                carbs_g REAL NOT NULL,
                fat_g REAL NOT NULL,
                fiber_g REAL,
                notes TEXT
              );
              CREATE TABLE daily_water_logs (
                day_key TEXT PRIMARY KEY NOT NULL,
                water_ml INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE macro_targets (
                id TEXT PRIMARY KEY NOT NULL,
                calories_kcal REAL NOT NULL,
                protein_g REAL NOT NULL,
                carbs_g REAL NOT NULL,
                fat_g REAL NOT NULL,
                water_ml INTEGER NOT NULL
              );
              CREATE TABLE body_weight_logs (
                id TEXT PRIMARY KEY NOT NULL,
                logged_at_ms INTEGER NOT NULL,
                weight_kg REAL NOT NULL,
                body_fat_percent REAL,
                notes TEXT
              );
              CREATE TABLE body_measurement_logs (
                id TEXT PRIMARY KEY NOT NULL,
                logged_at_ms INTEGER NOT NULL,
                waist_cm REAL,
                chest_cm REAL,
                shoulders_cm REAL,
                left_arm_cm REAL,
                right_arm_cm REAL,
                left_thigh_cm REAL,
                right_thigh_cm REAL,
                hips_cm REAL,
                neck_cm REAL,
                calves_cm REAL,
                notes TEXT
              );
              CREATE TABLE progress_photos (
                id TEXT PRIMARY KEY NOT NULL,
                captured_at_ms INTEGER NOT NULL,
                pose TEXT NOT NULL,
                local_path TEXT NOT NULL,
                weight_kg_snapshot REAL,
                notes TEXT
              );
              CREATE TABLE cardio_sessions (
                id TEXT PRIMARY KEY NOT NULL,
                started_at_ms INTEGER NOT NULL,
                duration_seconds INTEGER NOT NULL,
                modality TEXT NOT NULL,
                zone TEXT NOT NULL,
                distance_km REAL,
                calories_kcal REAL,
                avg_heart_rate_bpm INTEGER,
                notes TEXT
              );
              CREATE TABLE daily_activities (
                day_key TEXT PRIMARY KEY NOT NULL,
                date_ms INTEGER NOT NULL,
                steps INTEGER NOT NULL DEFAULT 0,
                active_calories_kcal REAL NOT NULL DEFAULT 0.0,
                step_goal INTEGER NOT NULL DEFAULT 10000,
                source TEXT NOT NULL DEFAULT 'manual'
              );
              CREATE TABLE health_snapshots (
                id TEXT PRIMARY KEY NOT NULL,
                date_ms INTEGER NOT NULL,
                sleep_total_hours REAL,
                sleep_deep_hours REAL,
                sleep_rem_hours REAL,
                sleep_efficiency_percent REAL,
                hrv_rmssd_ms REAL,
                hrv_recorded_at_ms INTEGER,
                resting_heart_rate_bpm INTEGER,
                steps INTEGER,
                active_energy_kcal REAL,
                source TEXT NOT NULL,
                synced_at_ms INTEGER NOT NULL
              );
              PRAGMA user_version = 3;
            ''');

            // Seed v1/v2 records.
            rawDb.execute(
              "INSERT INTO exercises (id, name, movement_pattern, equipment) VALUES ('ex_squat', 'Back Squat', 'squat', 'barbell');",
            );
            rawDb.execute(
              "INSERT INTO workout_routines (id, name) VALUES ('r_v3', 'V3 Split');",
            );
            rawDb.execute(
              "INSERT INTO routine_exercises (routine_id, exercise_id, order_index, superset_group_id) VALUES ('r_v3', 'ex_squat', 0, 'ss_v3');",
            );
            rawDb.execute(
              "INSERT INTO workout_sessions (id, name, started_at_ms, ended_at_ms, routine_id) VALUES ('s_v3', 'V3 Legs', 1700000000000, 1700003600000, 'r_v3');",
            );
            rawDb.execute(
              "INSERT INTO logged_sets (id, session_id, exercise_id, order_index, set_type, weight_kg, reps, is_completed, completed_at_ms, superset_group_id) VALUES ('set_v3', 's_v3', 'ex_squat', 0, 'working', 140.0, 5, 1, 1700001000000, 'ss_v3');",
            );

            // Seed v3 holistic records.
            rawDb.execute(
              "INSERT INTO nutrition_entries (id, logged_at_ms, meal_type, name, calories_kcal, protein_g, carbs_g, fat_g) VALUES ('n_v3', 1700000000000, 'lunch', 'Salmon Bowl', 720, 48, 65, 28);",
            );
            rawDb.execute(
              "INSERT INTO body_weight_logs (id, logged_at_ms, weight_kg, body_fat_percent) VALUES ('bw_v3', 1700000000000, 81.2, 13.5);",
            );
            rawDb.execute(
              "INSERT INTO cardio_sessions (id, started_at_ms, duration_seconds, modality, zone, distance_km) VALUES ('c_v3', 1700000000000, 1800, 'run', 'zone2Aerobic', 5.2);",
            );
          },
        ),
      );
      addTearDown(migratedDb.close);

      // Verify schemaVersion and SQLite PRAGMA user_version are 4.
      expect(migratedDb.schemaVersion, 4);
      final userVersionRow =
          await migratedDb.customSelect('PRAGMA user_version').getSingle();
      expect(userVersionRow.read<int>('user_version'), 4);

      // Verify v1-v2 data survived intact.
      final workoutRepo = DriftWorkoutRepository(migratedDb);
      final routines = await workoutRepo.watchRoutines().first;
      expect(routines.single.id, 'r_v3');
      expect(routines.single.exercises.single.supersetGroupId, 'ss_v3');

      final session = await workoutRepo.getSessionById('s_v3');
      expect(session!.sets.single.weightKg, 140.0);
      expect(session.sets.single.supersetGroupId, 'ss_v3');

      // Verify v3 data survived intact.
      final nutritionRepo = DriftNutritionRepository(migratedDb);
      final meals = await nutritionRepo.watchAllEntries().first;
      expect(meals.single.id, 'n_v3');
      expect(meals.single.proteinG, 48.0);

      final bodyRepo = DriftBodyMetricsRepository(migratedDb);
      final weights = await bodyRepo.watchWeightLogs().first;
      expect(weights.single.weightKg, 81.2);

      final cardioRepo = DriftCardioRepository(migratedDb);
      final cardio = await cardioRepo.watchCardioSessions().first;
      expect(cardio.single.distanceKm, 5.2);

      // Verify all 3 new Phase 4 tables exist and work cleanly.
      final mobilityRepo = DriftMobilityRepository(migratedDb);
      await mobilityRepo.upsertJointCheckIn(
        JointPainCheckIn(
          id: 'jp_v4',
          loggedAt: DateTime.utc(2026, 12, 23),
          joint: JointArea.hip,
          severity: 2,
          notes: 'Tight after squats',
        ),
      );
      await mobilityRepo.recordDrillCompletion(
        MobilityDrillCompletion(
          id: 'dc_v4',
          drillId: 'drill_90_90',
          completedAt: DateTime.utc(2026, 12, 23, 9),
        ),
      );

      expect((await mobilityRepo.watchJointCheckIns().first).single.id, 'jp_v4');
      expect(
        (await mobilityRepo.watchDrillCompletions().first).single.drillId,
        'drill_90_90',
      );

      final prefs = SharedPrefsPreferencesRepository.inMemory();
      addTearDown(prefs.dispose);
      final backupRepo = JsonBackupRepository(
        db: migratedDb,
        preferencesRepository: prefs,
      );
      final syncAdapter = LocalCloudSyncAdapter(
        db: migratedDb,
        backupRepository: backupRepo,
      );
      addTearDown(syncAdapter.dispose);

      await syncAdapter.configure(
        const CloudSyncConfig(
          enabled: true,
          backendName: 'Supabase',
          projectUrl: 'https://strive.supabase.co',
        ),
      );
      final synced = await syncAdapter.syncNow();
      expect(synced.state, SyncState.synced);
      expect(synced.cursor, isNotNull);
    });
  });

  group('DriftMobilityRepository CRUD & streams', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('supports full CRUD and reactive updates ordered newest first',
        () async {
      final repo = bundle.mobilityRepository;
      final checkInEvents = <List<JointPainCheckIn>>[];
      final sub = repo.watchJointCheckIns().listen(checkInEvents.add);
      addTearDown(sub.cancel);

      final older = JointPainCheckIn(
        id: 'jp_1',
        loggedAt: DateTime.utc(2026, 12, 20),
        joint: JointArea.shoulder,
        severity: 3,
        notes: 'Front delt pinch',
      );
      final newer = JointPainCheckIn(
        id: 'jp_2',
        loggedAt: DateTime.utc(2026, 12, 22),
        joint: JointArea.wrist,
        severity: 1,
      );

      await repo.upsertJointCheckIn(older);
      await repo.upsertJointCheckIn(newer);
      await Future<void>.delayed(const Duration(milliseconds: 25));

      final list = await repo.watchJointCheckIns().first;
      expect(list.map((e) => e.id).toList(), ['jp_2', 'jp_1']);

      // Update existing entry.
      await repo.upsertJointCheckIn(older.copyWith(severity: 1, notes: 'Better'));
      final updated = await repo.watchJointCheckIns().first;
      expect(updated.last.severity, 1);
      expect(updated.last.notes, 'Better');

      // Delete entry.
      await repo.deleteJointCheckIn('jp_2');
      final afterDelete = await repo.watchJointCheckIns().first;
      expect(afterDelete.map((e) => e.id).toList(), ['jp_1']);
      expect(checkInEvents.length, greaterThanOrEqualTo(2));

      // Drill completions CRUD.
      await repo.recordDrillCompletion(
        MobilityDrillCompletion(
          id: 'dc_1',
          drillId: 'thoracic_open_book',
          completedAt: DateTime.utc(2026, 12, 21),
        ),
      );
      await repo.recordDrillCompletion(
        MobilityDrillCompletion(
          id: 'dc_2',
          drillId: 'ankle_dorsiflexion',
          completedAt: DateTime.utc(2026, 12, 23),
        ),
      );

      final completions = await repo.watchDrillCompletions().first;
      expect(completions.map((e) => e.id).toList(), ['dc_2', 'dc_1']);

      await repo.deleteDrillCompletion('dc_2');
      final remaining = await repo.watchDrillCompletions().first;
      expect(remaining.map((e) => e.id).toList(), ['dc_1']);
    });
  });

  group('LocalCloudSyncAdapter', () {
    test('configure, deterministic syncNow cursor advance, persistence & disconnect',
        () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final prefs = SharedPrefsPreferencesRepository.inMemory();
      addTearDown(prefs.dispose);
      final backupRepo = JsonBackupRepository(
        db: db,
        preferencesRepository: prefs,
      );

      var tick = 0;
      DateTime fakeClock() {
        tick += 1;
        return DateTime.utc(2026, 12, 23, 12, 0, tick);
      }

      final adapter = LocalCloudSyncAdapter(
        db: db,
        backupRepository: backupRepo,
        deviceId: 'test-device',
        clock: fakeClock,
      );
      addTearDown(adapter.dispose);

      // Initial immediate emit is offline-only.
      final initial = await adapter.watchStatus().first;
      expect(initial.state, SyncState.offlineOnly);

      // Calling syncNow while offline stays offlineOnly.
      final offlineSync = await adapter.syncNow();
      expect(offlineSync.state, SyncState.offlineOnly);
      expect(offlineSync.cursor, isNull);

      // Rejects non-HTTPS URLs.
      expect(
        () => adapter.configure(
          const CloudSyncConfig(
            enabled: true,
            backendName: 'Supabase',
            projectUrl: 'http://insecure.example.com',
          ),
        ),
        throwsA(isA<FormatException>()),
      );

      // Accepts valid HTTPS URL.
      await adapter.configure(
        const CloudSyncConfig(
          enabled: true,
          backendName: 'Supabase',
          projectUrl: 'https://demo.supabase.co',
          userEmail: 'coach@strive.app',
          autoSyncOnFinish: true,
        ),
      );
      expect((await adapter.getStatus()).state, SyncState.idle);

      // Deterministic cursor advancement across successive syncNow calls.
      final firstSync = await adapter.syncNow();
      expect(firstSync.state, SyncState.synced);
      expect(firstSync.cursor!.cursorToken, 'v4_seq1');
      expect(firstSync.cursor!.schemaVersion, 4);
      expect(firstSync.cursor!.deviceId, 'test-device');

      final secondSync = await adapter.syncNow();
      expect(secondSync.state, SyncState.synced);
      expect(secondSync.cursor!.cursorToken, 'v4_seq2');
      expect(
        secondSync.cursor!.lastSyncedAt.isAfter(firstSync.cursor!.lastSyncedAt),
        isTrue,
      );

      // Reloaded adapter restores persisted config & cursor from sync_metadata.
      final reloaded = LocalCloudSyncAdapter(
        db: db,
        backupRepository: backupRepo,
        deviceId: 'test-device',
        clock: fakeClock,
      );
      addTearDown(reloaded.dispose);
      final restoredStatus = await reloaded.getStatus();
      expect(restoredStatus.state, SyncState.synced);
      expect(restoredStatus.cursor?.cursorToken, 'v4_seq2');
      expect(restoredStatus.config.projectUrl, 'https://demo.supabase.co');

      // Disconnect clears state cleanly back to offline-only.
      await reloaded.disconnect();
      final disconnected = await reloaded.getStatus();
      expect(disconnected.state, SyncState.offlineOnly);
      expect(disconnected.config.enabled, isFalse);
      expect(disconnected.cursor, isNull);
    });

    test('detects conflicts and resolves via keepLocal, keepRemote, and mergeNewest',
        () async {
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      await bundle.cloudSyncAdapter.configure(
        const CloudSyncConfig(
          enabled: true,
          backendName: 'Supabase',
          projectUrl: 'https://sync.supabase.co',
        ),
      );

      // Seed local check-in (older timestamp) + another local-only check-in.
      await bundle.mobilityRepository.upsertJointCheckIn(
        JointPainCheckIn(
          id: 'jp_shared',
          loggedAt: DateTime.utc(2026, 12, 20),
          joint: JointArea.shoulder,
          severity: 4,
          notes: 'Local older',
        ),
      );
      await bundle.mobilityRepository.upsertJointCheckIn(
        JointPainCheckIn(
          id: 'jp_local_only',
          loggedAt: DateTime.utc(2026, 12, 21),
          joint: JointArea.elbow,
          severity: 2,
          notes: 'Local only',
        ),
      );

      final baseBackupJson = await bundle.backupRepository.exportAllToJson();
      final remoteMap = jsonDecode(baseBackupJson) as Map<String, dynamic>;
      remoteMap['exportedAt'] = DateTime.utc(2026, 12, 23, 18).toIso8601String();
      remoteMap['jointPainCheckIns'] = [
        {
          'id': 'jp_shared',
          'loggedAtMs': DateTime.utc(2026, 12, 22).millisecondsSinceEpoch,
          'joint': JointArea.shoulder.name,
          'severity': 1,
          'notes': 'Remote newer',
        },
        {
          'id': 'jp_remote_only',
          'loggedAtMs': DateTime.utc(2026, 12, 23).millisecondsSinceEpoch,
          'joint': JointArea.ankle.name,
          'severity': 3,
          'notes': 'Remote only',
        },
      ];
      final remotePayload = jsonEncode(remoteMap);

      // 1. keepLocal leaves local data untouched.
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(remotePayload);
      final afterDetect = await bundle.cloudSyncAdapter.getStatus();
      expect(afterDetect.state, SyncState.conflict);
      expect(afterDetect.unresolvedConflictsCount, 1);

      final blockedSync = await bundle.cloudSyncAdapter.syncNow();
      expect(blockedSync.state, SyncState.conflict);

      final conflicts = await bundle.cloudSyncAdapter.watchConflicts().first;
      expect(conflicts.single.entityType, 'jointPainCheckIns');

      await bundle.cloudSyncAdapter.resolveConflict(
        conflicts.single.id,
        SyncResolutionStrategy.keepLocal,
      );
      final afterKeepLocal =
          await bundle.mobilityRepository.watchJointCheckIns().first;
      expect(
        afterKeepLocal.map((e) => e.id).toSet(),
        {'jp_shared', 'jp_local_only'},
      );
      expect(
        afterKeepLocal.firstWhere((e) => e.id == 'jp_shared').notes,
        'Local older',
      );
      expect((await bundle.cloudSyncAdapter.getStatus()).state, SyncState.idle);

      // 2. mergeNewest preserves both unique records and picks newer shared record.
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(remotePayload);
      await bundle.cloudSyncAdapter.resolveConflict(
        'conflict_jointPainCheckIns',
        SyncResolutionStrategy.mergeNewest,
      );
      final afterMerge =
          await bundle.mobilityRepository.watchJointCheckIns().first;
      expect(
        afterMerge.map((e) => e.id).toSet(),
        {'jp_shared', 'jp_local_only', 'jp_remote_only'},
      );
      expect(
        afterMerge.firstWhere((e) => e.id == 'jp_shared').notes,
        'Remote newer',
      );
      expect(
        afterMerge.firstWhere((e) => e.id == 'jp_shared').severity,
        1,
      );

      // 3. keepRemote replaces the conflicted collection with remote snapshot.
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(remotePayload);
      await bundle.cloudSyncAdapter.resolveConflict(
        'conflict_jointPainCheckIns',
        SyncResolutionStrategy.keepRemote,
      );
      final afterKeepRemote =
          await bundle.mobilityRepository.watchJointCheckIns().first;
      expect(
        afterKeepRemote.map((e) => e.id).toSet(),
        {'jp_shared', 'jp_remote_only'},
      );
      // 4. Unresolved conflicts are never masked as synced by a matching snapshot.
      final matchingLocal = await bundle.backupRepository.exportAllToJson();
      final diverged = jsonDecode(matchingLocal) as Map<String, dynamic>;
      diverged['jointPainCheckIns'] = <Map<String, dynamic>>[];
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(
        jsonEncode(diverged),
      );
      expect((await bundle.cloudSyncAdapter.getStatus()).state, SyncState.conflict);
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(matchingLocal);
      final afterMatching = await bundle.cloudSyncAdapter.getStatus();
      expect(afterMatching.state, SyncState.conflict);
      expect(afterMatching.unresolvedConflictsCount, greaterThan(0));

      // 5. keepRemote clears local collection when key is absent in older remote payload.
      final legacyRemote = jsonDecode(matchingLocal) as Map<String, dynamic>;
      legacyRemote.remove('jointPainCheckIns');
      await bundle.cloudSyncAdapter.recordRemoteSnapshotForMerge(
        jsonEncode(legacyRemote),
      );
      await bundle.cloudSyncAdapter.resolveConflict(
        'conflict_jointPainCheckIns',
        SyncResolutionStrategy.keepRemote,
      );
      expect(await bundle.mobilityRepository.watchJointCheckIns().first, isEmpty);

      // 6. SupabaseDataLayerBundle cleans up cleanly on invalid URL.
      await expectLater(
        SupabaseDataLayerBundle.openInMemory(
          config: const SupabaseConnectionConfig(
            projectUrl: 'http://invalid-insecure.supabase.co',
            anonKey: 'anon',
          ),
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('SupabaseDataLayerBundle 1-line swap seam', () {
    test('wires all 11 contracts with pre-configured Supabase sync adapter',
        () async {
      final bundle = await SupabaseDataLayerBundle.openInMemory(
        config: const SupabaseConnectionConfig(
          projectUrl: 'https://strive-test.supabase.co',
          anonKey: 'anon-test-key',
          userEmail: 'athlete@strive.app',
          autoSyncOnFinish: true,
        ),
      );
      addTearDown(bundle.dispose);

      // Verify all 11 repository/service contracts are functional.
      expect(await bundle.anatomyRepository.getMuscleGroups(), hasLength(11));
      expect(await bundle.anatomyRepository.getSubMuscles(), hasLength(28));
      expect(await bundle.workoutRepository.watchRoutines().first, hasLength(3));
      expect(
        (await bundle.preferencesRepository.getPreferences()).weightUnit,
        WeightUnit.kg,
      );
      expect(await bundle.gamificationRepository.watchTotalXp().first, 0);
      expect(
        await bundle.nutritionRepository.getMacroTargets(),
        MacroTargets.defaults,
      );
      expect(await bundle.bodyMetricsRepository.watchWeightLogs().first, isEmpty);
      expect(await bundle.cardioRepository.watchCardioSessions().first, isEmpty);
      expect(await bundle.healthSyncService.isAvailable(), isFalse);
      expect(await bundle.mobilityRepository.watchJointCheckIns().first, isEmpty);

      final syncStatus = await bundle.cloudSyncAdapter.getStatus();
      expect(syncStatus.state, SyncState.idle);
      expect(syncStatus.config.enabled, isTrue);
      expect(syncStatus.config.backendName, 'Supabase');
      expect(syncStatus.config.projectUrl, 'https://strive-test.supabase.co');
      expect(syncStatus.config.userEmail, 'athlete@strive.app');
      expect(syncStatus.config.autoSyncOnFinish, isTrue);

      final exported = await bundle.backupRepository.exportAllToJson();
      final decoded = jsonDecode(exported) as Map<String, dynamic>;
      expect(decoded['backupVersion'], 4);
    });
  });

  group('Phase 4 providers', () {
    test('reactive stream providers wire cleanly via ProviderScope overrides',
        () async {
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      final container = ProviderContainer(
        overrides: [
          mobilityRepositoryProvider
              .overrideWithValue(bundle.mobilityRepository),
          cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
        ],
      );
      addTearDown(container.dispose);

      final initialCheckIns = await container.read(jointPainCheckInsProvider.future);
      expect(initialCheckIns, isEmpty);

      final initialCompletions =
          await container.read(mobilityDrillCompletionsProvider.future);
      expect(initialCompletions, isEmpty);

      final initialSync = await container.read(cloudSyncStatusProvider.future);
      expect(initialSync.state, SyncState.offlineOnly);

      final initialConflicts =
          await container.read(cloudSyncConflictsProvider.future);
      expect(initialConflicts, isEmpty);
    });
  });

  group('JsonBackupRepository v1/v2/v3 -> v4 compatibility & v4 roundtrip', () {
    test('imports v1 legacy myoforge payload into v4 DB with empty Phase 4 sets',
        () async {
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);

      final v1Payload = jsonEncode({
        'app': 'myoforge',
        'backupVersion': 1,
        'routines': [
          {
            'id': 'v1_r',
            'name': 'V1 Legacy',
            'exercises': [
              {'exerciseId': 'ex_flat_barbell_bench', 'orderIndex': 0},
            ],
          },
        ],
      });

      await target.backupRepository.importFromJson(v1Payload);
      final routines = await target.workoutRepository.watchRoutines().first;
      expect(routines.single.id, 'v1_r');
      expect(await target.mobilityRepository.watchJointCheckIns().first, isEmpty);
      expect(
        await target.mobilityRepository.watchDrillCompletions().first,
        isEmpty,
      );
    });

    test('imports v2 and v3 strive payloads into v4 DB cleanly', () async {
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);

      final v2Payload = jsonEncode({
        'app': 'strive',
        'backupVersion': 2,
        'sessions': [
          {
            'id': 'v2_s',
            'name': 'V2 Upper',
            'startedAtMs': DateTime.utc(2026, 12, 10).millisecondsSinceEpoch,
            'sets': [
              {
                'id': 'v2_set',
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'setType': 'working',
                'weightKg': 85.0,
                'reps': 8,
                'isCompleted': true,
                'supersetGroupId': 'ss_2',
              },
            ],
          },
        ],
      });
      await target.backupRepository.importFromJson(v2Payload);
      expect(
        (await target.workoutRepository.getSessionById('v2_s'))!
            .sets
            .single
            .supersetGroupId,
        'ss_2',
      );
      expect(await target.mobilityRepository.watchJointCheckIns().first, isEmpty);

      final v3Payload = jsonEncode({
        'app': 'strive',
        'backupVersion': 3,
        'nutritionEntries': [
          {
            'id': 'v3_meal',
            'loggedAtMs': DateTime.utc(2026, 12, 15).millisecondsSinceEpoch,
            'mealType': 'dinner',
            'name': 'Steak & potatoes',
            'caloriesKcal': 800,
            'proteinG': 58,
            'carbsG': 60,
            'fatG': 32,
          },
        ],
      });
      await target.backupRepository.importFromJson(v3Payload);
      expect(
        (await target.nutritionRepository.watchAllEntries().first).single.id,
        'v3_meal',
      );
      expect(
        await target.mobilityRepository.watchDrillCompletions().first,
        isEmpty,
      );
    });

    test('exports and imports v4 payload preserving Phase 1, 2, 3 & 4 datasets',
        () async {
      expect(JsonBackupRepository.currentBackupVersion, 4);

      final source = await DataLayerBundle.openInMemory();
      addTearDown(source.dispose);

      final day = DateTime.utc(2026, 12, 23);

      // Phase 1 & 2
      await source.anatomyRepository.upsertCustomExercise(
        const Exercise(
          id: 'ex_custom_p4',
          name: 'Custom Face Pull',
          movementPattern: MovementPattern.horizontalPull,
          equipment: EquipmentType.cable,
          muscleWeights: [
            ExerciseMuscleWeight(
              subMuscleId: AnatomyIds.rearDelt,
              weightFactor: 1.0,
              role: MuscleRole.primary,
            ),
          ],
          isCustom: true,
        ),
      );
      await source.workoutRepository.saveRoutine(
        const WorkoutRoutine(
          id: 'r_p4',
          name: 'P4 Routine',
          exercises: [
            RoutineExercise(
              exerciseId: 'ex_custom_p4',
              orderIndex: 0,
              supersetGroupId: 'ss_p4',
            ),
          ],
        ),
      );
      final session = await source.workoutRepository.startSession(
        name: 'P4 Push',
        routineId: 'r_p4',
        startedAt: day,
      );
      await source.workoutRepository.upsertSet(
        LoggedSet(
          id: 'set_p4',
          sessionId: session.id,
          exerciseId: 'ex_custom_p4',
          orderIndex: 0,
          setType: SetType.working,
          weightKg: 35.0,
          reps: 15,
          isCompleted: true,
          completedAt: day.add(const Duration(minutes: 5)),
          supersetGroupId: 'ss_p4',
        ),
      );
      await source.gamificationRepository.addXpEvent(
        XpEvent(
          id: 'xp_p4_mob',
          type: XpEventType.mobilitySession,
          amount: 40,
          description: 'Mobility warmup complete',
          createdAt: day,
          sessionId: session.id,
        ),
      );
      await source.gamificationRepository.addXpEvent(
        XpEvent(
          id: 'xp_p4_quest',
          type: XpEventType.weeklyQuest,
          amount: 200,
          description: 'Weekly quest complete',
          createdAt: day.add(const Duration(minutes: 10)),
        ),
      );

      // Phase 3
      await source.nutritionRepository.upsertEntry(
        NutritionEntry(
          id: 'n_p4',
          loggedAt: day,
          mealType: MealType.breakfast,
          name: 'Eggs & toast',
          caloriesKcal: 520,
          proteinG: 36,
          carbsG: 40,
          fatG: 22,
        ),
      );
      await source.bodyMetricsRepository.upsertWeightLog(
        BodyWeightLog(id: 'bw_p4', loggedAt: day, weightKg: 77.5),
      );
      await source.cardioRepository.upsertCardioSession(
        CardioSession(
          id: 'c_p4',
          startedAt: day,
          durationSeconds: 1200,
          modality: CardioModality.cycle,
          zone: CardioZone.zone2Aerobic,
          distanceKm: 8.5,
        ),
      );
      await source.healthSyncService.saveManualSnapshot(
        HealthReadinessSnapshot(
          id: 'hs_p4',
          date: day,
          sleep: const SleepSummary(totalHours: 8.0),
          source: HealthPlatform.manualOnly,
          syncedAt: day,
        ),
      );

      // Phase 4
      final checkIn = JointPainCheckIn(
        id: 'jp_p4',
        loggedAt: day,
        joint: JointArea.lowerBack,
        severity: 2,
        notes: 'Mild morning stiffness',
      );
      final completion = MobilityDrillCompletion(
        id: 'dc_p4',
        drillId: 'cat_cow',
        completedAt: day.add(const Duration(minutes: 2)),
      );
      await source.mobilityRepository.upsertJointCheckIn(checkIn);
      await source.mobilityRepository.recordDrillCompletion(completion);

      final exported = await source.backupRepository.exportAllToJson();
      final decoded = jsonDecode(exported) as Map<String, dynamic>;
      expect(decoded['backupVersion'], 4);
      expect(decoded['app'], 'strive');

      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);
      await target.backupRepository.importFromJson(exported);

      final restoredRoutine =
          (await target.workoutRepository.watchRoutines().first)
              .firstWhere((r) => r.id == 'r_p4');
      expect(
        restoredRoutine.exercises.single.supersetGroupId,
        'ss_p4',
      );
      final xpTypes = (await target.gamificationRepository.getXpEvents())
          .map((e) => e.type)
          .toSet();
      expect(xpTypes, containsAll([XpEventType.mobilitySession, XpEventType.weeklyQuest]));
      expect(
        (await target.nutritionRepository.watchAllEntries().first).single.id,
        'n_p4',
      );
      expect(
        (await target.bodyMetricsRepository.watchWeightLogs().first).single.weightKg,
        77.5,
      );
      expect(
        (await target.cardioRepository.watchCardioSessions().first).single.distanceKm,
        8.5,
      );
      expect(
        (await target.healthSyncService.watchSnapshots().first).single.id,
        'hs_p4',
      );
      expect(
        (await target.mobilityRepository.watchJointCheckIns().first).single,
        equals(checkIn),
      );
      expect(
        (await target.mobilityRepository.watchDrillCompletions().first).single,
        equals(completion),
      );
    });
  });
}
