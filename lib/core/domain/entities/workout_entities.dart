import 'package:collection/collection.dart';

/// Classification of an individual logged set.
enum SetType {
  warmup,
  working,
  dropset,
  failure,
}

/// A single logged set inside a [WorkoutSession].
///
/// **Canonical storage rule:** [weightKg] is ALWAYS stored in SI kilograms.
/// Convert to/from `lb` strictly at the UI layer via `UnitConverter`.
class LoggedSet {
  const LoggedSet({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.orderIndex,
    required this.setType,
    required this.weightKg,
    required this.reps,
    this.rpe,
    this.isPerArm = false,
    this.isCompleted = false,
    this.completedAt,
    this.notes,
    this.supersetGroupId,
  });

  final String id;
  final String sessionId;
  final String exerciseId;
  final int orderIndex;
  final SetType setType;

  /// Load stored canonically in kilograms.
  final double weightKg;
  final int reps;

  /// Optional Rating of Perceived Exertion (1.0 – 10.0).
  final double? rpe;

  /// True when [weightKg] represents per-arm/per-side load (e.g., DB curls).
  final bool isPerArm;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? notes;

  /// Optional identifier grouping paired/alternating superset exercises.
  final String? supersetGroupId;

  /// Total volume load in kg (`weightKg * reps * (isPerArm ? 2 : 1)`).
  double get volumeLoadKg => weightKg * reps * (isPerArm ? 2.0 : 1.0);

  /// True for productive hypertrophy sets (excludes warmups).
  bool get countsTowardVolume => isCompleted && setType != SetType.warmup;

  LoggedSet copyWith({
    String? id,
    String? sessionId,
    String? exerciseId,
    int? orderIndex,
    SetType? setType,
    double? weightKg,
    int? reps,
    double? rpe,
    bool clearRpe = false,
    bool? isPerArm,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? notes,
    bool clearNotes = false,
    String? supersetGroupId,
    bool clearSupersetGroupId = false,
  }) {
    return LoggedSet(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      setType: setType ?? this.setType,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      rpe: clearRpe ? null : (rpe ?? this.rpe),
      isPerArm: isPerArm ?? this.isPerArm,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      notes: clearNotes ? null : (notes ?? this.notes),
      supersetGroupId: clearSupersetGroupId
          ? null
          : (supersetGroupId ?? this.supersetGroupId),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoggedSet &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sessionId == other.sessionId &&
          exerciseId == other.exerciseId &&
          orderIndex == other.orderIndex &&
          setType == other.setType &&
          weightKg == other.weightKg &&
          reps == other.reps &&
          rpe == other.rpe &&
          isPerArm == other.isPerArm &&
          isCompleted == other.isCompleted &&
          completedAt == other.completedAt &&
          notes == other.notes &&
          supersetGroupId == other.supersetGroupId;

  @override
  int get hashCode => Object.hash(
        id,
        sessionId,
        exerciseId,
        orderIndex,
        setType,
        weightKg,
        reps,
        rpe,
        isPerArm,
        isCompleted,
        completedAt,
        notes,
        supersetGroupId,
      );
}

/// A recorded or in-progress workout session containing [LoggedSet]s.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.name,
    required this.startedAt,
    this.endedAt,
    this.routineId,
    this.notes,
    this.sets = const [],
  });

  final String id;
  final String name;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? routineId;
  final String? notes;
  final List<LoggedSet> sets;

  bool get isActive => endedAt == null;

  Duration get duration {
    final end = endedAt ?? DateTime.now();
    final diff = end.difference(startedAt);
    return diff.isNegative ? Duration.zero : diff;
  }

  int get completedWorkingSetCount =>
      sets.where((s) => s.countsTowardVolume).length;

  double get totalVolumeLoadKg => sets
      .where((s) => s.countsTowardVolume)
      .fold(0.0, (sum, s) => sum + s.volumeLoadKg);

  WorkoutSession copyWith({
    String? id,
    String? name,
    DateTime? startedAt,
    DateTime? endedAt,
    bool clearEndedAt = false,
    String? routineId,
    bool clearRoutineId = false,
    String? notes,
    bool clearNotes = false,
    List<LoggedSet>? sets,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      endedAt: clearEndedAt ? null : (endedAt ?? this.endedAt),
      routineId: clearRoutineId ? null : (routineId ?? this.routineId),
      notes: clearNotes ? null : (notes ?? this.notes),
      sets: sets ?? this.sets,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          startedAt == other.startedAt &&
          endedAt == other.endedAt &&
          routineId == other.routineId &&
          notes == other.notes &&
          const ListEquality<LoggedSet>().equals(sets, other.sets);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        startedAt,
        endedAt,
        routineId,
        notes,
        const ListEquality<LoggedSet>().hash(sets),
      );
}

