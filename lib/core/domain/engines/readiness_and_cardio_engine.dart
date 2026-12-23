import '../entities/analytics_entities.dart';
import '../entities/cardio_entities.dart';
import '../entities/health_sync_entities.dart';
import '../entities/preferences_entities.dart';
import 'unit_converter.dart';

/// Qualitative readiness classification mapped from a `0–100` score.
enum ReadinessBand {
  peak(
    'Peak',
    'Systems are primed — great day for heavy compounds or PR attempts.',
  ),
  ready(
    'Ready',
    'Solid recovery — train your planned session as written.',
  ),
  moderate(
    'Moderate',
    'Manage fatigue — keep 1–2 reps in reserve on primary lifts.',
  ),
  recover(
    'Recover',
    'Prioritize sleep, hydration, easy Zone 2 work, or a lighter session.',
  );

  const ReadinessBand(this.displayName, this.guidance);

  final String displayName;
  final String guidance;

  static ReadinessBand fromScore(int score) {
    if (score >= 85) return ReadinessBand.peak;
    if (score >= 70) return ReadinessBand.ready;
    if (score >= 50) return ReadinessBand.moderate;
    return ReadinessBand.recover;
  }
}

/// Immutable daily readiness score synthesized from muscle recovery,
/// nightly sleep, HRV trend, and recent high-intensity cardio load.
class DailyReadinessScore {
  const DailyReadinessScore({
    required this.score,
    required this.band,
    required this.muscleRecoveryComponent,
    this.sleepComponent,
    this.hrvComponent,
    required this.cardioLoadPenalty,
    required this.headline,
    required this.guidance,
    required this.hasHealthData,
  });

  /// Overall readiness score clamped to `0..100`.
  final int score;
  final ReadinessBand band;

  /// Average sub-muscle recovery percentage (`0..100`).
  final double muscleRecoveryComponent;

  /// Normalized sleep quality score (`0..100`), or `null` when unavailable.
  final double? sleepComponent;

  /// Normalized HRV readiness score (`0..100`), or `null` when unavailable.
  final double? hrvComponent;

  /// Penalty subtracted for heavy Zone 3–5 cardio in the last 24 hours (`0..12`).
  final double cardioLoadPenalty;
  final String headline;
  final String guidance;

  /// True when at least one sleep or HRV metric contributed to [score].
  final bool hasHealthData;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyReadinessScore &&
          runtimeType == other.runtimeType &&
          score == other.score &&
          band == other.band &&
          muscleRecoveryComponent == other.muscleRecoveryComponent &&
          sleepComponent == other.sleepComponent &&
          hrvComponent == other.hrvComponent &&
          cardioLoadPenalty == other.cardioLoadPenalty &&
          headline == other.headline &&
          guidance == other.guidance &&
          hasHealthData == other.hasHealthData;

  @override
  int get hashCode => Object.hash(
        score,
        band,
        muscleRecoveryComponent,
        sleepComponent,
        hrvComponent,
        cardioLoadPenalty,
        headline,
        guidance,
        hasHealthData,
      );
}

/// Rolling 7-day conditioning rollup paired with today's step progress.
class WeeklyCardioSummary {
  const WeeklyCardioSummary({
    required this.totalSessions,
    required this.totalDurationMinutes,
    required this.zone2Minutes,
    required this.hiitMinutes,
    required this.totalDistanceKm,
    required this.totalCaloriesKcal,
    required this.weeklySteps,
    required this.todaySteps,
    required this.todayStepGoal,
  });

  final int totalSessions;
  final int totalDurationMinutes;
  final int zone2Minutes;

  /// Combined minutes spent in Zone 4 (Threshold) and Zone 5 (HIIT).
  final int hiitMinutes;
  final double totalDistanceKm;
  final double totalCaloriesKcal;
  final int weeklySteps;
  final int todaySteps;
  final int todayStepGoal;

  double get stepProgress =>
      todayStepGoal <= 0 ? 0.0 : (todaySteps / todayStepGoal).clamp(0.0, 1.0);

  bool get isStepGoalMet => todayStepGoal > 0 && todaySteps >= todayStepGoal;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyCardioSummary &&
          runtimeType == other.runtimeType &&
          totalSessions == other.totalSessions &&
          totalDurationMinutes == other.totalDurationMinutes &&
          zone2Minutes == other.zone2Minutes &&
          hiitMinutes == other.hiitMinutes &&
          totalDistanceKm == other.totalDistanceKm &&
          totalCaloriesKcal == other.totalCaloriesKcal &&
          weeklySteps == other.weeklySteps &&
          todaySteps == other.todaySteps &&
          todayStepGoal == other.todayStepGoal;

