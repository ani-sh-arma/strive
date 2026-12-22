import 'dart:math' as math;

import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/anatomy_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';
import 'imbalance_analyzer.dart';
import 'muscle_volume_engine.dart';

/// Typed output of [RoutineSimulatorEngine.simulate], projecting weekly volume,
/// coverage, blind spots, and structural imbalances before saving a routine.
class RoutineSimulationResult {
  const RoutineSimulationResult({
    required this.subMuscleStats,
    required this.muscleGroupStats,
    required this.coverageScore,
    required this.zeroSetSubMuscleIds,
    required this.imbalanceAlerts,
    required this.totalWeeklySets,
  });

  /// Projected weekly stats keyed by all 28 canonical sub-muscle IDs.
  final Map<String, SubMuscleStats> subMuscleStats;

  /// Projected weekly stats aggregated across all 11 major muscle groups.
  final List<MuscleGroupStats> muscleGroupStats;

  /// Completeness score from `0` to `100` across all 28 sub-muscles.
  final int coverageScore;

  /// Canonical sub-muscle IDs projected at `0` effective weekly sets.
  final List<String> zeroSetSubMuscleIds;

  /// Projected structural imbalance alerts from [ImbalanceAnalyzer].
  final List<ImbalanceAlert> imbalanceAlerts;

  /// Total raw target sets simulated across candidate (and optional siblings).
  final double totalWeeklySets;

  int get coveredSubMuscleCount =>
      AnatomyIds.allSubMuscles.length - zeroSetSubMuscleIds.length;

  int get coveredGroupCount =>
      muscleGroupStats.where((g) => g.effectiveWeeklySets > 0.001).length;
}

/// Pure Dart engine that simulates projected weekly muscle volume, coverage,
/// blind spots, and structural imbalances for a candidate routine (optionally
/// combined with sibling routines from the rest of the user's split).
class RoutineSimulatorEngine {
  const RoutineSimulatorEngine({
    this.imbalanceAnalyzer = const ImbalanceAnalyzer(),
    this.volumeEngine = const MuscleVolumeEngine(),
  });

  final ImbalanceAnalyzer imbalanceAnalyzer;
  final MuscleVolumeEngine volumeEngine;

  /// Classic under-trained blind spots prioritized first by [suggestGapFixes].
  static const List<String> classicBlindSpotPriority = [
    AnatomyIds.rearDelt,
    AnatomyIds.midBack,
    AnatomyIds.soleus,
    AnatomyIds.brachialis,
    AnatomyIds.hamstringsOuter,
    AnatomyIds.obliques,
    AnatomyIds.gluteMed,
    AnatomyIds.lowerChest,
    AnatomyIds.upperChest,
  ];