/// An exercise slot inside a reusable [WorkoutRoutine].
class RoutineExercise {
  const RoutineExercise({
    required this.exerciseId,
    required this.orderIndex,
    this.targetSets = 3,
    this.targetRepsMin = 8,
    this.targetRepsMax = 12,
    this.restSeconds = 90,
    this.targetRpe,
    this.notes,
    this.supersetGroupId,
  });

  final String exerciseId;
  final int orderIndex;
  final int targetSets;
  final int targetRepsMin;
  final int targetRepsMax;
  final int restSeconds;
  final double? targetRpe;
  final String? notes;

  /// Optional identifier grouping paired/alternating superset exercises.
  final String? supersetGroupId;

  RoutineExercise copyWith({
    String? exerciseId,
    int? orderIndex,
    int? targetSets,
    int? targetRepsMin,
    int? targetRepsMax,
    int? restSeconds,
    double? targetRpe,
    bool clearTargetRpe = false,
    String? notes,
    bool clearNotes = false,
    String? supersetGroupId,
    bool clearSupersetGroupId = false,
  }) {
    return RoutineExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      targetSets: targetSets ?? this.targetSets,
      targetRepsMin: targetRepsMin ?? this.targetRepsMin,
      targetRepsMax: targetRepsMax ?? this.targetRepsMax,
      restSeconds: restSeconds ?? this.restSeconds,
      targetRpe: clearTargetRpe ? null : (targetRpe ?? this.targetRpe),
      notes: clearNotes ? null : (notes ?? this.notes),
      supersetGroupId: clearSupersetGroupId
          ? null
          : (supersetGroupId ?? this.supersetGroupId),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoutineExercise &&
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          orderIndex == other.orderIndex &&
          targetSets == other.targetSets &&
          targetRepsMin == other.targetRepsMin &&
          targetRepsMax == other.targetRepsMax &&
          restSeconds == other.restSeconds &&
          targetRpe == other.targetRpe &&
          notes == other.notes &&
          supersetGroupId == other.supersetGroupId;

  @override
  int get hashCode => Object.hash(
        exerciseId,
        orderIndex,
        targetSets,
        targetRepsMin,
        targetRepsMax,
        restSeconds,
        targetRpe,
        notes,
        supersetGroupId,
      );
}

/// Reusable workout template / split day.
class WorkoutRoutine {
  const WorkoutRoutine({
    required this.id,
    required this.name,
    required this.exercises,
    this.description = '',
    this.colorHex,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String? colorHex;
  final List<RoutineExercise> exercises;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get totalTargetSets =>
      exercises.fold(0, (sum, e) => sum + e.targetSets);

  WorkoutRoutine copyWith({
    String? id,
    String? name,
    String? description,
    String? colorHex,
    bool clearColorHex = false,
    List<RoutineExercise>? exercises,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkoutRoutine(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorHex: clearColorHex ? null : (colorHex ?? this.colorHex),
      exercises: exercises ?? this.exercises,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutRoutine &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          colorHex == other.colorHex &&
          const ListEquality<RoutineExercise>().equals(exercises, other.exercises) &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        description,
        colorHex,
        const ListEquality<RoutineExercise>().hash(exercises),
        createdAt,
        updatedAt,
      );
}
