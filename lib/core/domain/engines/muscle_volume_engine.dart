import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/anatomy_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';
import 'recovery_engine.dart';

/// Pure Dart engine that aggregates logged workout sets into per-sub-muscle
/// and per-muscle-group effective weekly volume, status bands, and recovery.
class MuscleVolumeEngine {
  const MuscleVolumeEngine({
    this.recoveryEngine = const RecoveryEngine(),
  });

  final RecoveryEngine recoveryEngine;

  /// Classifies effective weekly sets against target min/max thresholds.
  static VolumeStatus classifyVolume({
    required double effectiveWeeklySets,
    required int minSets,
    required int maxSets,
  }) {
    if (effectiveWeeklySets <= 0.001) return VolumeStatus.zero;
    if (effectiveWeeklySets < minSets) return VolumeStatus.low;
    if (effectiveWeeklySets > maxSets) return VolumeStatus.high;
    return VolumeStatus.optimal;
  }

  /// Resolves the start timestamp for a [HeatmapTimeWindow].
  static DateTime? windowStart(HeatmapTimeWindow window, DateTime now) =>
      switch (window) {
        HeatmapTimeWindow.thisWeek => now.subtract(const Duration(days: 7)),
        HeatmapTimeWindow.past30Days => now.subtract(const Duration(days: 30)),
        HeatmapTimeWindow.past90Days => now.subtract(const Duration(days: 90)),
        HeatmapTimeWindow.allTime => null,
      };

  /// Computes [SubMuscleStats] keyed by canonical sub-muscle ID for all 28 heads.
  Map<String, SubMuscleStats> computeSubMuscleStats({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    required HeatmapTimeWindow window,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
    int? defaultWeeklySetTarget,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final start = windowStart(window, referenceNow);
    final exerciseMap = {for (final e in exercises) e.id: e};

    final subMuscleMap = <String, SubMuscle>{
      for (final sm in subMuscles) sm.id: sm,
    };

    // Ensure all 28 canonical IDs are always present in output.
    final directTotals = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };
    final synergistTotals = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };
    final lastTrained = <String, DateTime>{};

    DateTime? earliestSetInAllTime;

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;

        final setTime = set.completedAt ?? session.endedAt ?? session.startedAt;
        final exercise = exerciseMap[set.exerciseId];
        if (exercise == null) continue;

        // Track last trained across ALL sessions for accurate recency.
        for (final mw in exercise.muscleWeights) {
          if (countingMode == VolumeCountingMode.directOnly &&
              mw.role != MuscleRole.primary) {
            continue;
          }
          if (mw.weightFactor <= 0) continue;
          final existing = lastTrained[mw.subMuscleId];
          if (existing == null || setTime.isAfter(existing)) {
            lastTrained[mw.subMuscleId] = setTime;
          }
        }

        // Filter by requested time window for volume accumulation.
        if (start != null && setTime.isBefore(start)) continue;
        if (setTime.isAfter(referenceNow)) continue;

        if (earliestSetInAllTime == null ||
            setTime.isBefore(earliestSetInAllTime)) {
          earliestSetInAllTime = setTime;
        }

