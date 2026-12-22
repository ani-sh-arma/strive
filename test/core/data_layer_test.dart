import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/data/database/app_database.dart';
import 'package:myoforge/core/data/repositories/shared_prefs_preferences_repository.dart';
import 'package:myoforge/core/data/seeds/starter_routines_seed.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('DataLayerBundle seed integrity', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('seeds all 11 muscle groups and 28 sub-muscles canonically', () async {
      final groups = await bundle.anatomyRepository.getMuscleGroups();
      expect(groups.length, 11);
      expect(
        groups.map((g) => g.id).toList(),
        AnatomyIds.allGroups,
      );
      expect(
        groups.map((g) => g.sortOrder).toList(),
        List<int>.generate(11, (i) => i + 1),
      );

      final allSubs = await bundle.anatomyRepository.getSubMuscles();
      expect(allSubs.length, 28);
      expect(
        allSubs.map((s) => s.id).toSet(),
        AnatomyIds.allSubMuscles.toSet(),
      );

      for (final sub in allSubs) {
        expect(sub.functionCue.trim(), isNotEmpty,
            reason: 'Missing functionCue for ${sub.id}');
        expect(sub.recoveryHoursBase, inInclusiveRange(48, 72));
        expect(sub.defaultWeeklyMinSets, greaterThanOrEqualTo(6));
        expect(sub.defaultWeeklyMaxSets,
            greaterThanOrEqualTo(sub.defaultWeeklyMinSets));
      }
    });

    test('seeds 100+ exercises with >= 3 primary exercises per sub-muscle',
        () async {
      final exercises = await bundle.anatomyRepository.watchExercises().first;
      expect(exercises.length, greaterThanOrEqualTo(100));
      expect(exercises.length, lessThanOrEqualTo(150));

      final validSubIds = AnatomyIds.allSubMuscles.toSet();
      final primaryCountBySub = <String, int>{
        for (final id in AnatomyIds.allSubMuscles) id: 0,
      };

      for (final ex in exercises) {
        expect(ex.name.trim(), isNotEmpty);
        expect(ex.instructions.trim(), isNotEmpty,
            reason: 'Missing form cue for ${ex.id}');
        expect(ex.muscleWeights, isNotEmpty,
            reason: 'No muscle weights for ${ex.id}');
        for (final mw in ex.muscleWeights) {
          expect(validSubIds.contains(mw.subMuscleId), isTrue,
              reason: 'Invalid subMuscleId ${mw.subMuscleId} in ${ex.id}');
          if (mw.role == MuscleRole.primary) {
            primaryCountBySub[mw.subMuscleId] =
                (primaryCountBySub[mw.subMuscleId] ?? 0) + 1;
          }
        }
      }

      for (final id in AnatomyIds.allSubMuscles) {
        expect(
          primaryCountBySub[id] ?? 0,
          greaterThanOrEqualTo(3),
          reason: 'Sub-muscle $id has fewer than 3 primary exercises',
        );
      }
    });

    test('seeds 3 starter routines referencing valid exercises', () async {
      final routines = await bundle.workoutRepository.watchRoutines().first;
      final names = routines.map((r) => r.name).toSet();
      expect(
        names,
        containsAll([
          'Balanced Full Body',
          'Upper / Lower Split',
          'Push / Pull / Legs',
        ]),
      );

      final exercises = await bundle.anatomyRepository.watchExercises().first;
      final exerciseIds = exercises.map((e) => e.id).toSet();
      for (final routine in routines) {
        expect(routine.exercises, isNotEmpty);
        for (final slot in routine.exercises) {
          expect(exerciseIds.contains(slot.exerciseId), isTrue,
              reason:
                  'Routine ${routine.id} references unknown ${slot.exerciseId}');
        }
      }
    });

    test('DatabaseSeeder is idempotent on repeated calls', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await DatabaseSeeder.seedIfNeeded(db);
      final count1 = (await db.select(db.exercisesTable).get()).length;
      await DatabaseSeeder.seedIfNeeded(db);
      final count2 = (await db.select(db.exercisesTable).get()).length;

      expect(count1, greaterThanOrEqualTo(100));
      expect(count2, count1);
    });
  });

  group('AnatomyRepository queries & custom exercises', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('supports search, muscle filters, and custom exercise upsert',
        () async {
      final lateral = await bundle.anatomyRepository.searchExercises(
        'lateral raise',
        muscleGroupId: AnatomyIds.shoulders,
        equipment: EquipmentType.cable,
      );
      expect(lateral, isNotEmpty);
      expect(lateral.every((e) => e.equipment == EquipmentType.cable), isTrue);

      final primarySoleus = await bundle.anatomyRepository
          .getExercisesForSubMuscle(AnatomyIds.soleus, primaryOnly: true);
      expect(primarySoleus.length, greaterThanOrEqualTo(3));

      const custom = Exercise(
        id: 'custom_deficit_row',
        name: 'Custom Deficit Row',
        movementPattern: MovementPattern.horizontalPull,
        equipment: EquipmentType.dumbbell,
        muscleWeights: [
          ExerciseMuscleWeight(
            subMuscleId: AnatomyIds.midBack,
            weightFactor: 1.0,
            role: MuscleRole.primary,
          ),
          ExerciseMuscleWeight(
            subMuscleId: AnatomyIds.rearDelt,
            weightFactor: 0.5,
            role: MuscleRole.secondary,
          ),
        ],
        instructions: 'Pause 2 seconds at the top.',
        isCustom: true,
      );

      await bundle.anatomyRepository.upsertCustomExercise(custom);
      final found =
          await bundle.anatomyRepository.searchExercises('Custom Deficit Row');
      expect(found.length, 1);
      expect(found.first.isCustom, isTrue);
      expect(found.first.muscleWeights.length, 2);
    });
  });

  group('WorkoutRepository CRUD & streams', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('session lifecycle, reactive sets, range filter, and last sets',
        () async {
      final repo = bundle.workoutRepository;
      final t1 = DateTime.utc(2026, 12, 18, 10);
      final t2 = DateTime.utc(2026, 12, 20, 10);
      final t3 = DateTime.utc(2026, 12, 22, 10);

      final s1 = await repo.startSession(name: 'Push A', startedAt: t1);
      await repo.upsertSet(LoggedSet(
        id: 's1_set2',
        sessionId: s1.id,
        exerciseId: 'ex_incline_db_press',
        orderIndex: 1,
        setType: SetType.working,
        weightKg: 32.5,
        reps: 9,
        rpe: 8.5,
        isPerArm: true,
        isCompleted: true,
        completedAt: t1.add(const Duration(minutes: 12)),
      ));
      await repo.upsertSet(LoggedSet(
        id: 's1_set1',
        sessionId: s1.id,
        exerciseId: 'ex_incline_db_press',
        orderIndex: 0,
        setType: SetType.working,
        weightKg: 32.5,
        reps: 10,
        rpe: 8.0,
        isPerArm: true,
        isCompleted: true,
        completedAt: t1.add(const Duration(minutes: 10)),
      ));
      await repo.finishSession(s1.id,
          endedAt: t1.add(const Duration(minutes: 50)), notes: 'Strong');

      final loaded1 = await repo.getSessionById(s1.id);
      expect(loaded1, isNotNull);
      expect(loaded1!.isActive, isFalse);
      expect(loaded1.notes, 'Strong');
      expect(loaded1.sets.map((s) => s.id).toList(), ['s1_set1', 's1_set2']);

      // Second completed session with newer sets
      final s2 = await repo.startSession(name: 'Push B', startedAt: t2);
      await repo.upsertSet(LoggedSet(
        id: 's2_set1',
        sessionId: s2.id,
        exerciseId: 'ex_incline_db_press',
        orderIndex: 0,
        setType: SetType.working,
        weightKg: 35.0,
        reps: 8,
        isPerArm: true,
        isCompleted: true,
        completedAt: t2.add(const Duration(minutes: 10)),
      ));
      await repo.finishSession(s2.id,
          endedAt: t2.add(const Duration(minutes: 45)));

      // Active (unfinished) session should NOT override last completed sets
      final s3 = await repo.startSession(name: 'Push Active', startedAt: t3);
      await repo.upsertSet(LoggedSet(
        id: 's3_set1',
        sessionId: s3.id,
        exerciseId: 'ex_incline_db_press',
        orderIndex: 0,
        setType: SetType.working,
        weightKg: 37.5,
        reps: 6,
        isCompleted: false,
      ));

      final lastSets =
          await repo.getLastLoggedSetsForExercise('ex_incline_db_press');
      expect(lastSets.length, 1);
      expect(lastSets.first.id, 's2_set1');
      expect(lastSets.first.weightKg, 35.0);

      final inRange = await repo.getSessionsInRange(
        DateTime.utc(2026, 12, 19),
        DateTime.utc(2026, 12, 21),
      );
      expect(inRange.map((s) => s.id).toList(), [s2.id]);

      await repo.deleteSet('s1_set2');
      final afterDeleteSet = await repo.getSessionById(s1.id);
      expect(afterDeleteSet!.sets.length, 1);

      await repo.deleteSession(s1.id);
      expect(await repo.getSessionById(s1.id), isNull);
    });

    test('routine save, update, and delete', () async {
      final repo = bundle.workoutRepository;
      const customRoutine = WorkoutRoutine(
        id: 'routine_custom_arms',
        name: 'Arm Focus',
        description: 'Direct biceps, triceps, and forearm balance.',
        exercises: [
          RoutineExercise(
            exerciseId: 'ex_hammer_curl',
            orderIndex: 1,
            targetSets: 3,
          ),
          RoutineExercise(
            exerciseId: 'ex_overhead_cable_triceps_ext',
            orderIndex: 0,
            targetSets: 4,
          ),
        ],
      );

      await repo.saveRoutine(customRoutine);
      final routines = await repo.watchRoutines().first;
      final saved = routines.firstWhere((r) => r.id == customRoutine.id);
      expect(
        saved.exercises.map((e) => e.exerciseId).toList(),
        ['ex_overhead_cable_triceps_ext', 'ex_hammer_curl'],
      );

      await repo.deleteRoutine(customRoutine.id);
      final afterDelete = await repo.watchRoutines().first;
      expect(afterDelete.any((r) => r.id == customRoutine.id), isFalse);
    });
  });

  group('PreferencesRepository', () {
    test('persists and streams preferences via SharedPreferences JSON',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsPreferencesRepository(prefs);
      addTearDown(repo.dispose);

      expect(await repo.getPreferences(), UserPreferences.defaults);

      final updated = UserPreferences.defaults.copyWith(
        weightUnit: WeightUnit.lb,
        distanceUnit: DistanceUnit.mi,
        bodyLengthUnit: BodyLengthUnit.inch,
        heightUnit: HeightUnit.ftIn,
        energyUnit: EnergyUnit.kj,
        volumeCountingMode: VolumeCountingMode.directOnly,
        defaultWeeklySetTarget: 14,
        defaultRestSeconds: 120,
        prefer2dHeatmap: true,
      );

      final emitted = <UserPreferences>[];
      final sub = repo.watchPreferences().listen(emitted.add);
      await Future<void>.delayed(Duration.zero);

      await repo.updatePreferences(updated);
      await Future<void>.delayed(Duration.zero);

      expect(emitted.first, UserPreferences.defaults);
      expect(emitted.last, updated);

      // Re-instantiate from same SharedPreferences to verify persistence.
      final repo2 = SharedPrefsPreferencesRepository(prefs);
      addTearDown(repo2.dispose);
      expect(await repo2.getPreferences(), updated);

      await sub.cancel();
    });
  });

  group('GamificationRepository', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    test('records XP events and reactively sums total XP', () async {
      final repo = bundle.gamificationRepository;
      expect(await repo.watchTotalXp().first, 0);

      await repo.addXpEvent(XpEvent(
        id: 'xp1',
        type: XpEventType.workoutCompleted,
        amount: 120,
        description: 'Completed Upper Day',
        createdAt: DateTime.utc(2026, 12, 20),
      ));
      await repo.addXpEvent(XpEvent(
        id: 'xp2',
        type: XpEventType.personalRecord,
        amount: 100,
        description: 'Incline DB Press PR',
        createdAt: DateTime.utc(2026, 12, 21),
      ));

      expect(await repo.watchTotalXp().first, 220);
      final events = await repo.getXpEvents();
      expect(events.map((e) => e.id).toList(), ['xp2', 'xp1']);
    });
  });

  group('JsonBackupRepository roundtrip', () {
    test('exports and restores all user data cleanly across instances',
        () async {
      final source = await DataLayerBundle.openInMemory();
      addTearDown(source.dispose);

      // Add custom exercise
      const customEx = Exercise(
        id: 'custom_cable_y_raise',
        name: 'Custom Cable Y-Raise',
        movementPattern: MovementPattern.isolation,
        equipment: EquipmentType.cable,
        muscleWeights: [
          ExerciseMuscleWeight(
            subMuscleId: AnatomyIds.rearDelt,
            weightFactor: 1.0,
            role: MuscleRole.primary,
          ),
          ExerciseMuscleWeight(
            subMuscleId: AnatomyIds.midBack,
            weightFactor: 0.5,
            role: MuscleRole.secondary,
          ),
        ],
        instructions: 'Raise arms in a Y overhead.',
        isCustom: true,
      );
      await source.anatomyRepository.upsertCustomExercise(customEx);

      // Add custom routine using custom exercise
      const routine = WorkoutRoutine(
        id: 'routine_backup_test',
        name: 'Backup Test Split',
        exercises: [
          RoutineExercise(
            exerciseId: 'custom_cable_y_raise',
            orderIndex: 0,
            targetSets: 3,
          ),
        ],
      );
      await source.workoutRepository.saveRoutine(routine);

      // Add workout session + set
      final session = await source.workoutRepository.startSession(
        name: 'Backup Session',
        routineId: routine.id,
        startedAt: DateTime.utc(2026, 12, 21, 9),
      );
      await source.workoutRepository.upsertSet(LoggedSet(
        id: 'backup_set_1',
        sessionId: session.id,
        exerciseId: 'custom_cable_y_raise',
        orderIndex: 0,
        setType: SetType.working,
        weightKg: 12.5,
        reps: 15,
        rpe: 8.5,
        isCompleted: true,
        completedAt: DateTime.utc(2026, 12, 21, 9, 10),
      ));
      await source.workoutRepository.finishSession(
        session.id,
        endedAt: DateTime.utc(2026, 12, 21, 9, 45),
      );

      // Add XP event
      await source.gamificationRepository.addXpEvent(XpEvent(
        id: 'backup_xp_1',
        type: XpEventType.zeroGapBonus,
        amount: 250,
        description: 'Zero-gap weekly audit',
        createdAt: DateTime.utc(2026, 12, 21, 10),
        sessionId: session.id,
      ));

      // Update preferences
      final prefs = UserPreferences.defaults.copyWith(
        weightUnit: WeightUnit.lb,
        energyUnit: EnergyUnit.kj,
        prefer2dHeatmap: true,
      );
      await source.preferencesRepository.updatePreferences(prefs);

      // Export JSON
      final jsonPayload = await source.backupRepository.exportAllToJson();

      // Restore into a fresh in-memory bundle
      final target = await DataLayerBundle.openInMemory();
      addTearDown(target.dispose);
      await target.backupRepository.importFromJson(jsonPayload);

      final restoredCustom = await target.anatomyRepository
          .searchExercises('Custom Cable Y-Raise');
      expect(restoredCustom.length, 1);
      expect(restoredCustom.first.isCustom, isTrue);

      // Built-in seeded exercises remain intact.
      final allTargetExercises =
          await target.anatomyRepository.watchExercises().first;
      expect(allTargetExercises.length, greaterThanOrEqualTo(100));

      final restoredRoutines =
          await target.workoutRepository.watchRoutines().first;
      expect(restoredRoutines.any((r) => r.id == routine.id), isTrue);

      final restoredSession =
          await target.workoutRepository.getSessionById(session.id);
      expect(restoredSession, isNotNull);
      expect(restoredSession!.routineId, routine.id);
      expect(restoredSession.sets.length, 1);
      expect(restoredSession.sets.first.weightKg, 12.5);

      expect(await target.gamificationRepository.watchTotalXp().first, 250);
      final restoredXp = await target.gamificationRepository.getXpEvents();
      expect(restoredXp.first.sessionId, session.id);

      expect(await target.preferencesRepository.getPreferences(), prefs);
    });

    test('rejects invalid backup version', () async {
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      expect(
        () => bundle.backupRepository
            .importFromJson('{"backupVersion": 999}'),
        throwsFormatException,
      );
    });
  });
}
