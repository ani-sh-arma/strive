import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/engines/weekly_quest_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/mobility_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/quest_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  const engine = WeeklyQuestEngine();
  final wednesdayNow = DateTime.utc(2026, 12, 23, 14, 30);
  final mondayStart = DateTime.utc(2026, 12, 21, 0, 0);
  final priorSundayEnd = DateTime.utc(2026, 12, 20, 23, 59, 59);
  final nextMondayStart = DateTime.utc(2026, 12, 28, 0, 0);

  MuscleGroupStats makeGroup(String id, double sets) {
    return MuscleGroupStats(
      muscleGroupId: id,
      effectiveWeeklySets: sets,
      directSets: sets,
      synergistSets: 0,
      averageRecoveryPercent: 100,
      status: sets <= 0 ? VolumeStatus.zero : VolumeStatus.optimal,
      subMuscles: const [],
    );
  }

  WorkoutSession makeSession({
    required String id,
    required DateTime startedAt,
    DateTime? endedAt,
    bool hasWorkingSet = true,
  }) {
    return WorkoutSession(
      id: id,
      name: 'Session $id',
      startedAt: startedAt,
      endedAt: endedAt,
      sets: [
        LoggedSet(
          id: '${id}_s1',
          sessionId: id,
          exerciseId: 'barbell_bench_press',
          orderIndex: 0,
          setType: hasWorkingSet ? SetType.working : SetType.warmup,
          weightKg: 80,
          reps: 8,
          isCompleted: true,
        ),
      ],
    );
  }

  group('WeeklyQuestEngine date helpers', () {
    test('weekStartUtc anchors any day in the week to UTC Monday midnight', () {
      expect(WeeklyQuestEngine.weekStartUtc(mondayStart), mondayStart);
      expect(WeeklyQuestEngine.weekStartUtc(wednesdayNow), mondayStart);
      expect(
        WeeklyQuestEngine.weekStartUtc(DateTime.utc(2026, 12, 27, 23, 59)),
        mondayStart,
      );
      expect(
        WeeklyQuestEngine.weekStartUtc(nextMondayStart),
        nextMondayStart,
      );
      expect(
        WeeklyQuestEngine.weekStartUtc(priorSundayEnd),
        DateTime.utc(2026, 12, 14, 0, 0),
      );
    });

    test('weekKeyFor returns deterministic ISO-8601 week keys', () {
      expect(WeeklyQuestEngine.weekKeyFor(mondayStart), '2026-W52');
      expect(WeeklyQuestEngine.weekKeyFor(wednesdayNow), '2026-W52');
      expect(
        WeeklyQuestEngine.weekKeyFor(DateTime.utc(2026, 12, 27, 22, 0)),
        '2026-W52',
      );
      expect(WeeklyQuestEngine.weekKeyFor(nextMondayStart), '2026-W53');
      expect(
        WeeklyQuestEngine.weekKeyFor(DateTime.utc(2027, 1, 4, 8, 0)),
        '2027-W01',
      );
      expect(WeeklyQuestEngine.weekKeyFor(priorSundayEnd), '2026-W51');
    });
  });

  group('WeeklyQuestEngine.computeWeeklyQuests', () {
    test('returns 5 canonical zero-state quests when no activity exists', () {
      final quests = engine.computeWeeklyQuests(
        sessions: const [],
        muscleGroupStats: const [],
        cardioSessions: const [],
        nutritionEntries: const [],
        macroTargets: MacroTargets.defaults,
        mobilityCompletions: const [],
        xpEvents: const [],
        now: wednesdayNow,
      );

      expect(quests, hasLength(5));
      expect(
        quests.map((q) => q.id).toList(),
        [
          'all_11_groups',
          'strength_3_sessions',
          'conditioning_3_sessions',
          'protein_5_days',
          'mobility_4_drills',
        ],
      );
      expect(
        quests.map((q) => q.category).toList(),
        [
          WeeklyQuestCategory.coverage,
          WeeklyQuestCategory.strength,
          WeeklyQuestCategory.conditioning,
          WeeklyQuestCategory.nutrition,
          WeeklyQuestCategory.mobility,
        ],
      );
      expect(quests.map((q) => q.xpReward).toList(), [250, 100, 120, 150, 80]);
      expect(quests.map((q) => q.targetValue).toList(), [11, 3, 3, 5, 4]);
      expect(
        quests.map((q) => q.unitLabel).toList(),
        ['groups', 'workouts', 'sessions', 'days', 'drills'],
      );
      expect(
        quests.map((q) => q.title).toList(),
        [
          'Train all 11 muscle groups',
          'Complete 3 strength workouts',
          'Log 3 cardio sessions',
          'Hit protein target 5 days',
          'Complete 4 mobility drills',
        ],
      );

      for (final quest in quests) {
        expect(quest.weekKey, '2026-W52');
        expect(quest.currentValue, 0);
        expect(quest.isCompleted, isFalse);
        expect(quest.isClaimed, isFalse);
        expect(quest.progress, 0.0);
      }
    });

    test('computes all 5 counters accurately and excludes out-of-week items',
        () {
      final groups = [
        makeGroup('shoulders', 4),
        makeGroup('chest', 6),
        makeGroup('back', 0.001), // at threshold -> excluded
        makeGroup('biceps', 0.002), // above threshold -> counted
        makeGroup('triceps', 0),
        makeGroup('forearms', 2),
        makeGroup('abs', 3),
        makeGroup('glutes', 5),
        makeGroup('quads', 8),
        makeGroup('hamstrings', 4),
        makeGroup('calves', 3),
      ];

      final sessions = [
        // Prior week -> excluded
        makeSession(
          id: 'prev',
          startedAt: priorSundayEnd.subtract(const Duration(hours: 1)),
          endedAt: priorSundayEnd,
        ),
        // Next week -> excluded
        makeSession(
          id: 'next',
          startedAt: nextMondayStart,
          endedAt: nextMondayStart.add(const Duration(minutes: 45)),
        ),
        // Active (no endedAt) -> excluded
        makeSession(
          id: 'active',
          startedAt: mondayStart.add(const Duration(hours: 9)),
        ),
        // Warmup-only -> excluded
        makeSession(
          id: 'warmup_only',
          startedAt: mondayStart.add(const Duration(hours: 11)),
          endedAt: mondayStart.add(const Duration(hours: 12)),
          hasWorkingSet: false,
        ),
        // Valid current-week sessions (2)
        makeSession(
          id: 's1',
          startedAt: mondayStart,
          endedAt: mondayStart,
        ),
        makeSession(
          id: 's2',
          startedAt: DateTime.utc(2026, 12, 23, 7, 0),
          endedAt: DateTime.utc(2026, 12, 23, 8, 0),
        ),
      ];

      final cardioSessions = [
        // Prior week -> excluded
        CardioSession(
          id: 'c_prev',
          startedAt: priorSundayEnd,
          durationSeconds: 1800,
          modality: CardioModality.run,
          zone: CardioZone.zone2Aerobic,
        ),
        // Current week (3)
        CardioSession(
          id: 'c1',
          startedAt: mondayStart,
          durationSeconds: 1800,
          modality: CardioModality.cycle,
          zone: CardioZone.zone2Aerobic,
        ),
        CardioSession(
          id: 'c2',
          startedAt: DateTime.utc(2026, 12, 22, 6, 30),
          durationSeconds: 1200,
          modality: CardioModality.run,
          zone: CardioZone.zone3Tempo,
        ),
        CardioSession(
          id: 'c3',
          startedAt: DateTime.utc(2026, 12, 27, 23, 59),
          durationSeconds: 1500,
          modality: CardioModality.row,
          zone: CardioZone.zone4Threshold,
        ),
        // Next week -> excluded
        CardioSession(
          id: 'c_next',
          startedAt: nextMondayStart,
          durationSeconds: 1800,
          modality: CardioModality.walk,
          zone: CardioZone.zone1Recovery,
        ),
      ];

      const targets = MacroTargets(proteinG: 200); // 90% threshold = 180g
      final nutritionEntries = [
        // Prior week -> excluded
        NutritionEntry(
          id: 'n_prev',
          loggedAt: priorSundayEnd,
          mealType: MealType.dinner,
          name: 'Old meal',
          caloriesKcal: 800,
          proteinG: 200,
          carbsG: 40,
          fatG: 20,
        ),
        // Mon: 100 + 80 = 180g (exact 90% threshold -> HIT day 1)
        NutritionEntry(
          id: 'n1',
          loggedAt: DateTime.utc(2026, 12, 21, 8, 0),
          mealType: MealType.breakfast,
          name: 'Breakfast',
          caloriesKcal: 500,
          proteinG: 100,
          carbsG: 40,
          fatG: 15,
        ),
        NutritionEntry(
          id: 'n2',
          loggedAt: DateTime.utc(2026, 12, 21, 19, 0),
          mealType: MealType.dinner,
          name: 'Dinner',
          caloriesKcal: 600,
          proteinG: 80,
          carbsG: 40,
          fatG: 15,
        ),
        // Tue: 179.9g (below 90% -> MISS)
        NutritionEntry(
          id: 'n3',
          loggedAt: DateTime.utc(2026, 12, 22, 12, 0),
          mealType: MealType.lunch,
          name: 'Lunch',
          caloriesKcal: 700,
          proteinG: 179.9,
          carbsG: 40,
          fatG: 15,
        ),
        // Wed: 210g (HIT day 2)
        NutritionEntry(
          id: 'n4',
          loggedAt: DateTime.utc(2026, 12, 23, 12, 0),
          mealType: MealType.lunch,
          name: 'Big bowl',
          caloriesKcal: 800,
          proteinG: 210,
          carbsG: 50,
          fatG: 20,
        ),
        // Next week -> excluded
        NutritionEntry(
          id: 'n_next',
          loggedAt: nextMondayStart,
          mealType: MealType.breakfast,
          name: 'Next week',
          caloriesKcal: 800,
          proteinG: 220,
          carbsG: 50,
          fatG: 20,
        ),
      ];

      final mobilityCompletions = [
        // Prior week -> excluded
        MobilityDrillCompletion(
          id: 'm_prev',
          drillId: 'd1',
          completedAt: priorSundayEnd,
        ),
        // Current week (4)
        MobilityDrillCompletion(
          id: 'm1',
          drillId: 'd1',
          completedAt: mondayStart,
        ),
        MobilityDrillCompletion(
          id: 'm2',
          drillId: 'd2',
          completedAt: DateTime.utc(2026, 12, 22, 7, 0),
        ),
        MobilityDrillCompletion(
          id: 'm3',
          drillId: 'd3',
          completedAt: DateTime.utc(2026, 12, 23, 7, 0),
        ),
        MobilityDrillCompletion(
          id: 'm4',
          drillId: 'd4',
          completedAt: DateTime.utc(2026, 12, 27, 23, 0),
        ),
      ];

      final quests = engine.computeWeeklyQuests(
        sessions: sessions,
        muscleGroupStats: groups,
        cardioSessions: cardioSessions,
        nutritionEntries: nutritionEntries,
        macroTargets: targets,
        mobilityCompletions: mobilityCompletions,
        xpEvents: const [],
        now: wednesdayNow,
      );

      final byId = {for (final q in quests) q.id: q};
      expect(byId['all_11_groups']!.currentValue, 9);
      expect(byId['all_11_groups']!.isCompleted, isFalse);
      expect(byId['strength_3_sessions']!.currentValue, 2);
      expect(byId['strength_3_sessions']!.isCompleted, isFalse);
      expect(byId['conditioning_3_sessions']!.currentValue, 3);
      expect(byId['conditioning_3_sessions']!.isCompleted, isTrue);
      expect(byId['protein_5_days']!.currentValue, 2);
      expect(byId['protein_5_days']!.isCompleted, isFalse);
      expect(byId['mobility_4_drills']!.currentValue, 4);
      expect(byId['mobility_4_drills']!.isCompleted, isTrue);
    });

    test('returns 0 protein hit days when protein target is non-positive', () {
      final quests = engine.computeWeeklyQuests(
        sessions: const [],
        muscleGroupStats: const [],
        cardioSessions: const [],
        nutritionEntries: [
          NutritionEntry(
            id: 'n1',
            loggedAt: wednesdayNow,
            mealType: MealType.lunch,
            name: 'Chicken',
            caloriesKcal: 500,
            proteinG: 50,
            carbsG: 30,
            fatG: 10,
          ),
        ],
        macroTargets: const MacroTargets(proteinG: 0),
        mobilityCompletions: const [],
        xpEvents: const [],
        now: wednesdayNow,
      );

      final proteinQuest =
          quests.firstWhere((q) => q.id == 'protein_5_days');
      expect(proteinQuest.currentValue, 0);
      expect(proteinQuest.isCompleted, isFalse);
    });

    test('marks quests claimed only when exact week claimEventId is present',
        () {
      final quests = engine.computeWeeklyQuests(
        sessions: const [],
        muscleGroupStats: const [],
        cardioSessions: const [],
        nutritionEntries: const [],
        macroTargets: MacroTargets.defaults,
        mobilityCompletions: [
          for (var i = 0; i < 4; i++)
            MobilityDrillCompletion(
              id: 'm$i',
              drillId: 'drill_$i',
              completedAt: mondayStart.add(Duration(hours: i)),
            ),
        ],
        xpEvents: [
          // Matching current week claim ID
          XpEvent(
            id: 'quest_2026-W52_mobility_4_drills',
            type: XpEventType.weeklyQuest,
            amount: 80,
            description: 'Weekly quest: Complete 4 mobility drills',
            createdAt: wednesdayNow,
          ),
          // Prior week claim ID should NOT mark current week claimed
          XpEvent(
            id: 'quest_2026-W51_conditioning_3_sessions',
            type: XpEventType.weeklyQuest,
            amount: 120,
            description: 'Old week quest',
            createdAt: priorSundayEnd,
          ),
        ],
        now: wednesdayNow,
      );

      final byId = {for (final q in quests) q.id: q};
      expect(byId['mobility_4_drills']!.isClaimed, isTrue);
      expect(byId['conditioning_3_sessions']!.isClaimed, isFalse);
    });
  });
}
