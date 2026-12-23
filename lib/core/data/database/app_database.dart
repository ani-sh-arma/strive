import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Offline-first Drift SQLite database backing all STRIVE repositories.
@DriftDatabase(
  tables: [
    MuscleGroupsTable,
    SubMusclesTable,
    ExercisesTable,
    ExerciseMuscleWeightsTable,
    WorkoutRoutinesTable,
    RoutineExercisesTable,
    WorkoutSessionsTable,
    LoggedSetsTable,
    XpEventsTable,
    NutritionEntriesTable,
    DailyWaterLogsTable,
    MacroTargetsTable,
    BodyWeightLogsTable,
    BodyMeasurementLogsTable,
    ProgressPhotosTable,
    CardioSessionsTable,
    DailyActivitiesTable,
    HealthSnapshotsTable,
    JointPainCheckInsTable,
    MobilityDrillCompletionsTable,
    SyncMetadataTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the persistent on-device SQLite database inside the app documents
  /// directory using a background isolate.
  static Future<AppDatabase> openLocal({String fileName = 'myoforge.sqlite'}) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, fileName));
    final executor = NativeDatabase.createInBackground(file);
    return AppDatabase(executor);
  }

  /// Creates an isolated in-memory SQLite database suitable for unit tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(
              loggedSetsTable,
              loggedSetsTable.supersetGroupId,
            );
            await m.addColumn(
              routineExercisesTable,
              routineExercisesTable.supersetGroupId,
            );
          }
          if (from < 3) {
            await m.createTable(nutritionEntriesTable);
            await m.createTable(dailyWaterLogsTable);
            await m.createTable(macroTargetsTable);
            await m.createTable(bodyWeightLogsTable);
            await m.createTable(bodyMeasurementLogsTable);
            await m.createTable(progressPhotosTable);
            await m.createTable(cardioSessionsTable);
            await m.createTable(dailyActivitiesTable);
            await m.createTable(healthSnapshotsTable);
          }
          if (from < 4) {
            await m.createTable(jointPainCheckInsTable);
            await m.createTable(mobilityDrillCompletionsTable);
            await m.createTable(syncMetadataTable);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Emits the result of [fetch] immediately upon subscription and re-emits
  /// whenever any table in [tables] is modified.
  Stream<T> watchTables<T>(
    Set<TableInfo<Table, Object?>> tables,
    Future<T> Function() fetch,
  ) {
    return Stream<T>.multi((controller) {
      var cancelled = false;

      Future<void> emit() async {
        try {
          final value = await fetch();
          if (!cancelled) controller.add(value);
        } catch (error, stackTrace) {
          if (!cancelled) controller.addError(error, stackTrace);
        }
      }

      emit();
      final subscription =
          tableUpdates(TableUpdateQuery.onAllTables(tables)).listen((_) {
        emit();
      });

      controller.onCancel = () {
        cancelled = true;
        return subscription.cancel();
      };
    }, isBroadcast: true);
  }

  /// Reactive stream of all muscle group rows ordered by `sortOrder`.
  Stream<List<MuscleGroupRow>> watchMuscleGroupRows() =>
      (select(muscleGroupsTable)
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  /// Reactive stream of all sub-muscle rows ordered by `sortOrder`.
  Stream<List<SubMuscleRow>> watchSubMuscleRows() =>
      (select(subMusclesTable)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  /// Reactive stream of all exercise rows ordered alphabetically by name.
  Stream<List<ExerciseRow>> watchExerciseRows() =>
      (select(exercisesTable)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch();

  /// Reactive stream of all workout routine rows ordered by newest update.
  Stream<List<WorkoutRoutineRow>> watchRoutineRows() =>
      (select(workoutRoutinesTable)
            ..orderBy([
              (t) => OrderingTerm.desc(t.updatedAtMs),
              (t) => OrderingTerm.asc(t.name),
            ]))
          .watch();

  /// Reactive stream of all workout session rows ordered newest first.
  Stream<List<WorkoutSessionRow>> watchSessionRows() =>
      (select(workoutSessionsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.startedAtMs)]))
          .watch();

  /// Reactive stream of XP ledger entries ordered newest first.
  Stream<List<XpEventRow>> watchXpEventRows() =>
      (select(xpEventsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)]))
          .watch();

  /// Reactive stream summing all XP event amounts (`0` when empty).
  Stream<int> watchTotalXpAmount() {
    final totalExpr = xpEventsTable.amount.sum();
    final query = selectOnly(xpEventsTable)..addColumns([totalExpr]);
    return query.map((row) => row.read(totalExpr) ?? 0).watchSingle();
  }
}
