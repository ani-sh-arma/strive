import '../entities/analytics_entities.dart';
import '../entities/cardio_entities.dart';
import '../entities/mobility_entities.dart';
import '../entities/nutrition_entities.dart';
import '../entities/quest_entities.dart';
import '../entities/workout_entities.dart';

/// Deterministic pure Dart engine computing weekly gamification quests anchored
/// to Monday `00:00:00Z` (ISO-8601 week boundaries).
class WeeklyQuestEngine {
  const WeeklyQuestEngine();

  /// Minimum fraction of [MacroTargets.proteinG] required on a UTC calendar day
  /// to count toward the weekly protein adherence quest.
  static const double proteinTargetThresholdRatio = 0.90;

  /// Minimum effective weekly sets required to count a muscle group as trained.
  static const double minEffectiveSetsThreshold = 0.001;

  /// Returns UTC Monday midnight (`00:00:00Z`) for the week containing [date].
  static DateTime weekStartUtc(DateTime date) {
    final utc = date.toUtc();
    final utcDay = DateTime.utc(utc.year, utc.month, utc.day);
    final mondayOffset = utcDay.weekday - DateTime.monday;
    return DateTime.utc(utcDay.year, utcDay.month, utcDay.day - mondayOffset);
  }

  /// Returns the deterministic Monday-anchored ISO-8601 week key for [date],
  /// e.g. `'2026-W52'`.
  static String weekKeyFor(DateTime date) {
    final monday = weekStartUtc(date);
    final thursday = DateTime.utc(monday.year, monday.month, monday.day + 3);
    final isoYear = thursday.year;
    final jan4 = DateTime.utc(isoYear, 1, 4);
    final firstMonday = DateTime.utc(
      jan4.year,
      jan4.month,
      jan4.day - (jan4.weekday - DateTime.monday),
    );
    final weekNumber = (thursday.difference(firstMonday).inDays ~/ 7) + 1;
    final paddedWeek = weekNumber.toString().padLeft(2, '0');
    return '$isoYear-W$paddedWeek';
  }

  /// Evaluates all 5 canonical weekly quests for the Monday-anchored week
  /// containing [now] (defaults to `DateTime.now()`).
  List<WeeklyQuest> computeWeeklyQuests({
    required List<WorkoutSession> sessions,
    required List<MuscleGroupStats> muscleGroupStats,
    required List<CardioSession> cardioSessions,
    required List<NutritionEntry> nutritionEntries,
    required MacroTargets macroTargets,
    required List<MobilityDrillCompletion> mobilityCompletions,
    required List<XpEvent> xpEvents,
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toUtc();
    final weekStart = weekStartUtc(referenceNow);
    final nextWeekStart =
        DateTime.utc(weekStart.year, weekStart.month, weekStart.day + 7);
    final weekKey = weekKeyFor(referenceNow);
    final claimedIds = {for (final event in xpEvents) event.id};

    final trainedGroupIds = <String>{
      for (final group in muscleGroupStats)
        if (group.effectiveWeeklySets > minEffectiveSetsThreshold)
          group.muscleGroupId,
    };

    var strengthSessionCount = 0;
    for (final session in sessions) {
      if (session.isActive || session.completedWorkingSetCount <= 0) continue;
      final timestamp = session.endedAt ?? session.startedAt;
      if (_isInWeek(timestamp, weekStart, nextWeekStart)) {
        strengthSessionCount++;
      }
    }

    var cardioSessionCount = 0;
    for (final cardio in cardioSessions) {
      if (_isInWeek(cardio.startedAt, weekStart, nextWeekStart)) {
        cardioSessionCount++;
      }
    }

    var proteinHitDays = 0;
    if (macroTargets.proteinG > 0) {
      final proteinByUtcDay = <DateTime, double>{};
      for (final entry in nutritionEntries) {
        if (!_isInWeek(entry.loggedAt, weekStart, nextWeekStart)) continue;
        final utc = entry.loggedAt.toUtc();
        final day = DateTime.utc(utc.year, utc.month, utc.day);
        proteinByUtcDay[day] = (proteinByUtcDay[day] ?? 0.0) + entry.proteinG;
      }
      final threshold = macroTargets.proteinG * proteinTargetThresholdRatio;
      for (final totalProtein in proteinByUtcDay.values) {
        if (totalProtein >= threshold) {
          proteinHitDays++;
        }
      }
    }

    var mobilityCompletionCount = 0;
    for (final completion in mobilityCompletions) {
      if (_isInWeek(completion.completedAt, weekStart, nextWeekStart)) {
        mobilityCompletionCount++;
      }
    }

    WeeklyQuest buildQuest({
      required String id,
      required WeeklyQuestCategory category,
      required String title,
      required String description,
      required double currentValue,
      required double targetValue,
      required String unitLabel,
      required int xpReward,
    }) {
      return WeeklyQuest(
        id: id,
        weekKey: weekKey,
        title: title,
        description: description,
        category: category,
        currentValue: currentValue,
        targetValue: targetValue,
        unitLabel: unitLabel,
        xpReward: xpReward,
        isClaimed: claimedIds.contains('quest_${weekKey}_$id'),
      );
    }

    return List<WeeklyQuest>.unmodifiable([
      buildQuest(
        id: 'all_11_groups',
        category: WeeklyQuestCategory.coverage,
        title: 'Train all 11 muscle groups',
        description: 'Log effective weekly volume for every major muscle group.',
        currentValue: trainedGroupIds.length.toDouble(),
        targetValue: 11,
        unitLabel: 'groups',
        xpReward: 250,
      ),
      buildQuest(
        id: 'strength_3_sessions',
        category: WeeklyQuestCategory.strength,
        title: 'Complete 3 strength workouts',
        description:
            'Finish at least three resistance sessions with working sets.',
        currentValue: strengthSessionCount.toDouble(),
        targetValue: 3,
        unitLabel: 'workouts',
        xpReward: 100,
      ),
      buildQuest(
        id: 'conditioning_3_sessions',
        category: WeeklyQuestCategory.conditioning,
        title: 'Log 3 cardio sessions',
        description: 'Record three conditioning sessions this week.',
        currentValue: cardioSessionCount.toDouble(),
        targetValue: 3,
        unitLabel: 'sessions',
        xpReward: 120,
      ),
      buildQuest(
        id: 'protein_5_days',
        category: WeeklyQuestCategory.nutrition,
        title: 'Hit protein target 5 days',
        description: 'Reach at least 90% of your daily protein target.',
        currentValue: proteinHitDays.toDouble(),
        targetValue: 5,
        unitLabel: 'days',
        xpReward: 150,
      ),
      buildQuest(
        id: 'mobility_4_drills',
        category: WeeklyQuestCategory.mobility,
        title: 'Complete 4 mobility drills',
        description: 'Check off four warm-up or prehab drills this week.',
        currentValue: mobilityCompletionCount.toDouble(),
        targetValue: 4,
        unitLabel: 'drills',
        xpReward: 80,
      ),
    ]);
  }

  static bool _isInWeek(
    DateTime timestamp,
    DateTime weekStart,
    DateTime nextWeekStart,
  ) {
    final utc = timestamp.toUtc();
    return !utc.isBefore(weekStart) && utc.isBefore(nextWeekStart);
  }
}