  /// Simulates weekly volume & balance for [candidateExercises].
  ///
  /// When [daysPerWeekMultiplier] is provided, it scales the candidate
  /// routine's set contributions (useful for previewing how running the day
  /// 1x/2x per week affects weekly balance). Each routine in [siblingRoutines]
  /// is added at `1.0x` so users can preview full-week split coverage.
  RoutineSimulationResult simulate({
    required List<RoutineExercise> candidateExercises,
    List<WorkoutRoutine> siblingRoutines = const [],
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
    double daysPerWeekMultiplier = 1.0,
    int? defaultWeeklySetTarget,
  }) {
    final safeMultiplier =
        daysPerWeekMultiplier <= 0 ? 1.0 : daysPerWeekMultiplier;
    final exerciseMap = {for (final e in exercises) e.id: e};
    final subMuscleMap = {for (final sm in subMuscles) sm.id: sm};

    final directTotals = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };
    final synergistTotals = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };

    var totalSets = 0.0;

    void accumulate(List<RoutineExercise> items, double multiplier) {
      for (final item in items) {
        final scaledSets = item.targetSets * multiplier;
        totalSets += scaledSets;
        final exercise = exerciseMap[item.exerciseId];
        if (exercise == null) continue;
        for (final mw in exercise.muscleWeights) {
          if (!directTotals.containsKey(mw.subMuscleId)) continue;
          if (mw.role == MuscleRole.primary) {
            directTotals[mw.subMuscleId] =
                (directTotals[mw.subMuscleId] ?? 0.0) +
                    (scaledSets * mw.weightFactor);
          } else if (countingMode == VolumeCountingMode.fractional) {
            synergistTotals[mw.subMuscleId] =
                (synergistTotals[mw.subMuscleId] ?? 0.0) +
                    (scaledSets * mw.weightFactor);
          }
        }
      }
    }

    accumulate(candidateExercises, safeMultiplier);
    for (final sibling in siblingRoutines) {
      accumulate(sibling.exercises, 1.0);
    }

    final subMuscleStats = <String, SubMuscleStats>{};
    final zeroSetIds = <String>[];
    var earnedCoverage = 0.0;

    for (final id in AnatomyIds.allSubMuscles) {
      final meta = subMuscleMap[id];
      final groupId = meta?.muscleGroupId ?? AnatomyIds.subMuscleToGroup[id]!;
      final rawDirect = directTotals[id] ?? 0.0;
      final rawSynergist = synergistTotals[id] ?? 0.0;
      final effectiveWeekly = rawDirect + rawSynergist;

      final minSets = meta?.defaultWeeklyMinSets ??
          (defaultWeeklySetTarget != null
              ? (defaultWeeklySetTarget * 0.6).round().clamp(1, 30)
              : 6);
      final maxSets = meta?.defaultWeeklyMaxSets ??
          (defaultWeeklySetTarget != null
              ? (defaultWeeklySetTarget * 1.4).round().clamp(minSets, 40)
              : 14);
      final targetSets =
          defaultWeeklySetTarget ?? ((minSets + maxSets) / 2).round();

      final status = MuscleVolumeEngine.classifyVolume(
        effectiveWeeklySets: effectiveWeekly,
        minSets: minSets,
        maxSets: maxSets,
      );

      if (status == VolumeStatus.zero) {
        zeroSetIds.add(id);
      } else if (status == VolumeStatus.low && minSets > 0) {
        earnedCoverage += (effectiveWeekly / minSets).clamp(0.1, 0.9);
      } else {
        earnedCoverage += 1.0;
      }

      subMuscleStats[id] = SubMuscleStats(
        subMuscleId: id,
        muscleGroupId: groupId,
        effectiveWeeklySets: _round1(effectiveWeekly),
        directSets: _round1(rawDirect),
        synergistSets: _round1(rawSynergist),
        recoveryPercent: 100.0,
        status: status,
        targetWeeklySets: targetSets,
      );
    }

    final groupStats = volumeEngine.computeMuscleGroupStats(
      subMuscleStats: subMuscleStats,
    );
    final coverageScore =
        ((earnedCoverage / AnatomyIds.allSubMuscles.length) * 100.0)
            .round()
            .clamp(0, 100);
    final alerts = imbalanceAnalyzer.analyze(subMuscleStats);

    return RoutineSimulationResult(
      subMuscleStats: subMuscleStats,
      muscleGroupStats: groupStats,
      coverageScore: coverageScore,
      zeroSetSubMuscleIds: zeroSetIds,
      imbalanceAlerts: alerts,
      totalWeeklySets: _round1(totalSets),
    );
  }

  /// Suggests minimal, high-value [RoutineExercise] additions that close
  /// zero-set blind spots without duplicating exercises already in
  /// [candidateExercises].
  ///
  /// Prioritizes classic blind spots ([classicBlindSpotPriority]) first, then
  /// any remaining uncovered sub-muscles in canonical order. For each gap,
  /// picks the highest-weight-factor primary exercise not already present,
  /// optionally constrained to [allowedEquipment].
  List<RoutineExercise> suggestGapFixes({
    required List<RoutineExercise> candidateExercises,
    List<WorkoutRoutine> siblingRoutines = const [],
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
    Set<EquipmentType>? allowedEquipment,
    double daysPerWeekMultiplier = 1.0,
    int? defaultWeeklySetTarget,
    int? maxAdditions,
  }) {
    if (allowedEquipment != null && allowedEquipment.isEmpty) {
      return const [];
    }

    final initial = simulate(
      candidateExercises: candidateExercises,
      siblingRoutines: siblingRoutines,
      exercises: exercises,
      subMuscles: subMuscles,
      countingMode: countingMode,
      daysPerWeekMultiplier: daysPerWeekMultiplier,
      defaultWeeklySetTarget: defaultWeeklySetTarget,
    );

    final remainingZero = initial.zeroSetSubMuscleIds.toSet();
    if (remainingZero.isEmpty) return const [];

    final orderedTargets = <String>[
      for (final id in classicBlindSpotPriority)
        if (remainingZero.contains(id)) id,
      for (final id in AnatomyIds.allSubMuscles)
        if (remainingZero.contains(id) &&
            !classicBlindSpotPriority.contains(id))
          id,
    ];

    final usedIds = {for (final item in candidateExercises) item.exerciseId};
    var nextOrderIndex = candidateExercises.isEmpty
        ? 0
        : candidateExercises.map((e) => e.orderIndex).reduce(math.max) + 1;

    final additions = <RoutineExercise>[];

    for (final targetSubId in orderedTargets) {
      if (maxAdditions != null && additions.length >= maxAdditions) break;
      if (!remainingZero.contains(targetSubId)) continue;

      final best = _pickBestPrimaryExercise(
        targetSubMuscleId: targetSubId,
        exercises: exercises,
        excludedIds: usedIds,
        remainingZeroIds: remainingZero,
        countingMode: countingMode,
        allowedEquipment: allowedEquipment,
      );
      if (best == null) continue;

      usedIds.add(best.id);
      additions.add(
        RoutineExercise(
          exerciseId: best.id,
          orderIndex: nextOrderIndex++,
          targetSets: 3,
          targetRepsMin: 10,
          targetRepsMax: 15,
          restSeconds: 60,
        ),
      );

      // Mark every sub-muscle stimulated by the added exercise as covered so
      // we do not stack redundant additions for overlapping heads.
      for (final mw in best.muscleWeights) {
        if (mw.weightFactor <= 0) continue;
        if (countingMode == VolumeCountingMode.directOnly &&
            mw.role != MuscleRole.primary) {
          continue;
        }
        remainingZero.remove(mw.subMuscleId);
      }
    }

    return additions;
  }

  Exercise? _pickBestPrimaryExercise({
    required String targetSubMuscleId,
    required List<Exercise> exercises,
    required Set<String> excludedIds,
    required Set<String> remainingZeroIds,
    required VolumeCountingMode countingMode,
    required Set<EquipmentType>? allowedEquipment,
  }) {
    Exercise? bestExercise;
    var bestPrimaryWeight = -1.0;
    var bestBonusCoverage = -1;

    for (final ex in exercises) {
      if (excludedIds.contains(ex.id)) continue;
      if (allowedEquipment != null && !allowedEquipment.contains(ex.equipment)) {
        continue;
      }

      double? targetWeight;
      for (final mw in ex.muscleWeights) {
        if (mw.subMuscleId == targetSubMuscleId &&
            mw.role == MuscleRole.primary &&
            mw.weightFactor > 0) {
          targetWeight = mw.weightFactor;
          break;
        }
      }
      if (targetWeight == null) continue;

      var bonusCoverage = 0;
      for (final mw in ex.muscleWeights) {
        if (mw.subMuscleId == targetSubMuscleId || mw.weightFactor <= 0) {
          continue;
        }
        if (countingMode == VolumeCountingMode.directOnly &&
            mw.role != MuscleRole.primary) {
          continue;
        }
        if (remainingZeroIds.contains(mw.subMuscleId)) {
          bonusCoverage++;
        }
      }

      final isBetter = targetWeight > bestPrimaryWeight ||
          (targetWeight == bestPrimaryWeight &&
              bonusCoverage > bestBonusCoverage) ||
          (targetWeight == bestPrimaryWeight &&
              bonusCoverage == bestBonusCoverage &&
              bestExercise != null &&
              ex.id.compareTo(bestExercise.id) < 0);

      if (isBetter) {
        bestExercise = ex;
        bestPrimaryWeight = targetWeight;
        bestBonusCoverage = bonusCoverage;
      }
    }

    return bestExercise;
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;
}
