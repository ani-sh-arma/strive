import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../core/domain/engines/nutrition_engine.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/nutrition_entities.dart';

const _uuid = Uuid();

/// Result returned after logging a meal entry.
class MealLogResult {
  const MealLogResult({
    required this.entry,
    required this.awardedProteinXp,
    required this.xpAwarded,
  });

  final NutritionEntry entry;
  final bool awardedProteinXp;
  final int xpAwarded;
}

/// Pure Dart nutrition analytics engine provider.
final nutritionEngineProvider = Provider<NutritionEngine>(
  (ref) => const NutritionEngine(),
);

/// Currently selected calendar day in [NutritionScreen], normalized to UTC
/// midnight using the device's local date.
final selectedNutritionDayProvider = StateProvider<DateTime>((ref) {
  return NutritionEngine.localDayAsUtcMidnight(DateTime.now());
});

/// Canonical UTC midnight representing today's local date.
final _todayNutritionUtcDayProvider = Provider<DateTime>((ref) {
  return NutritionEngine.localDayAsUtcMidnight(DateTime.now());
});

/// Stream of nutrition entries logged for [selectedNutritionDayProvider].
final dayNutritionEntriesProvider = StreamProvider<List<NutritionEntry>>((ref) {
  final day = ref.watch(selectedNutritionDayProvider);
  return ref.watch(nutritionRepositoryProvider).watchEntriesForDay(day);
});

/// Stream of hydration volume (`ml`) logged for [selectedNutritionDayProvider].
final dayWaterMlProvider = StreamProvider<int>((ref) {
  final day = ref.watch(selectedNutritionDayProvider);
  return ref.watch(nutritionRepositoryProvider).watchWaterMlForDay(day);
});

/// Stream of hydration volume (`ml`) logged for today.
final todayWaterMlProvider = StreamProvider<int>((ref) {
  final today = ref.watch(_todayNutritionUtcDayProvider);
  return ref.watch(nutritionRepositoryProvider).watchWaterMlForDay(today);
});

