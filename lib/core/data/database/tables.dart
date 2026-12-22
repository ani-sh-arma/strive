import 'package:drift/drift.dart';

/// Major anatomical muscle groups (11 canonical records).
@DataClassName('MuscleGroupRow')
class MuscleGroupsTable extends Table {
  @override
  String get tableName => 'muscle_groups';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get shortDescription => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isAnteriorDefault =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Specific sub-heads or subdivisions (28 canonical records).
@DataClassName('SubMuscleRow')
class SubMusclesTable extends Table {
  @override
  String get tableName => 'sub_muscles';

  TextColumn get id => text()();
  TextColumn get muscleGroupId =>
      text().references(MuscleGroupsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get functionCue => text()();
  IntColumn get defaultWeeklyMinSets => integer()();
  IntColumn get defaultWeeklyMaxSets => integer()();
  IntColumn get recoveryHoursBase => integer()();
  BoolColumn get isFrontSide => boolean()();
  BoolColumn get isBackSide => boolean()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Exercise catalog (built-in seeded movements + user-created custom exercises).
@DataClassName('ExerciseRow')
class ExercisesTable extends Table {
  @override
  String get tableName => 'exercises';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get movementPattern => text()();
  TextColumn get equipment => text()();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  BoolColumn get isUnilateral => boolean().withDefault(const Constant(false))();
  BoolColumn get isBodyweight => boolean().withDefault(const Constant(false))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Fractional mapping from each exercise to its primary and secondary sub-muscles.
@DataClassName('ExerciseMuscleWeightRow')
class ExerciseMuscleWeightsTable extends Table {
  @override
  String get tableName => 'exercise_muscle_weights';

  TextColumn get exerciseId =>
      text().references(ExercisesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get subMuscleId =>
      text().references(SubMusclesTable, #id, onDelete: KeyAction.cascade)();
  RealColumn get weightFactor => real()();
  TextColumn get role => text()();

  @override
  Set<Column> get primaryKey => {exerciseId, subMuscleId};
}

/// Reusable workout templates / split days.
@DataClassName('WorkoutRoutineRow')
class WorkoutRoutinesTable extends Table {
  @override
  String get tableName => 'workout_routines';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get colorHex => text().nullable()();
  IntColumn get createdAtMs => integer().nullable()();
  IntColumn get updatedAtMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ordered exercise slots within a [WorkoutRoutinesTable] record.
@DataClassName('RoutineExerciseRow')
class RoutineExercisesTable extends Table {
  @override
  String get tableName => 'routine_exercises';

  TextColumn get routineId => text()
      .references(WorkoutRoutinesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(ExercisesTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
  IntColumn get targetRepsMin => integer().withDefault(const Constant(8))();
  IntColumn get targetRepsMax => integer().withDefault(const Constant(12))();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  RealColumn get targetRpe => real().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get supersetGroupId => text().nullable()();

  @override
  Set<Column> get primaryKey => {routineId, orderIndex};
}

/// Recorded or active workout sessions.
@DataClassName('WorkoutSessionRow')
class WorkoutSessionsTable extends Table {
  @override
  String get tableName => 'workout_sessions';

  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get startedAtMs => integer()();
  IntColumn get endedAtMs => integer().nullable()();
  TextColumn get routineId => text()
      .nullable()
      .references(WorkoutRoutinesTable, #id, onDelete: KeyAction.setNull)();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Individual sets belonging to a workout session.
///
/// Canonical unit rule: [weightKg] is always stored in SI kilograms.
@DataClassName('LoggedSetRow')
class LoggedSetsTable extends Table {
  @override
  String get tableName => 'logged_sets';

  TextColumn get id => text()();
  TextColumn get sessionId => text()
      .references(WorkoutSessionsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(ExercisesTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  TextColumn get setType => text()();
  RealColumn get weightKg => real()();
  IntColumn get reps => integer()();
  RealColumn get rpe => real().nullable()();
  BoolColumn get isPerArm => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get completedAtMs => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get supersetGroupId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Immutable XP ledger entries driving rank tiers and level progression.
@DataClassName('XpEventRow')
class XpEventsTable extends Table {
  @override
  String get tableName => 'xp_events';

  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get description => text()();
  IntColumn get createdAtMs => integer()();
  TextColumn get sessionId => text()
      .nullable()
      .references(WorkoutSessionsTable, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}
