import 'package:drift/drift.dart';

import '../../domain/entities/workout_entities.dart';
import '../database/app_database.dart';
import 'anatomy_seed_data.dart';
import 'exercise_seed_data.dart';

/// Balanced starter workout templates ready to launch or customize immediately.
abstract final class StarterRoutinesSeed {
  static final List<WorkoutRoutine> routines = [
    const WorkoutRoutine(
      id: 'routine_balanced_full_body',
      name: 'Balanced Full Body',
      description:
          'Covers every major group including often-missed rear delts, upper chest, soleus, hamstrings, and core.',
      colorHex: '#18E096',
      exercises: [
        RoutineExercise(
          exerciseId: 'ex_incline_db_press',
          orderIndex: 0,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_chest_supported_row',
          orderIndex: 1,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_barbell_back_squat',
          orderIndex: 2,
          targetSets: 3,
          targetRepsMin: 6,
          targetRepsMax: 10,
          restSeconds: 180,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_romanian_deadlift',
          orderIndex: 3,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 150,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_lat_pulldown',
          orderIndex: 4,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 12,
          restSeconds: 90,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_db_lateral_raise',
          orderIndex: 5,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_reverse_pec_deck',
          orderIndex: 6,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_calf_raise',
          orderIndex: 7,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_cable_crunch',
          orderIndex: 8,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 15,
          restSeconds: 60,
          targetRpe: 8.0,
        ),
      ],
    ),
    const WorkoutRoutine(
      id: 'routine_upper_lower_split',
      name: 'Upper / Lower Split',
      description:
          'Balanced upper and lower emphasis hitting pressing, vertical/horizontal pulling, arm heads, and complete posterior chain.',
      colorHex: '#38BDF8',
      exercises: [
        RoutineExercise(
          exerciseId: 'ex_flat_barbell_bench',
          orderIndex: 0,
          targetSets: 4,
          targetRepsMin: 6,
          targetRepsMax: 10,
          restSeconds: 150,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_barbell_row',
          orderIndex: 1,
          targetSets: 4,
          targetRepsMin: 8,
          targetRepsMax: 10,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_db_shoulder_press',
          orderIndex: 2,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_pull_up',
          orderIndex: 3,
          targetSets: 3,
          targetRepsMin: 6,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_incline_db_curl',
          orderIndex: 4,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 14,
          restSeconds: 75,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_overhead_cable_triceps_ext',
          orderIndex: 5,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 14,
          restSeconds: 75,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_bulgarian_split_squat',
          orderIndex: 6,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_leg_curl',
          orderIndex: 7,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 14,
          restSeconds: 90,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_standing_calf_raise',
          orderIndex: 8,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 15,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
      ],
    ),
    const WorkoutRoutine(
      id: 'routine_push_pull_legs',
      name: 'Push / Pull / Legs',
      description:
          'Classic high-coverage hypertrophy blueprint targeting all 3 chest zones, delts, biceps/triceps heads, glutes, quads, and calves.',
      colorHex: '#8B5CF6',
      exercises: [
        RoutineExercise(
          exerciseId: 'ex_incline_db_press',
          orderIndex: 0,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_weighted_dips',
          orderIndex: 1,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_cable_lateral_raise',
          orderIndex: 2,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_rope_triceps_pushdown',
          orderIndex: 3,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 15,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_cable_row',
          orderIndex: 4,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 90,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_face_pull',
          orderIndex: 5,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_hammer_curl',
          orderIndex: 6,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 14,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_barbell_hip_thrust',
          orderIndex: 7,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restSeconds: 120,
          targetRpe: 8.0,
        ),
        RoutineExercise(
          exerciseId: 'ex_leg_extension',
          orderIndex: 8,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 15,
          restSeconds: 75,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_lying_leg_curl',
          orderIndex: 9,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 14,
          restSeconds: 75,
          targetRpe: 8.5,
        ),
        RoutineExercise(
          exerciseId: 'ex_seated_calf_raise',
          orderIndex: 10,
          targetSets: 3,
          targetRepsMin: 12,
          targetRepsMax: 16,
          restSeconds: 60,
          targetRpe: 8.5,
        ),
      ],
    ),
  ];
}

/// Idempotent first-launch seeder populating anatomy taxonomy, exercise catalog,
/// and starter routines whenever tables are empty.
abstract final class DatabaseSeeder {
  static Future<void> seedIfNeeded(AppDatabase db) async {
    await db.transaction(() async {
      final existingGroups = await db.select(db.muscleGroupsTable).get();
      if (existingGroups.isEmpty) {
        await db.batch((batch) {
          batch.insertAll(
            db.muscleGroupsTable,
            [
              for (final group in AnatomySeedData.muscleGroups)
                MuscleGroupsTableCompanion.insert(
                  id: group.id,
                  name: group.name,
                  shortDescription: group.shortDescription,
                  sortOrder: group.sortOrder,
                  isAnteriorDefault: Value(group.isAnteriorDefault),
                ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      final existingSubs = await db.select(db.subMusclesTable).get();
      if (existingSubs.isEmpty) {
        await db.batch((batch) {
          batch.insertAll(
            db.subMusclesTable,
            [
              for (final sub in AnatomySeedData.subMuscles)
                SubMusclesTableCompanion.insert(
                  id: sub.id,
                  muscleGroupId: sub.muscleGroupId,
                  name: sub.name,
                  functionCue: sub.functionCue,
                  defaultWeeklyMinSets: sub.defaultWeeklyMinSets,
                  defaultWeeklyMaxSets: sub.defaultWeeklyMaxSets,
                  recoveryHoursBase: sub.recoveryHoursBase,
                  isFrontSide: sub.isFrontSide,
                  isBackSide: sub.isBackSide,
                  sortOrder: Value(sub.sortOrder),
                ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      final existingExercises = await db.select(db.exercisesTable).get();
      if (existingExercises.isEmpty) {
        await db.batch((batch) {
          batch.insertAll(
            db.exercisesTable,
            [
              for (final ex in ExerciseSeedData.exercises)
                ExercisesTableCompanion.insert(
                  id: ex.id,
                  name: ex.name,
                  movementPattern: ex.movementPattern.name,
                  equipment: ex.equipment.name,
                  instructions: Value(ex.instructions),
                  isUnilateral: Value(ex.isUnilateral),
                  isBodyweight: Value(ex.isBodyweight),
                  isCustom: Value(ex.isCustom),
                ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
          batch.insertAll(
            db.exerciseMuscleWeightsTable,
            [
              for (final ex in ExerciseSeedData.exercises)
                for (final weight in ex.muscleWeights)
                  ExerciseMuscleWeightsTableCompanion.insert(
                    exerciseId: ex.id,
                    subMuscleId: weight.subMuscleId,
                    weightFactor: weight.weightFactor,
                    role: weight.role.name,
                  ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      final existingRoutines = await db.select(db.workoutRoutinesTable).get();
      if (existingRoutines.isEmpty) {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await db.batch((batch) {
          batch.insertAll(
            db.workoutRoutinesTable,
            [
              for (final routine in StarterRoutinesSeed.routines)
                WorkoutRoutinesTableCompanion.insert(
                  id: routine.id,
                  name: routine.name,
                  description: Value(routine.description),
                  colorHex: Value(routine.colorHex),
                  createdAtMs: Value(nowMs),
                  updatedAtMs: Value(nowMs),
                ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
          batch.insertAll(
            db.routineExercisesTable,
            [
              for (final routine in StarterRoutinesSeed.routines)
                for (final slot in routine.exercises)
                  RoutineExercisesTableCompanion.insert(
                    routineId: routine.id,
                    exerciseId: slot.exerciseId,
                    orderIndex: slot.orderIndex,
                    targetSets: Value(slot.targetSets),
                    targetRepsMin: Value(slot.targetRepsMin),
                    targetRepsMax: Value(slot.targetRepsMax),
                    restSeconds: Value(slot.restSeconds),
                    targetRpe: Value(slot.targetRpe),
                    notes: Value(slot.notes),
                  ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
        });
      }
    });
  }
}
