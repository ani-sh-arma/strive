import 'mastery_entities.dart';

/// Unit selection for weights / barbell loads / bodyweight.
enum WeightUnit {
  kg('kg'),
  lb('lb');

  const WeightUnit(this.symbol);
  final String symbol;
}

/// Unit selection for cardio & route distances.
enum DistanceUnit {
  km('km'),
  mi('mi');

  const DistanceUnit(this.symbol);
  final String symbol;
}

/// Unit selection for body circumferences & limb measurements.
enum BodyLengthUnit {
  cm('cm'),
  inch('in');

  const BodyLengthUnit(this.symbol);
  final String symbol;
}

/// Unit selection for stature / height.
enum HeightUnit {
  cm('cm'),
  ftIn('ft/in');

  const HeightUnit(this.symbol);
  final String symbol;
}

/// Unit selection for dietary and workout energy expenditure.
enum EnergyUnit {
  kcal('kcal'),
  kj('kJ');

  const EnergyUnit(this.symbol);
  final String symbol;
}

/// How synergist (secondary) muscle hits contribute to effective set totals.
enum VolumeCountingMode {
  /// Primary counts as 1.0 (or defined weightFactor); secondary counts proportionally (typically 0.5).
  fractional,

  /// Only primary (`MuscleRole.primary`) hits count; secondary muscles count as 0.0.
  directOnly,
}

/// Time aggregation window for heatmap & analytics engines.
enum HeatmapTimeWindow {
  thisWeek('7d'),
  past30Days('30d'),
  past90Days('90d'),
  allTime('All');

  const HeatmapTimeWindow(this.shortLabel);
  final String shortLabel;
}

/// Heatmap visualization metric.
enum HeatmapDisplayMode {
  volume,
  recovery,
}

/// Immutable user preferences governing measurement units, volume counting,
/// heatmap display defaults, and workout timer defaults.
class UserPreferences {
  const UserPreferences({
    this.weightUnit = WeightUnit.kg,
    this.distanceUnit = DistanceUnit.km,
    this.bodyLengthUnit = BodyLengthUnit.cm,
    this.heightUnit = HeightUnit.cm,
    this.energyUnit = EnergyUnit.kcal,
    this.volumeCountingMode = VolumeCountingMode.fractional,
    this.defaultWeeklySetTarget = 10,
    this.defaultRestSeconds = 90,
    this.defaultTimeWindow = HeatmapTimeWindow.thisWeek,
    this.defaultDisplayMode = HeatmapDisplayMode.volume,
    this.prefer2dHeatmap = false,
    this.physiquePreset = PhysiquePreset.male,
  });

  final WeightUnit weightUnit;
  final DistanceUnit distanceUnit;
  final BodyLengthUnit bodyLengthUnit;
  final HeightUnit heightUnit;
  final EnergyUnit energyUnit;
  final VolumeCountingMode volumeCountingMode;
  final int defaultWeeklySetTarget;
  final int defaultRestSeconds;
  final HeatmapTimeWindow defaultTimeWindow;
  final HeatmapDisplayMode defaultDisplayMode;
  final bool prefer2dHeatmap;
  final PhysiquePreset physiquePreset;

  static const UserPreferences defaults = UserPreferences();

  UserPreferences copyWith({
    WeightUnit? weightUnit,
    DistanceUnit? distanceUnit,
    BodyLengthUnit? bodyLengthUnit,
    HeightUnit? heightUnit,
    EnergyUnit? energyUnit,
    VolumeCountingMode? volumeCountingMode,
    int? defaultWeeklySetTarget,
    int? defaultRestSeconds,
    HeatmapTimeWindow? defaultTimeWindow,
    HeatmapDisplayMode? defaultDisplayMode,
    bool? prefer2dHeatmap,
    PhysiquePreset? physiquePreset,
  }) {
    return UserPreferences(
      weightUnit: weightUnit ?? this.weightUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      bodyLengthUnit: bodyLengthUnit ?? this.bodyLengthUnit,
      heightUnit: heightUnit ?? this.heightUnit,
      energyUnit: energyUnit ?? this.energyUnit,
      volumeCountingMode: volumeCountingMode ?? this.volumeCountingMode,
      defaultWeeklySetTarget:
          defaultWeeklySetTarget ?? this.defaultWeeklySetTarget,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      defaultTimeWindow: defaultTimeWindow ?? this.defaultTimeWindow,
      defaultDisplayMode: defaultDisplayMode ?? this.defaultDisplayMode,
      prefer2dHeatmap: prefer2dHeatmap ?? this.prefer2dHeatmap,
      physiquePreset: physiquePreset ?? this.physiquePreset,
    );
  }

