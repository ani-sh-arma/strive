/// Reason a deload or training adjustment alert was raised.
enum DeloadReason {
  /// Sustained high RPE combined with suppressed multi-group recovery.
  fatigue,

  /// Multi-week stall in estimated 1RM despite consistent working volume.
  plateau,
}

/// Chronological progression snapshot for a single exercise in one session.
///
/// All weights and volume values are persisted canonically in SI kilograms.
class ExerciseProgressPoint {
  const ExerciseProgressPoint({
    required this.date,
    required this.sessionId,
    required this.sessionName,
    required this.bestE1rmKg,
    required this.topSetWeightKg,
    required this.topSetReps,
    required this.totalVolumeKg,
    required this.workingSetCount,
    this.topSetRpe,
    this.isPerArm = false,
  });

  final DateTime date;
  final String sessionId;
  final String sessionName;

  /// Best Epley estimated 1RM across qualifying sets in this session (kg).
  final double bestE1rmKg;

  /// Load of the highest-e1RM set in this session (kg).
  final double topSetWeightKg;

  /// Reps performed on the top set in this session.
  final int topSetReps;

  /// Optional RPE recorded on the top set.
  final double? topSetRpe;

  /// Total volume load across qualifying working sets in this session (kg).
  final double totalVolumeKg;

  /// Number of completed non-warmup sets logged for the exercise.
  final int workingSetCount;

  /// True when [topSetWeightKg] reflects per-arm/per-side load.
  final bool isPerArm;

