import 'dart:math' as math;

import '../entities/anatomy_entities.dart';
import '../entities/overload_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';
import 'unit_converter.dart';

/// Pure Dart progressive overload coach, PR detector, and barbell plate
/// calculator engine.
class OverloadCoachEngine {
  const OverloadCoachEngine();

  static const double defaultKgBarWeight = 20.0;
  static const double defaultLbBarWeight = 45.0;

  static const List<double> standardKgPlates = [
    25.0,
    20.0,
    15.0,
    10.0,
    5.0,
    2.5,
    1.25,
  ];

  static const List<double> standardLbPlates = [
    45.0,
    35.0,
    25.0,
    10.0,
    5.0,
    2.5,
  ];

  static const double _eps = 1e-6;

  /// Epley estimated 1RM formula:
  /// - returns `0.0` if `weightKg <= 0 || reps <= 0`
  /// - returns `weightKg` for single-rep sets (`reps == 1`)
  /// - otherwise `weightKg * (1 + reps / 30.0)`
  double computeE1rm(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + (reps / 30.0));
  }

  /// Generates a double-progression recommendation for the next session from
  /// the most recent completed session's sets for [exercise].
  OverloadRecommendation recommendNextSession({
    required Exercise exercise,
    required List<LoggedSet> previousSets,
    int targetRepsMin = 8,
    int targetRepsMax = 12,
    WeightUnit displayUnit = WeightUnit.kg,
    DateTime? now,
  }) {
    final safeMin = targetRepsMin.clamp(1, 50);
    final safeMax = math.max(safeMin, targetRepsMax.clamp(1, 60));

    final workingSets = previousSets
        .where((s) => s.countsTowardVolume && s.weightKg > 0 && s.reps > 0)
        .toList(growable: false);

    if (workingSets.isEmpty) {
      return OverloadRecommendation(
        exerciseId: exercise.id,
        action: OverloadAction.startFresh,
        suggestedWeightKg: 0.0,
        suggestedRepsMin: safeMin,
        suggestedRepsMax: safeMax,
        incrementKg: recommendedIncrementKg(exercise),
        rationale:
            'No prior working sets logged. Pick a clean starting load around RPE 7–8.',
      );
    }

    final baseWeightKg =
        workingSets.map((s) => s.weightKg).reduce(math.max);
    final incrementKg = recommendedIncrementKg(exercise);

    LoggedSet bestSet = workingSets.first;
    var bestE1rm = computeE1rm(bestSet.weightKg, bestSet.reps);
    for (final s in workingSets.skip(1)) {
      final e1rm = computeE1rm(s.weightKg, s.reps);
      if (e1rm > bestE1rm) {
        bestE1rm = e1rm;
        bestSet = s;
      }
    }
    final bestSetLabel =
        '${UnitConverter.formatWeight(bestSet.weightKg, displayUnit)} × ${bestSet.reps}';

    final allHitTop = workingSets.every((s) => s.reps >= safeMax);
    final anyBelowMin = workingSets.any((s) => s.reps < safeMin);

    final rpeValues = workingSets
        .where((s) => s.rpe != null)
        .map((s) => s.rpe!)
        .toList(growable: false);
    final maxRpe = rpeValues.isEmpty ? null : rpeValues.reduce(math.max);
    final avgRpe = rpeValues.isEmpty
        ? null
        : rpeValues.reduce((a, b) => a + b) / rpeValues.length;

    final highFatigue = maxRpe != null && maxRpe >= 9.5;
    final easyEnoughToIncrease =
        maxRpe == null || (avgRpe! <= 8.0 + _eps && maxRpe <= 8.0 + _eps);

    if (anyBelowMin || highFatigue) {
      final note = highFatigue
          ? 'High fatigue (RPE ${_formatRpe(maxRpe)}). Hold load and rebuild crisp reps.'
          : 'Reps dipped below $safeMin. Hold load and consolidate form.';
      return OverloadRecommendation(
        exerciseId: exercise.id,
        action: OverloadAction.holdConsolidate,
        suggestedWeightKg: baseWeightKg,
        suggestedRepsMin: safeMin,
        suggestedRepsMax: safeMax,
        incrementKg: 0.0,
        rationale: note,
        referenceE1rmKg: bestE1rm,
        previousBestSetLabel: bestSetLabel,
      );
    }

    if (allHitTop && easyEnoughToIncrease) {
      final nextWeightKg = _snapWeightKg(
        baseWeightKg + incrementKg,
        displayUnit,
      );
      return OverloadRecommendation(
        exerciseId: exercise.id,
        action: OverloadAction.increaseLoad,
        suggestedWeightKg: nextWeightKg,
        suggestedRepsMin: safeMin,
        suggestedRepsMax: safeMin,
        incrementKg: incrementKg,
        rationale: maxRpe == null
            ? 'All sets hit $safeMax reps. Increase load and reset to $safeMin reps.'
            : 'All sets hit $safeMax reps at ≤ RPE 8. Increase load and reset to $safeMin reps.',
        referenceE1rmKg: bestE1rm,
        previousBestSetLabel: bestSetLabel,
      );
    }

    if (allHitTop && maxRpe != null && maxRpe > 8.0 + _eps) {
      return OverloadRecommendation(
        exerciseId: exercise.id,
        action: OverloadAction.holdConsolidate,
        suggestedWeightKg: baseWeightKg,
        suggestedRepsMin: safeMax,
        suggestedRepsMax: safeMax,
        incrementKg: 0.0,
        rationale:
            'Hit $safeMax reps at RPE ${_formatRpe(maxRpe)}. Hold load until sets feel ≤ RPE 8.',
        referenceE1rmKg: bestE1rm,
        previousBestSetLabel: bestSetLabel,
      );
    }

    final lowestReps = workingSets.map((s) => s.reps).reduce(math.min);
    final nextRepTarget = math.min(safeMax, lowestReps + 1);
    return OverloadRecommendation(
      exerciseId: exercise.id,
      action: OverloadAction.addReps,
      suggestedWeightKg: baseWeightKg,
      suggestedRepsMin: nextRepTarget,
      suggestedRepsMax: safeMax,
      incrementKg: 0.0,
      rationale: 'Same load. Aim for +1 rep (target $nextRepTarget–$safeMax).',
      referenceE1rmKg: bestE1rm,
      previousBestSetLabel: bestSetLabel,
    );
  }

  /// Determines the progressive load increment in canonical kilograms based on
  /// movement pattern and equipment.
  double recommendedIncrementKg(Exercise exercise) {
    final isLowerCompound = exercise.movementPattern == MovementPattern.squat ||
        exercise.movementPattern == MovementPattern.hinge ||
        exercise.movementPattern == MovementPattern.lunge;
    final isBarbellLike = exercise.equipment == EquipmentType.barbell ||
        exercise.equipment == EquipmentType.smithMachine;
    final isUpperCompound =
        exercise.movementPattern == MovementPattern.horizontalPush ||
            exercise.movementPattern == MovementPattern.verticalPush ||
            exercise.movementPattern == MovementPattern.horizontalPull ||
            exercise.movementPattern == MovementPattern.verticalPull;

    if (isLowerCompound && isBarbellLike) return 5.0;
    if (isBarbellLike && isUpperCompound) return 2.5;
    if (exercise.equipment == EquipmentType.machine ||
        exercise.equipment == EquipmentType.cable) {
      return 2.5;
    }
    return 2.0;
  }

  /// Detects all PR types broken by [candidate] compared against prior
  /// completed non-warmup sets for the same exercise.
  List<PersonalRecord> detectPersonalRecords({
    required LoggedSet candidate,
    required List<LoggedSet> historicalSets,
    DateTime? now,
  }) {
    if (!candidate.isCompleted ||
        candidate.setType == SetType.warmup ||
        candidate.weightKg <= 0 ||
        candidate.reps <= 0) {
      return const [];
    }

    final prior = historicalSets.where((s) {
      return s.id != candidate.id &&
          s.exerciseId == candidate.exerciseId &&
          s.isCompleted &&
          s.setType != SetType.warmup &&
          s.weightKg > 0 &&
          s.reps > 0;
    }).toList(growable: false);

    if (prior.isEmpty) return const [];

    var maxWeight = 0.0;
    var maxVolume = 0.0;
    var maxE1rm = 0.0;
    var hasSameOrHeavier = false;
    var maxRepsAtSameOrHeavier = 0;

    for (final s in prior) {
      if (s.weightKg > maxWeight) maxWeight = s.weightKg;
      if (s.volumeLoadKg > maxVolume) maxVolume = s.volumeLoadKg;
      final e1rm = computeE1rm(s.weightKg, s.reps);
      if (e1rm > maxE1rm) maxE1rm = e1rm;

      if (s.weightKg >= candidate.weightKg - _eps) {
        hasSameOrHeavier = true;
        if (s.reps > maxRepsAtSameOrHeavier) {
          maxRepsAtSameOrHeavier = s.reps;
        }
      }
    }

    final records = <PersonalRecord>[];
    final candidateE1rm = computeE1rm(candidate.weightKg, candidate.reps);

    if (candidate.weightKg > maxWeight + _eps) {
      records.add(PersonalRecord(
        exerciseId: candidate.exerciseId,
        setId: candidate.id,
        type: PrType.weight,
        value: candidate.weightKg,
        previousBest: maxWeight,
        weightKg: candidate.weightKg,
        reps: candidate.reps,
      ));
    }

    if (hasSameOrHeavier && candidate.reps > maxRepsAtSameOrHeavier) {
      records.add(PersonalRecord(
        exerciseId: candidate.exerciseId,
        setId: candidate.id,
        type: PrType.reps,
        value: candidate.reps.toDouble(),
        previousBest: maxRepsAtSameOrHeavier.toDouble(),
        weightKg: candidate.weightKg,
        reps: candidate.reps,
      ));
    }

    if (candidate.volumeLoadKg > maxVolume + _eps) {
      records.add(PersonalRecord(
        exerciseId: candidate.exerciseId,
        setId: candidate.id,
        type: PrType.volume,
        value: candidate.volumeLoadKg,
        previousBest: maxVolume,
        weightKg: candidate.weightKg,
        reps: candidate.reps,
      ));
    }

    if (candidateE1rm > maxE1rm + _eps) {
      records.add(PersonalRecord(
        exerciseId: candidate.exerciseId,
        setId: candidate.id,
        type: PrType.e1rm,
        value: candidateE1rm,
        previousBest: maxE1rm,
        weightKg: candidate.weightKg,
        reps: candidate.reps,
      ));
    }

    return records;
  }

  /// Computes a greedy per-side barbell plate stack in [unit].
  PlateBreakdown computePlateBreakdown({
    required double targetWeight,
    required WeightUnit unit,
    double? barWeight,
    List<double>? availablePlates,
  }) {
    final effectiveBar = barWeight ??
        (unit == WeightUnit.lb ? defaultLbBarWeight : defaultKgBarWeight);
    final sortedPlates = [
      ...(availablePlates ??
          (unit == WeightUnit.lb ? standardLbPlates : standardKgPlates)),
    ]..sort((a, b) => b.compareTo(a));

    if (targetWeight <= 0) {
      return PlateBreakdown(
        unit: unit,
        targetWeight: targetWeight,
        barWeight: effectiveBar,
        platesPerSide: const [],
        achievableTotal: 0.0,
        remainder: 0.0,
      );
    }

    if (targetWeight < effectiveBar - _eps) {
      return PlateBreakdown(
        unit: unit,
        targetWeight: targetWeight,
        barWeight: effectiveBar,
        platesPerSide: const [],
        achievableTotal: effectiveBar,
        remainder: _round3(targetWeight - effectiveBar),
      );
    }

    var remainingPerSide = (targetWeight - effectiveBar) / 2.0;
    var loadedPerSide = 0.0;
    final stack = <PlateCount>[];

    for (final plate in sortedPlates) {
      if (plate <= 0) continue;
      final count = ((remainingPerSide + _eps) / plate).floor();
      if (count > 0) {
        stack.add(PlateCount(plateWeight: plate, countPerSide: count));
        loadedPerSide += plate * count;
        remainingPerSide -= plate * count;
      }
    }

    final achievable = _round3(effectiveBar + (loadedPerSide * 2.0));
    final diff = targetWeight - achievable;
    final remainder = diff.abs() < 0.001 ? 0.0 : _round3(diff);

    return PlateBreakdown(
      unit: unit,
      targetWeight: targetWeight,
      barWeight: effectiveBar,
      platesPerSide: List<PlateCount>.unmodifiable(stack),
      achievableTotal: achievable,
      remainder: remainder,
    );
  }

  /// Assigns readable superset labels (`A1`, `A2`, `B1`, `B2`, ...) to
  /// exercises sharing a non-null `supersetGroupId`.
  Map<String, String> computeSupersetLabels({
    required List<String> exerciseOrder,
    required Map<String, String?> supersetGroupByExercise,
  }) {
    final groupMembers = <String, List<String>>{};
    for (final exId in exerciseOrder) {
      final groupId = supersetGroupByExercise[exId];
      if (groupId == null || groupId.isEmpty) continue;
      groupMembers.putIfAbsent(groupId, () => []).add(exId);
    }

    final labels = <String, String>{};
    var letterIndex = 0;
    for (final entry in groupMembers.entries) {
      if (entry.value.length < 2) continue;
      final prefix = String.fromCharCode('A'.codeUnitAt(0) + (letterIndex % 26));
      letterIndex++;
      for (var i = 0; i < entry.value.length; i++) {
        labels[entry.value[i]] = '$prefix${i + 1}';
      }
    }
    return labels;
  }

  double _snapWeightKg(double weightKg, WeightUnit displayUnit) {
    if (displayUnit == WeightUnit.lb) {
      final lb = UnitConverter.kgToLb(weightKg);
      final snappedLb = (lb / 5.0).round() * 5.0;
      return _round3(UnitConverter.lbToKg(snappedLb));
    }
    // Snap cleanly to 0.5 kg increments to stay loadable on standard plates.
    return _round3((weightKg * 2.0).round() / 2.0);
  }

  String _formatRpe(double rpe) =>
      rpe % 1 == 0 ? rpe.toInt().toString() : rpe.toStringAsFixed(1);

  double _round3(double value) => (value * 1000.0).round() / 1000.0;
}
