import '../entities/body_metrics_entities.dart';

/// Single chronological point on the body weight trend curve.
///
/// Both [rawWeightKg] and [smoothedWeightKg] are stored in canonical SI `kg`.
class WeightTrendPoint {
  const WeightTrendPoint({
    required this.date,
    required this.rawWeightKg,
    required this.smoothedWeightKg,
    this.bodyFatPercent,
  });

  final DateTime date;
  final double rawWeightKg;
  final double smoothedWeightKg;
  final double? bodyFatPercent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeightTrendPoint &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          rawWeightKg == other.rawWeightKg &&
          smoothedWeightKg == other.smoothedWeightKg &&
          bodyFatPercent == other.bodyFatPercent;

  @override
  int get hashCode =>
      Object.hash(date, rawWeightKg, smoothedWeightKg, bodyFatPercent);
}

/// Aggregated body composition metrics derived from weight logs and
/// circumference measurements.
///
/// All mass values use canonical SI kilograms (`kg`).
class BodyCompositionSummary {
  const BodyCompositionSummary({
    this.latestWeightKg,
    this.latestSmoothedWeightKg,
    this.weeklyRateKg,
    this.latestBodyFatPercent,
    this.estimatedLeanMassKg,
    this.estimatedFatMassKg,
    this.waistToChestRatio,
    this.shoulderToWaistRatio,
    required this.totalWeightLogs,
  });

  static const BodyCompositionSummary empty = BodyCompositionSummary(
    totalWeightLogs: 0,
  );

  final double? latestWeightKg;
  final double? latestSmoothedWeightKg;

  /// Weekly rate of change derived from the smoothed EMA series.
  /// Positive = gaining, negative = losing.
  final double? weeklyRateKg;
  final double? latestBodyFatPercent;
  final double? estimatedLeanMassKg;
  final double? estimatedFatMassKg;
  final double? waistToChestRatio;
  final double? shoulderToWaistRatio;
  final int totalWeightLogs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BodyCompositionSummary &&
          runtimeType == other.runtimeType &&
          latestWeightKg == other.latestWeightKg &&
          latestSmoothedWeightKg == other.latestSmoothedWeightKg &&
          weeklyRateKg == other.weeklyRateKg &&
          latestBodyFatPercent == other.latestBodyFatPercent &&
          estimatedLeanMassKg == other.estimatedLeanMassKg &&
          estimatedFatMassKg == other.estimatedFatMassKg &&
          waistToChestRatio == other.waistToChestRatio &&
          shoulderToWaistRatio == other.shoulderToWaistRatio &&
          totalWeightLogs == other.totalWeightLogs;

  @override
  int get hashCode => Object.hash(
        latestWeightKg,
        latestSmoothedWeightKg,
        weeklyRateKg,
        latestBodyFatPercent,
        estimatedLeanMassKg,
        estimatedFatMassKg,
        waistToChestRatio,
        shoulderToWaistRatio,
        totalWeightLogs,
      );
}

/// Change summary for a single body circumference site in canonical `cm`.
class MeasurementDelta {
  const MeasurementDelta({
    required this.label,
    required this.latestCm,
    this.previousCm,
    this.deltaCm,
  });

  final String label;
  final double latestCm;
  final double? previousCm;
  final double? deltaCm;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeasurementDelta &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          latestCm == other.latestCm &&
          previousCm == other.previousCm &&
          deltaCm == other.deltaCm;

  @override
  int get hashCode => Object.hash(label, latestCm, previousCm, deltaCm);
}

/// Pure Dart body composition analytics engine.
///
/// Uses a 7-day exponential moving average (`alpha = 2 / (7 + 1) = 0.25`) to
/// dampen daily water-weight fluctuations while staying responsive to true
/// tissue change.
class BodyCompositionEngine {
  const BodyCompositionEngine();

  static const double defaultEmaAlpha = 0.25;

  /// Computes a chronological list of [WeightTrendPoint]s smoothed with an EMA.
  List<WeightTrendPoint> computeWeightTrend(
    List<BodyWeightLog> logs, {
    double alpha = defaultEmaAlpha,
  }) {
    assert(alpha > 0 && alpha <= 1, 'EMA alpha must be in (0, 1].');
    if (logs.isEmpty) return const [];

    final sorted = List<BodyWeightLog>.of(logs)
      ..sort((a, b) {
        final byTime = a.loggedAt.compareTo(b.loggedAt);
        if (byTime != 0) return byTime;
        return a.id.compareTo(b.id);
      });

    final points = <WeightTrendPoint>[];
    double? ema;
    for (final log in sorted) {
      ema = ema == null
          ? log.weightKg
          : (alpha * log.weightKg) + ((1.0 - alpha) * ema);
      points.add(
        WeightTrendPoint(
          date: log.loggedAt,
          rawWeightKg: log.weightKg,
          smoothedWeightKg: ema,
          bodyFatPercent: log.bodyFatPercent,
        ),
      );
    }

    return List<WeightTrendPoint>.unmodifiable(points);
  }

