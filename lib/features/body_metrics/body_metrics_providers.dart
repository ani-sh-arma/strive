import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/phase3_providers.dart';
import '../../core/domain/engines/body_composition_engine.dart';

/// Pure Dart body composition analytics engine provider.
final bodyCompositionEngineProvider = Provider<BodyCompositionEngine>(
  (ref) => const BodyCompositionEngine(),
);

/// Active chart range selector in days (`30`, `90`, or `365`).
final selectedWeightRangeDaysProvider = StateProvider<int>((ref) => 30);

/// Chronological 7-day EMA weight trend series derived from persisted weight logs.
final weightTrendPointsProvider = Provider<List<WeightTrendPoint>>((ref) {
  final engine = ref.watch(bodyCompositionEngineProvider);
  final logs = ref.watch(bodyWeightLogsProvider).valueOrNull ?? const [];
  return engine.computeWeightTrend(logs);
});

/// High-level body composition summary reusable across Body Metrics, Health Hub,
/// and Today screens.
final bodyCompositionSummaryProvider = Provider<BodyCompositionSummary>((ref) {
  final engine = ref.watch(bodyCompositionEngineProvider);
  final weightLogs = ref.watch(bodyWeightLogsProvider).valueOrNull ?? const [];
  final measurements =
      ref.watch(bodyMeasurementsProvider).valueOrNull ?? const [];
  return engine.computeSummary(
    weightLogs: weightLogs,
    measurements: measurements,
  );
});

/// Latest-vs-previous circumference deltas derived from persisted measurements.
final measurementDeltasProvider = Provider<List<MeasurementDelta>>((ref) {
  final engine = ref.watch(bodyCompositionEngineProvider);
  final measurements =
      ref.watch(bodyMeasurementsProvider).valueOrNull ?? const [];
  return engine.computeMeasurementDeltas(measurements);
});
