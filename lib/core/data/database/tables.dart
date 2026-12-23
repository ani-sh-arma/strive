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

// -----------------------------------------------------------------------------
// Phase 3 Tables: Nutrition, Body Metrics, Cardio & Health Sync
// -----------------------------------------------------------------------------

/// Logged meal/food entries stored canonically in kcal and grams.
@DataClassName('NutritionEntryRow')
class NutritionEntriesTable extends Table {
  @override
  String get tableName => 'nutrition_entries';

  TextColumn get id => text()();
  IntColumn get loggedAtMs => integer()();
  TextColumn get mealType => text()();
  TextColumn get name => text()();
  RealColumn get caloriesKcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();
  RealColumn get fiberG => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Daily hydration totals keyed by UTC `YYYY-MM-DD`.
@DataClassName('DailyWaterLogRow')
class DailyWaterLogsTable extends Table {
  @override
  String get tableName => 'daily_water_logs';

  TextColumn get dayKey => text()();
  IntColumn get waterMl => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dayKey};
}

/// Singleton daily macro & water targets (single row id = `'default'`).
@DataClassName('MacroTargetsRow')
class MacroTargetsTable extends Table {
  @override
  String get tableName => 'macro_targets';

  TextColumn get id => text()();
  RealColumn get caloriesKcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();
  IntColumn get waterMl => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Body weight and optional body-fat snapshots stored canonically in kg.
@DataClassName('BodyWeightLogRow')
class BodyWeightLogsTable extends Table {
  @override
  String get tableName => 'body_weight_logs';

  TextColumn get id => text()();
  IntColumn get loggedAtMs => integer()();
  RealColumn get weightKg => real()();
  RealColumn get bodyFatPercent => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Body circumference measurement logs stored canonically in cm.
@DataClassName('BodyMeasurementLogRow')
class BodyMeasurementLogsTable extends Table {
  @override
  String get tableName => 'body_measurement_logs';

  TextColumn get id => text()();
  IntColumn get loggedAtMs => integer()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get shouldersCm => real().nullable()();
  RealColumn get leftArmCm => real().nullable()();
  RealColumn get rightArmCm => real().nullable()();
  RealColumn get leftThighCm => real().nullable()();
  RealColumn get rightThighCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get neckCm => real().nullable()();
  RealColumn get calvesCm => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Metadata for on-device progress photos.
@DataClassName('ProgressPhotoRow')
class ProgressPhotosTable extends Table {
  @override
  String get tableName => 'progress_photos';

  TextColumn get id => text()();
  IntColumn get capturedAtMs => integer()();
  TextColumn get pose => text()();
  TextColumn get localPath => text()();
  RealColumn get weightKgSnapshot => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Logged cardio sessions stored in km, seconds, kcal, and bpm.
@DataClassName('CardioSessionRow')
class CardioSessionsTable extends Table {
  @override
  String get tableName => 'cardio_sessions';

  TextColumn get id => text()();
  IntColumn get startedAtMs => integer()();
  IntColumn get durationSeconds => integer()();
  TextColumn get modality => text()();
  TextColumn get zone => text()();
  RealColumn get distanceKm => real().nullable()();
  RealColumn get caloriesKcal => real().nullable()();
  IntColumn get avgHeartRateBpm => integer().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Daily step count and active energy summaries keyed by UTC `YYYY-MM-DD`.
@DataClassName('DailyActivityRow')
class DailyActivitiesTable extends Table {
  @override
  String get tableName => 'daily_activities';

  TextColumn get dayKey => text()();
  IntColumn get dateMs => integer()();
  IntColumn get steps => integer().withDefault(const Constant(0))();
  RealColumn get activeCaloriesKcal =>
      real().withDefault(const Constant(0.0))();
  IntColumn get stepGoal => integer().withDefault(const Constant(10000))();
  TextColumn get source => text().withDefault(const Constant('manual'))();

  @override
  Set<Column> get primaryKey => {dayKey};
}

/// Persisted health & readiness snapshots (hours, ms HRV, bpm, kcal).
@DataClassName('HealthSnapshotRow')
class HealthSnapshotsTable extends Table {
  @override
  String get tableName => 'health_snapshots';

  TextColumn get id => text()();
  IntColumn get dateMs => integer()();
  RealColumn get sleepTotalHours => real().nullable()();
  RealColumn get sleepDeepHours => real().nullable()();
  RealColumn get sleepRemHours => real().nullable()();
  RealColumn get sleepEfficiencyPercent => real().nullable()();
  RealColumn get hrvRmssdMs => real().nullable()();
  IntColumn get hrvRecordedAtMs => integer().nullable()();
  IntColumn get restingHeartRateBpm => integer().nullable()();
  IntColumn get steps => integer().nullable()();
  RealColumn get activeEnergyKcal => real().nullable()();
  TextColumn get source => text()();
  IntColumn get syncedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// -----------------------------------------------------------------------------
// Phase 4 Tables: Mobility, Joint Pain Check-Ins & Cloud Sync Metadata
// -----------------------------------------------------------------------------

/// User-logged joint discomfort or stiffness check-ins (severity 1..5).
@DataClassName('JointPainCheckInRow')
class JointPainCheckInsTable extends Table {
  @override
  String get tableName => 'joint_pain_check_ins';

  TextColumn get id => text()();
  IntColumn get loggedAtMs => integer()();
  TextColumn get joint => text()();
  IntColumn get severity => integer()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Completed mobility/prehab drill records.
@DataClassName('MobilityDrillCompletionRow')
class MobilityDrillCompletionsTable extends Table {
  @override
  String get tableName => 'mobility_drill_completions';

  TextColumn get id => text()();
  TextColumn get drillId => text()();
  IntColumn get completedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key-value JSON metadata backing offline cloud sync config, cursor, and conflicts.
@DataClassName('SyncMetadataRow')
class SyncMetadataTable extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {key};
}
