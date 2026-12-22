import '../entities/strength_analytics_entities.dart';
import '../entities/workout_entities.dart';

/// Pure Dart strength analytics engine computing Epley e1RM progression,
/// Monday-anchored weekly volume buckets, and daily consistency heatmaps.
class StrengthAnalyticsEngine {
  const StrengthAnalyticsEngine();

  static const int defaultConsistencyWeeks = 12;

  /// Computes Epley estimated 1RM in canonical kilograms.
  ///
  /// - Returns `0.0` when [weightKg] `<= 0` or [reps] `<= 0`.
  /// - Returns [weightKg] directly when [reps] `== 1`.
  /// - Otherwise returns `weightKg * (1 + reps / 30.0)`.
  static double epleyE1rm(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + (reps / 30.0));
  }

  /// Normalizes a timestamp to a UTC calendar day (`00:00:00Z`).
  static DateTime utcDayKey(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  /// Resolves the Monday `00:00:00Z` anchoring the calendar week of [date].
  static DateTime mondayOfWeekUtc(DateTime date) {
    final day = utcDayKey(date);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  /// Produces chronological [ExerciseProgressPoint]s for [exerciseId].
  ///
  /// Warm-up and incomplete sets are excluded via [LoggedSet.countsTowardVolume].
  List<ExerciseProgressPoint> computeExerciseProgress({
    required String exerciseId,
    required List<WorkoutSession> sessions,
  }) {
    final points = <ExerciseProgressPoint>[];

    for (final session in sessions) {
      final qualifying = session.sets
          .where((s) => s.exerciseId == exerciseId && s.countsTowardVolume)
          .toList(growable: false);
      if (qualifying.isEmpty) continue;

      LoggedSet topSet = qualifying.first;
      var bestE1rm = epleyE1rm(topSet.weightKg, topSet.reps);
      var totalVolumeKg = 0.0;
      DateTime? latestSetTime = topSet.completedAt;

      for (final set in qualifying) {
        totalVolumeKg += set.volumeLoadKg;
        final setE1rm = epleyE1rm(set.weightKg, set.reps);
        final isBetter = setE1rm > bestE1rm ||
            (setE1rm == bestE1rm && set.weightKg > topSet.weightKg) ||
            (setE1rm == bestE1rm &&
                set.weightKg == topSet.weightKg &&
                set.reps > topSet.reps);
        if (isBetter) {
          topSet = set;
          bestE1rm = setE1rm;
        }
        final completedAt = set.completedAt;
        if (completedAt != null &&
            (latestSetTime == null || completedAt.isAfter(latestSetTime))) {
          latestSetTime = completedAt;
        }
      }

      points.add(
        ExerciseProgressPoint(
          date: session.endedAt ?? latestSetTime ?? session.startedAt,
          sessionId: session.id,
          sessionName: session.name,
          bestE1rmKg: bestE1rm,
          topSetWeightKg: topSet.weightKg,
          topSetReps: topSet.reps,
          topSetRpe: topSet.rpe,
          totalVolumeKg: totalVolumeKg,
          workingSetCount: qualifying.length,
          isPerArm: topSet.isPerArm,
        ),
      );
    }

    points.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.sessionId.compareTo(b.sessionId);
    });
    return points;
  }

  /// Aggregates completed working sets and tonnage across the last [weekCount]
  /// Monday-anchored UTC weeks (chronological, oldest week first).
  List<WeeklyVolumeBucket> computeWeeklyVolumeBuckets({
    required List<WorkoutSession> sessions,
    int weekCount = 8,
    DateTime? now,
  }) {
    if (weekCount <= 0) return const [];

    final referenceNow = now ?? DateTime.now();
    final currentMonday = mondayOfWeekUtc(referenceNow);
    final earliestMonday =
        currentMonday.subtract(Duration(days: (weekCount - 1) * 7));

    final setCounts = List<int>.filled(weekCount, 0);
    final tonnageTotals = List<double>.filled(weekCount, 0.0);
    final sessionSets = List<Set<String>>.generate(weekCount, (_) => <String>{});

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final setDate = set.completedAt ?? session.endedAt ?? session.startedAt;
        final weekMonday = mondayOfWeekUtc(setDate);
        final diffDays = weekMonday.difference(earliestMonday).inDays;
        if (diffDays < 0) continue;
        final bucketIndex = diffDays ~/ 7;
        if (bucketIndex < 0 || bucketIndex >= weekCount) continue;

        setCounts[bucketIndex] += 1;
        tonnageTotals[bucketIndex] += set.volumeLoadKg;
        sessionSets[bucketIndex].add(session.id);
      }
    }

    return List<WeeklyVolumeBucket>.generate(weekCount, (index) {
      final start = earliestMonday.add(Duration(days: index * 7));
      final end = DateTime.utc(
        start.year,
        start.month,
        start.day + 6,
        23,
        59,
        59,
        999,
      );
      return WeeklyVolumeBucket(
        weekStartUtc: start,
        weekEndUtc: end,
        workingSets: setCounts[index],
        tonnageKg: tonnageTotals[index],
        sessionCount: sessionSets[index].length,
      );
    }, growable: false);
  }

  /// Maps normalized UTC day keys (`DateTime.utc(y, m, d)`) to the count of
  /// completed working sets logged within the last [weeks] Monday-anchored weeks.
  Map<DateTime, int> computeConsistencyHeatmap({
    required List<WorkoutSession> sessions,
    int weeks = defaultConsistencyWeeks,
    DateTime? now,
  }) {
    if (weeks <= 0) return const {};

    final referenceNow = now ?? DateTime.now();
    final todayUtc = utcDayKey(referenceNow);
    final currentMonday = mondayOfWeekUtc(referenceNow);
    final rangeStart = currentMonday.subtract(Duration(days: (weeks - 1) * 7));

    final result = <DateTime, int>{};

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final setDate = set.completedAt ?? session.endedAt ?? session.startedAt;
        final dayKey = utcDayKey(setDate);
        if (dayKey.isBefore(rangeStart) || dayKey.isAfter(todayUtc)) continue;
        result[dayKey] = (result[dayKey] ?? 0) + 1;
      }
    }

    return result;
  }

  /// Returns a contiguous chronological list of [ConsistencyDay] entries
  /// spanning [weeks] Monday-anchored weeks (including zero-set rest days).
  List<ConsistencyDay> computeConsistencyDays({
    required List<WorkoutSession> sessions,
    int weeks = defaultConsistencyWeeks,
    DateTime? now,
  }) {
    if (weeks <= 0) return const [];

    final referenceNow = now ?? DateTime.now();
    final todayUtc = utcDayKey(referenceNow);
    final currentMonday = mondayOfWeekUtc(referenceNow);
    final rangeStart = currentMonday.subtract(Duration(days: (weeks - 1) * 7));

    final setCounts = <DateTime, int>{};
    final tonnageTotals = <DateTime, double>{};
    final sessionSets = <DateTime, Set<String>>{};

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final setDate = set.completedAt ?? session.endedAt ?? session.startedAt;
        final dayKey = utcDayKey(setDate);
        if (dayKey.isBefore(rangeStart) || dayKey.isAfter(todayUtc)) continue;

        setCounts[dayKey] = (setCounts[dayKey] ?? 0) + 1;
        tonnageTotals[dayKey] = (tonnageTotals[dayKey] ?? 0.0) + set.volumeLoadKg;
        (sessionSets[dayKey] ??= <String>{}).add(session.id);
      }
    }

    final totalDays = weeks * 7;
    return List<ConsistencyDay>.generate(totalDays, (offset) {
      final day = DateTime.utc(
        rangeStart.year,
        rangeStart.month,
        rangeStart.day + offset,
      );
      return ConsistencyDay(
        dateUtc: day,
        workingSets: setCounts[day] ?? 0,
        tonnageKg: tonnageTotals[day] ?? 0.0,
        sessionCount: sessionSets[day]?.length ?? 0,
      );
    }, growable: false);
  }
}
