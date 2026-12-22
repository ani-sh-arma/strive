import 'dart:math' as math;

import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/anatomy_entities.dart';
import '../entities/strength_analytics_entities.dart';
import '../entities/workout_entities.dart';
import 'strength_analytics_engine.dart';

/// Pure Dart engine detecting systemic fatigue and multi-week e1RM plateaus
/// to recommend timely deloads.
class DeloadDetectorEngine {
  const DeloadDetectorEngine({
    this.analyticsEngine = const StrengthAnalyticsEngine(),
  });

  final StrengthAnalyticsEngine analyticsEngine;

  static const int fatigueLookbackDays = 14;
  static const int minRpeTaggedSets = 6;
  static const double fatigueRpeThreshold = 9.5;
  static const double lowRecoveryThreshold = 55.0;
  static const int minFatiguedGroups = 3;

  static const int minPlateauSessions = 3;
  static const int minPlateauSpanDays = 21;
  static const double minWeeklyWorkingSetsForPlateau = 2.0;
  static const double plateauImprovementTolerance = 1.005;
  static const int maxRecencyGapDays = 28;

  /// Analyzes recent training history and recovery state to return prioritized
  /// [DeloadAlert] recommendations (highest priority first).
  List<DeloadAlert> detectAlerts({
    required List<WorkoutSession> sessions,
    required Map<String, SubMuscleStats> subMuscleStats,
    List<Exercise> exercises = const [],
    Map<String, String>? exerciseNames,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final alerts = <DeloadAlert>[];

    final fatigueAlert = _detectSystemicFatigue(
      sessions: sessions,
      subMuscleStats: subMuscleStats,
      now: referenceNow,
    );
    if (fatigueAlert != null) {
      alerts.add(fatigueAlert);
    }

    final resolvedNames = <String, String>{
      for (final ex in exercises) ex.id: ex.name,
      if (exerciseNames != null) ...exerciseNames,
    };

    alerts.addAll(
      _detectPlateaus(
        sessions: sessions,
        exerciseNames: resolvedNames,
        now: referenceNow,
      ),
    );

    alerts.sort((a, b) {
      final byPriority = b.priority.compareTo(a.priority);
      if (byPriority != 0) return byPriority;
      final byDays = (b.stalledDays ?? 0).compareTo(a.stalledDays ?? 0);
      if (byDays != 0) return byDays;
      return a.title.compareTo(b.title);
    });

    return alerts;
  }

  DeloadAlert? _detectSystemicFatigue({
    required List<WorkoutSession> sessions,
    required Map<String, SubMuscleStats> subMuscleStats,
    required DateTime now,
  }) {
    final windowStart = now.subtract(const Duration(days: fatigueLookbackDays));
    var rpeSum = 0.0;
    var rpeCount = 0;

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final rpe = set.rpe;
        if (rpe == null) continue;
        final setTime = set.completedAt ?? session.endedAt ?? session.startedAt;
        if (setTime.isBefore(windowStart) || setTime.isAfter(now)) continue;
        rpeSum += rpe;
        rpeCount += 1;
      }
    }

    if (rpeCount < minRpeTaggedSets) return null;
    final avgRpe = rpeSum / rpeCount;
    if (avgRpe < fatigueRpeThreshold) return null;

    final fatiguedGroups = _countFatiguedMuscleGroups(subMuscleStats);
    if (fatiguedGroups < minFatiguedGroups) return null;