        for (final mw in exercise.muscleWeights) {
          if (!directTotals.containsKey(mw.subMuscleId)) continue;
          if (mw.role == MuscleRole.primary) {
            directTotals[mw.subMuscleId] =
                (directTotals[mw.subMuscleId] ?? 0.0) + mw.weightFactor;
          } else if (countingMode == VolumeCountingMode.fractional) {
            synergistTotals[mw.subMuscleId] =
                (synergistTotals[mw.subMuscleId] ?? 0.0) + mw.weightFactor;
          }
        }
      }
    }

    final weeksDivisor = _weeksDivisor(
      window: window,
      earliestSet: earliestSetInAllTime,
      now: referenceNow,
    );

    final recoveryMap = recoveryEngine.computeRecoveryBySubMuscle(
      sessions: sessions,
      exercises: exercises,
      subMuscles: subMuscles,
      countingMode: countingMode,
      now: referenceNow,
    );

    final result = <String, SubMuscleStats>{};
    for (final id in AnatomyIds.allSubMuscles) {
      final meta = subMuscleMap[id];
      final groupId = meta?.muscleGroupId ?? AnatomyIds.subMuscleToGroup[id]!;
      final rawDirect = directTotals[id] ?? 0.0;
      final rawSynergist = synergistTotals[id] ?? 0.0;
      final weeklyDirect = rawDirect / weeksDivisor;
      final weeklySynergist = rawSynergist / weeksDivisor;
      final effectiveWeekly = weeklyDirect + weeklySynergist;

      final minSets = meta?.defaultWeeklyMinSets ??
          (defaultWeeklySetTarget != null
              ? (defaultWeeklySetTarget * 0.6).round().clamp(1, 30)
              : 6);
      final maxSets = meta?.defaultWeeklyMaxSets ??
          (defaultWeeklySetTarget != null
              ? (defaultWeeklySetTarget * 1.4).round().clamp(minSets, 40)
              : 14);
      final targetSets = defaultWeeklySetTarget ??
          ((minSets + maxSets) / 2).round();

      result[id] = SubMuscleStats(
        subMuscleId: id,
        muscleGroupId: groupId,
        effectiveWeeklySets: _round1(effectiveWeekly),
        directSets: _round1(weeklyDirect),
        synergistSets: _round1(weeklySynergist),
        recoveryPercent: recoveryMap[id] ?? 100.0,
        status: classifyVolume(
          effectiveWeeklySets: effectiveWeekly,
          minSets: minSets,
          maxSets: maxSets,
        ),
        targetWeeklySets: targetSets,
        lastTrainedAt: lastTrained[id],
      );
    }

    return result;
  }

  /// Aggregates [SubMuscleStats] into the 11 major [MuscleGroupStats].
  List<MuscleGroupStats> computeMuscleGroupStats({
    required Map<String, SubMuscleStats> subMuscleStats,
  }) {
    final groups = <MuscleGroupStats>[];
    for (final groupId in AnatomyIds.allGroups) {
      final childIds = AnatomyIds.groupToSubMuscles[groupId] ?? const [];
      final children = childIds
          .map((id) => subMuscleStats[id])
          .whereType<SubMuscleStats>()
          .toList(growable: false);

      final direct =
          children.fold<double>(0.0, (sum, c) => sum + c.directSets);
      final synergist =
          children.fold<double>(0.0, (sum, c) => sum + c.synergistSets);
      final effective = direct + synergist;
      final avgRecovery = children.isEmpty
          ? 100.0
          : children.fold<double>(0.0, (sum, c) => sum + c.recoveryPercent) /
              children.length;
      final avgTarget = children.isEmpty
          ? 10
          : children.fold<int>(0, (sum, c) => sum + c.targetWeeklySets);

      DateTime? latest;
      for (final c in children) {
        final t = c.lastTrainedAt;
        if (t != null && (latest == null || t.isAfter(latest))) {
          latest = t;
        }
      }

      final minGroup = (avgTarget * 0.6).round().clamp(1, 60);
      final maxGroup = (avgTarget * 1.4).round().clamp(minGroup, 100);

      groups.add(
        MuscleGroupStats(
          muscleGroupId: groupId,
          effectiveWeeklySets: _round1(effective),
          directSets: _round1(direct),
          synergistSets: _round1(synergist),
          averageRecoveryPercent: _round1(avgRecovery),
          status: classifyVolume(
            effectiveWeeklySets: effective,
            minSets: minGroup,
            maxSets: maxGroup,
          ),
          subMuscles: children,
          lastTrainedAt: latest,
        ),
      );
    }
    return groups;
  }

  static double _weeksDivisor({
    required HeatmapTimeWindow window,
    required DateTime? earliestSet,
    required DateTime now,
  }) {
    switch (window) {
      case HeatmapTimeWindow.thisWeek:
        return 1.0;
      case HeatmapTimeWindow.past30Days:
        return 30.0 / 7.0;
      case HeatmapTimeWindow.past90Days:
        return 90.0 / 7.0;
      case HeatmapTimeWindow.allTime:
        if (earliestSet == null) return 1.0;
        final days = now.difference(earliestSet).inHours / 24.0;
        return (days / 7.0).clamp(1.0, 520.0);
    }
  }

  static double _round1(double value) => (value * 10).roundToDouble() / 10;
}
