import 'dart:math' as math;

import '../anatomy_ids.dart';
import '../entities/anatomy_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';

/// Pure Dart exponential fatigue-decay model estimating `0–100%` muscle
/// freshness from recent completed sets weighted by RPE intensity.
class RecoveryEngine {
  const RecoveryEngine({
    this.defaultRecoveryHours = 48,
    this.lookbackDays = 10,
  });

  final int defaultRecoveryHours;
  final int lookbackDays;

  /// Returns a map of canonical sub-muscle ID → recovery freshness (`0.0–100.0`).
  Map<String, double> computeRecoveryBySubMuscle({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final cutoff = referenceNow.subtract(Duration(days: lookbackDays));
    final exerciseMap = {for (final e in exercises) e.id: e};
    final recoveryHoursById = <String, double>{
      for (final sm in subMuscles)
        sm.id: sm.recoveryHoursBase > 0
            ? sm.recoveryHoursBase.toDouble()
            : defaultRecoveryHours.toDouble(),
    };

    // Accumulated residual fatigue index per sub-muscle (0.0 = completely fresh).
    final fatigueBySubMuscle = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };

    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;

        final setTime = set.completedAt ?? session.endedAt ?? session.startedAt;
        if (setTime.isBefore(cutoff) || setTime.isAfter(referenceNow)) continue;

        final exercise = exerciseMap[set.exerciseId];
        if (exercise == null) continue;

        final hoursElapsed =
            referenceNow.difference(setTime).inMinutes / 60.0;
        final intensityFactor = _intensityMultiplier(set);

        for (final mw in exercise.muscleWeights) {
          if (!fatigueBySubMuscle.containsKey(mw.subMuscleId)) continue;
          if (countingMode == VolumeCountingMode.directOnly &&
              mw.role != MuscleRole.primary) {
            continue;
          }

          final baseHours =
              recoveryHoursById[mw.subMuscleId] ?? defaultRecoveryHours.toDouble();

          // Choose decay constant so ~95% of a single session's fatigue clears
          // at `baseHours`: exp(-3.0) ≈ 0.0498.
          final decayLambda = 3.0 / math.max(12.0, baseHours);
          final setFatigue =
              mw.weightFactor * intensityFactor * 0.22;
          final remainingFatigue =
              setFatigue * math.exp(-decayLambda * hoursElapsed);

          fatigueBySubMuscle[mw.subMuscleId] =
              (fatigueBySubMuscle[mw.subMuscleId] ?? 0.0) + remainingFatigue;
        }
      }
    }

    final result = <String, double>{};
    for (final id in AnatomyIds.allSubMuscles) {
      final fatigue = fatigueBySubMuscle[id] ?? 0.0;
      // Smooth saturation curve so extreme volume approaches 0% rather than negative.
      final freshness = (100.0 * math.exp(-fatigue)).clamp(0.0, 100.0);
      result[id] = (freshness * 10).roundToDouble() / 10;
    }
    return result;
  }

  /// Scales fatigue contribution by set effort (RPE and set type).
  static double _intensityMultiplier(LoggedSet set) {
    final rpe = set.rpe;
    double factor;
    if (rpe != null) {
      // RPE 6 ≈ 0.72x, RPE 8 ≈ 1.0x, RPE 10 ≈ 1.32x.
      factor = (0.72 + ((rpe.clamp(5.0, 10.0) - 6.0) * 0.15)).clamp(0.65, 1.4);
    } else {
      factor = 0.95;
    }
    if (set.setType == SetType.failure) {
      factor *= 1.18;
    } else if (set.setType == SetType.dropset) {
      factor *= 1.12;
    }
    return factor;
  }
}
