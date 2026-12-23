import 'package:drift/drift.dart';

import '../../domain/entities/nutrition_entities.dart';
import '../../repositories/nutrition_repository.dart';
import '../database/app_database.dart';

/// Drift/SQLite implementation of [NutritionRepository].
class DriftNutritionRepository implements NutritionRepository {
  DriftNutritionRepository(this._db);

  static const String defaultTargetsId = 'default';

  final AppDatabase _db;

  /// Canonical UTC `YYYY-MM-DD` calendar key for [day].
  static String utcDayKey(DateTime day) {
    final u = day.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime _utcMidnight(DateTime day) {
    final u = day.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  @override
  Stream<List<NutritionEntry>> watchEntriesForDay(DateTime day) {
    final start = _utcMidnight(day);
    final startMs = start.millisecondsSinceEpoch;
    final endMs = start.add(const Duration(days: 1)).millisecondsSinceEpoch - 1;

    return (_db.select(_db.nutritionEntriesTable)
          ..where(
            (t) =>
                t.loggedAtMs.isBiggerOrEqualValue(startMs) &
                t.loggedAtMs.isSmallerOrEqualValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapEntry).toList(growable: false));
  }

  @override
  Future<List<NutritionEntry>> getEntriesInRange(
    DateTime start,
    DateTime end,
  ) async {
    final startMs = start.toUtc().millisecondsSinceEpoch;
    final endMs = end.toUtc().millisecondsSinceEpoch;

    final rows = await (_db.select(_db.nutritionEntriesTable)
          ..where(
            (t) =>
                t.loggedAtMs.isBiggerOrEqualValue(startMs) &
                t.loggedAtMs.isSmallerOrEqualValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.loggedAtMs)]))
        .get();
    return rows.map(_mapEntry).toList(growable: false);
  }

  @override
  Stream<List<NutritionEntry>> watchAllEntries() {
    return (_db.select(_db.nutritionEntriesTable)
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAtMs)]))
        .watch()
        .map((rows) => rows.map(_mapEntry).toList(growable: false));
  }

  @override
  Future<void> upsertEntry(NutritionEntry entry) async {
    await _db.into(_db.nutritionEntriesTable).insertOnConflictUpdate(
          NutritionEntriesTableCompanion.insert(
            id: entry.id,
            loggedAtMs: entry.loggedAt.toUtc().millisecondsSinceEpoch,
            mealType: entry.mealType.name,
            name: entry.name,
            caloriesKcal: entry.caloriesKcal,
            proteinG: entry.proteinG,
            carbsG: entry.carbsG,
            fatG: entry.fatG,
            fiberG: Value(entry.fiberG),
            notes: Value(entry.notes),
          ),
        );
  }

  @override
  Future<void> deleteEntry(String id) async {
    await (_db.delete(_db.nutritionEntriesTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Stream<int> watchWaterMlForDay(DateTime day) {
    final key = utcDayKey(day);
    return (_db.select(_db.dailyWaterLogsTable)
          ..where((t) => t.dayKey.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.waterMl ?? 0);
  }

  @override
  Future<int> addWaterMl(DateTime day, int deltaMl) async {
    final key = utcDayKey(day);
    return _db.transaction(() async {
      final existing = await (_db.select(_db.dailyWaterLogsTable)
            ..where((t) => t.dayKey.equals(key)))
          .getSingleOrNull();
      final next = (existing?.waterMl ?? 0) + deltaMl;
      final clamped = next < 0 ? 0 : next;
      await _db.into(_db.dailyWaterLogsTable).insertOnConflictUpdate(
            DailyWaterLogsTableCompanion.insert(
              dayKey: key,
              waterMl: Value(clamped),
            ),
          );
      return clamped;
    });
  }

  @override
  Future<void> setWaterMl(DateTime day, int waterMl) async {
    final key = utcDayKey(day);
    final clamped = waterMl < 0 ? 0 : waterMl;
    await _db.into(_db.dailyWaterLogsTable).insertOnConflictUpdate(
          DailyWaterLogsTableCompanion.insert(
            dayKey: key,
            waterMl: Value(clamped),
          ),
        );
  }

  @override
  Stream<MacroTargets> watchMacroTargets() {
    return (_db.select(_db.macroTargetsTable)
          ..where((t) => t.id.equals(defaultTargetsId)))
        .watchSingleOrNull()
        .map((row) => row == null ? MacroTargets.defaults : _mapTargets(row));
  }

  @override
  Future<MacroTargets> getMacroTargets() async {
    final row = await (_db.select(_db.macroTargetsTable)
          ..where((t) => t.id.equals(defaultTargetsId)))
        .getSingleOrNull();
    return row == null ? MacroTargets.defaults : _mapTargets(row);
  }

  @override
  Future<void> updateMacroTargets(MacroTargets targets) async {
    await _db.into(_db.macroTargetsTable).insertOnConflictUpdate(
          MacroTargetsTableCompanion.insert(
            id: defaultTargetsId,
            caloriesKcal: targets.caloriesKcal,
            proteinG: targets.proteinG,
            carbsG: targets.carbsG,
            fatG: targets.fatG,
            waterMl: targets.waterMl,
          ),
        );
  }

  static NutritionEntry _mapEntry(NutritionEntryRow row) {
    return NutritionEntry(
      id: row.id,
      loggedAt: DateTime.fromMillisecondsSinceEpoch(row.loggedAtMs, isUtc: true),
      mealType: _parseMealType(row.mealType),
      name: row.name,
      caloriesKcal: row.caloriesKcal,
      proteinG: row.proteinG,
      carbsG: row.carbsG,
      fatG: row.fatG,
      fiberG: row.fiberG,
      notes: row.notes,
    );
  }

  static MacroTargets _mapTargets(MacroTargetsRow row) {
    return MacroTargets(
      caloriesKcal: row.caloriesKcal,
      proteinG: row.proteinG,
      carbsG: row.carbsG,
      fatG: row.fatG,
      waterMl: row.waterMl,
    );
  }

  static MealType _parseMealType(String raw) {
    for (final value in MealType.values) {
      if (value.name == raw) return value;
    }
    return MealType.snack;
  }
}
