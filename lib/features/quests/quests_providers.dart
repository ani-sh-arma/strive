import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../app/providers/phase4_providers.dart';
import '../../core/domain/engines/weekly_quest_engine.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/nutrition_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/quest_entities.dart';

/// Pure Dart weekly quests evaluation engine provider.
final weeklyQuestEngineProvider = Provider<WeeklyQuestEngine>(
  (ref) => const WeeklyQuestEngine(),
);

/// Monday-anchored current calendar-week muscle group stats independent of the
/// Body Map heatmap's selected rolling/multi-week time window.
final mondayAnchoredWeeklyMuscleGroupStatsProvider =
    Provider<List<MuscleGroupStats>>((ref) {
  final volumeEngine = ref.watch(muscleVolumeEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

  final nowUtc = DateTime.now().toUtc();
  final weekStart = WeeklyQuestEngine.weekStartUtc(nowUtc);
  final nextWeekStart = weekStart.add(const Duration(days: 7));

  final weekSessions = sessions.where((s) {
    if (s.isActive) return false;
    final t = (s.endedAt ?? s.startedAt).toUtc();
    return !t.isBefore(weekStart) && t.isBefore(nextWeekStart);
  }).toList(growable: false);

  final subStats = volumeEngine.computeSubMuscleStats(
    sessions: weekSessions,
    exercises: exercises,
    subMuscles: subMuscles,
    window: HeatmapTimeWindow.thisWeek,
    countingMode: prefs.volumeCountingMode,
    defaultWeeklySetTarget: prefs.defaultWeeklySetTarget,
    now: nowUtc,
  );
  return volumeEngine.computeMuscleGroupStats(subMuscleStats: subStats);
});

/// Current week's 5 canonical gamification quests derived reactively from
/// strength, Monday-anchored muscle volume, cardio, nutrition, mobility, and XP ledger data.
final weeklyQuestsProvider = Provider<List<WeeklyQuest>>((ref) {
  final engine = ref.watch(weeklyQuestEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final muscleGroupStats =
      ref.watch(mondayAnchoredWeeklyMuscleGroupStatsProvider);
  final cardioSessions =
      ref.watch(cardioSessionsProvider).valueOrNull ?? const [];
  final nutritionEntries =
      ref.watch(allNutritionEntriesProvider).valueOrNull ?? const [];
  final macroTargets =
      ref.watch(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;
  final mobilityCompletions =
      ref.watch(mobilityDrillCompletionsProvider).valueOrNull ?? const [];
  final xpEvents = ref.watch(xpEventsProvider).valueOrNull ?? const [];

  return engine.computeWeeklyQuests(
    sessions: sessions,
    muscleGroupStats: muscleGroupStats,
    cardioSessions: cardioSessions,
    nutritionEntries: nutritionEntries,
    macroTargets: macroTargets,
    mobilityCompletions: mobilityCompletions,
    xpEvents: xpEvents,
  );
});

/// Count of completed weekly quests whose XP bonus has not yet been claimed.
final claimableQuestCountProvider = Provider<int>((ref) {
  final quests = ref.watch(weeklyQuestsProvider);
  return quests.where((q) => q.isCompleted && !q.isClaimed).length;
});

/// Actions for claiming completed weekly quest XP rewards.
final questActionsProvider = Provider<QuestActions>(
  (ref) => QuestActions(ref),
);

/// Coordinates deduplicated, race-safe XP claims for completed [WeeklyQuest] records.
class QuestActions {
  QuestActions(this._ref);

  final Ref _ref;
  final Set<String> _inFlightClaimIds = <String>{};

  /// Awards streak-boosted XP for [quest] once completed and not yet claimed.
  ///
  /// Returns the awarded XP amount, or `0` if ineligible, already in flight,
  /// or already claimed.
  Future<int> claimQuest(WeeklyQuest quest) async {
    if (!quest.isCompleted || quest.isClaimed) return 0;
    if (!_inFlightClaimIds.add(quest.claimEventId)) return 0;

    try {
      final gamificationRepo = _ref.read(gamificationRepositoryProvider);
      final existingEvents = await gamificationRepo.getXpEvents();
      if (existingEvents.any((e) => e.id == quest.claimEventId)) {
        return 0;
      }

      final rankProgress = _ref.read(rankProgressProvider);
      final boostedXp = (quest.xpReward * rankProgress.xpMultiplier).round();

      await gamificationRepo.addXpEvent(
        XpEvent(
          id: quest.claimEventId,
          type: XpEventType.weeklyQuest,
          amount: boostedXp,
          description: 'Weekly quest: ${quest.title}',
          createdAt: DateTime.now(),
        ),
      );
      return boostedXp;
    } finally {
      _inFlightClaimIds.remove(quest.claimEventId);
    }
  }
}
