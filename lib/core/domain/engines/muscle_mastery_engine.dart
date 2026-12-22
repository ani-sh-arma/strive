import 'dart:math' as math;

import '../anatomy_ids.dart';
import '../entities/anatomy_entities.dart';
import '../entities/mastery_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';

/// Pure Dart engine that derives RPG-style per-muscle mastery (`Lvl 1–50`)
/// directly from historical [WorkoutSession] logs.
///
/// Requires zero extra database tables and respects [VolumeCountingMode].
class MuscleMasteryEngine {
  const MuscleMasteryEngine();

  static const int minLevel = 1;
  static const int maxLevel = 50;
  static const double baseXpPerEffectiveSet = 20.0;
  static const double hardSetMultiplier = 1.15;
  static const double curveExponent = 1.45;
  static const double curveScale = 100.0;

  /// Cumulative mastery XP threshold required to reach [level] (`1..50`).
  ///
  /// Uses a smooth monotonic curve:
  /// `round(100 * (level - 1)^1.45)` with Level 1 starting at `0 XP`.
  static int cumulativeXpForLevel(int level) {
    if (level <= minLevel) return 0;
    final clamped = math.min(level, maxLevel);
    return (curveScale * math.pow(clamped - 1, curveExponent)).round();
  }

  /// True when a completed set qualifies for the hard-set mastery multiplier
  /// (`failure`, `dropset`, or `RPE >= 8.5`).
  static bool isHardSet(LoggedSet set) {
    return set.setType == SetType.failure ||
        set.setType == SetType.dropset ||
        (set.rpe ?? 0.0) >= 8.5;
  }

  /// Computes mastery XP contributed by a single completed set at [weightFactor].
  static double setMasteryXp(LoggedSet set, double weightFactor) {
    if (!set.countsTowardVolume || weightFactor <= 0.0) return 0.0;
    final multiplier = isHardSet(set) ? hardSetMultiplier : 1.0;
    return weightFactor * multiplier * baseXpPerEffectiveSet;
  }

  /// Resolves a [MuscleMasteryStats] snapshot from raw accumulated XP and sets.
  static MuscleMasteryStats statsFromTotals({
    required String muscleId,
    required double rawXp,
    required double lifetimeEffectiveSets,
  }) {
    final safeTotalXp = rawXp <= 0.0 ? 0 : rawXp.round();
    final safeSets = lifetimeEffectiveSets <= 0.0
        ? 0.0
        : (lifetimeEffectiveSets * 10.0).roundToDouble() / 10.0;

    var level = minLevel;
    for (var candidate = minLevel + 1; candidate <= maxLevel; candidate++) {
      if (safeTotalXp >= cumulativeXpForLevel(candidate)) {
        level = candidate;
      } else {
        break;
      }
    }

    final levelStartXp = cumulativeXpForLevel(level);
    if (level >= maxLevel) {
      return MuscleMasteryStats(
        muscleId: muscleId,
        level: maxLevel,
        currentXp: safeTotalXp - levelStartXp,
        xpForNextLevel: 0,
        totalXp: safeTotalXp,
        progress: 1.0,
        lifetimeEffectiveSets: safeSets,
      );
    }

    final nextLevelStartXp = cumulativeXpForLevel(level + 1);
    final span = math.max(1, nextLevelStartXp - levelStartXp);
    final currentXp = math.max(0, safeTotalXp - levelStartXp);
    final progress = (currentXp / span).clamp(0.0, 1.0);

    return MuscleMasteryStats(
      muscleId: muscleId,
      level: level,
      currentXp: currentXp,
      xpForNextLevel: span,
      totalXp: safeTotalXp,
      progress: progress,
      lifetimeEffectiveSets: safeSets,
    );
  }

  /// Computes mastery stats keyed by all 28 canonical sub-muscle IDs.
  Map<String, MuscleMasteryStats> computeSubMuscleMastery({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
  }) {
    final totals = _accumulateSubMuscleTotals(
      sessions: sessions,
      exercises: exercises,
      countingMode: countingMode,
    );

    final result = <String, MuscleMasteryStats>{};
    for (final id in AnatomyIds.allSubMuscles) {
      result[id] = statsFromTotals(
        muscleId: id,
        rawXp: totals.xp[id] ?? 0.0,
        lifetimeEffectiveSets: totals.sets[id] ?? 0.0,
      );
    }
    return result;
  }

  /// Computes mastery stats keyed by all 11 canonical muscle group IDs.
  Map<String, MuscleMasteryStats> computeMuscleGroupMastery({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
  }) {
    final totals = _accumulateSubMuscleTotals(
      sessions: sessions,
      exercises: exercises,
      countingMode: countingMode,
    );

    final result = <String, MuscleMasteryStats>{};
    for (final groupId in AnatomyIds.allGroups) {
      final childIds = AnatomyIds.groupToSubMuscles[groupId] ?? const [];
      var groupXp = 0.0;
      var groupSets = 0.0;
      for (final subId in childIds) {
        groupXp += totals.xp[subId] ?? 0.0;
        groupSets += totals.sets[subId] ?? 0.0;
      }
      result[groupId] = statsFromTotals(
        muscleId: groupId,
        rawXp: groupXp,
        lifetimeEffectiveSets: groupSets,
      );
    }
    return result;
  }

  ({Map<String, double> xp, Map<String, double> sets})
      _accumulateSubMuscleTotals({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    required VolumeCountingMode countingMode,
  }) {
    final exerciseMap = <String, Exercise>{
      for (final exercise in exercises) exercise.id: exercise,
    };

    final xpBySub = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };
    final setsBySub = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final exercise = exerciseMap[set.exerciseId];
        if (exercise == null) continue;

        for (final mw in exercise.muscleWeights) {
          if (!xpBySub.containsKey(mw.subMuscleId)) continue;
          if (mw.weightFactor <= 0.0) continue;
          if (countingMode == VolumeCountingMode.directOnly &&
              mw.role != MuscleRole.primary) {
            continue;
          }

          xpBySub[mw.subMuscleId] =
              (xpBySub[mw.subMuscleId] ?? 0.0) +
                  setMasteryXp(set, mw.weightFactor);
          setsBySub[mw.subMuscleId] =
              (setsBySub[mw.subMuscleId] ?? 0.0) + mw.weightFactor;
        }
      }
    }

    return (xp: xpBySub, sets: setsBySub);
  }
}
