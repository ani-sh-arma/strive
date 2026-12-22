import '../domain/entities/anatomy_entities.dart';

/// Persistence-agnostic contract for anatomical metadata and exercise catalog.
abstract interface class AnatomyRepository {
  Stream<List<MuscleGroup>> watchMuscleGroups();

  Future<List<MuscleGroup>> getMuscleGroups();

  Future<List<SubMuscle>> getSubMuscles({String? muscleGroupId});

  Stream<List<Exercise>> watchExercises();

  Future<List<Exercise>> searchExercises(
    String query, {
    String? muscleGroupId,
    String? subMuscleId,
    EquipmentType? equipment,
  });

  Future<List<Exercise>> getExercisesForSubMuscle(
    String subMuscleId, {
    bool primaryOnly = false,
  });

  Future<void> upsertCustomExercise(Exercise exercise);
}