  /// Computes a high-level [BodyCompositionSummary] from weight logs and
  /// circumference measurements.
  BodyCompositionSummary computeSummary({
    required List<BodyWeightLog> weightLogs,
    required List<BodyMeasurementLog> measurements,
    DateTime? now,
    double alpha = defaultEmaAlpha,
  }) {
    final trend = computeWeightTrend(weightLogs, alpha: alpha);

    final latestWeightKg = trend.isEmpty ? null : trend.last.rawWeightKg;
    final latestSmoothedWeightKg =
        trend.isEmpty ? null : trend.last.smoothedWeightKg;

    final weeklyRateKg = _computeWeeklyRateKg(trend, now: now);

    double? latestBodyFatPercent;
    for (var i = trend.length - 1; i >= 0; i--) {
      final bf = trend[i].bodyFatPercent;
      if (bf != null && bf > 0 && bf < 100) {
        latestBodyFatPercent = bf;
        break;
      }
    }

    double? estimatedFatMassKg;
    double? estimatedLeanMassKg;
    if (latestSmoothedWeightKg != null && latestBodyFatPercent != null) {
      estimatedFatMassKg =
          latestSmoothedWeightKg * (latestBodyFatPercent / 100.0);
      estimatedLeanMassKg = latestSmoothedWeightKg - estimatedFatMassKg;
    }

    final sortedMeasurements = _sortMeasurements(measurements);
    final latestWaist =
        _latestPositiveSite(sortedMeasurements, (m) => m.waistCm);
    final latestChest =
        _latestPositiveSite(sortedMeasurements, (m) => m.chestCm);
    final latestShoulders =
        _latestPositiveSite(sortedMeasurements, (m) => m.shouldersCm);

    final waistToChestRatio =
        (latestWaist != null && latestChest != null && latestChest > 0)
            ? latestWaist / latestChest
            : null;
    final shoulderToWaistRatio =
        (latestShoulders != null && latestWaist != null && latestWaist > 0)
            ? latestShoulders / latestWaist
            : null;

    return BodyCompositionSummary(
      latestWeightKg: latestWeightKg,
      latestSmoothedWeightKg: latestSmoothedWeightKg,
      weeklyRateKg: weeklyRateKg,
      latestBodyFatPercent: latestBodyFatPercent,
      estimatedLeanMassKg: estimatedLeanMassKg,
      estimatedFatMassKg: estimatedFatMassKg,
      waistToChestRatio: waistToChestRatio,
      shoulderToWaistRatio: shoulderToWaistRatio,
      totalWeightLogs: trend.length,
    );
  }

  /// Computes latest-vs-previous deltas for all recorded measurement sites.
  List<MeasurementDelta> computeMeasurementDeltas(
    List<BodyMeasurementLog> measurements,
  ) {
    if (measurements.isEmpty) return const [];

    final sorted = _sortMeasurements(measurements);
    final sites = <(String label, double? Function(BodyMeasurementLog) getter)>[
      ('Waist', (m) => m.waistCm),
      ('Chest', (m) => m.chestCm),
      ('Shoulders', (m) => m.shouldersCm),
      ('Left Arm', (m) => m.leftArmCm),
      ('Right Arm', (m) => m.rightArmCm),
      ('Left Thigh', (m) => m.leftThighCm),
      ('Right Thigh', (m) => m.rightThighCm),
      ('Hips', (m) => m.hipsCm),
      ('Neck', (m) => m.neckCm),
      ('Calves', (m) => m.calvesCm),
    ];

    final deltas = <MeasurementDelta>[];
    for (final (label, getter) in sites) {
      final values = <double>[];
      for (final log in sorted) {
        final value = getter(log);
        if (value != null && value > 0) {
          values.add(value);
        }
      }
      if (values.isEmpty) continue;

      final latest = values.last;
      final previous = values.length >= 2 ? values[values.length - 2] : null;
      deltas.add(
        MeasurementDelta(
          label: label,
          latestCm: latest,
          previousCm: previous,
          deltaCm: previous == null ? null : latest - previous,
        ),
      );
    }

    return List<MeasurementDelta>.unmodifiable(deltas);
  }

  /// Computes weekly EMA rate of change (`kg/wk`) over the last 7–14 days.
  static double? _computeWeeklyRateKg(
    List<WeightTrendPoint> trend, {
    DateTime? now,
  }) {
    if (trend.length < 2) return null;

    final end = trend.last;
    if (now != null && now.difference(end.date).inDays > 21) {
      return null;
    }

    const minPreferredHours = 7 * 24;
    const maxWindowHours = 14 * 24;

    // Prefer the earliest point within the 7–14 day lookback window.
    WeightTrendPoint? baseline;
    for (final point in trend) {
      if (identical(point, end)) break;
      final elapsedHours = end.date.difference(point.date).inMinutes / 60.0;
      if (elapsedHours >= minPreferredHours && elapsedHours <= maxWindowHours) {
        baseline = point;
        break;
      }
    }

    // Fall back to the earliest point inside the last 14 days if at least 24h apart.
    if (baseline == null) {
      for (final point in trend) {
        if (identical(point, end)) break;
        final elapsedHours = end.date.difference(point.date).inMinutes / 60.0;
        if (elapsedHours >= 24.0 && elapsedHours <= maxWindowHours) {
          baseline = point;
          break;
        }
      }
    }

    if (baseline == null) return null;

    final elapsedDays = end.date.difference(baseline.date).inMinutes / (60.0 * 24.0);
    if (elapsedDays < 1.0) return null;

    return ((end.smoothedWeightKg - baseline.smoothedWeightKg) / elapsedDays) *
        7.0;
  }

  static List<BodyMeasurementLog> _sortMeasurements(
    List<BodyMeasurementLog> measurements,
  ) {
    return List<BodyMeasurementLog>.of(measurements)
      ..sort((a, b) {
        final byTime = a.loggedAt.compareTo(b.loggedAt);
        if (byTime != 0) return byTime;
        return a.id.compareTo(b.id);
      });
  }

  static double? _latestPositiveSite(
    List<BodyMeasurementLog> sorted,
    double? Function(BodyMeasurementLog) getter,
  ) {
    for (var i = sorted.length - 1; i >= 0; i--) {
      final value = getter(sorted[i]);
      if (value != null && value > 0) return value;
    }
    return null;
  }
}
