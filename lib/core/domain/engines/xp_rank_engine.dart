import 'dart:math' as math;

import '../entities/analytics_entities.dart';
import '../entities/workout_entities.dart';

/// Pure Dart XP, streak multiplier, level, and Rank tier engine
/// (`Bronze → Silver → Gold → Platinum → Diamond → Obsidian → Apex`).
class XpRankEngine {
  const XpRankEngine();

  static const int baseWorkingSetXp = 15;
  static const int baseWorkoutCompleteXp = 60;
  static const int basePrBonusXp = 100;
  static const int perSetPrBonusXp = 25;
  static const int baseZeroGapBonusXp = 250;

  /// Calculates streak boost percentage: `+5%` per consecutive active week,
  /// capped at `+25%` (5+ weeks).
  int streakBoostPercent(int streakWeeks) {
    if (streakWeeks <= 0) return 0;
    return math.min(25, streakWeeks * 5);
  }

  /// XP awarded for a completed working set (includes failure/dropset bonus
  /// and active streak multiplier).
  int calculateSetXp(
    LoggedSet set, {
    int streakWeeks = 0,
  }) {
    if (!set.countsTowardVolume) return 0;
    var base = baseWorkingSetXp;
    if (set.setType == SetType.failure) {
      base += 5;
    } else if (set.setType == SetType.dropset) {
      base += 4;
    }
    if ((set.rpe ?? 0) >= 8.5) {
      base += 3;
    }
    return _applyBoost(base, streakWeeks);
  }

  /// XP awarded when finishing a workout session, including PR bonuses.
  int calculateSessionXp(
    WorkoutSession session, {
    int prCount = 0,
    int streakWeeks = 0,
  }) {
    final setXp = session.sets
        .fold<int>(0, (sum, s) => sum + calculateSetXp(s, streakWeeks: streakWeeks));
    final completion =
        session.completedWorkingSetCount > 0 ? baseWorkoutCompleteXp : 0;
    final prXp = prCount * basePrBonusXp;
    return setXp + _applyBoost(completion + prXp, streakWeeks);
  }

  /// XP bonus for breaking one or more personal records inside a session.
  int calculatePrBonusXp({int prCount = 1, int streakWeeks = 0}) {
    if (prCount <= 0) return 0;
    return _applyBoost(prCount * perSetPrBonusXp, streakWeeks);
  }

  /// XP bonus for achieving zero 0-set sub-muscle blind spots across a week.
  int calculateZeroGapBonus({int streakWeeks = 0}) =>
      _applyBoost(baseZeroGapBonusXp, streakWeeks);

  /// Computes consecutive weekly training streak ending in the current (or
  /// immediately previous) calendar week.
  int computeStreakWeeks(
    List<WorkoutSession> sessions, {
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final activeWeekKeys = <int>{};

    for (final session in sessions) {
      if (session.completedWorkingSetCount == 0) continue;
      final date = session.endedAt ?? session.startedAt;
      activeWeekKeys.add(_weekIndex(date));
    }
    if (activeWeekKeys.isEmpty) return 0;

    final currentWeek = _weekIndex(referenceNow);
    // Allow current week to be in progress if last week had a logged session.
    var cursor = activeWeekKeys.contains(currentWeek)
        ? currentWeek
        : currentWeek - 1;

    var streak = 0;
    while (activeWeekKeys.contains(cursor)) {
      streak++;
      cursor--;
    }
    return streak;
  }

  /// Resolves [RankTier], level number, progress bar XP, and active boost.
  RankProgress computeRankProgress({
    required int totalXp,
    required int streakWeeks,
  }) {
    final safeXp = math.max(0, totalXp);
    final tier = _tierForXp(safeXp);
    final tierIndex = RankTier.values.indexOf(tier);
    final nextTier = tierIndex + 1 < RankTier.values.length
        ? RankTier.values[tierIndex + 1]
        : null;

    // Gentle quadratic curve: L1→L2 = 250 XP, L2→L3 = 320 XP, etc.
    var level = 1;
    var xpRemaining = safeXp;
    var xpForLevel = _xpNeededForLevel(level);

    while (xpRemaining >= xpForLevel) {
      xpRemaining -= xpForLevel;
      level++;
      xpForLevel = _xpNeededForLevel(level);
    }

    return RankProgress(
      tier: tier,
      level: level,
      currentXp: xpRemaining,
      xpForNextLevel: xpForLevel,
      totalXp: safeXp,
      streakWeeks: math.max(0, streakWeeks),
      xpBoostPercent: streakBoostPercent(streakWeeks),
      nextTier: nextTier,
    );
  }

  int _applyBoost(int baseXp, int streakWeeks) {
    final multiplier = 1.0 + (streakBoostPercent(streakWeeks) / 100.0);
    return (baseXp * multiplier).round();
  }

  RankTier _tierForXp(int totalXp) {
    var resolved = RankTier.bronze;
    for (final tier in RankTier.values) {
      if (totalXp >= tier.minTotalXp) {
        resolved = tier;
      } else {
        break;
      }
    }
    return resolved;
  }

  int _xpNeededForLevel(int level) => 250 + ((level - 1) * 70);

  /// Monotonic integer index representing the ISO-like Monday-anchored week.
  int _weekIndex(DateTime date) {
    final utcDay = DateTime.utc(date.year, date.month, date.day);
    final mondayOffset = utcDay.weekday - DateTime.monday;
    final monday = utcDay.subtract(Duration(days: mondayOffset));
    return monday.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay ~/ 7;
  }
}