  Map<String, dynamic> toJson() => {
        'weightUnit': weightUnit.name,
        'distanceUnit': distanceUnit.name,
        'bodyLengthUnit': bodyLengthUnit.name,
        'heightUnit': heightUnit.name,
        'energyUnit': energyUnit.name,
        'volumeCountingMode': volumeCountingMode.name,
        'defaultWeeklySetTarget': defaultWeeklySetTarget,
        'defaultRestSeconds': defaultRestSeconds,
        'defaultTimeWindow': defaultTimeWindow.name,
        'defaultDisplayMode': defaultDisplayMode.name,
        'prefer2dHeatmap': prefer2dHeatmap,
        'physiquePreset': physiquePreset.name,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      weightUnit: _parseEnum(
        WeightUnit.values,
        json['weightUnit'],
        WeightUnit.kg,
      ),
      distanceUnit: _parseEnum(
        DistanceUnit.values,
        json['distanceUnit'],
        DistanceUnit.km,
      ),
      bodyLengthUnit: _parseEnum(
        BodyLengthUnit.values,
        json['bodyLengthUnit'],
        BodyLengthUnit.cm,
      ),
      heightUnit: _parseEnum(
        HeightUnit.values,
        json['heightUnit'],
        HeightUnit.cm,
      ),
      energyUnit: _parseEnum(
        EnergyUnit.values,
        json['energyUnit'],
        EnergyUnit.kcal,
      ),
      volumeCountingMode: _parseEnum(
        VolumeCountingMode.values,
        json['volumeCountingMode'],
        VolumeCountingMode.fractional,
      ),
      defaultWeeklySetTarget:
          (json['defaultWeeklySetTarget'] as num?)?.toInt() ?? 10,
      defaultRestSeconds: (json['defaultRestSeconds'] as num?)?.toInt() ?? 90,
      defaultTimeWindow: _parseEnum(
        HeatmapTimeWindow.values,
        json['defaultTimeWindow'],
        HeatmapTimeWindow.thisWeek,
      ),
      defaultDisplayMode: _parseEnum(
        HeatmapDisplayMode.values,
        json['defaultDisplayMode'],
        HeatmapDisplayMode.volume,
      ),
      prefer2dHeatmap: json['prefer2dHeatmap'] as bool? ?? false,
      physiquePreset: _parseEnum(
        PhysiquePreset.values,
        json['physiquePreset'],
        PhysiquePreset.male,
      ),
    );
  }

  static T _parseEnum<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPreferences &&
          runtimeType == other.runtimeType &&
          weightUnit == other.weightUnit &&
          distanceUnit == other.distanceUnit &&
          bodyLengthUnit == other.bodyLengthUnit &&
          heightUnit == other.heightUnit &&
          energyUnit == other.energyUnit &&
          volumeCountingMode == other.volumeCountingMode &&
          defaultWeeklySetTarget == other.defaultWeeklySetTarget &&
          defaultRestSeconds == other.defaultRestSeconds &&
          defaultTimeWindow == other.defaultTimeWindow &&
          defaultDisplayMode == other.defaultDisplayMode &&
          prefer2dHeatmap == other.prefer2dHeatmap &&
          physiquePreset == other.physiquePreset;

  @override
  int get hashCode => Object.hash(
        weightUnit,
        distanceUnit,
        bodyLengthUnit,
        heightUnit,
        energyUnit,
        volumeCountingMode,
        defaultWeeklySetTarget,
        defaultRestSeconds,
        defaultTimeWindow,
        defaultDisplayMode,
        prefer2dHeatmap,
        physiquePreset,
      );
}
