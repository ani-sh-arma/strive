/// Supported cardiovascular training modalities.
enum CardioModality {
  run('Run'),
  walk('Walk'),
  cycle('Cycle'),
  row('Row'),
  swim('Swim'),
  elliptical('Elliptical'),
  stairClimber('Stair Climber'),
  hiit('HIIT'),
  other('Other');

  const CardioModality(this.displayName);
  final String displayName;
}

/// Heart-rate / intensity training zone for cardio sessions.
enum CardioZone {
  zone1Recovery('Z1', 'Zone 1 Recovery'),
  zone2Aerobic('Z2', 'Zone 2 Aerobic'),
  zone3Tempo('Z3', 'Zone 3 Tempo'),
  zone4Threshold('Z4', 'Zone 4 Threshold'),
  zone5Hiit('Z5', 'Zone 5 HIIT');

  const CardioZone(this.shortLabel, this.displayName);
  final String shortLabel;
  final String displayName;
}

/// A single logged cardio workout session.
///
/// **Canonical storage rule:** distance is `km`, duration is `seconds`,
/// energy is `kcal`, and heart rate is `bpm`.
class CardioSession {
  const CardioSession({
    required this.id,
    required this.startedAt,
    required this.durationSeconds,
    required this.modality,
    required this.zone,
    this.distanceKm,
    this.caloriesKcal,
    this.avgHeartRateBpm,
    this.notes,
  });

  final String id;
  final DateTime startedAt;
  final int durationSeconds;
  final CardioModality modality;
  final CardioZone zone;
  final double? distanceKm;
  final double? caloriesKcal;
  final int? avgHeartRateBpm;
  final String? notes;

  /// Average pace in seconds per kilometer, or `null` if distance/duration is absent.
  double? get paceSecondsPerKm {
    final dist = distanceKm;
    if (dist == null || dist <= 0 || durationSeconds <= 0) return null;
    return durationSeconds / dist;
  }

  CardioSession copyWith({
    String? id,
    DateTime? startedAt,
    int? durationSeconds,
    CardioModality? modality,
    CardioZone? zone,
    double? distanceKm,
    bool clearDistanceKm = false,
    double? caloriesKcal,
    bool clearCaloriesKcal = false,
    int? avgHeartRateBpm,
    bool clearAvgHeartRateBpm = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return CardioSession(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      modality: modality ?? this.modality,
      zone: zone ?? this.zone,
      distanceKm: clearDistanceKm ? null : (distanceKm ?? this.distanceKm),
      caloriesKcal:
          clearCaloriesKcal ? null : (caloriesKcal ?? this.caloriesKcal),
      avgHeartRateBpm: clearAvgHeartRateBpm
          ? null
          : (avgHeartRateBpm ?? this.avgHeartRateBpm),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardioSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          startedAt == other.startedAt &&
          durationSeconds == other.durationSeconds &&
          modality == other.modality &&
          zone == other.zone &&
          distanceKm == other.distanceKm &&
          caloriesKcal == other.caloriesKcal &&
          avgHeartRateBpm == other.avgHeartRateBpm &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        startedAt,
        durationSeconds,
        modality,
        zone,
        distanceKm,
        caloriesKcal,
        avgHeartRateBpm,
        notes,
      );
}

/// Daily step count and active energy summary keyed by UTC `YYYY-MM-DD`.
class DailyActivitySummary {
  const DailyActivitySummary({
    required this.dayKey,
    required this.date,
    required this.steps,
    required this.activeCaloriesKcal,
    this.stepGoal = 10000,
    this.source = 'manual',
  });

  /// Canonical UTC calendar key in `YYYY-MM-DD` format.
  final String dayKey;

  /// Canonical UTC midnight matching [dayKey].
  final DateTime date;
  final int steps;
  final double activeCaloriesKcal;
  final int stepGoal;
  final String source;

  DailyActivitySummary copyWith({
    String? dayKey,
    DateTime? date,
    int? steps,
    double? activeCaloriesKcal,
    int? stepGoal,
    String? source,
  }) {
    return DailyActivitySummary(
      dayKey: dayKey ?? this.dayKey,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      activeCaloriesKcal: activeCaloriesKcal ?? this.activeCaloriesKcal,
      stepGoal: stepGoal ?? this.stepGoal,
      source: source ?? this.source,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyActivitySummary &&
          runtimeType == other.runtimeType &&
          dayKey == other.dayKey &&
          date == other.date &&
          steps == other.steps &&
          activeCaloriesKcal == other.activeCaloriesKcal &&
          stepGoal == other.stepGoal &&
          source == other.source;

  @override
  int get hashCode => Object.hash(
        dayKey,
        date,
        steps,
        activeCaloriesKcal,
        stepGoal,
        source,
      );
}
