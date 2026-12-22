import '../entities/preferences_entities.dart';

/// Pure Dart unit conversion and formatting helpers.
///
/// All persistence uses canonical SI metric units (`kg`, `km`, `cm`, `kcal`).
/// Convert and format strictly at the UI boundary using the active
/// [UserPreferences].
abstract final class UnitConverter {
  static const double _kgToLb = 2.20462262185;
  static const double _kmToMi = 0.62137119224;
  static const double _cmToIn = 0.3937007874;
  static const double _kcalToKj = 4.184;

  // ---------------------------------------------------------------------------
  // Weight (canonical: kg)
  // ---------------------------------------------------------------------------
  static double kgToLb(double kg) => kg * _kgToLb;

  static double lbToKg(double lb) => lb / _kgToLb;

  static double fromCanonicalKg(double kg, WeightUnit unit) =>
      unit == WeightUnit.lb ? kgToLb(kg) : kg;

  static double toCanonicalKg(double value, WeightUnit unit) =>
      unit == WeightUnit.lb ? lbToKg(value) : value;

  static String formatWeight(
    double kg,
    WeightUnit unit, {
    int? decimals,
    bool includeUnit = true,
  }) {
    final value = fromCanonicalKg(kg, unit);
    final digits = decimals ?? _smartDecimals(value);
    final formatted = _trimFixed(value, digits);
    return includeUnit ? '$formatted ${unit.symbol}' : formatted;
  }

  /// Formats cumulative tonnage/volume (e.g. `12,450 kg` or `27.4k lb`).
  static String formatVolume(
    double volumeKg,
    WeightUnit unit, {
    bool compact = false,
  }) {
    final value = fromCanonicalKg(volumeKg, unit);
    if (compact && value >= 1000) {
      return '${_trimFixed(value / 1000.0, 1)}k ${unit.symbol}';
    }
    return '${_formatWithCommas(value.round())} ${unit.symbol}';
  }

  // ---------------------------------------------------------------------------
  // Distance (canonical: km)
  // ---------------------------------------------------------------------------
  static double kmToMi(double km) => km * _kmToMi;

  static double miToKm(double mi) => mi / _kmToMi;

  static double fromCanonicalKm(double km, DistanceUnit unit) =>
      unit == DistanceUnit.mi ? kmToMi(km) : km;

  static double toCanonicalKm(double value, DistanceUnit unit) =>
      unit == DistanceUnit.mi ? miToKm(value) : value;

  static String formatDistance(
    double km,
    DistanceUnit unit, {
    int decimals = 2,
    bool includeUnit = true,
  }) {
    final value = fromCanonicalKm(km, unit);
    final formatted = _trimFixed(value, decimals);
    return includeUnit ? '$formatted ${unit.symbol}' : formatted;
  }

  // ---------------------------------------------------------------------------
  // Body Length / Circumference (canonical: cm)
  // ---------------------------------------------------------------------------
  static double cmToIn(double cm) => cm * _cmToIn;

  static double inToCm(double inches) => inches / _cmToIn;

  static double fromCanonicalCm(double cm, BodyLengthUnit unit) =>
      unit == BodyLengthUnit.inch ? cmToIn(cm) : cm;

  static double toCanonicalCm(double value, BodyLengthUnit unit) =>
      unit == BodyLengthUnit.inch ? inToCm(value) : value;

  static String formatBodyLength(
    double cm,
    BodyLengthUnit unit, {
    int decimals = 1,
    bool includeUnit = true,
  }) {
    final value = fromCanonicalCm(cm, unit);
    final formatted = _trimFixed(value, decimals);
    return includeUnit ? '$formatted ${unit.symbol}' : formatted;
  }

  // ---------------------------------------------------------------------------
  // Height (canonical: cm)
  // ---------------------------------------------------------------------------
  static ({int feet, int inches}) cmToFeetInches(double cm) {
    final totalInches = (cm * _cmToIn).round();
    final feet = totalInches ~/ 12;
    final inches = totalInches % 12;
    return (feet: feet, inches: inches);
  }

  static double feetInchesToCm({required int feet, required double inches}) =>
      inToCm((feet * 12) + inches);

  static String formatHeight(double cm, HeightUnit unit) {
    if (unit == HeightUnit.ftIn) {
      final fi = cmToFeetInches(cm);
      return "${fi.feet}'${fi.inches}\"";
    }
    return '${_trimFixed(cm, 1)} cm';
  }

  // ---------------------------------------------------------------------------
  // Energy (canonical: kcal)
  // ---------------------------------------------------------------------------
  static double kcalToKj(double kcal) => kcal * _kcalToKj;

  static double kjToKcal(double kj) => kj / _kcalToKj;

  static double fromCanonicalKcal(double kcal, EnergyUnit unit) =>
      unit == EnergyUnit.kj ? kcalToKj(kcal) : kcal;

  static double toCanonicalKcal(double value, EnergyUnit unit) =>
      unit == EnergyUnit.kj ? kjToKcal(value) : value;

  static String formatEnergy(
    double kcal,
    EnergyUnit unit, {
    bool includeUnit = true,
  }) {
    final value = fromCanonicalKcal(kcal, unit).round();
    final formatted = _formatWithCommas(value);
    return includeUnit ? '$formatted ${unit.symbol}' : formatted;
  }

  // ---------------------------------------------------------------------------
  // Duration & Rest Timer Formatting
  // ---------------------------------------------------------------------------
  static String formatDuration(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours;
    final minutes = safe.inMinutes.remainder(60);
    final seconds = safe.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Formats decimal set counts cleanly (e.g., `10` or `10.5`).
  static String formatSetCount(double sets) => _trimFixed(sets, 1);

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------
  static int _smartDecimals(double value) {
    final roundedHalf = (value * 2).round() / 2;
    if ((roundedHalf - roundedHalf.round()).abs() < 0.001) return 0;
    if ((value - roundedHalf).abs() < 0.05) return 1;
    return 1;
  }

  static String _trimFixed(double value, int decimals) {
    final fixed = value.toStringAsFixed(decimals);
    if (!fixed.contains('.')) return fixed;
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String _formatWithCommas(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return negative ? '-$buffer' : buffer.toString();
  }
}
