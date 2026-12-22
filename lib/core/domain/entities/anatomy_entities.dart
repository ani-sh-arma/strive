import 'package:collection/collection.dart';

/// Whether a sub-muscle is a primary mover or secondary synergist for an exercise.
enum MuscleRole {
  primary,
  secondary,
}

/// High-level biomechanical movement pattern.
enum MovementPattern {
  horizontalPush,
  horizontalPull,
  verticalPush,
  verticalPull,
  hinge,
  squat,
  lunge,
  carry,
  isolation,
  core,
  calfRaise,
}

/// Equipment category required for an exercise.
enum EquipmentType {
  barbell,
  dumbbell,
  cable,
  machine,
  bodyweight,
  kettlebell,
  band,
  ezBar,
  smithMachine,
  other,
}

/// Major anatomical group (11 total).
class MuscleGroup {
  const MuscleGroup({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.sortOrder,
    required this.isAnteriorDefault,
    this.subMuscles = const [],
  });

  final String id;
  final String name;
  final String shortDescription;
  final int sortOrder;
  final bool isAnteriorDefault;
  final List<SubMuscle> subMuscles;

  MuscleGroup copyWith({
    String? id,
    String? name,
    String? shortDescription,
    int? sortOrder,
    bool? isAnteriorDefault,
    List<SubMuscle>? subMuscles,
  }) {
    return MuscleGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      shortDescription: shortDescription ?? this.shortDescription,
      sortOrder: sortOrder ?? this.sortOrder,
      isAnteriorDefault: isAnteriorDefault ?? this.isAnteriorDefault,
      subMuscles: subMuscles ?? this.subMuscles,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MuscleGroup &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          shortDescription == other.shortDescription &&
          sortOrder == other.sortOrder &&
          isAnteriorDefault == other.isAnteriorDefault &&
          const ListEquality<SubMuscle>().equals(subMuscles, other.subMuscles);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        shortDescription,
        sortOrder,
        isAnteriorDefault,
        const ListEquality<SubMuscle>().hash(subMuscles),
      );
}

/// Specific sub-head or subdivision within a [MuscleGroup] (28 total).
class SubMuscle {
  const SubMuscle({
    required this.id,
    required this.muscleGroupId,
    required this.name,
    required this.functionCue,
    required this.defaultWeeklyMinSets,
    required this.defaultWeeklyMaxSets,
    required this.recoveryHoursBase,
    required this.isFrontSide,
    required this.isBackSide,
    this.sortOrder = 0,
  });

  final String id;
  final String muscleGroupId;
  final String name;
  final String functionCue;
  final int defaultWeeklyMinSets;
  final int defaultWeeklyMaxSets;

  /// Baseline hours to return from heavy session fatigue (~100% recovery).
  final int recoveryHoursBase;
  final bool isFrontSide;
  final bool isBackSide;
  final int sortOrder;

  SubMuscle copyWith({
    String? id,
    String? muscleGroupId,
    String? name,
    String? functionCue,
    int? defaultWeeklyMinSets,
    int? defaultWeeklyMaxSets,
    int? recoveryHoursBase,
    bool? isFrontSide,
    bool? isBackSide,
    int? sortOrder,
  }) {
    return SubMuscle(
      id: id ?? this.id,
      muscleGroupId: muscleGroupId ?? this.muscleGroupId,
      name: name ?? this.name,
      functionCue: functionCue ?? this.functionCue,
      defaultWeeklyMinSets: defaultWeeklyMinSets ?? this.defaultWeeklyMinSets,
      defaultWeeklyMaxSets: defaultWeeklyMaxSets ?? this.defaultWeeklyMaxSets,
      recoveryHoursBase: recoveryHoursBase ?? this.recoveryHoursBase,
      isFrontSide: isFrontSide ?? this.isFrontSide,
      isBackSide: isBackSide ?? this.isBackSide,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubMuscle &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          muscleGroupId == other.muscleGroupId &&
          name == other.name &&
          functionCue == other.functionCue &&
          defaultWeeklyMinSets == other.defaultWeeklyMinSets &&
          defaultWeeklyMaxSets == other.defaultWeeklyMaxSets &&
          recoveryHoursBase == other.recoveryHoursBase &&
          isFrontSide == other.isFrontSide &&
          isBackSide == other.isBackSide &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(
        id,
        muscleGroupId,
        name,
        functionCue,
        defaultWeeklyMinSets,
        defaultWeeklyMaxSets,
        recoveryHoursBase,
        isFrontSide,
        isBackSide,
        sortOrder,
      );
}

/// Fractional contribution weight of an exercise toward a [SubMuscle].
class ExerciseMuscleWeight {
  const ExerciseMuscleWeight({
    required this.subMuscleId,
    required this.weightFactor,
    required this.role,
  });

  final String subMuscleId;

  /// Typically `1.0` for primary target heads and `0.25`–`0.5` for synergists.
  final double weightFactor;
  final MuscleRole role;

  ExerciseMuscleWeight copyWith({
    String? subMuscleId,
    double? weightFactor,
    MuscleRole? role,
  }) {
    return ExerciseMuscleWeight(
      subMuscleId: subMuscleId ?? this.subMuscleId,
      weightFactor: weightFactor ?? this.weightFactor,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseMuscleWeight &&
          runtimeType == other.runtimeType &&
          subMuscleId == other.subMuscleId &&
          weightFactor == other.weightFactor &&
          role == other.role;

  @override
  int get hashCode => Object.hash(subMuscleId, weightFactor, role);
}

/// Movement definition in the exercise catalog with sub-muscle weights.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.movementPattern,
    required this.equipment,
    required this.muscleWeights,
    this.instructions = '',
    this.isUnilateral = false,
    this.isBodyweight = false,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final MovementPattern movementPattern;
  final EquipmentType equipment;
  final List<ExerciseMuscleWeight> muscleWeights;
  final String instructions;
  final bool isUnilateral;
  final bool isBodyweight;
  final bool isCustom;

  Iterable<ExerciseMuscleWeight> get primaryWeights =>
      muscleWeights.where((w) => w.role == MuscleRole.primary);

  Iterable<ExerciseMuscleWeight> get secondaryWeights =>
      muscleWeights.where((w) => w.role == MuscleRole.secondary);

  Exercise copyWith({
    String? id,
    String? name,
    MovementPattern? movementPattern,
    EquipmentType? equipment,
    List<ExerciseMuscleWeight>? muscleWeights,
    String? instructions,
    bool? isUnilateral,
    bool? isBodyweight,
    bool? isCustom,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      movementPattern: movementPattern ?? this.movementPattern,
      equipment: equipment ?? this.equipment,
      muscleWeights: muscleWeights ?? this.muscleWeights,
      instructions: instructions ?? this.instructions,
      isUnilateral: isUnilateral ?? this.isUnilateral,
      isBodyweight: isBodyweight ?? this.isBodyweight,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Exercise &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          movementPattern == other.movementPattern &&
          equipment == other.equipment &&
          const ListEquality<ExerciseMuscleWeight>()
              .equals(muscleWeights, other.muscleWeights) &&
          instructions == other.instructions &&
          isUnilateral == other.isUnilateral &&
          isBodyweight == other.isBodyweight &&
          isCustom == other.isCustom;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        movementPattern,
        equipment,
        const ListEquality<ExerciseMuscleWeight>().hash(muscleWeights),
        instructions,
        isUnilateral,
        isBodyweight,
        isCustom,
      );
}