    return DeloadAlert(
      id: 'fatigue_systemic',
      reason: DeloadReason.fatigue,
      title: 'Deload recommended: high fatigue',
      description:
          'Average working-set RPE is ${avgRpe.toStringAsFixed(1)} across $rpeCount '
          'recent sets, with $fatiguedGroups muscle groups below '
          '${lowRecoveryThreshold.round()}% recovery.',
      recommendation:
          'Reduce volume by 40–50% or cap sets at RPE 6–7 for 5–7 days to clear accumulated fatigue.',
      priority: 100,
      averageRpe: avgRpe,
      fatiguedMuscleGroupCount: fatiguedGroups,
    );
  }

  int _countFatiguedMuscleGroups(Map<String, SubMuscleStats> subMuscleStats) {
    final byGroup = <String, List<double>>{};
    for (final stats in subMuscleStats.values) {
      final groupId = stats.muscleGroupId.isNotEmpty
          ? stats.muscleGroupId
          : (AnatomyIds.subMuscleToGroup[stats.subMuscleId] ?? '');
      if (groupId.isEmpty) continue;
      (byGroup[groupId] ??= <double>[]).add(stats.recoveryPercent);
    }

    var fatigued = 0;
    for (final recoveries in byGroup.values) {
      if (recoveries.isEmpty) continue;
      final avg =
          recoveries.reduce((sum, v) => sum + v) / recoveries.length;
      if (avg < lowRecoveryThreshold) {
        fatigued += 1;
      }
    }
    return fatigued;
  }

  List<DeloadAlert> _detectPlateaus({
    required List<WorkoutSession> sessions,
    required Map<String, String> exerciseNames,
    required DateTime now,
  }) {
    final exerciseIds = <String>{};
    for (final session in sessions) {
      for (final set in session.sets) {
        if (set.countsTowardVolume && set.weightKg > 0 && set.reps > 0) {
          exerciseIds.add(set.exerciseId);
        }
      }
    }

    final alerts = <DeloadAlert>[];

    for (final exerciseId in exerciseIds) {
      final allPoints = analyticsEngine
          .computeExerciseProgress(
            exerciseId: exerciseId,
            sessions: sessions,
          )
          .where((p) => p.bestE1rmKg > 0 && !p.date.isAfter(now))
          .toList(growable: false);

      if (allPoints.length < minPlateauSessions) continue;

      final latest = allPoints.last;
      if (now.difference(latest.date).inDays > maxRecencyGapDays) continue;

      // Build the shortest trailing window containing >= 3 sessions spanning >= 21 days.
      var startIdx = allPoints.length - minPlateauSessions;
      while (startIdx > 0 &&
          latest.date.difference(allPoints[startIdx].date).inDays <
              minPlateauSpanDays) {
        startIdx -= 1;
      }

      final window = allPoints.sublist(startIdx);
      final spanDuration = window.last.date.difference(window.first.date);
      final spanDays = spanDuration.inDays;
      if (window.length < minPlateauSessions || spanDays < minPlateauSpanDays) {
        continue;
      }

      final totalWorkingSets =
          window.fold<int>(0, (sum, p) => sum + p.workingSetCount);
      final spanWeeks = math.max(spanDuration.inHours / 24.0 / 7.0, 1.0);
      final setsPerWeek = totalWorkingSets / spanWeeks;
      if (setsPerWeek + 1e-9 < minWeeklyWorkingSetsForPlateau) continue;

      final splitIndex = (window.length / 2).floor().clamp(1, window.length - 1);
      final earlier = window.sublist(0, splitIndex);
      final recent = window.sublist(splitIndex);

      final maxEarlier = earlier.fold<double>(
        0.0,
        (max, p) => p.bestE1rmKg > max ? p.bestE1rmKg : max,
      );
      final maxRecent = recent.fold<double>(
        0.0,
        (max, p) => p.bestE1rmKg > max ? p.bestE1rmKg : max,
      );

      if (maxEarlier <= 0) continue;
      if (maxRecent > maxEarlier * plateauImprovementTolerance) continue;

      final displayName =
          exerciseNames[exerciseId] ?? _humanizeExerciseId(exerciseId);
      final weeksStalled = (spanDays / 7).floor().clamp(3, 52);

      alerts.add(
        DeloadAlert(
          id: 'plateau_$exerciseId',
          reason: DeloadReason.plateau,
          title: '$displayName plateau detected',
          description:
              'Estimated 1RM has stalled across ${window.length} sessions over '
              '$weeksStalled weeks ($totalWorkingSets working sets logged).',
          recommendation:
              'Take a brief pivot or deload: cut volume by 40% for 5–7 days, or swap variation/rep range for 2–3 weeks.',
          priority: 60,
          exerciseId: exerciseId,
          exerciseName: displayName,
          stalledDays: spanDays,
          currentE1rmKg: latest.bestE1rmKg,
        ),
      );
    }

    return alerts;
  }

  static String _humanizeExerciseId(String id) {
    final words = id
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}');
    return words.isEmpty ? id : words.join(' ');
  }
}