  @override
  int get hashCode => Object.hash(
        totalSessions,
        totalDurationMinutes,
        zone2Minutes,
        hiitMinutes,
        totalDistanceKm,
        totalCaloriesKcal,
        weeklySteps,
        todaySteps,
        todayStepGoal,
      );
}

/// Pure, deterministic domain engine for daily readiness scoring, rolling
/// 7-day cardio summaries, cardio/step XP rewards, and pace formatting.
class ReadinessAndCardioEngine {
  const ReadinessAndCardioEngine();

  /// Once-per-day XP bonus granted when daily steps reach the step goal.
  static const int dailyStepGoalXp = 25;

  /// Default daily step goal when no activity summary exists for today.
  static const int defaultStepGoal = 10000;

  /// Fallback RMSSD HRV baseline (`ms`) when insufficient personal history exists.
  static const double defaultHrvBaselineMs = 60.0;

  static const double _weightMuscle = 0.45;
  static const double _weightSleep = 0.30;
  static const double _weightHrv = 0.25;
  static const double _maxCardioPenalty = 12.0;

  /// Returns canonical UTC midnight for [day].
  static DateTime utcMidnight(DateTime day) {
    final u = day.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  /// Returns canonical UTC calendar key `YYYY-MM-DD` for [day].
  static String utcDayKey(DateTime day) {
    final u = day.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Computes a `0–100` daily readiness score by blending sub-muscle recovery,
  /// sleep duration, and HRV against a personal 14-day baseline, minus a
  /// modest penalty for heavy Zone 4/5 conditioning in the last 24 hours.
  DailyReadinessScore computeDailyReadiness({
    required Map<String, SubMuscleStats> subMuscleStats,
    required List<HealthReadinessSnapshot> snapshots,
    required List<CardioSession> cardioSessions,
    DateTime? now,
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    final muscleScore = _computeMuscleRecoveryScore(subMuscleStats);

    final eligibleSnapshots = snapshots
        .where((s) => !s.date.toUtc().isAfter(reference.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) {
        final dateCmp = b.date.toUtc().compareTo(a.date.toUtc());
        if (dateCmp != 0) return dateCmp;
        return b.syncedAt.toUtc().compareTo(a.syncedAt.toUtc());
      });

    final latestSleepSnapshot = _firstWhereOrNull(
      eligibleSnapshots,
      (s) => s.sleep != null,
    );
    final latestHrvSnapshot = _firstWhereOrNull(
      eligibleSnapshots,
      (s) => s.hrv != null,
    );

    final sleepScore = latestSleepSnapshot?.sleep != null
        ? _scoreSleepHours(latestSleepSnapshot!.sleep!.totalHours)
        : null;

    final hrvScore = latestHrvSnapshot?.hrv != null
        ? _scoreHrvReading(
            latestSnapshot: latestHrvSnapshot!,
            allSnapshots: eligibleSnapshots,
          )
        : null;

    var weightedSum = muscleScore * _weightMuscle;
    var activeWeight = _weightMuscle;

    if (sleepScore != null) {
      weightedSum += sleepScore * _weightSleep;
      activeWeight += _weightSleep;
    }
    if (hrvScore != null) {
      weightedSum += hrvScore * _weightHrv;
      activeWeight += _weightHrv;
    }

    final baseScore = activeWeight > 0 ? weightedSum / activeWeight : muscleScore;
    final penalty = _computeRecentCardioPenalty(cardioSessions, reference);
    final finalScore = (baseScore - penalty).round().clamp(0, 100);
    final band = ReadinessBand.fromScore(finalScore);
    final hasHealthData = sleepScore != null || hrvScore != null;

    final headline = switch (band) {
      ReadinessBand.peak => 'Primed for peak output',
      ReadinessBand.ready => 'Ready to train hard',
      ReadinessBand.moderate => 'Moderate readiness today',
      ReadinessBand.recover => 'Recovery priority today',
    };

    final guidance = _buildGuidance(
      band: band,
      muscleScore: muscleScore,
      sleepScore: sleepScore,
      hrvScore: hrvScore,
      penalty: penalty,
      hasHealthData: hasHealthData,
    );

    return DailyReadinessScore(
      score: finalScore,
      band: band,
      muscleRecoveryComponent: muscleScore,
      sleepComponent: sleepScore,
      hrvComponent: hrvScore,
      cardioLoadPenalty: penalty,
      headline: headline,
      guidance: guidance,
      hasHealthData: hasHealthData,
    );
  }

  /// Computes a rolling 7-day summary of cardio sessions and daily activity.
  WeeklyCardioSummary computeWeeklyCardioSummary({
    required List<CardioSession> sessions,
    required List<DailyActivitySummary> activities,
    DateTime? now,
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    final windowStart = reference.subtract(const Duration(days: 7));

    var totalSessions = 0;
    var totalSeconds = 0;
    var zone2Seconds = 0;
    var hiitSeconds = 0;
    var totalDistanceKm = 0.0;
    var totalCaloriesKcal = 0.0;

    for (final session in sessions) {
      final startedUtc = session.startedAt.toUtc();
      if (startedUtc.isBefore(windowStart) || startedUtc.isAfter(reference)) {
        continue;
      }
      totalSessions++;
      final duration = session.durationSeconds < 0 ? 0 : session.durationSeconds;
      totalSeconds += duration;
      if (session.zone == CardioZone.zone2Aerobic) {
        zone2Seconds += duration;
      } else if (session.zone == CardioZone.zone4Threshold ||
          session.zone == CardioZone.zone5Hiit) {
        hiitSeconds += duration;
      }
      totalDistanceKm += session.distanceKm ?? 0.0;
      totalCaloriesKcal += session.caloriesKcal ?? 0.0;
    }

    final todayUtc = utcMidnight(reference);
    final activityStartUtc = todayUtc.subtract(const Duration(days: 6));
    final todayKey = utcDayKey(todayUtc);

    var weeklySteps = 0;
    var todaySteps = 0;
    var todayStepGoal = defaultStepGoal;

    for (final activity in activities) {
      final dayUtc = utcMidnight(activity.date);
      if (!dayUtc.isBefore(activityStartUtc) && !dayUtc.isAfter(todayUtc)) {
        weeklySteps += activity.steps < 0 ? 0 : activity.steps;
      }
      if (activity.dayKey == todayKey || dayUtc == todayUtc) {
        todaySteps = activity.steps < 0 ? 0 : activity.steps;
        todayStepGoal =
            activity.stepGoal > 0 ? activity.stepGoal : defaultStepGoal;
      }
    }

    return WeeklyCardioSummary(
      totalSessions: totalSessions,
      totalDurationMinutes: (totalSeconds / 60.0).round(),
      zone2Minutes: (zone2Seconds / 60.0).round(),
      hiitMinutes: (hiitSeconds / 60.0).round(),
      totalDistanceKm: totalDistanceKm,
      totalCaloriesKcal: totalCaloriesKcal,
      weeklySteps: weeklySteps,
      todaySteps: todaySteps,
      todayStepGoal: todayStepGoal,
    );
  }

  /// Awards deterministic XP for a logged cardio session scaled by duration
  /// and intensity zone, boosted by consecutive [streakWeeks] (`+5%` each up
  /// to `+25%`), and hard-capped to prevent spam.
  int calculateCardioXp(CardioSession session, {int streakWeeks = 0}) {
    final minutes = session.durationSeconds / 60.0;
    if (minutes < 5.0) return 0;

    final zoneMultiplier = switch (session.zone) {
      CardioZone.zone1Recovery => 0.75,
      CardioZone.zone2Aerobic => 1.0,
      CardioZone.zone3Tempo => 1.15,
      CardioZone.zone4Threshold => 1.30,
      CardioZone.zone5Hiit => 1.45,
    };

    final cappedMinutes = minutes.clamp(0.0, 240.0);
    final baseXp = (cappedMinutes * 0.9 * zoneMultiplier).round().clamp(15, 60);

    final boostPercent = streakWeeks.clamp(0, 5) * 5;
    final totalXp = (baseXp * (1.0 + boostPercent / 100.0)).round();
    return totalXp.clamp(15, 75);
  }

  /// Formats running/cardio pace in the requested display [unit] (e.g.
  /// `5:12 /km` or `8:22 /mi`). Returns `'--'` if distance or duration is `<= 0`.
  static String formatPace({
    required double distanceKm,
    required int durationSeconds,
    required DistanceUnit unit,
  }) {
    if (distanceKm <= 0 || durationSeconds <= 0) return '--';
    final displayDistance = UnitConverter.fromCanonicalKm(distanceKm, unit);
    if (displayDistance <= 0) return '--';

    final secondsPerUnit = (durationSeconds / displayDistance).round();
    final minutes = secondsPerUnit ~/ 60;
    final seconds = secondsPerUnit % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')} /${unit.symbol}';
  }

  double _computeMuscleRecoveryScore(Map<String, SubMuscleStats> stats) {
    if (stats.isEmpty) return 85.0;
    var sum = 0.0;
    for (final s in stats.values) {
      sum += s.recoveryPercent.clamp(0.0, 100.0);
    }
    return (sum / stats.length).clamp(0.0, 100.0);
  }

  double _scoreSleepHours(double totalHours) {
    final hours = totalHours.clamp(0.0, 14.0);
    if (hours >= 7.5 && hours <= 8.5) return 100.0;
    if (hours >= 7.0 && hours < 7.5) {
      return 88.0 + ((hours - 7.0) / 0.5) * 12.0;
    }
    if (hours >= 6.0 && hours < 7.0) {
      return 70.0 + ((hours - 6.0) / 1.0) * 18.0;
    }
    if (hours >= 5.0 && hours < 6.0) {
      return 48.0 + ((hours - 5.0) / 1.0) * 22.0;
    }
    if (hours < 5.0) {
      // Steep penalty below 5 hours of sleep.
      return ((hours / 5.0) * 35.0).clamp(0.0, 35.0);
    }
    // Gentle taper above 8.5 hours.
    return (100.0 - (hours - 8.5) * 6.0).clamp(78.0, 100.0);
  }

  double _scoreHrvReading({
    required HealthReadinessSnapshot latestSnapshot,
    required List<HealthReadinessSnapshot> allSnapshots,
  }) {
    final latestMs = latestSnapshot.hrv!.rmssdMs;
    final latestDay = utcMidnight(latestSnapshot.date);
    final baselineStart = latestDay.subtract(const Duration(days: 14));

    final baselineValues = <double>[];
    for (final s in allSnapshots) {
      if (s.id == latestSnapshot.id) continue;
      final hrv = s.hrv;
      if (hrv == null || hrv.rmssdMs <= 0) continue;
      final day = utcMidnight(s.date);
      if (!day.isBefore(baselineStart) && !day.isAfter(latestDay)) {
        baselineValues.add(hrv.rmssdMs);
      }
    }

    final baseline = baselineValues.length >= 3
        ? baselineValues.reduce((a, b) => a + b) / baselineValues.length
        : defaultHrvBaselineMs;

    final safeBaseline = baseline <= 0 ? defaultHrvBaselineMs : baseline;
    final ratio = latestMs / safeBaseline;

    if (ratio >= 1.15) return 100.0;
    if (ratio >= 1.0) return 85.0 + ((ratio - 1.0) / 0.15) * 15.0;
    if (ratio >= 0.85) return 60.0 + ((ratio - 0.85) / 0.15) * 25.0;
    if (ratio >= 0.65) return 28.0 + ((ratio - 0.65) / 0.20) * 32.0;
    return ((ratio / 0.65) * 28.0).clamp(0.0, 28.0);
  }

  double _computeRecentCardioPenalty(
    List<CardioSession> sessions,
    DateTime referenceUtc,
  ) {
    final cutoff = referenceUtc.subtract(const Duration(hours: 24));
    var penalty = 0.0;

    for (final session in sessions) {
      final startedUtc = session.startedAt.toUtc();
      if (startedUtc.isBefore(cutoff) || startedUtc.isAfter(referenceUtc)) {
        continue;
      }
      final minutes = (session.durationSeconds / 60.0).clamp(0.0, 240.0);
      switch (session.zone) {
        case CardioZone.zone1Recovery:
        case CardioZone.zone2Aerobic:
          break;
        case CardioZone.zone3Tempo:
          penalty += minutes * 0.05;
        case CardioZone.zone4Threshold:
          penalty += minutes * 0.22;
        case CardioZone.zone5Hiit:
          penalty += minutes * 0.35;
      }
    }

    return penalty.clamp(0.0, _maxCardioPenalty);
  }

  String _buildGuidance({
    required ReadinessBand band,
    required double muscleScore,
    required double? sleepScore,
    required double? hrvScore,
    required double penalty,
    required bool hasHealthData,
  }) {
    if (band == ReadinessBand.recover) {
      if (sleepScore != null && sleepScore < 45) {
        return 'Sleep deficit is dragging readiness down — keep volume light and recover tonight.';
      }
      if (hrvScore != null && hrvScore < 45) {
        return 'HRV is suppressed below baseline — favor Zone 2 movement or mobility work.';
      }
      if (penalty >= 6) {
        return 'Heavy conditioning in the last 24h — prioritize fuel, fluids, and active recovery.';
      }
      return band.guidance;
    }

    if (!hasHealthData) {
      if (muscleScore >= 85) {
        return 'Muscle recovery looks fresh. Add sleep & HRV check-ins for full readiness precision.';
      }
      return '${band.guidance} Add sleep & HRV check-ins to sharpen this score.';
    }

    if (penalty >= 6) {
      return 'Recent high-intensity cardio added fatigue — trim accessory volume if needed.';
    }
    return band.guidance;
  }

  T? _firstWhereOrNull<T>(List<T> items, bool Function(T) predicate) {
    for (final item in items) {
      if (predicate(item)) return item;
    }
    return null;
  }
}
