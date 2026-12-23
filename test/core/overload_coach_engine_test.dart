import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/data/database/app_database.dart';
import 'package:myoforge/core/data/repositories/drift_workout_repository.dart';
import 'package:myoforge/core/data/repositories/json_backup_repository.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/overload_coach_engine.dart';
import 'package:myoforge/core/domain/engines/xp_rank_engine.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/overload_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  const engine = OverloadCoachEngine();
  final fixedNow = DateTime.utc(2026, 12, 22, 12);

  const benchExercise = Exercise(
    id: 'ex_flat_barbell_bench',
    name: 'Flat Barbell Bench Press',
    movementPattern: MovementPattern.horizontalPush,
    equipment: EquipmentType.barbell,
    muscleWeights: [
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.midChest,
        weightFactor: 1.0,
        role: MuscleRole.primary,
      ),
    ],
  );

  const squatExercise = Exercise(
    id: 'ex_barbell_back_squat',
    name: 'Barbell Back Squat',
    movementPattern: MovementPattern.squat,
    equipment: EquipmentType.barbell,
    muscleWeights: [
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.vastusLateralis,
        weightFactor: 1.0,
        role: MuscleRole.primary,
      ),
    ],
  );

  const dbCurlExercise = Exercise(
    id: 'ex_incline_db_curl',
    name: 'Incline DB Curl',
    movementPattern: MovementPattern.isolation,
    equipment: EquipmentType.dumbbell,
    muscleWeights: [
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.bicepsLong,
        weightFactor: 1.0,
        role: MuscleRole.primary,
      ),
    ],
  );

  LoggedSet makeSet({
    required String id,
    String sessionId = 's1',
    String exerciseId = 'ex_flat_barbell_bench',
    int orderIndex = 0,
    SetType setType = SetType.working,
    required double weightKg,
    required int reps,
    double? rpe,
    bool isPerArm = false,
    bool isCompleted = true,
    DateTime? completedAt,
    String? supersetGroupId,
  }) {
    return LoggedSet(
      id: id,
      sessionId: sessionId,
      exerciseId: exerciseId,
      orderIndex: orderIndex,
      setType: setType,
      weightKg: weightKg,
      reps: reps,
      rpe: rpe,
      isPerArm: isPerArm,
      isCompleted: isCompleted,
      completedAt: completedAt ?? fixedNow,
      supersetGroupId: supersetGroupId,
    );
  }

  group('OverloadCoachEngine - Epley e1RM', () {
    test('handles zero, negative, single-rep, and multi-rep edge cases', () {
      expect(engine.computeE1rm(0, 10), 0.0);
      expect(engine.computeE1rm(100, 0), 0.0);
      expect(engine.computeE1rm(-50, 5), 0.0);
      expect(engine.computeE1rm(100, -3), 0.0);
      expect(engine.computeE1rm(120, 1), 120.0);
      expect(engine.computeE1rm(100, 5), closeTo(116.6667, 0.001));
      expect(engine.computeE1rm(100, 10), closeTo(133.3333, 0.001));
      expect(engine.computeE1rm(100, 12), closeTo(140.0, 0.001));
    });
  });

  group('OverloadCoachEngine - double progression', () {
    test('returns startFresh when no working sets exist', () {
      final rec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(
            id: 'w1',
            setType: SetType.warmup,
            weightKg: 40,
            reps: 10,
          ),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );

      expect(rec.action, OverloadAction.startFresh);
      expect(rec.suggestedWeightKg, 0.0);
      expect(rec.suggestedRepsMin, 8);
      expect(rec.suggestedRepsMax, 12);
    });

    test('increases load when all sets hit top of range at RPE <= 8.0', () {
      final benchRec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(id: '1', weightKg: 80, reps: 12, rpe: 7.5),
          makeSet(id: '2', weightKg: 80, reps: 12, rpe: 8.0),
          makeSet(id: '3', weightKg: 80, reps: 12, rpe: 8.0),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(benchRec.action, OverloadAction.increaseLoad);
      expect(benchRec.suggestedWeightKg, 82.5);
      expect(benchRec.incrementKg, 2.5);
      expect(benchRec.suggestedRepsMin, 8);

      final squatRec = engine.recommendNextSession(
        exercise: squatExercise,
        previousSets: [
          makeSet(
            id: 'sq1',
            exerciseId: squatExercise.id,
            weightKg: 100,
            reps: 10,
            rpe: null,
          ),
        ],
        targetRepsMin: 6,
        targetRepsMax: 10,
        now: fixedNow,
      );
      expect(squatRec.action, OverloadAction.increaseLoad);
      expect(squatRec.suggestedWeightKg, 105.0);
      expect(squatRec.incrementKg, 5.0);

      final dbRec = engine.recommendNextSession(
        exercise: dbCurlExercise,
        previousSets: [
          makeSet(
            id: 'c1',
            exerciseId: dbCurlExercise.id,
            weightKg: 14,
            reps: 12,
            rpe: 8.0,
          ),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(dbRec.action, OverloadAction.increaseLoad);
      expect(dbRec.suggestedWeightKg, 16.0);
    });

    test('holds load when all sets hit top of range but RPE is 9.0', () {
      final rec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(id: '1', weightKg: 80, reps: 12, rpe: 8.5),
          makeSet(id: '2', weightKg: 80, reps: 12, rpe: 9.0),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(rec.action, OverloadAction.holdConsolidate);
      expect(rec.suggestedWeightKg, 80.0);
      expect(rec.rationale, contains('9'));
    });

    test('recommends addReps when sets are mid-range', () {
      final rec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(id: '1', weightKg: 80, reps: 10, rpe: 8.0),
          makeSet(id: '2', weightKg: 80, reps: 9, rpe: 8.5),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(rec.action, OverloadAction.addReps);
      expect(rec.suggestedWeightKg, 80.0);
      expect(rec.suggestedRepsMin, 10);
      expect(rec.suggestedRepsMax, 12);
    });

    test('holds load on fatigue (RPE >= 9.5) or reps below target min', () {
      final fatigueRec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(id: '1', weightKg: 80, reps: 10, rpe: 9.5),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(fatigueRec.action, OverloadAction.holdConsolidate);
      expect(fatigueRec.rationale.toLowerCase(), contains('fatigue'));

      final lowRepsRec = engine.recommendNextSession(
        exercise: benchExercise,
        previousSets: [
          makeSet(id: '1', weightKg: 80, reps: 6, rpe: 8.0),
        ],
        targetRepsMin: 8,
        targetRepsMax: 12,
        now: fixedNow,
      );
      expect(lowRepsRec.action, OverloadAction.holdConsolidate);
      expect(lowRepsRec.suggestedWeightKg, 80.0);
    });
  });

  group('OverloadCoachEngine - PR detection & XP', () {
    test('detects all 4 PR types and ignores warmup/incomplete/zero sets', () {
      final history = [
        makeSet(id: 'h1', weightKg: 100, reps: 5, isCompleted: true),
        makeSet(id: 'h2', weightKg: 80, reps: 8, isCompleted: true),
      ];

      // Warmup must never trigger PRs even if heavier.
      expect(
        engine.detectPersonalRecords(
          candidate: makeSet(
            id: 'w',
            setType: SetType.warmup,
            weightKg: 140,
            reps: 10,
          ),
          historicalSets: history,
          now: fixedNow,
        ),
        isEmpty,
      );

      // Incomplete set must never trigger PRs.
      expect(
        engine.detectPersonalRecords(
          candidate: makeSet(
            id: 'inc',
            weightKg: 140,
            reps: 10,
            isCompleted: false,
          ),
          historicalSets: history,
          now: fixedNow,
        ),
        isEmpty,
      );

      // Zero weight or reps ignored.
      expect(
        engine.detectPersonalRecords(
          candidate: makeSet(id: 'z', weightKg: 0, reps: 10),
          historicalSets: history,
          now: fixedNow,
        ),
        isEmpty,
      );

      // Weight PR + Volume PR + e1RM PR (105 x 7 = 735 kg > max 640 kg & 100 x 5)
      final heavyPrs = engine.detectPersonalRecords(
        candidate: makeSet(id: 'c1', weightKg: 105, reps: 7),
        historicalSets: history,
        now: fixedNow,
      );
      expect(
        heavyPrs.map((p) => p.type).toSet(),
        {PrType.weight, PrType.volume, PrType.e1rm},
      );

      // Rep PR at same weight (80 x 9 beats 80 x 8 & 100 x 5? No, volume 720 > 640!)
      final repPrs = engine.detectPersonalRecords(
        candidate: makeSet(id: 'c2', weightKg: 80, reps: 9),
        historicalSets: history,
        now: fixedNow,
      );
      expect(
        repPrs.map((p) => p.type).toSet(),
        {PrType.reps, PrType.volume},
      );
    });

    test('XpRankEngine preserves basePrBonusXp=100 and adds perSetPrBonusXp=25',
        () {
      const xpEngine = XpRankEngine();
      expect(XpRankEngine.basePrBonusXp, 100);
      expect(XpRankEngine.perSetPrBonusXp, 25);
      expect(xpEngine.calculatePrBonusXp(prCount: 0), 0);
      expect(xpEngine.calculatePrBonusXp(prCount: 1, streakWeeks: 0), 25);
      expect(xpEngine.calculatePrBonusXp(prCount: 2, streakWeeks: 4), 60); // 50 * 1.2
    });
  });

  group('OverloadCoachEngine - plate calculator', () {
    test('computes exact stacks in kg and lb', () {
      final kg100 = engine.computePlateBreakdown(
        targetWeight: 100,
        unit: WeightUnit.kg,
      );
      expect(kg100.isExact, isTrue);
      expect(kg100.achievableTotal, 100.0);
      expect(kg100.platesPerSide, const [
        PlateCount(plateWeight: 25, countPerSide: 1),
        PlateCount(plateWeight: 15, countPerSide: 1),
      ]);

      final kgMicro = engine.computePlateBreakdown(
        targetWeight: 62.5,
        unit: WeightUnit.kg,
      );
      expect(kgMicro.isExact, isTrue);
      expect(kgMicro.platesPerSide, const [
        PlateCount(plateWeight: 20, countPerSide: 1),
        PlateCount(plateWeight: 1.25, countPerSide: 1),
      ]);

      final lb225 = engine.computePlateBreakdown(
        targetWeight: 225,
        unit: WeightUnit.lb,
      );
      expect(lb225.isExact, isTrue);
      expect(lb225.achievableTotal, 225.0);
      expect(lb225.platesPerSide, const [
        PlateCount(plateWeight: 45, countPerSide: 2),
      ]);
    });

    test('reports remainder warning for un-loadable and sub-bar weights', () {
      final kgOdd = engine.computePlateBreakdown(
        targetWeight: 101,
        unit: WeightUnit.kg,
      );
      expect(kgOdd.isExact, isFalse);
      expect(kgOdd.achievableTotal, 100.0);
      expect(kgOdd.remainder, closeTo(1.0, 0.001));

      final lbOdd = engine.computePlateBreakdown(
        targetWeight: 137,
        unit: WeightUnit.lb,
      );
      expect(lbOdd.isExact, isFalse);
      expect(lbOdd.achievableTotal, 135.0);
      expect(lbOdd.remainder, closeTo(2.0, 0.001));

      final belowBar = engine.computePlateBreakdown(
        targetWeight: 15,
        unit: WeightUnit.kg,
      );
      expect(belowBar.isBelowBar, isTrue);
      expect(belowBar.isExact, isFalse);
      expect(belowBar.platesPerSide, isEmpty);
    });

    test('assigns superset labels only to groups with >= 2 exercises', () {
      final labels = engine.computeSupersetLabels(
        exerciseOrder: const ['e1', 'e2', 'e3', 'e4', 'e5'],
        supersetGroupByExercise: const {
          'e1': 'g1',
          'e2': 'g1',
          'e3': 'orphan',
          'e4': 'g2',
          'e5': 'g2',
        },
      );
      expect(labels, const {
        'e1': 'A1',
        'e2': 'A2',
        'e4': 'B1',
        'e5': 'B2',
      });
    });
  });

  group('Drift v1 -> v2 schema migration & getCompletedSetsForExercise', () {
    test('migrates existing v1 data cleanly with supersetGroupId == null',
        () async {
      final migratedDb = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            // Recreate exact v1 schema (no superset_group_id columns).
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
                notes TEXT
              );
              CREATE TABLE xp_events (
                id TEXT PRIMARY KEY NOT NULL,
                type TEXT NOT NULL,
                amount INTEGER NOT NULL,
                description TEXT NOT NULL,
                created_at_ms INTEGER NOT NULL,
                session_id TEXT REFERENCES workout_sessions(id) ON DELETE SET NULL
              );
              PRAGMA user_version = 1;
            ''');

            // Seed v1 rows.
            rawDb.execute(
              "INSERT INTO exercises (id, name, movement_pattern, equipment) VALUES ('ex_bench', 'Bench', 'horizontalPush', 'barbell');",
            );
            rawDb.execute(
              "INSERT INTO workout_routines (id, name) VALUES ('r1', 'Legacy Split');",
            );
            rawDb.execute(
              "INSERT INTO routine_exercises (routine_id, exercise_id, order_index) VALUES ('r1', 'ex_bench', 0);",
            );
            rawDb.execute(
              "INSERT INTO workout_sessions (id, name, started_at_ms, ended_at_ms, routine_id) VALUES ('s1', 'Legacy Session', 1700000000000, 1700003600000, 'r1');",
            );
            rawDb.execute(
              "INSERT INTO logged_sets (id, session_id, exercise_id, order_index, set_type, weight_kg, reps, is_completed, completed_at_ms) VALUES ('set1', 's1', 'ex_bench', 0, 'working', 80.0, 10, 1, 1700001000000);",
            );
          },
        ),
      );
      addTearDown(migratedDb.close);

      final repo = DriftWorkoutRepository(migratedDb);
      final routines = await repo.watchRoutines().first;
      expect(routines.length, 1);
      expect(routines.first.exercises.first.supersetGroupId, isNull);

      final session = await repo.getSessionById('s1');
      expect(session, isNotNull);
      expect(session!.sets.length, 1);
      expect(session.sets.first.weightKg, 80.0);
      expect(session.sets.first.supersetGroupId, isNull);

      // Ensure new v2 writes persist supersetGroupId.
      await repo.upsertSet(
        session.sets.first.copyWith(id: 'set2', orderIndex: 1, supersetGroupId: 'ss_a'),
      );
      final completed = await repo.getCompletedSetsForExercise('ex_bench');
      expect(completed.length, 2);
      expect(completed.first.supersetGroupId, 'ss_a');
    });

    test('getCompletedSetsForExercise orders newest first and excludes incomplete',
        () async {
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      final repo = bundle.workoutRepository;
      final session = await repo.startSession(
        name: 'Bench History',
        startedAt: DateTime.utc(2026, 12, 20),
      );
      await repo.upsertSet(makeSet(
        id: 'old_set',
        sessionId: session.id,
        weightKg: 80,
        reps: 8,
        completedAt: DateTime.utc(2026, 12, 20, 10),
      ));
      await repo.upsertSet(makeSet(
        id: 'new_set',
        sessionId: session.id,
        weightKg: 85,
        reps: 8,
        completedAt: DateTime.utc(2026, 12, 20, 11),
      ));
      await repo.upsertSet(makeSet(
        id: 'incomplete_set',
        sessionId: session.id,
        weightKg: 100,
        reps: 10,
        isCompleted: false,
      ));

      final results =
          await repo.getCompletedSetsForExercise('ex_flat_barbell_bench');
      expect(results.map((s) => s.id).toList(), ['new_set', 'old_set']);
    });
  });

  group('JsonBackupRepository v1 import & v2 roundtrip', () {
    test('imports legacy v1 myoforge payload cleanly into v2 repository',
        () async {
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);

      final v1Payload = jsonEncode({
        'app': 'myoforge',
        'backupVersion': 1,
        'routines': [
          {
            'id': 'legacy_r1',
            'name': 'Legacy MyoForge Split',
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
            'id': 'legacy_s1',
            'name': 'Legacy Push',
            'startedAtMs': 1700000000000,
            'endedAtMs': 1700003600000,
            'routineId': 'legacy_r1',
            'sets': [
              {
                'id': 'legacy_set1',
                'exerciseId': 'ex_flat_barbell_bench',
                'orderIndex': 0,
                'setType': 'working',
                'weightKg': 90.0,
                'reps': 8,
                'isCompleted': true,
                'completedAtMs': 1700001000000,
              },
            ],
          },
        ],
      });

      await target.backupRepository.importFromJson(v1Payload);

      final routines = await target.workoutRepository.watchRoutines().first;
      final restoredRoutine =
          routines.firstWhere((r) => r.id == 'legacy_r1');
      expect(restoredRoutine.exercises.first.supersetGroupId, isNull);

      final restoredSession =
          await target.workoutRepository.getSessionById('legacy_s1');
      expect(restoredSession, isNotNull);
      expect(restoredSession!.sets.first.weightKg, 90.0);
      expect(restoredSession.sets.first.supersetGroupId, isNull);
    });

    test('exports v3 strive payload and roundtrips supersetGroupId intact',
        () async {
      expect(JsonBackupRepository.currentBackupVersion, 3);

      final source = await DataLayerBundle.openInMemory();
      addTearDown(source.dispose);

      const routine = WorkoutRoutine(
        id: 'r_ss',
        name: 'Superset Upper',
        exercises: [
          RoutineExercise(
            exerciseId: 'ex_flat_barbell_bench',
            orderIndex: 0,
            supersetGroupId: 'ss_group_1',
          ),
          RoutineExercise(
            exerciseId: 'ex_barbell_row',
            orderIndex: 1,
            supersetGroupId: 'ss_group_1',
          ),
        ],
      );
      await source.workoutRepository.saveRoutine(routine);

      final session = await source.workoutRepository.startSession(
        name: 'SS Session',
        routineId: routine.id,
      );
      await source.workoutRepository.upsertSet(makeSet(
        id: 'ss_set_1',
        sessionId: session.id,
        exerciseId: 'ex_flat_barbell_bench',
        weightKg: 80,
        reps: 10,
        supersetGroupId: 'ss_group_1',
      ));

      final jsonStr = await source.backupRepository.exportAllToJson();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['app'], 'strive');
      expect(decoded['backupVersion'], 3);

      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);
      await target.backupRepository.importFromJson(jsonStr);

      final restoredRoutine = (await target.workoutRepository.watchRoutines().first)
          .firstWhere((r) => r.id == 'r_ss');
      expect(restoredRoutine.exercises[0].supersetGroupId, 'ss_group_1');
      expect(restoredRoutine.exercises[1].supersetGroupId, 'ss_group_1');

      final restoredSession =
          await target.workoutRepository.getSessionById(session.id);
      expect(restoredSession!.sets.first.supersetGroupId, 'ss_group_1');
    });

    test('rejects unsupported app id', () async {
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      expect(
        () => bundle.backupRepository
            .importFromJson('{"app": "other_app", "backupVersion": 2}'),
        throwsFormatException,
      );
    });
  });
}
