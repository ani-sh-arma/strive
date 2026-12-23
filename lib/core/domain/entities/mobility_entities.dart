import 'package:collection/collection.dart';

/// Major joint regions tracked for warm-ups, mobility, and pain check-ins.
enum JointArea {
  shoulder('Shoulder'),
  elbow('Elbow'),
  wrist('Wrist'),
  lowerBack('Lower back'),
  hip('Hip'),
  knee('Knee'),
  ankle('Ankle');

  const JointArea(this.displayName);
  final String displayName;
}

/// Functional category of a mobility or prep drill.
enum DrillCategory {
  dynamicWarmup('Dynamic warm-up'),
  jointPrep('Joint prep'),
  correctivePrehab('Corrective prehab'),
  cooldown('Cooldown');

  const DrillCategory(this.displayName);
  final String displayName;
}

/// Actionable mobility, warm-up, or prehab drill.
class MobilityDrill {
  const MobilityDrill({
    required this.id,
    required this.name,
    required this.category,
    required this.durationSeconds,
    required this.targetMuscleGroupIds,
    required this.targetJoints,
    required this.addressesImbalanceIds,
    required this.cues,
    this.repsHint,
  });

  final String id;
  final String name;
  final DrillCategory category;
  final int durationSeconds;
  final List<String> targetMuscleGroupIds;
  final List<JointArea> targetJoints;
  final List<String> addressesImbalanceIds;
  final String cues;
  final String? repsHint;

  MobilityDrill copyWith({
    String? id,
    String? name,
    DrillCategory? category,
    int? durationSeconds,
    List<String>? targetMuscleGroupIds,
    List<JointArea>? targetJoints,
    List<String>? addressesImbalanceIds,
    String? cues,
    String? repsHint,
    bool clearRepsHint = false,
  }) {
    return MobilityDrill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      targetMuscleGroupIds: targetMuscleGroupIds ?? this.targetMuscleGroupIds,
      targetJoints: targetJoints ?? this.targetJoints,
      addressesImbalanceIds:
          addressesImbalanceIds ?? this.addressesImbalanceIds,
      cues: cues ?? this.cues,
      repsHint: clearRepsHint ? null : (repsHint ?? this.repsHint),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MobilityDrill &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          durationSeconds == other.durationSeconds &&
          const ListEquality<String>()
              .equals(targetMuscleGroupIds, other.targetMuscleGroupIds) &&
          const ListEquality<JointArea>()
              .equals(targetJoints, other.targetJoints) &&
          const ListEquality<String>()
              .equals(addressesImbalanceIds, other.addressesImbalanceIds) &&
          cues == other.cues &&
          repsHint == other.repsHint;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        category,
        durationSeconds,
        const ListEquality<String>().hash(targetMuscleGroupIds),
        const ListEquality<JointArea>().hash(targetJoints),
        const ListEquality<String>().hash(addressesImbalanceIds),
        cues,
        repsHint,
      );
}

/// Single progressive ramp-up set prior to working sets (canonical kg).
class WarmupRampSet {
  const WarmupRampSet({
    required this.stepNumber,
    required this.percentOfWorkingWeight,
    required this.weightKg,
    required this.reps,
    required this.restSeconds,
    required this.purpose,
  });

  final int stepNumber;
  final double percentOfWorkingWeight;
  final double weightKg;
  final int reps;
  final int restSeconds;
  final String purpose;

  WarmupRampSet copyWith({
    int? stepNumber,
    double? percentOfWorkingWeight,
    double? weightKg,
    int? reps,
    int? restSeconds,
    String? purpose,
  }) {
    return WarmupRampSet(
      stepNumber: stepNumber ?? this.stepNumber,
      percentOfWorkingWeight:
          percentOfWorkingWeight ?? this.percentOfWorkingWeight,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      purpose: purpose ?? this.purpose,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WarmupRampSet &&
          runtimeType == other.runtimeType &&
          stepNumber == other.stepNumber &&
          percentOfWorkingWeight == other.percentOfWorkingWeight &&
          weightKg == other.weightKg &&
          reps == other.reps &&
          restSeconds == other.restSeconds &&
          purpose == other.purpose;

  @override
  int get hashCode => Object.hash(
        stepNumber,
        percentOfWorkingWeight,
        weightKg,
        reps,
        restSeconds,
        purpose,
      );
}

/// Generated warm-up & prehab protocol combining mobility drills and ramp sets.
class WarmupProtocol {
  const WarmupProtocol({
    required this.title,
    required this.estimatedMinutes,
    required this.drills,
    required this.rampSets,
    required this.safetyNotes,
  });

  final String title;
  final int estimatedMinutes;
  final List<MobilityDrill> drills;
  final List<WarmupRampSet> rampSets;
  final List<String> safetyNotes;

  WarmupProtocol copyWith({
    String? title,
    int? estimatedMinutes,
    List<MobilityDrill>? drills,
    List<WarmupRampSet>? rampSets,
    List<String>? safetyNotes,
  }) {
    return WarmupProtocol(
      title: title ?? this.title,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      drills: drills ?? this.drills,
      rampSets: rampSets ?? this.rampSets,
      safetyNotes: safetyNotes ?? this.safetyNotes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WarmupProtocol &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          estimatedMinutes == other.estimatedMinutes &&
          const ListEquality<MobilityDrill>().equals(drills, other.drills) &&
          const ListEquality<WarmupRampSet>().equals(rampSets, other.rampSets) &&
          const ListEquality<String>().equals(safetyNotes, other.safetyNotes);

  @override
  int get hashCode => Object.hash(
        title,
        estimatedMinutes,
        const ListEquality<MobilityDrill>().hash(drills),
        const ListEquality<WarmupRampSet>().hash(rampSets),
        const ListEquality<String>().hash(safetyNotes),
      );
}

/// User-logged joint discomfort or stiffness check-in.
class JointPainCheckIn {
  const JointPainCheckIn({
    required this.id,
    required this.loggedAt,
    required this.joint,
    required this.severity,
    this.notes,
  }) : assert(
          severity >= 1 && severity <= 5,
          'severity must be between 1 (mild stiffness) and 5 (sharp pain)',
        );

  final String id;
  final DateTime loggedAt;
  final JointArea joint;

  /// Severity rating `1..5` (1 = mild stiffness, 5 = sharp pain).
  final int severity;
  final String? notes;

  JointPainCheckIn copyWith({
    String? id,
    DateTime? loggedAt,
    JointArea? joint,
    int? severity,
    String? notes,
    bool clearNotes = false,
  }) {
    return JointPainCheckIn(
      id: id ?? this.id,
      loggedAt: loggedAt ?? this.loggedAt,
      joint: joint ?? this.joint,
      severity: severity ?? this.severity,
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JointPainCheckIn &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          loggedAt == other.loggedAt &&
          joint == other.joint &&
          severity == other.severity &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(id, loggedAt, joint, severity, notes);
}

/// Recorded completion of a mobility or prehab drill.
class MobilityDrillCompletion {
  const MobilityDrillCompletion({
    required this.id,
    required this.drillId,
    required this.completedAt,
  });

  final String id;
  final String drillId;
  final DateTime completedAt;

  MobilityDrillCompletion copyWith({
    String? id,
    String? drillId,
    DateTime? completedAt,
  }) {
    return MobilityDrillCompletion(
      id: id ?? this.id,
      drillId: drillId ?? this.drillId,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MobilityDrillCompletion &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          drillId == other.drillId &&
          completedAt == other.completedAt;

  @override
  int get hashCode => Object.hash(id, drillId, completedAt);
}
