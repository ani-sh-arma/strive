import 'dart:math' as math;

import '../entities/nutrition_entities.dart';

/// Curated 1-tap quick-add meal template stored in canonical SI metric units.
class NutritionPreset {
  const NutritionPreset({
    required this.name,
    required this.mealType,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  final String name;
  final MealType mealType;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NutritionPreset &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          mealType == other.mealType &&
          caloriesKcal == other.caloriesKcal &&
          proteinG == other.proteinG &&
          carbsG == other.carbsG &&
          fatG == other.fatG;

  @override
  int get hashCode => Object.hash(
        name,
        mealType,
        caloriesKcal,
        proteinG,
        carbsG,
        fatG,
      );
}

/// Deterministic pure Dart engine for daily nutrition summaries, protein
/// streaks, weekly adherence, and macro calorie checks.
class NutritionEngine {
  const NutritionEngine();

  /// Base XP awarded once per calendar day when reaching the protein target.
  static const int dailyProteinGoalXp = 30;

  /// Fraction of [MacroTargets.proteinG] required to count as hitting target.
  static const double proteinGoalThresholdRatio = 0.90;

  /// Curated high-protein quick-add meal presets (canonical `kcal` & grams).
  static const List<NutritionPreset> defaultQuickPresets = [
    NutritionPreset(
      name: 'Whey protein shake',
      mealType: MealType.snack,
      caloriesKcal: 130,
      proteinG: 25,
      carbsG: 3,
      fatG: 2,
    ),
    NutritionPreset(
      name: 'Chicken & rice bowl',
      mealType: MealType.lunch,
      caloriesKcal: 620,
      proteinG: 52,
      carbsG: 68,
      fatG: 14,
    ),
    NutritionPreset(
      name: 'Greek yogurt & berries',
      mealType: MealType.snack,
      caloriesKcal: 240,
      proteinG: 22,
      carbsG: 28,
      fatG: 4,
    ),
    NutritionPreset(
      name: 'Oats & eggs',
      mealType: MealType.breakfast,
      caloriesKcal: 520,
      proteinG: 30,
      carbsG: 54,
      fatG: 20,
    ),
    NutritionPreset(
      name: 'Salmon & sweet potato',
      mealType: MealType.dinner,
      caloriesKcal: 610,
      proteinG: 44,
      carbsG: 48,
      fatG: 26,
    ),
    NutritionPreset(
      name: 'Cottage cheese & almonds',
      mealType: MealType.snack,
      caloriesKcal: 280,
      proteinG: 28,
      carbsG: 9,
      fatG: 15,
    ),
  ];

  /// Normalizes any [date] instant to canonical UTC midnight (`00:00:00Z`).
  static DateTime utcMidnight(DateTime date) {
    final u = date.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  /// Normalizes a local calendar date (`year`, `month`, `day`) to UTC midnight.
  static DateTime localDayAsUtcMidnight(DateTime localDate) =>
      DateTime.utc(localDate.year, localDate.month, localDate.day);

  /// Canonical UTC `YYYY-MM-DD` string key for [day].
  static String utcDayKey(DateTime day) {
    final u = utcMidnight(day);
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Deterministic XP ledger event ID preventing duplicate daily protein awards.
  static String proteinGoalXpEventId(DateTime day) =>
      'protein_goal_${utcDayKey(day)}';

  /// Estimates energy in canonical `kcal` using the standard Atwater factors
  /// (`4 * protein + 4 * carbs + 9 * fat`).
  static double macroDerivedCalories({
    required double proteinG,
    required double carbsG,
    required double fatG,
  }) {
    final p = proteinG < 0 ? 0.0 : proteinG;
    final c = carbsG < 0 ? 0.0 : carbsG;
    final f = fatG < 0 ? 0.0 : fatG;
    return (p * 4.0) + (c * 4.0) + (f * 9.0);
  }

  /// Computes XP earned for hitting the daily protein target with an optional
  /// streak boost percentage (e.g., `15` for `+15%`).
  int calculateProteinGoalXp({int streakBoostPercent = 0}) {
    final safeBoost = math.max(0, streakBoostPercent);
    return (dailyProteinGoalXp * (1.0 + (safeBoost / 100.0))).round();
  }

  /// Aggregates all [entries] matching [day]'s UTC calendar date and builds a
  /// [DailyNutritionSummary].
  DailyNutritionSummary computeDailySummary({
    required DateTime day,
    required List<NutritionEntry> entries,
    required int waterMl,
    required MacroTargets targets,
  }) {
    final targetDay = utcMidnight(day);
    final matchingEntries = <NutritionEntry>[];
    var totalCalories = 0.0;
    var totalProtein = 0.0;
    var totalCarbs = 0.0;
    var totalFat = 0.0;

    for (final entry in entries) {
      if (utcMidnight(entry.loggedAt) != targetDay) continue;
      matchingEntries.add(entry);
      totalCalories += entry.caloriesKcal;
      totalProtein += entry.proteinG;
      totalCarbs += entry.carbsG;
      totalFat += entry.fatG;
    }

    matchingEntries.sort((a, b) => a.loggedAt.compareTo(b.loggedAt));

    return DailyNutritionSummary(
      day: targetDay,
      entries: List<NutritionEntry>.unmodifiable(matchingEntries),
      totalCaloriesKcal: totalCalories,
      totalProteinG: totalProtein,
      totalCarbsG: totalCarbs,
      totalFatG: totalFat,
      waterMl: waterMl < 0 ? 0 : waterMl,
      targets: targets,
    );
  }

  /// Computes consecutive UTC calendar days ending today (or yesterday if
  /// today is still in progress) where total protein reached at least 90% of
  /// [MacroTargets.proteinG].
  int computeProteinStreakDays({
    required List<NutritionEntry> allEntries,
    required MacroTargets targets,
    DateTime? now,
  }) {
    if (targets.proteinG <= 0 || allEntries.isEmpty) return 0;

    final proteinByDay = <DateTime, double>{};
    for (final entry in allEntries) {
      final key = utcMidnight(entry.loggedAt);
      proteinByDay[key] = (proteinByDay[key] ?? 0.0) + entry.proteinG;
    }

    final threshold = targets.proteinG * proteinGoalThresholdRatio;
    final hitDays = <DateTime>{
      for (final item in proteinByDay.entries)
        if (item.value >= threshold) item.key,
    };
    if (hitDays.isEmpty) return 0;

    final today = utcMidnight(now ?? DateTime.now());
    var cursor = hitDays.contains(today)
        ? today
        : DateTime.utc(today.year, today.month, today.day - 1);

    var streak = 0;
    while (hitDays.contains(cursor)) {
      streak++;
      cursor = DateTime.utc(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  /// Computes the average daily protein goal completion (`0.0..1.0`) across
  /// active days (days with at least one logged entry) within the trailing
  /// 7-day UTC window ending on [now].
  double computeWeeklyAverageAdherence({
    required List<NutritionEntry> allEntries,
    required MacroTargets targets,
    DateTime? now,
  }) {
    if (targets.proteinG <= 0 || allEntries.isEmpty) return 0.0;

    final today = utcMidnight(now ?? DateTime.now());
    final windowStart = DateTime.utc(today.year, today.month, today.day - 6);

    final proteinByActiveDay = <DateTime, double>{};
    for (final entry in allEntries) {
      final day = utcMidnight(entry.loggedAt);
      if (day.isBefore(windowStart) || day.isAfter(today)) continue;
      proteinByActiveDay[day] =
          (proteinByActiveDay[day] ?? 0.0) + entry.proteinG;
    }

    if (proteinByActiveDay.isEmpty) return 0.0;

    var sumCompletion = 0.0;
    for (final totalProtein in proteinByActiveDay.values) {
      sumCompletion += (totalProtein / targets.proteinG).clamp(0.0, 1.0);
    }
    return (sumCompletion / proteinByActiveDay.length).clamp(0.0, 1.0);
  }
}
