import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/anatomy_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/workout_entities.dart';
import 'muscle_volume_engine.dart';

/// Pure Dart engine that audits a set of weekly [WorkoutRoutine]s (or a single
/// routine) against all 11 muscle groups and 28 sub-muscles to surface 0-set
/// and low-set blind spots with recommended exercises.
class MuscleAuditEngine {
  const MuscleAuditEngine();

  /// Computes per-sub-muscle gap items for [routines].
  ///
  /// Returns uncovered (`zero`) items first, followed by `low` items sorted by
  /// largest deficit.
  List<AuditGapItem> auditRoutines({
    required List<WorkoutRoutine> routines,
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
    int? defaultWeeklyMinSets,
    int maxRecommendationsPerGap = 3,
  }) {
    final exerciseMap = {for (final e in exercises) e.id: e};
    final subMuscleMap = {for (final sm in subMuscles) sm.id: sm};

    final plannedSets = <String, double>{
      for (final id in AnatomyIds.allSubMuscles) id: 0.0,
    };

    for (final routine in routines) {
      for (final item in routine.exercises) {
        final exercise = exerciseMap[item.exerciseId];
        if (exercise == null) continue;
        for (final mw in exercise.muscleWeights) {
          if (!plannedSets.containsKey(mw.subMuscleId)) continue;
          if (countingMode == VolumeCountingMode.directOnly &&
              mw.role != MuscleRole.primary) {
            continue;
          }
          plannedSets[mw.subMuscleId] =
              (plannedSets[mw.subMuscleId] ?? 0.0) +
                  (item.targetSets * mw.weightFactor);
        }
      }
    }

    final gaps = <AuditGapItem>[];
    for (final id in AnatomyIds.allSubMuscles) {
      final meta = subMuscleMap[id];
      final groupId = meta?.muscleGroupId ?? AnatomyIds.subMuscleToGroup[id]!;
      final planned = _round1(plannedSets[id] ?? 0.0);
      final minSets = meta?.defaultWeeklyMinSets ?? defaultWeeklyMinSets ?? 6;
      final maxSets = meta?.defaultWeeklyMaxSets ?? (minSets * 2);

      final status = MuscleVolumeEngine.classifyVolume(
        effectiveWeeklySets: planned,
        minSets: minSets,
        maxSets: maxSets,
      );

      if (status == VolumeStatus.zero || status == VolumeStatus.low) {
        final recs = _recommendExercises(
          subMuscleId: id,
          exercises: exercises,
          limit: maxRecommendationsPerGap,
        );
        final displayName = AnatomyIds.subMuscleDisplayNames[id] ?? id;
        final rationale = status == VolumeStatus.zero
            ? '$displayName has 0 planned sets across your routine.'
            : '$displayName has ${_fmt(planned)} of $minSets target weekly sets.';

        gaps.add(
          AuditGapItem(
            subMuscleId: id,
            muscleGroupId: groupId,
            plannedWeeklySets: planned,
            targetMinSets: minSets,
            status: status,
            recommendedExerciseIds: recs,
            rationale: rationale,
          ),
        );
      }
    }

    gaps.sort((a, b) {
      if (a.status != b.status) {
        return a.status == VolumeStatus.zero ? -1 : 1;
      }
      return b.deficitSets.compareTo(a.deficitSets);
    });

    return gaps;
  }

  /// Calculates a `0–100` completeness score for routine coverage across all
  /// 28 sub-muscles.
  int computeCoverageScore({
    required List<WorkoutRoutine> routines,
    required List<Exercise> exercises,
    required List<SubMuscle> subMuscles,
    VolumeCountingMode countingMode = VolumeCountingMode.fractional,
  }) {
    final gaps = auditRoutines(
      routines: routines,
      exercises: exercises,
      subMuscles: subMuscles,
      countingMode: countingMode,
    );
    final gapById = {for (final g in gaps) g.subMuscleId: g};

    var earned = 0.0;
    final total = AnatomyIds.allSubMuscles.length.toDouble();
    for (final id in AnatomyIds.allSubMuscles) {
      final gap = gapById[id];
      if (gap == null) {
        earned += 1.0;
      } else if (gap.status == VolumeStatus.low && gap.targetMinSets > 0) {
        earned += (gap.plannedWeeklySets / gap.targetMinSets).clamp(0.1, 0.9);
      }
    }
    return ((earned / total) * 100.0).round().clamp(0, 100);
  }

  List<String> _recommendExercises({
    required String subMuscleId,
    required List<Exercise> exercises,
    required int limit,
  }) {
    final matches = <({String id, double score})>[];
    for (final ex in exercises) {
      for (final mw in ex.muscleWeights) {
        if (mw.subMuscleId != subMuscleId) continue;
        final score =
            mw.weightFactor + (mw.role == MuscleRole.primary ? 1.0 : 0.0);
        matches.add((id: ex.id, score: score));
        break;
      }
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(limit).map((m) => m.id).toList(growable: false);
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;

  static String _fmt(double v) {
    final r = _round1(v);
    return r % 1 == 0 ? r.toInt().toString() : r.toStringAsFixed(1);
  }
}