  ExerciseProgressPoint copyWith({
    DateTime? date,
    String? sessionId,
    String? sessionName,
    double? bestE1rmKg,
    double? topSetWeightKg,
    int? topSetReps,
    double? topSetRpe,
    bool clearTopSetRpe = false,
    double? totalVolumeKg,
    int? workingSetCount,
    bool? isPerArm,
  }) {
    return ExerciseProgressPoint(
      date: date ?? this.date,
      sessionId: sessionId ?? this.sessionId,
      sessionName: sessionName ?? this.sessionName,
      bestE1rmKg: bestE1rmKg ?? this.bestE1rmKg,
      topSetWeightKg: topSetWeightKg ?? this.topSetWeightKg,
      topSetReps: topSetReps ?? this.topSetReps,
      topSetRpe: clearTopSetRpe ? null : (topSetRpe ?? this.topSetRpe),
      totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
      workingSetCount: workingSetCount ?? this.workingSetCount,
      isPerArm: isPerArm ?? this.isPerArm,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseProgressPoint &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          sessionId == other.sessionId &&
          sessionName == other.sessionName &&
          bestE1rmKg == other.bestE1rmKg &&
          topSetWeightKg == other.topSetWeightKg &&
          topSetReps == other.topSetReps &&
          topSetRpe == other.topSetRpe &&
          totalVolumeKg == other.totalVolumeKg &&
          workingSetCount == other.workingSetCount &&
          isPerArm == other.isPerArm;

  @override
  int get hashCode => Object.hash(
        date,
        sessionId,
        sessionName,
        bestE1rmKg,
        topSetWeightKg,
        topSetReps,
        topSetRpe,
        totalVolumeKg,
        workingSetCount,
        isPerArm,
      );
}

/// Aggregated working sets and tonnage for a single Monday-anchored UTC week.
class WeeklyVolumeBucket {
  const WeeklyVolumeBucket({
    required this.weekStartUtc,
    required this.weekEndUtc,
    required this.workingSets,
    required this.tonnageKg,
    required this.sessionCount,
  });

  /// Monday `00:00:00Z` anchoring this week.
  final DateTime weekStartUtc;

  /// Sunday `23:59:59.999Z` ending this week.
  final DateTime weekEndUtc;

  final int workingSets;

  /// Cumulative volume load in canonical SI kilograms.
  final double tonnageKg;

  /// Number of distinct sessions containing completed working sets this week.
  final int sessionCount;

  WeeklyVolumeBucket copyWith({
    DateTime? weekStartUtc,
    DateTime? weekEndUtc,
    int? workingSets,
    double? tonnageKg,
    int? sessionCount,
  }) {
    return WeeklyVolumeBucket(
      weekStartUtc: weekStartUtc ?? this.weekStartUtc,
      weekEndUtc: weekEndUtc ?? this.weekEndUtc,
      workingSets: workingSets ?? this.workingSets,
      tonnageKg: tonnageKg ?? this.tonnageKg,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyVolumeBucket &&
          runtimeType == other.runtimeType &&
          weekStartUtc == other.weekStartUtc &&
          weekEndUtc == other.weekEndUtc &&
          workingSets == other.workingSets &&
          tonnageKg == other.tonnageKg &&
          sessionCount == other.sessionCount;

  @override
  int get hashCode => Object.hash(
        weekStartUtc,
        weekEndUtc,
        workingSets,
        tonnageKg,
        sessionCount,
      );
}

/// Daily training summary used by the 12-week consistency calendar heatmap.
class ConsistencyDay {
  const ConsistencyDay({
    required this.dateUtc,
    required this.workingSets,
    this.tonnageKg = 0.0,
    this.sessionCount = 0,
  });

  /// Normalized UTC midnight key (`DateTime.utc(y, m, d)`).
  final DateTime dateUtc;

  final int workingSets;
  final double tonnageKg;
  final int sessionCount;

  /// Discrete intensity bucket `0..4` for emerald heatmap shading.
  int get intensityLevel {
    if (workingSets <= 0) return 0;
    if (workingSets <= 5) return 1;
    if (workingSets <= 11) return 2;
    if (workingSets <= 19) return 3;
    return 4;
  }

  ConsistencyDay copyWith({
    DateTime? dateUtc,
    int? workingSets,
    double? tonnageKg,
    int? sessionCount,
  }) {
    return ConsistencyDay(
      dateUtc: dateUtc ?? this.dateUtc,
      workingSets: workingSets ?? this.workingSets,
      tonnageKg: tonnageKg ?? this.tonnageKg,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsistencyDay &&
          runtimeType == other.runtimeType &&
          dateUtc == other.dateUtc &&
          workingSets == other.workingSets &&
          tonnageKg == other.tonnageKg &&
          sessionCount == other.sessionCount;

  @override
  int get hashCode => Object.hash(
        dateUtc,
        workingSets,
        tonnageKg,
        sessionCount,
      );
}

/// Actionable deload or plateau recommendation emitted by `DeloadDetectorEngine`.
class DeloadAlert {
  const DeloadAlert({
    required this.id,
    required this.reason,
    required this.title,
    required this.description,
    required this.recommendation,
    required this.priority,
    this.exerciseId,
    this.exerciseName,
    this.averageRpe,
    this.fatiguedMuscleGroupCount,
    this.stalledDays,
    this.currentE1rmKg,
  });

  final String id;
  final DeloadReason reason;
  final String title;
  final String description;
  final String recommendation;

  /// Higher values indicate more urgent alerts (fatigue alerts rank first).
  final int priority;

  final String? exerciseId;
  final String? exerciseName;
  final double? averageRpe;
  final int? fatiguedMuscleGroupCount;
  final int? stalledDays;
  final double? currentE1rmKg;

  DeloadAlert copyWith({
    String? id,
    DeloadReason? reason,
    String? title,
    String? description,
    String? recommendation,
    int? priority,
    String? exerciseId,
    String? exerciseName,
    double? averageRpe,
    int? fatiguedMuscleGroupCount,
    int? stalledDays,
    double? currentE1rmKg,
  }) {
    return DeloadAlert(
      id: id ?? this.id,
      reason: reason ?? this.reason,
      title: title ?? this.title,
      description: description ?? this.description,
      recommendation: recommendation ?? this.recommendation,
      priority: priority ?? this.priority,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      averageRpe: averageRpe ?? this.averageRpe,
      fatiguedMuscleGroupCount:
          fatiguedMuscleGroupCount ?? this.fatiguedMuscleGroupCount,
      stalledDays: stalledDays ?? this.stalledDays,
      currentE1rmKg: currentE1rmKg ?? this.currentE1rmKg,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeloadAlert &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          reason == other.reason &&
          title == other.title &&
          description == other.description &&
          recommendation == other.recommendation &&
          priority == other.priority &&
          exerciseId == other.exerciseId &&
          exerciseName == other.exerciseName &&
          averageRpe == other.averageRpe &&
          fatiguedMuscleGroupCount == other.fatiguedMuscleGroupCount &&
          stalledDays == other.stalledDays &&
          currentE1rmKg == other.currentE1rmKg;

  @override
  int get hashCode => Object.hash(
        id,
        reason,
        title,
        description,
        recommendation,
        priority,
        exerciseId,
        exerciseName,
        averageRpe,
        fatiguedMuscleGroupCount,
        stalledDays,
        currentE1rmKg,
      );
}
