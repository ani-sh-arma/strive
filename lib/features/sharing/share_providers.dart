import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../core/domain/engines/export_and_share_engine.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/share_export_entities.dart';
import '../body_map/body_map_providers.dart';
import '../body_metrics/body_metrics_providers.dart';
import '../cardio/cardio_providers.dart';
import '../nutrition/nutrition_providers.dart';

/// Pure Dart export and read-only coach sharing engine provider.
final exportAndShareEngineProvider = Provider<ExportAndShareEngine>(
  (ref) => const ExportAndShareEngine(),
);

/// Reactive read-only [CoachShareSummary] combining training, balance,
/// mastery, readiness, nutrition streak, and bodyweight signals.
final coachShareSummaryProvider = Provider<CoachShareSummary>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final rankProgress = ref.watch(rankProgressProvider);
  final coverageScore = ref.watch(coverageScoreProvider);
  final liveBalanceScore = ref.watch(liveBalanceScoreProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final subMuscleStats = ref.watch(subMuscleStatsProvider);
  final imbalanceAlerts = ref.watch(imbalanceAlertsProvider);
  final muscleGroupMastery = ref.watch(muscleGroupMasteryProvider);
  final dailyReadiness = ref.watch(dailyReadinessProvider);
  final proteinStreakDays = ref.watch(proteinStreakDaysProvider);
  final bodySummary = ref.watch(bodyCompositionSummaryProvider);

  return engine.buildCoachShareSummary(
    rankProgress: rankProgress,
    coverageScore: coverageScore,
    liveBalanceScore: liveBalanceScore,
    sessions: sessions,
    subMuscleStats: subMuscleStats,
    imbalanceAlerts: imbalanceAlerts,
    muscleGroupMastery: muscleGroupMastery,
    dailyReadinessScore: dailyReadiness.score,
    proteinStreakDays: proteinStreakDays,
    latestWeightKg: bodySummary.latestWeightKg,
  );
});

/// Encoded `strive://share/v1/...` code representing the current summary.
final coachShareCodeProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final summary = ref.watch(coachShareSummaryProvider);
  return engine.encodeShareCode(summary);
});

/// Unit-aware Markdown coach report formatted from [coachShareSummaryProvider].
final coachMarkdownReportProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final summary = ref.watch(coachShareSummaryProvider);
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  return engine.formatCoachMarkdownReport(
    summary: summary,
    preferences: prefs,
  );
});

/// RFC-4180 CSV export for logged workouts in the user's preferred weight unit.
final workoutsCsvProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  return engine.exportWorkoutsCsv(
    sessions: sessions,
    exercises: exercises,
    weightUnit: prefs.weightUnit,
  );
});

/// RFC-4180 CSV export for nutrition entries in the user's preferred energy unit.
final nutritionCsvProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final entries = ref.watch(allNutritionEntriesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  return engine.exportNutritionCsv(
    entries: entries,
    energyUnit: prefs.energyUnit,
  );
});

/// RFC-4180 CSV export for body weight logs in the user's preferred weight unit.
final bodyWeightCsvProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final logs = ref.watch(bodyWeightLogsProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  return engine.exportBodyWeightCsv(
    logs: logs,
    weightUnit: prefs.weightUnit,
  );
});

/// RFC-4180 CSV export for cardio sessions in preferred distance/energy units.
final cardioCsvProvider = Provider<String>((ref) {
  final engine = ref.watch(exportAndShareEngineProvider);
  final sessions = ref.watch(cardioSessionsProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  return engine.exportCardioCsv(
    sessions: sessions,
    distanceUnit: prefs.distanceUnit,
    energyUnit: prefs.energyUnit,
  );
});
