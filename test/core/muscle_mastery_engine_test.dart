import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/muscle_mastery_engine.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/mastery_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  const engine = MuscleMasteryEngine();

  final benchPress = const Exercise(
    id: 'bench_press',
    name: 'Flat Barbell Bench Press',
    movementPattern: MovementPattern.horizontalPush,
    equipment: EquipmentType.barbell,
    muscleWeights: [
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.midChest,
        weightFactor: 1.0,
        role: MuscleRole.primary,
      ),
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.upperChest,
        weightFactor: 0.5,
        role: MuscleRole.secondary,
      ),
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.frontDelt,
        weightFactor: 0.5,
        role: MuscleRole.secondary,
      ),
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.tricepsLatMed,
        weightFactor: 0.5,
        role: MuscleRole.secondary,
      ),
    ],
  );

  WorkoutSession buildSession({
    required String id,
    required List<LoggedSet> sets,
  }) {
    final started = DateTime.utc(2026, 6, 1, 10, 0);
    return WorkoutSession(
      id: id,
      name: 'Session $id',
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 45)),
      sets: sets,
    );
  }

  group('MuscleMasteryEngine curve & bounds', () {
    test('level threshold curve matches round(100 * (L - 1)^1.45) and is strictly monotonic', () {
      expect(MuscleMasteryEngine.cumulativeXpForLevel(1), 0);
      expect(MuscleMasteryEngine.cumulativeXpForLevel(0), 0);
      expect(MuscleMasteryEngine.cumulativeXpForLevel(-3), 0);

      var previous = -1;
      for (var level = 1; level <= MuscleMasteryEngine.maxLevel; level++) {
        final threshold = MuscleMasteryEngine.cumulativeXpForLevel(level);
        final expected =
            level <= 1 ? 0 : (100.0 * math.pow(level - 1, 1.45)).round();
        expect(threshold, expected, reason: 'level $level formula mismatch');
        expect(threshold, greaterThan(previous), reason: 'level $level not monotonic');
        previous = threshold;
      }

      // Capped at Level 50
      expect(
        MuscleMasteryEngine.cumulativeXpForLevel(99),
        MuscleMasteryEngine.cumulativeXpForLevel(50),
      );
    });

    test('level stays clamped within 1..50 across extreme XP values', () {
      final zero = MuscleMasteryEngine.statsFromTotals(
        muscleId: AnatomyIds.midChest,
        rawXp: 0,
        lifetimeEffectiveSets: 0,
      );
      expect(zero.level, 1);
      expect(zero.currentXp, 0);
      expect(zero.xpForNextLevel, 100);
      expect(zero.progress, 0.0);
      expect(zero.isMaxLevel, isFalse);

      final negative = MuscleMasteryEngine.statsFromTotals(
        muscleId: AnatomyIds.midChest,
        rawXp: -500,
        lifetimeEffectiveSets: -10,
      );
      expect(negative.level, 1);
      expect(negative.totalXp, 0);
      expect(negative.lifetimeEffectiveSets, 0.0);

      final lvl2 = MuscleMasteryEngine.statsFromTotals(
        muscleId: AnatomyIds.midChest,
        rawXp: 100,
        lifetimeEffectiveSets: 5,
      );
      expect(lvl2.level, 2);
      expect(lvl2.currentXp, 0);
      expect(lvl2.progress, 0.0);

      final capped = MuscleMasteryEngine.statsFromTotals(
        muscleId: AnatomyIds.midChest,
        rawXp: 999999,
        lifetimeEffectiveSets: 50000,
      );
      expect(capped.level, 50);
      expect(capped.xpForNextLevel, 0);
      expect(capped.progress, 1.0);
      expect(capped.isMaxLevel, isTrue);
    });
  });

  group('MuscleMasteryEngine aggregation', () {
    test('zero-history baseline returns all 11 groups and 28 sub-muscles at Lvl 1 / 0.0 progress', () {
      final subMastery = engine.computeSubMuscleMastery(
        sessions: const [],
        exercises: [benchPress],
      );
      final groupMastery = engine.computeMuscleGroupMastery(
        sessions: const [],
        exercises: [benchPress],
      );

      expect(subMastery.length, AnatomyIds.allSubMuscles.length);
      expect(groupMastery.length, AnatomyIds.allGroups.length);

      for (final id in AnatomyIds.allSubMuscles) {
        final s = subMastery[id]!;
        expect(s.muscleId, id);
        expect(s.level, 1);
        expect(s.currentXp, 0);
        expect(s.totalXp, 0);
        expect(s.progress, 0.0);
        expect(s.lifetimeEffectiveSets, 0.0);
      }

      for (final id in AnatomyIds.allGroups) {
        final g = groupMastery[id]!;
        expect(g.muscleId, id);
        expect(g.level, 1);
        expect(g.totalXp, 0);
        expect(g.progress, 0.0);
        expect(g.lifetimeEffectiveSets, 0.0);
      }
    });

    test('applies 1.15x hard-set multiplier for failure, dropset, and RPE >= 8.5 only', () {
      final session = buildSession(
        id: 's1',
        sets: const [
          LoggedSet(
            id: 'w1',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 0,
            setType: SetType.warmup,
            weightKg: 40,
            reps: 10,
            rpe: 9.5,
            isCompleted: true,
          ),
          LoggedSet(
            id: 'i1',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 1,
            setType: SetType.working,
            weightKg: 80,
            reps: 8,
            rpe: 9.0,
            isCompleted: false,
          ),
          LoggedSet(
            id: 'n1',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 2,
            setType: SetType.working,
            weightKg: 80,
            reps: 8,
            rpe: 8.0,
            isCompleted: true,
          ), // 1.0 * 1.0 * 20 = 20 XP
          LoggedSet(
            id: 'h1',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 3,
            setType: SetType.working,
            weightKg: 80,
            reps: 8,
            rpe: 8.5,
            isCompleted: true,
          ), // 1.0 * 1.15 * 20 = 23 XP
          LoggedSet(
            id: 'h2',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 4,
            setType: SetType.failure,
            weightKg: 80,
            reps: 7,
            isCompleted: true,
          ), // 1.0 * 1.15 * 20 = 23 XP
          LoggedSet(
            id: 'h3',
            sessionId: 's1',
            exerciseId: 'bench_press',
            orderIndex: 5,
            setType: SetType.dropset,
            weightKg: 60,
            reps: 12,
            isCompleted: true,
          ), // 1.0 * 1.15 * 20 = 23 XP
        ],
      );

      final subMastery = engine.computeSubMuscleMastery(
        sessions: [session],
        exercises: [benchPress],
      );
      final midChest = subMastery[AnatomyIds.midChest]!;
      expect(midChest.totalXp, 20 + 23 + 23 + 23);
      expect(midChest.lifetimeEffectiveSets, 4.0);
      expect(midChest.level, 1);
      expect(midChest.progress, closeTo(0.89, 0.001));
    });

    test('respects fractional vs directOnly VolumeCountingMode for sub-muscles and groups', () {
      final sets = List<LoggedSet>.generate(
        6,
        (i) => LoggedSet(
          id: 'set_$i',
          sessionId: 's1',
          exerciseId: 'bench_press',
          orderIndex: i,
          setType: SetType.working,
          weightKg: 80,
          reps: 8,
          isCompleted: true,
        ),
      );
      final session = buildSession(id: 's1', sets: sets);

      final fractionalSub = engine.computeSubMuscleMastery(
        sessions: [session],
        exercises: [benchPress],
        countingMode: VolumeCountingMode.fractional,
      );
      final directSub = engine.computeSubMuscleMastery(
        sessions: [session],
        exercises: [benchPress],
        countingMode: VolumeCountingMode.directOnly,
      );

      // Primary midChest is identical in both modes (6 * 20 = 120 XP -> Lvl 2)
      expect(fractionalSub[AnatomyIds.midChest]!.totalXp, 120);
      expect(fractionalSub[AnatomyIds.midChest]!.level, 2);
      expect(directSub[AnatomyIds.midChest]!.totalXp, 120);
      expect(directSub[AnatomyIds.midChest]!.level, 2);

      // Secondary muscles count in fractional mode (6 * 0.5 * 20 = 60 XP) and 0 in directOnly
      expect(fractionalSub[AnatomyIds.frontDelt]!.totalXp, 60);
      expect(fractionalSub[AnatomyIds.frontDelt]!.lifetimeEffectiveSets, 3.0);
      expect(directSub[AnatomyIds.frontDelt]!.totalXp, 0);
      expect(directSub[AnatomyIds.frontDelt]!.lifetimeEffectiveSets, 0.0);

      // Muscle group totals reflect counting mode consistently
      final fractionalGroups = engine.computeMuscleGroupMastery(
        sessions: [session],
        exercises: [benchPress],
        countingMode: VolumeCountingMode.fractional,
      );
      final directGroups = engine.computeMuscleGroupMastery(
        sessions: [session],
        exercises: [benchPress],
        countingMode: VolumeCountingMode.directOnly,
      );

      // Chest group = midChest (120) + upperChest (60) = 180 XP, 9.0 sets
      expect(fractionalGroups[AnatomyIds.chest]!.totalXp, 180);
      expect(fractionalGroups[AnatomyIds.chest]!.lifetimeEffectiveSets, 9.0);
      expect(directGroups[AnatomyIds.chest]!.totalXp, 120);
      expect(directGroups[AnatomyIds.chest]!.lifetimeEffectiveSets, 6.0);

      expect(fractionalGroups[AnatomyIds.triceps]!.totalXp, 60);
      expect(directGroups[AnatomyIds.triceps]!.totalXp, 0);
    });
  });

  group('UserPreferences physiquePreset JSON compatibility', () {
    test('legacy JSON without physiquePreset falls back safely to male', () {
      final legacy = UserPreferences.fromJson({
        'weightUnit': 'lb',
        'prefer2dHeatmap': true,
      });
      expect(legacy.weightUnit, WeightUnit.lb);
      expect(legacy.prefer2dHeatmap, isTrue);
      expect(legacy.physiquePreset, PhysiquePreset.male);

      final invalid = UserPreferences.fromJson({
        'physiquePreset': 'unknown_preset',
      });
      expect(invalid.physiquePreset, PhysiquePreset.male);
    });

    test('round-trips female physiquePreset via toJson/fromJson', () {
      const prefs = UserPreferences(physiquePreset: PhysiquePreset.female);
      final decoded = UserPreferences.fromJson(prefs.toJson());
      expect(decoded.physiquePreset, PhysiquePreset.female);
      expect(decoded, prefs);
      expect(decoded.hashCode, prefs.hashCode);
    });
  });
}
