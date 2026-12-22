import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../core/domain/engines/deload_detector_engine.dart';
import '../../core/domain/engines/strength_analytics_engine.dart';
import '../../core/domain/entities/strength_analytics_entities.dart';

/// Feature-scoped providers for Workstream 2D strength analytics & deload alerts.
///
/// Kept outside `lib/app/providers/app_providers.dart` to preserve clean
/// workstream modularity.
final strengthAnalyticsEngineProvider = Provider<StrengthAnalyticsEngine>(
  (ref) => const StrengthAnalyticsEngine(),
);

final deloadDetectorEngineProvider = Provider<DeloadDetectorEngine>(
  (ref) => DeloadDetectorEngine(
    analyticsEngine: ref.watch(strengthAnalyticsEngineProvider),
  ),
);

/// Selected window (4, 8, or 12 weeks) for the weekly volume trend chart.
final selectedVolumeWeeksProvider = StateProvider<int>((ref) => 8);

/// Chronological e1RM and top-set progression points for a single exercise ID.
final exerciseProgressProvider =
    Provider.family<List<ExerciseProgressPoint>, String>((ref, exerciseId) {
  final engine = ref.watch(strengthAnalyticsEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  return engine.computeExerciseProgress(
    exerciseId: exerciseId,
    sessions: sessions,
  );
});

/// Weekly sets and tonnage buckets across the last [weekCount] Monday-anchored
/// UTC weeks (`4`, `8`, or `12`).
final weeklyVolumeBucketsProvider =
    Provider.family<List<WeeklyVolumeBucket>, int>((ref, weekCount) {
  final engine = ref.watch(strengthAnalyticsEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  return engine.computeWeeklyVolumeBuckets(
    sessions: sessions,
    weekCount: weekCount,
  );
});

/// Sparse UTC-day key -> completed working sets map for the 12-week heatmap.
final consistencyHeatmapProvider = Provider<Map<DateTime, int>>((ref) {
  final engine = ref.watch(strengthAnalyticsEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  return engine.computeConsistencyHeatmap(
    sessions: sessions,
    weeks: StrengthAnalyticsEngine.defaultConsistencyWeeks,
  );
});

/// Prioritized deload and plateau alerts from recent training & recovery state.
final deloadAlertsProvider = Provider<List<DeloadAlert>>((ref) {
  final engine = ref.watch(deloadDetectorEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final subStats = ref.watch(subMuscleStatsProvider);
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  return engine.detectAlerts(
    sessions: sessions,
    subMuscleStats: subStats,
    exercises: exercises,
  );
});
