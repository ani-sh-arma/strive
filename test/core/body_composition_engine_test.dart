import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/engines/body_composition_engine.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';

void main() {
  const engine = BodyCompositionEngine();

  group('BodyCompositionEngine.computeWeightTrend', () {
    test('returns empty list when logs are empty', () {
      expect(engine.computeWeightTrend(const []), isEmpty);
    });

    test('sorts unsorted logs chronologically and dampens single-day water spike',
        () {
      final logs = [
        BodyWeightLog(
          id: 'd4',
          loggedAt: DateTime.utc(2026, 12, 4, 7),
          weightKg: 80.0,
        ),
        BodyWeightLog(
          id: 'd2',
          loggedAt: DateTime.utc(2026, 12, 2, 7),
          weightKg: 80.0,
        ),
        BodyWeightLog(
          id: 'd3',
          loggedAt: DateTime.utc(2026, 12, 3, 7),
          weightKg: 82.0, // +2.0 kg water-weight spike
        ),
        BodyWeightLog(
          id: 'd1',
          loggedAt: DateTime.utc(2026, 12, 1, 7),
          weightKg: 80.0,
        ),
      ];

      final trend = engine.computeWeightTrend(logs, alpha: 0.25);

      expect(trend.length, 4);
      // Chronological order
      expect(trend[0].date, DateTime.utc(2026, 12, 1, 7));
      expect(trend[1].date, DateTime.utc(2026, 12, 2, 7));
      expect(trend[2].date, DateTime.utc(2026, 12, 3, 7));
      expect(trend[3].date, DateTime.utc(2026, 12, 4, 7));

      // Day 1: 80.0
      expect(trend[0].smoothedWeightKg, closeTo(80.0, 0.0001));
      // Day 2: 0.25*80 + 0.75*80 = 80.0
      expect(trend[1].smoothedWeightKg, closeTo(80.0, 0.0001));
      // Day 3: 0.25*82 + 0.75*80 = 80.5 (only +0.5 kg vs +2.0 kg spike)
      expect(trend[2].rawWeightKg, closeTo(82.0, 0.0001));
      expect(trend[2].smoothedWeightKg, closeTo(80.5, 0.0001));
      // Day 4: 0.25*80 + 0.75*80.5 = 80.375
      expect(trend[3].smoothedWeightKg, closeTo(80.375, 0.0001));
    });
  });

  group('BodyCompositionEngine.computeSummary', () {
    test('returns empty summary when no data is recorded', () {
      final summary = engine.computeSummary(
        weightLogs: const [],
        measurements: const [],
        now: DateTime.utc(2026, 12, 23),
      );

      expect(summary, BodyCompositionSummary.empty);
      expect(summary.totalWeightLogs, 0);
      expect(summary.latestWeightKg, isNull);
      expect(summary.weeklyRateKg, isNull);
      expect(summary.shoulderToWaistRatio, isNull);
      expect(summary.waistToChestRatio, isNull);
    });

    test('computes negative weekly rate accurately during a cut', () {
      final start = DateTime.utc(2026, 12, 1, 7);
      final logs = [
        for (var i = 0; i <= 14; i++)
          BodyWeightLog(
            id: 'w$i',
            loggedAt: start.add(Duration(days: i)),
            weightKg: 82.0 - (i * 0.05), // -0.35 kg/wk true slope
            bodyFatPercent: i == 10 ? 15.0 : null,
          ),
      ];

      final summary = engine.computeSummary(
        weightLogs: logs,
        measurements: const [],
        now: start.add(const Duration(days: 14)),
      );

      expect(summary.totalWeightLogs, 15);
      expect(summary.latestWeightKg, closeTo(81.3, 0.0001));
      expect(summary.weeklyRateKg, isNotNull);
      expect(summary.weeklyRateKg!, lessThan(0));
      expect(summary.weeklyRateKg!, closeTo(-0.275, 0.05));
      expect(summary.latestBodyFatPercent, 15.0);
      expect(
        summary.estimatedFatMassKg,
        closeTo(summary.latestSmoothedWeightKg! * 0.15, 0.0001),
      );
      expect(
        summary.estimatedLeanMassKg,
        closeTo(summary.latestSmoothedWeightKg! * 0.85, 0.0001),
      );
    });

    test('computes positive weekly rate accurately during a lean bulk', () {
      final start = DateTime.utc(2026, 12, 1, 7);
      final logs = [
        for (var i = 0; i <= 14; i++)
          BodyWeightLog(
            id: 'b$i',
            loggedAt: start.add(Duration(days: i)),
            weightKg: 75.0 + (i * 0.04),
          ),
      ];

      final summary = engine.computeSummary(
        weightLogs: logs,
        measurements: const [],
        now: start.add(const Duration(days: 14)),
      );

      expect(summary.weeklyRateKg, isNotNull);
      expect(summary.weeklyRateKg!, greaterThan(0));
    });

    test('computes flat weekly rate as zero for steady weight', () {
      final start = DateTime.utc(2026, 12, 1, 7);
      final logs = [
        for (var i = 0; i <= 10; i++)
          BodyWeightLog(
            id: 'f$i',
            loggedAt: start.add(Duration(days: i)),
            weightKg: 78.5,
          ),
      ];

      final summary = engine.computeSummary(
        weightLogs: logs,
        measurements: const [],
        now: start.add(const Duration(days: 10)),
      );

      expect(summary.weeklyRateKg, closeTo(0.0, 0.0001));
    });

    test('computes shoulder-to-waist and waist-to-chest aesthetic ratios', () {
      final measurements = [
        BodyMeasurementLog(
          id: 'm1',
          loggedAt: DateTime.utc(2026, 12, 10),
          waistCm: 84.0,
          chestCm: 100.0,
          shouldersCm: 120.0,
        ),
        BodyMeasurementLog(
          id: 'm2',
          loggedAt: DateTime.utc(2026, 12, 20),
          waistCm: 80.0,
          chestCm: 104.0,
          shouldersCm: 124.0,
        ),
      ];

      final summary = engine.computeSummary(
        weightLogs: const [],
        measurements: measurements,
        now: DateTime.utc(2026, 12, 20),
      );

      expect(summary.shoulderToWaistRatio, closeTo(124.0 / 80.0, 0.0001));
      expect(summary.waistToChestRatio, closeTo(80.0 / 104.0, 0.0001));
    });

    test('returns null weekly rate when latest weigh-in is stale (>21d old)', () {
      final logs = [
        BodyWeightLog(
          id: 'old1',
          loggedAt: DateTime.utc(2026, 1, 1),
          weightKg: 80.0,
        ),
        BodyWeightLog(
          id: 'old2',
          loggedAt: DateTime.utc(2026, 1, 10),
          weightKg: 79.0,
        ),
      ];

      final summary = engine.computeSummary(
        weightLogs: logs,
        measurements: const [],
        now: DateTime.utc(2026, 12, 23),
      );

      expect(summary.weeklyRateKg, isNull);
    });
  });

  group('BodyCompositionEngine.computeMeasurementDeltas', () {
    test('returns deltas across all 10 sites in canonical order', () {
      final measurements = [
        BodyMeasurementLog(
          id: 'm1',
          loggedAt: DateTime.utc(2026, 12, 1),
          waistCm: 82.0,
          chestCm: 102.0,
          shouldersCm: 122.0,
          leftArmCm: 37.5,
          rightArmCm: 37.8,
          leftThighCm: 57.0,
          rightThighCm: 57.2,
          hipsCm: 97.5,
          neckCm: 38.5,
          calvesCm: 38.0,
        ),
        BodyMeasurementLog(
          id: 'm2',
          loggedAt: DateTime.utc(2026, 12, 22),
          waistCm: 80.0,
          chestCm: 103.5,
          shouldersCm: 123.0,
          leftArmCm: 38.0,
          rightArmCm: 38.3,
          leftThighCm: 57.5,
          rightThighCm: 57.7,
          hipsCm: 96.0,
          neckCm: 38.5,
          calvesCm: 38.4,
        ),
      ];

      final deltas = engine.computeMeasurementDeltas(measurements);

      expect(
        deltas.map((d) => d.label).toList(),
        [
          'Waist',
          'Chest',
          'Shoulders',
          'Left Arm',
          'Right Arm',
          'Left Thigh',
          'Right Thigh',
          'Hips',
          'Neck',
          'Calves',
        ],
      );

      expect(deltas[0].latestCm, 80.0);
      expect(deltas[0].previousCm, 82.0);
      expect(deltas[0].deltaCm, closeTo(-2.0, 0.0001));

      expect(deltas[1].deltaCm, closeTo(1.5, 0.0001));
      expect(deltas[8].deltaCm, closeTo(0.0, 0.0001));
    });

    test('sets previousCm and deltaCm to null when only one log exists', () {
      final deltas = engine.computeMeasurementDeltas([
        BodyMeasurementLog(
          id: 'solo',
          loggedAt: DateTime.utc(2026, 12, 22),
          waistCm: 81.0,
          calvesCm: 39.0,
        ),
      ]);

      expect(deltas.length, 2);
      expect(deltas[0].label, 'Waist');
      expect(deltas[0].previousCm, isNull);
      expect(deltas[0].deltaCm, isNull);
      expect(deltas[1].label, 'Calves');
    });
  });
}