/// Derived [DailyNutritionSummary] for the currently selected day.
final dailyNutritionSummaryProvider = Provider<DailyNutritionSummary>((ref) {
  final engine = ref.watch(nutritionEngineProvider);
  final day = ref.watch(selectedNutritionDayProvider);
  final entries = ref.watch(dayNutritionEntriesProvider).valueOrNull ?? const [];
  final waterMl = ref.watch(dayWaterMlProvider).valueOrNull ?? 0;
  final targets =
      ref.watch(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;

  return engine.computeDailySummary(
    day: day,
    entries: entries,
    waterMl: waterMl,
    targets: targets,
  );
});

/// Derived [DailyNutritionSummary] always anchored to today — safe to reuse
/// across `HealthHubScreen` and `TodayScreen` regardless of selected browse day.
final todayNutritionSummaryProvider = Provider<DailyNutritionSummary>((ref) {
  final engine = ref.watch(nutritionEngineProvider);
  final today = ref.watch(_todayNutritionUtcDayProvider);
  final allEntries =
      ref.watch(allNutritionEntriesProvider).valueOrNull ?? const [];
  final waterMl = ref.watch(todayWaterMlProvider).valueOrNull ?? 0;
  final targets =
      ref.watch(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;

  return engine.computeDailySummary(
    day: today,
    entries: allEntries,
    waterMl: waterMl,
    targets: targets,
  );
});

/// Consecutive calendar days hitting at least 90% of the daily protein target.
final proteinStreakDaysProvider = Provider<int>((ref) {
  final engine = ref.watch(nutritionEngineProvider);
  final allEntries =
      ref.watch(allNutritionEntriesProvider).valueOrNull ?? const [];
  final targets =
      ref.watch(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;
  final today = ref.watch(_todayNutritionUtcDayProvider);

  return engine.computeProteinStreakDays(
    allEntries: allEntries,
    targets: targets,
    now: today,
  );
});

/// Trailing 7-day average protein goal completion (`0.0..1.0`) across active days.
final weeklyProteinAdherenceProvider = Provider<double>((ref) {
  final engine = ref.watch(nutritionEngineProvider);
  final allEntries =
      ref.watch(allNutritionEntriesProvider).valueOrNull ?? const [];
  final targets =
      ref.watch(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;
  final today = ref.watch(_todayNutritionUtcDayProvider);

  return engine.computeWeeklyAverageAdherence(
    allEntries: allEntries,
    targets: targets,
    now: today,
  );
});

/// Coordinator handling nutrition CRUD, hydration updates, macro target edits,
/// and deduplicated daily protein goal XP awards.
final nutritionActionsProvider = Provider<NutritionActions>(
  (ref) => NutritionActions(ref),
);

class NutritionActions {
  const NutritionActions(this._ref);

  final Ref _ref;

  /// Moves [selectedNutritionDayProvider] to [day] normalized to UTC midnight.
  void selectDay(DateTime day) {
    _ref.read(selectedNutritionDayProvider.notifier).state =
        NutritionEngine.utcMidnight(day);
  }

  /// Shifts [selectedNutritionDayProvider] by [deltaDays], clamped at today.
  void shiftDay(int deltaDays) {
    final current = _ref.read(selectedNutritionDayProvider);
    final today = NutritionEngine.localDayAsUtcMidnight(DateTime.now());
    final candidate =
        DateTime.utc(current.year, current.month, current.day + deltaDays);
    _ref.read(selectedNutritionDayProvider.notifier).state =
        candidate.isAfter(today) ? today : candidate;
  }

  /// Jumps [selectedNutritionDayProvider] back to today.
  void selectToday() {
    _ref.read(selectedNutritionDayProvider.notifier).state =
        NutritionEngine.localDayAsUtcMidnight(DateTime.now());
  }

  /// Logs a meal entry in canonical SI units (`kcal` and grams) and awards a
  /// deduplicated once-per-day [XpEventType.proteinGoal] bonus if logging for
  /// today crosses the daily protein threshold.
  Future<MealLogResult> logMeal({
    required String name,
    required MealType mealType,
    required double caloriesKcal,
    required double proteinG,
    required double carbsG,
    required double fatG,
    DateTime? day,
    double? fiberG,
    String? notes,
  }) async {
    final repo = _ref.read(nutritionRepositoryProvider);
    final engine = _ref.read(nutritionEngineProvider);
    final nowLocal = DateTime.now();
    final todayUtc = NutritionEngine.localDayAsUtcMidnight(nowLocal);
    final targetDay = day != null
        ? NutritionEngine.utcMidnight(day)
        : _ref.read(selectedNutritionDayProvider);

    // Anchor loggedAt inside targetDay's UTC calendar date while preserving
    // chronological wall-clock ordering within the day.
    final loggedAt = DateTime.utc(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      nowLocal.hour,
      nowLocal.minute,
      nowLocal.second,
      nowLocal.millisecond,
    );

    final entry = NutritionEntry(
      id: _uuid.v4(),
      loggedAt: loggedAt,
      mealType: mealType,
      name: name.trim(),
      caloriesKcal: caloriesKcal < 0 ? 0 : caloriesKcal,
      proteinG: proteinG < 0 ? 0 : proteinG,
      carbsG: carbsG < 0 ? 0 : carbsG,
      fatG: fatG < 0 ? 0 : fatG,
      fiberG: fiberG,
      notes: notes,
    );

    await repo.upsertEntry(entry);

    var awardedXp = 0;
    if (targetDay == todayUtc) {
      final endOfDay = targetDay
          .add(const Duration(days: 1))
          .subtract(const Duration(milliseconds: 1));
      final dayEntries = await repo.getEntriesInRange(targetDay, endOfDay);
      final targets = await repo.getMacroTargets();
      final summary = engine.computeDailySummary(
        day: targetDay,
        entries: dayEntries,
        waterMl: 0,
        targets: targets,
      );

      if (summary.hitProteinTarget) {
        awardedXp = await _awardProteinGoalXpIfNeeded(targetDay);
      }
    }

    return MealLogResult(
      entry: entry,
      awardedProteinXp: awardedXp > 0,
      xpAwarded: awardedXp,
    );
  }

  /// Logs one of the curated 1-tap [NutritionPreset] items.
  Future<MealLogResult> logPreset(
    NutritionPreset preset, {
    DateTime? day,
  }) {
    return logMeal(
      name: preset.name,
      mealType: preset.mealType,
      caloriesKcal: preset.caloriesKcal,
      proteinG: preset.proteinG,
      carbsG: preset.carbsG,
      fatG: preset.fatG,
      day: day,
    );
  }

  /// Deletes a logged meal entry by its ID.
  Future<void> deleteMeal(String id) async {
    await _ref.read(nutritionRepositoryProvider).deleteEntry(id);
  }

  /// Adjusts daily hydration volume by [deltaMl] (`+250`, `+500`, `-250`).
  Future<int> addWater(int deltaMl, {DateTime? day}) async {
    final targetDay = day != null
        ? NutritionEngine.utcMidnight(day)
        : _ref.read(selectedNutritionDayProvider);
    return _ref.read(nutritionRepositoryProvider).addWaterMl(targetDay, deltaMl);
  }

  /// Persists updated canonical [MacroTargets].
  Future<void> updateMacroTargets(MacroTargets targets) async {
    await _ref.read(nutritionRepositoryProvider).updateMacroTargets(targets);
  }

  Future<int> _awardProteinGoalXpIfNeeded(DateTime dayUtcMidnight) async {
    final gamificationRepo = _ref.read(gamificationRepositoryProvider);
    final engine = _ref.read(nutritionEngineProvider);
    final eventId = NutritionEngine.proteinGoalXpEventId(dayUtcMidnight);

    final existingEvents = await gamificationRepo.getXpEvents();
    final alreadyAwarded = existingEvents.any(
      (event) =>
          event.id == eventId ||
          (event.type == XpEventType.proteinGoal &&
              NutritionEngine.utcMidnight(event.createdAt) == dayUtcMidnight),
    );
    if (alreadyAwarded) return 0;

    final streakWeeks = _ref.read(streakWeeksProvider);
    final boostPercent =
        _ref.read(xpRankEngineProvider).streakBoostPercent(streakWeeks);
    final xpAmount =
        engine.calculateProteinGoalXp(streakBoostPercent: boostPercent);

    await gamificationRepo.addXpEvent(
      XpEvent(
        id: eventId,
        type: XpEventType.proteinGoal,
        amount: xpAmount,
        description: boostPercent > 0
            ? 'Daily protein goal hit (+$boostPercent% streak)'
            : 'Daily protein goal hit',
        createdAt: dayUtcMidnight,
      ),
    );
    return xpAmount;
  }
}
