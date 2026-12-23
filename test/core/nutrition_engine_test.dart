import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/engines/nutrition_engine.dart';
import 'package:myoforge/core/domain/engines/unit_converter.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';

void main() {
  const engine = NutritionEngine();

  NutritionEntry entry({
    required String id,
    required DateTime loggedAt,
    required double proteinG,
    double caloriesKcal = 500,
    double carbsG = 50,
    double fatG = 15,
    MealType mealType = MealType.lunch,
    String name = 'Test meal',
  }) {
    return NutritionEntry(
      id: id,
      loggedAt: loggedAt,
      mealType: mealType,
      name: name,
      caloriesKcal: caloriesKcal,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
    );
  }

  group('NutritionEngine.defaultQuickPresets', () {
    test('contains curated non-empty presets with positive macros', () {
      expect(NutritionEngine.defaultQuickPresets.length, greaterThanOrEqualTo(6));
      final names = NutritionEngine.defaultQuickPresets.map((p) => p.name).toSet();
      expect(
        names,
        containsAll([
          'Whey protein shake',
          'Chicken & rice bowl',
          'Greek yogurt & berries',
          'Oats & eggs',
          'Salmon & sweet potato',
          'Cottage cheese & almonds',
        ]),
      );
      for (final preset in NutritionEngine.defaultQuickPresets) {
        expect(preset.caloriesKcal, greaterThan(0));
        expect(preset.proteinG, greaterThan(0));
      }
      expect(NutritionEngine.dailyProteinGoalXp, 30);
    });
  });

  group('NutritionEngine.computeDailySummary', () {
    test('filters to matching UTC calendar day and computes totals accurately', () {
      final targetDay = DateTime.utc(2026, 12, 23);
      const targets = MacroTargets(
        caloriesKcal: 2400,
        proteinG: 170,
        carbsG: 260,
        fatG: 75,
        waterMl: 3000,
      );

      final entries = [
        entry(
          id: 'prev',
          loggedAt: DateTime.utc(2026, 12, 22, 23, 59, 59),
          caloriesKcal: 700,
          proteinG: 60,
          carbsG: 70,
          fatG: 20,
        ),
        entry(
          id: 'm1',
          loggedAt: DateTime.utc(2026, 12, 23, 7, 30),
          mealType: MealType.breakfast,
          caloriesKcal: 520,
          proteinG: 35,
          carbsG: 54,
          fatG: 20,
        ),
        entry(
          id: 'm2',
          loggedAt: DateTime.utc(2026, 12, 23, 13, 0),
          mealType: MealType.lunch,
          caloriesKcal: 880,
          proteinG: 120,
          carbsG: 80,
          fatG: 18,
        ),
        entry(
          id: 'next',
          loggedAt: DateTime.utc(2026, 12, 24, 0, 0, 0),
          caloriesKcal: 400,
          proteinG: 40,
          carbsG: 40,
          fatG: 10,
        ),
      ];

      final summary = engine.computeDailySummary(
        day: targetDay,
        entries: entries,
        waterMl: 1750,
        targets: targets,
      );

      expect(summary.day, DateTime.utc(2026, 12, 23));
      expect(summary.entries.map((e) => e.id).toList(), ['m1', 'm2']);
      expect(summary.totalCaloriesKcal, 1400);
      expect(summary.totalProteinG, 155);
      expect(summary.totalCarbsG, 134);
      expect(summary.totalFatG, 38);
      expect(summary.remainingCaloriesKcal, 1000);
      expect(summary.waterMl, 1750);
      // 155 >= 170 * 0.90 (153)
      expect(summary.hitProteinTarget, isTrue);
    });

    test('returns hitProteinTarget false below 90% and clamps negative water', () {
      const targets = MacroTargets(proteinG: 100);
      final summary = engine.computeDailySummary(
        day: DateTime.utc(2026, 12, 23),
        entries: [
          entry(
            id: 'm1',
            loggedAt: DateTime.utc(2026, 12, 23, 10),
            proteinG: 89.9,
          ),
        ],
        waterMl: -250,
        targets: targets,
      );

      expect(summary.hitProteinTarget, isFalse);
      expect(summary.waterMl, 0);
    });
  });

  group('NutritionEngine.computeProteinStreakDays', () {
    const targets = MacroTargets(proteinG: 100); // 90% threshold = 90g
    final now = DateTime.utc(2026, 12, 23, 14);

    test('returns 0 for empty history or non-positive protein target', () {
      expect(
        engine.computeProteinStreakDays(
          allEntries: const [],
          targets: targets,
          now: now,
        ),
        0,
      );
      expect(
        engine.computeProteinStreakDays(
          allEntries: [entry(id: 'e1', loggedAt: now, proteinG: 100)],
          targets: const MacroTargets(proteinG: 0),
          now: now,
        ),
        0,
      );
    });

    test('counts consecutive days ending today (including split meals)', () {
      final entries = [
        entry(id: 'd0a', loggedAt: DateTime.utc(2026, 12, 23, 8), proteinG: 45),
        entry(id: 'd0b', loggedAt: DateTime.utc(2026, 12, 23, 12), proteinG: 45),
        entry(id: 'd1', loggedAt: DateTime.utc(2026, 12, 22, 18), proteinG: 95),
        entry(id: 'd2', loggedAt: DateTime.utc(2026, 12, 21, 18), proteinG: 110),
      ];

      expect(
        engine.computeProteinStreakDays(
          allEntries: entries,
          targets: targets,
          now: now,
        ),
        3,
      );
    });

    test('preserves active streak when today is still in progress', () {
      final entries = [
        entry(id: 'd0', loggedAt: DateTime.utc(2026, 12, 23, 8), proteinG: 30),
        entry(id: 'd1', loggedAt: DateTime.utc(2026, 12, 22, 18), proteinG: 90),
        entry(id: 'd2', loggedAt: DateTime.utc(2026, 12, 21, 18), proteinG: 100),
      ];

      expect(
        engine.computeProteinStreakDays(
          allEntries: entries,
          targets: targets,
          now: now,
        ),
        2,
      );
    });

    test('breaks streak when there is a missed calendar day gap', () {
      final entries = [
        entry(id: 'd0', loggedAt: DateTime.utc(2026, 12, 23, 12), proteinG: 100),
        // d1 (Dec 22) missed
        entry(id: 'd2', loggedAt: DateTime.utc(2026, 12, 21, 18), proteinG: 100),
        entry(id: 'd3', loggedAt: DateTime.utc(2026, 12, 20, 18), proteinG: 100),
      ];

      expect(
        engine.computeProteinStreakDays(
          allEntries: entries,
          targets: targets,
          now: now,
        ),
        1,
      );
    });

    test('returns 0 when both today and yesterday missed target', () {
      final entries = [
        entry(id: 'd2', loggedAt: DateTime.utc(2026, 12, 21, 18), proteinG: 120),
      ];

      expect(
        engine.computeProteinStreakDays(
          allEntries: entries,
          targets: targets,
          now: now,
        ),
        0,
      );
    });
  });

  group('NutritionEngine.computeWeeklyAverageAdherence', () {
    const targets = MacroTargets(proteinG: 100);
    final now = DateTime.utc(2026, 12, 23, 18);

    test('averages completion across active days within trailing 7 days', () {
      final entries = [
        // Outside 7-day window (Dec 16 is 7 days before Dec 23 -> excluded)
        entry(id: 'old', loggedAt: DateTime.utc(2026, 12, 16, 12), proteinG: 10),
        // Active day 1: 120g -> clamped to 1.0
        entry(id: 'a1', loggedAt: DateTime.utc(2026, 12, 17, 12), proteinG: 120),
        // Active day 2: 50g -> 0.5
        entry(id: 'a2', loggedAt: DateTime.utc(2026, 12, 20, 12), proteinG: 50),
        // Active day 3: 60g + 30g = 90g -> 0.9
        entry(id: 'a3a', loggedAt: DateTime.utc(2026, 12, 23, 8), proteinG: 60),
        entry(id: 'a3b', loggedAt: DateTime.utc(2026, 12, 23, 13), proteinG: 30),
      ];

      final adherence = engine.computeWeeklyAverageAdherence(
        allEntries: entries,
        targets: targets,
        now: now,
      );
      expect(adherence, closeTo((1.0 + 0.5 + 0.9) / 3.0, 0.0001));
    });

    test('returns 0.0 with no active days in window', () {
      final adherence = engine.computeWeeklyAverageAdherence(
        allEntries: [
          entry(id: 'old', loggedAt: DateTime.utc(2026, 12, 1, 12), proteinG: 100),
        ],
        targets: targets,
        now: now,
      );
      expect(adherence, 0.0);
    });
  });

  group('Macro check, XP boost, and energy unit roundtrips', () {
    test('macroDerivedCalories computes 4P + 4C + 9F', () {
      expect(
        NutritionEngine.macroDerivedCalories(
          proteinG: 170,
          carbsG: 260,
          fatG: 75,
        ),
        closeTo(170 * 4 + 260 * 4 + 75 * 9, 0.0001),
      );
    });

    test('calculateProteinGoalXp applies streak boost accurately', () {
      expect(engine.calculateProteinGoalXp(streakBoostPercent: 0), 30);
      expect(engine.calculateProteinGoalXp(streakBoostPercent: 10), 33);
      expect(engine.calculateProteinGoalXp(streakBoostPercent: 25), 38);
    });

    test('UnitConverter kcal <-> kJ roundtrip preserves canonical energy', () {
      const canonicalKcal = 2400.0;
      final kj = UnitConverter.fromCanonicalKcal(canonicalKcal, EnergyUnit.kj);
      expect(kj, closeTo(10041.6, 0.01));
      expect(
        UnitConverter.toCanonicalKcal(kj, EnergyUnit.kj),
        closeTo(canonicalKcal, 0.0001),
      );
      expect(
        UnitConverter.formatEnergy(canonicalKcal, EnergyUnit.kcal),
        '2,400 kcal',
      );
      expect(
        UnitConverter.formatEnergy(canonicalKcal, EnergyUnit.kj),
        '10,042 kJ',
      );
    });
  });
}
