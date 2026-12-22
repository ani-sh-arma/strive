import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/data/seeds/anatomy_seed_data.dart';
import 'package:myoforge/core/data/seeds/exercise_seed_data.dart';
import 'package:myoforge/core/data/seeds/program_templates_seed.dart';
import 'package:myoforge/core/data/seeds/starter_routines_seed.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/routine_simulator_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  const simulator = RoutineSimulatorEngine();
  final exercises = ExerciseSeedData.exercises;
  final subMuscles = AnatomySeedData.subMuscles;

  group('RoutineSimulatorEngine', () {
    test('fractional vs directOnly counting mode parity', () {
      const candidate = [
        RoutineExercise(
          exerciseId: 'ex_flat_barbell_bench',
          orderIndex: 0,
          targetSets: 8,
        ),
      ];

      final fractional = simulator.simulate(
        candidateExercises: candidate,
        exercises: exercises,
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.fractional,
      );

      final directOnly = simulator.simulate(
        candidateExercises: candidate,
        exercises: exercises,
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.directOnly,
      );

      // Mid chest is primary (1.0) in both modes.
      expect(fractional.subMuscleStats[AnatomyIds.midChest]!.directSets, 8.0);
      expect(directOnly.subMuscleStats[AnatomyIds.midChest]!.directSets, 8.0);
      expect(
        fractional.subMuscleStats[AnatomyIds.midChest]!.effectiveWeeklySets,
        8.0,
      );
      expect(
        directOnly.subMuscleStats[AnatomyIds.midChest]!.effectiveWeeklySets,
        8.0,
      );

      // Front delt & triceps_lat_med are secondary (0.5) on flat barbell bench.
      expect(
        fractional.subMuscleStats[AnatomyIds.frontDelt]!.synergistSets,
        4.0,
      );
      expect(
        fractional.subMuscleStats[AnatomyIds.frontDelt]!.effectiveWeeklySets,
        4.0,
      );
      expect(
        directOnly.subMuscleStats[AnatomyIds.frontDelt]!.effectiveWeeklySets,
        0.0,
      );
      expect(
        directOnly.subMuscleStats[AnatomyIds.frontDelt]!.status,
        VolumeStatus.zero,
      );

      expect(fractional.coverageScore, greaterThan(directOnly.coverageScore));
      expect(
        directOnly.zeroSetSubMuscleIds.length,
        greaterThan(fractional.zeroSetSubMuscleIds.length),
      );
    });

    test('daysPerWeekMultiplier scales candidate only and includes siblings 1x',
        () {
      const candidate = [
        RoutineExercise(
          exerciseId: 'ex_seated_leg_curl',
          orderIndex: 0,
          targetSets: 3,
        ),
      ];
      const sibling = WorkoutRoutine(
        id: 'sib_1',
        name: 'Upper',
        exercises: [
          RoutineExercise(
            exerciseId: 'ex_flat_barbell_bench',
            orderIndex: 0,
            targetSets: 4,
          ),
        ],
      );

      final result = simulator.simulate(
        candidateExercises: candidate,
        siblingRoutines: const [sibling],
        exercises: exercises,
        subMuscles: subMuscles,
        daysPerWeekMultiplier: 2.0,
      );

      // Candidate 3 sets * 2 = 6 sets; sibling 4 sets * 1 = 4 sets.
      expect(
        result.subMuscleStats[AnatomyIds.hamstringsInner]!.effectiveWeeklySets,
        6.0,
      );
      expect(
        result.subMuscleStats[AnatomyIds.midChest]!.effectiveWeeklySets,
        4.0,
      );
      expect(result.totalWeeklySets, 10.0);
    });

    test('push-heavy routine triggers push_to_pull imbalance alert', () {
      const pushHeavy = [
        RoutineExercise(
          exerciseId: 'ex_flat_barbell_bench',
          orderIndex: 0,
          targetSets: 5,
        ),
        RoutineExercise(
          exerciseId: 'ex_incline_db_press',
          orderIndex: 1,
          targetSets: 4,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_db_shoulder_press',
          orderIndex: 2,
          targetSets: 4,
        ),
        RoutineExercise(
          exerciseId: 'ex_rope_triceps_pushdown',
          orderIndex: 3,
          targetSets: 4,
        ),
        RoutineExercise(
          exerciseId: 'ex_lat_pulldown',
          orderIndex: 4,
          targetSets: 2,
        ),
      ];

      final result = simulator.simulate(
        candidateExercises: pushHeavy,
        exercises: exercises,
        subMuscles: subMuscles,
      );

      final pushPull =
          result.imbalanceAlerts.where((a) => a.id == 'push_to_pull').toList();
      expect(pushPull, hasLength(1));
      expect(pushPull.first.dominantSets, greaterThan(pushPull.first.laggingSets));
    });

    test(
        'suggestGapFixes eliminates zero-set gaps without duplicates and applies defaults',
        () {
      const starter = [
        RoutineExercise(
          exerciseId: 'ex_flat_barbell_bench',
          orderIndex: 0,
          targetSets: 4,
        ),
      ];

      final fixes = simulator.suggestGapFixes(
        candidateExercises: starter,
        exercises: exercises,
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.fractional,
      );

      expect(fixes, isNotEmpty);

      // No duplicates against existing candidate or within additions.
      final existingIds = starter.map((e) => e.exerciseId).toSet();
      final addedIds = fixes.map((e) => e.exerciseId).toList();
      expect(addedIds.toSet().length, addedIds.length);
      expect(addedIds.any(existingIds.contains), isFalse);

      // Default prescription check.
      for (final fix in fixes) {
        expect(fix.targetSets, 3);
        expect(fix.targetRepsMin, 10);
        expect(fix.targetRepsMax, 15);
        expect(fix.restSeconds, 60);
      }

      // First suggestion should target the highest-priority classic blind spot (rear_delt).
      final exerciseMap = {for (final e in exercises) e.id: e};
      final firstAdded = exerciseMap[fixes.first.exerciseId]!;
      expect(
        firstAdded.muscleWeights.any(
          (mw) =>
              mw.subMuscleId == AnatomyIds.rearDelt &&
              mw.role == MuscleRole.primary,
        ),
        isTrue,
      );

      // Applying all fixes eliminates every zero-set gap across 28 sub-muscles.
      final afterFix = simulator.simulate(
        candidateExercises: [...starter, ...fixes],
        exercises: exercises,
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.fractional,
      );
      expect(afterFix.zeroSetSubMuscleIds, isEmpty);
      expect(afterFix.coveredSubMuscleCount, AnatomyIds.allSubMuscles.length);
    });

    test('suggestGapFixes respects allowedEquipment filter', () {
      const allowed = {EquipmentType.dumbbell, EquipmentType.bodyweight};
      final fixes = simulator.suggestGapFixes(
        candidateExercises: const [],
        exercises: exercises,
        subMuscles: subMuscles,
        allowedEquipment: allowed,
      );

      final exerciseMap = {for (final e in exercises) e.id: e};
      expect(fixes, isNotEmpty);
      for (final fix in fixes) {
        expect(allowed.contains(exerciseMap[fix.exerciseId]!.equipment), isTrue);
      }
    });
  });

  group('ProgramTemplatesCatalog integrity & coverage', () {
    test('preserves exact 3 starter routines untouched', () {
      expect(StarterRoutinesSeed.routines, hasLength(3));
    });

    test('contains all 4 multi-day splits with exact expected day names', () {
      expect(ProgramTemplatesCatalog.templates, hasLength(4));

      final byId = {
        for (final t in ProgramTemplatesCatalog.templates) t.id: t,
      };
      expect(
        byId['program_upper_lower_4d']!.days.map((d) => d.name).toList(),
        ['Upper A', 'Lower A', 'Upper B', 'Lower B'],
      );
      expect(
        byId['program_ppl_6d']!.days.map((d) => d.name).toList(),
        ['Push A', 'Pull A', 'Legs A', 'Push B', 'Pull B', 'Legs B'],
      );
      expect(
        byId['program_full_body_3d']!.days.map((d) => d.name).toList(),
        ['Full Body A', 'Full Body B', 'Full Body C'],
      );
      expect(
        byId['program_torso_limbs_4d']!.days.map((d) => d.name).toList(),
        ['Torso A', 'Limbs A', 'Torso B', 'Limbs B'],
      );
    });

    test(
        'every template references only valid seeded exercise IDs and achieves >= 85% coverage',
        () {
      final validExerciseIds = exercises.map((e) => e.id).toSet();

      for (final template in ProgramTemplatesCatalog.templates) {
        for (final day in template.days) {
          expect(day.exercises, isNotEmpty,
              reason: '${template.name} / ${day.name} must not be empty');
          for (final slot in day.exercises) {
            expect(
              validExerciseIds.contains(slot.exerciseId),
              isTrue,
              reason:
                  'Template ${template.id} day ${day.id} references unknown exerciseId ${slot.exerciseId}',
            );
          }
        }

        final sim = simulator.simulate(
          candidateExercises: const [],
          siblingRoutines: template.days,
          exercises: exercises,
          subMuscles: subMuscles,
          countingMode: VolumeCountingMode.fractional,
        );

        expect(
          sim.coverageScore,
          greaterThanOrEqualTo(85),
          reason:
              '${template.name} scored ${sim.coverageScore}% (zero sets: ${sim.zeroSetSubMuscleIds})',
        );
        expect(
          sim.zeroSetSubMuscleIds,
          isEmpty,
          reason:
              '${template.name} left uncovered sub-muscles: ${sim.zeroSetSubMuscleIds}',
        );
      }
    });
  });
}
