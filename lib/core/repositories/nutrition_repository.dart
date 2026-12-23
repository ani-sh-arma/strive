import '../domain/entities/nutrition_entities.dart';

/// Persistence-agnostic contract for nutrition entries, daily hydration, and macro targets.
abstract class NutritionRepository {
  Stream<List<NutritionEntry>> watchEntriesForDay(DateTime day);

  Future<List<NutritionEntry>> getEntriesInRange(
    DateTime start,
    DateTime end,
  );

  Stream<List<NutritionEntry>> watchAllEntries();

  Future<void> upsertEntry(NutritionEntry entry);

  Future<void> deleteEntry(String id);

  Stream<int> watchWaterMlForDay(DateTime day);

  Future<int> addWaterMl(DateTime day, int deltaMl);

  Future<void> setWaterMl(DateTime day, int waterMl);

  Stream<MacroTargets> watchMacroTargets();

  Future<MacroTargets> getMacroTargets();

  Future<void> updateMacroTargets(MacroTargets targets);
}
