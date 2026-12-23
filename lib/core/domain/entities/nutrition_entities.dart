import 'package:collection/collection.dart';

/// Meal slot classification for daily nutrition logs.
enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snack');

  const MealType(this.displayName);
  final String displayName;
}

/// A single logged food or meal entry.
///
/// **Canonical storage rule:** energy is stored in `kcal`, macronutrients in
/// grams (`g`), and hydration in milliliters (`ml`). Convert to/from `kJ` or
/// imperial units strictly at the UI layer via `UnitConverter`.
class NutritionEntry {
  const NutritionEntry({
    required this.id,
    required this.loggedAt,
    required this.mealType,
    required this.name,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    this.notes,
  });

  final String id;
  final DateTime loggedAt;
  final MealType mealType;
  final String name;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final String? notes;

  NutritionEntry copyWith({
    String? id,
    DateTime? loggedAt,
    MealType? mealType,
    String? name,
    double? caloriesKcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    bool clearFiberG = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return NutritionEntry(
      id: id ?? this.id,
      loggedAt: loggedAt ?? this.loggedAt,
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: clearFiberG ? null : (fiberG ?? this.fiberG),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NutritionEntry &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          loggedAt == other.loggedAt &&
          mealType == other.mealType &&
          name == other.name &&
          caloriesKcal == other.caloriesKcal &&
          proteinG == other.proteinG &&
          carbsG == other.carbsG &&
          fatG == other.fatG &&
          fiberG == other.fiberG &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        loggedAt,
        mealType,
        name,
        caloriesKcal,
        proteinG,
        carbsG,
        fatG,
        fiberG,
        notes,
      );
}

/// Daily nutrition and hydration targets stored canonically in SI units.
class MacroTargets {
  const MacroTargets({
    this.caloriesKcal = 2400,
    this.proteinG = 170,
    this.carbsG = 260,
    this.fatG = 75,
    this.waterMl = 3000,
  });

  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int waterMl;

  static const MacroTargets defaults = MacroTargets();

  MacroTargets copyWith({
    double? caloriesKcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    int? waterMl,
  }) {
    return MacroTargets(
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      waterMl: waterMl ?? this.waterMl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MacroTargets &&
          runtimeType == other.runtimeType &&
          caloriesKcal == other.caloriesKcal &&
          proteinG == other.proteinG &&
          carbsG == other.carbsG &&
          fatG == other.fatG &&
          waterMl == other.waterMl;

  @override
  int get hashCode => Object.hash(
        caloriesKcal,
        proteinG,
        carbsG,
        fatG,
        waterMl,
      );
}

/// Aggregated nutrition totals and target progress for a single UTC day.
class DailyNutritionSummary {
  const DailyNutritionSummary({
    required this.day,
    required this.entries,
    required this.totalCaloriesKcal,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatG,
    required this.waterMl,
    required this.targets,
  });

  /// Canonical UTC midnight representing the summary date.
  final DateTime day;
  final List<NutritionEntry> entries;
  final double totalCaloriesKcal;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final int waterMl;
  final MacroTargets targets;

  double get remainingCaloriesKcal => targets.caloriesKcal - totalCaloriesKcal;

  double get proteinProgress {
    if (targets.proteinG <= 0) return 0.0;
    return totalProteinG / targets.proteinG;
  }

  double get caloriesProgress {
    if (targets.caloriesKcal <= 0) return 0.0;
    return totalCaloriesKcal / targets.caloriesKcal;
  }

  double get waterProgress {
    if (targets.waterMl <= 0) return 0.0;
    return waterMl / targets.waterMl;
  }

  /// True once logged protein reaches at least 90% of [MacroTargets.proteinG].
  bool get hitProteinTarget => totalProteinG >= targets.proteinG * 0.9;

  DailyNutritionSummary copyWith({
    DateTime? day,
    List<NutritionEntry>? entries,
    double? totalCaloriesKcal,
    double? totalProteinG,
    double? totalCarbsG,
    double? totalFatG,
    int? waterMl,
    MacroTargets? targets,
  }) {
    return DailyNutritionSummary(
      day: day ?? this.day,
      entries: entries ?? this.entries,
      totalCaloriesKcal: totalCaloriesKcal ?? this.totalCaloriesKcal,
      totalProteinG: totalProteinG ?? this.totalProteinG,
      totalCarbsG: totalCarbsG ?? this.totalCarbsG,
      totalFatG: totalFatG ?? this.totalFatG,
      waterMl: waterMl ?? this.waterMl,
      targets: targets ?? this.targets,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyNutritionSummary &&
          runtimeType == other.runtimeType &&
          day == other.day &&
          const ListEquality<NutritionEntry>().equals(entries, other.entries) &&
          totalCaloriesKcal == other.totalCaloriesKcal &&
          totalProteinG == other.totalProteinG &&
          totalCarbsG == other.totalCarbsG &&
          totalFatG == other.totalFatG &&
          waterMl == other.waterMl &&
          targets == other.targets;

  @override
  int get hashCode => Object.hash(
        day,
        const ListEquality<NutritionEntry>().hash(entries),
        totalCaloriesKcal,
        totalProteinG,
        totalCarbsG,
        totalFatG,
        waterMl,
        targets,
      );
}
