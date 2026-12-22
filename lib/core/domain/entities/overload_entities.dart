import 'package:collection/collection.dart';

import 'preferences_entities.dart';

/// Action recommended by the progressive overload coach for the next session.
enum OverloadAction {
  increaseLoad,
  addReps,
  holdConsolidate,
  startFresh,
}

/// Dimension on which a newly completed set beats prior history.
enum PrType {
  weight,
  reps,
  volume,
  e1rm;

  String get displayLabel => switch (this) {
        PrType.weight => 'Weight PR',
        PrType.reps => 'Rep PR',
        PrType.volume => 'Volume PR',
        PrType.e1rm => 'e1RM PR',
      };
}

/// Next-session progressive overload target for an exercise.
///
/// **Canonical storage rule:** [suggestedWeightKg], [incrementKg], and
/// [referenceE1rmKg] are always stored in SI kilograms. Convert for display at
/// the UI boundary via `UnitConverter`.
class OverloadRecommendation {
  const OverloadRecommendation({
    required this.exerciseId,
    required this.action,
    required this.suggestedWeightKg,
    required this.suggestedRepsMin,
    required this.suggestedRepsMax,
    required this.incrementKg,
    required this.rationale,
    this.referenceE1rmKg = 0.0,
    this.previousBestSetLabel,
  });

  final String exerciseId;
  final OverloadAction action;
  final double suggestedWeightKg;
  final int suggestedRepsMin;
  final int suggestedRepsMax;
  final double incrementKg;
  final String rationale;
  final double referenceE1rmKg;
  final String? previousBestSetLabel;

  OverloadRecommendation copyWith({
    String? exerciseId,
    OverloadAction? action,
    double? suggestedWeightKg,
    int? suggestedRepsMin,
    int? suggestedRepsMax,
    double? incrementKg,
    String? rationale,
    double? referenceE1rmKg,
    String? previousBestSetLabel,
    bool clearPreviousBestSetLabel = false,
  }) {
    return OverloadRecommendation(
      exerciseId: exerciseId ?? this.exerciseId,
      action: action ?? this.action,
      suggestedWeightKg: suggestedWeightKg ?? this.suggestedWeightKg,
      suggestedRepsMin: suggestedRepsMin ?? this.suggestedRepsMin,
      suggestedRepsMax: suggestedRepsMax ?? this.suggestedRepsMax,
      incrementKg: incrementKg ?? this.incrementKg,
      rationale: rationale ?? this.rationale,
      referenceE1rmKg: referenceE1rmKg ?? this.referenceE1rmKg,
      previousBestSetLabel: clearPreviousBestSetLabel
          ? null
          : (previousBestSetLabel ?? this.previousBestSetLabel),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OverloadRecommendation &&
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          action == other.action &&
          suggestedWeightKg == other.suggestedWeightKg &&
          suggestedRepsMin == other.suggestedRepsMin &&
          suggestedRepsMax == other.suggestedRepsMax &&
          incrementKg == other.incrementKg &&
          rationale == other.rationale &&
          referenceE1rmKg == other.referenceE1rmKg &&
          previousBestSetLabel == other.previousBestSetLabel;

  @override
  int get hashCode => Object.hash(
        exerciseId,
        action,
        suggestedWeightKg,
        suggestedRepsMin,
        suggestedRepsMax,
        incrementKg,
        rationale,
        referenceE1rmKg,
        previousBestSetLabel,
      );
}

/// A personal record broken by a newly completed working set.
class PersonalRecord {
  const PersonalRecord({
    required this.exerciseId,
    required this.setId,
    required this.type,
    required this.value,
    required this.weightKg,
    required this.reps,
    this.previousBest,
  });

  final String exerciseId;
  final String setId;
  final PrType type;
  final double value;
  final double? previousBest;
  final double weightKg;
  final int reps;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalRecord &&
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          setId == other.setId &&
          type == other.type &&
          value == other.value &&
          previousBest == other.previousBest &&
          weightKg == other.weightKg &&
          reps == other.reps;

  @override
  int get hashCode => Object.hash(
        exerciseId,
        setId,
        type,
        value,
        previousBest,
        weightKg,
        reps,
      );
}

/// Count of a single plate denomination to load on one side of a barbell.
class PlateCount {
  const PlateCount({
    required this.plateWeight,
    required this.countPerSide,
  });

  final double plateWeight;
  final int countPerSide;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlateCount &&
          runtimeType == other.runtimeType &&
          plateWeight == other.plateWeight &&
          countPerSide == other.countPerSide;

  @override
  int get hashCode => Object.hash(plateWeight, countPerSide);
}

/// Result of computing the greedy per-side plate stack for a barbell load.
class PlateBreakdown {
  const PlateBreakdown({
    required this.unit,
    required this.targetWeight,
    required this.barWeight,
    required this.platesPerSide,
    required this.achievableTotal,
    required this.remainder,
  });

  final WeightUnit unit;
  final double targetWeight;
  final double barWeight;
  final List<PlateCount> platesPerSide;
  final double achievableTotal;

  /// `targetWeight - achievableTotal`. Zero when exactly loadable.
  final double remainder;

  bool get isExact => remainder.abs() < 0.001;

  bool get isBelowBar => targetWeight > 0 && targetWeight < barWeight - 0.001;

  double get perSideWeight =>
      achievableTotal > barWeight ? (achievableTotal - barWeight) / 2.0 : 0.0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlateBreakdown &&
          runtimeType == other.runtimeType &&
          unit == other.unit &&
          targetWeight == other.targetWeight &&
          barWeight == other.barWeight &&
          const ListEquality<PlateCount>()
              .equals(platesPerSide, other.platesPerSide) &&
          achievableTotal == other.achievableTotal &&
          remainder == other.remainder;

  @override
  int get hashCode => Object.hash(
        unit,
        targetWeight,
        barWeight,
        const ListEquality<PlateCount>().hash(platesPerSide),
        achievableTotal,
        remainder,
      );
}
