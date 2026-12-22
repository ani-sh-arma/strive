import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';

/// Shared color & formatting helpers so 3D WebGL, 2D silhouette, inspector
/// sheet, and callout cards stay visually locked to the exact same palette.
abstract final class BodyMapColors {
  static Color volumeColor(VolumeStatus status) => switch (status) {
        VolumeStatus.zero => AppColors.zeroSets,
        VolumeStatus.low => AppColors.lowAmber,
        VolumeStatus.optimal => AppColors.optimalEmerald,
        VolumeStatus.high => AppColors.highCoral,
      };

  static Color recoveryColor(double recoveryPercent) {
    final pct = recoveryPercent.clamp(0.0, 100.0);
    if (pct <= 35) {
      return Color.lerp(
        AppColors.highCoral,
        AppColors.lowAmber,
        (pct / 35) * 0.45,
      )!;
    }
    if (pct <= 75) {
      return Color.lerp(
        AppColors.lowAmber,
        AppColors.optimalEmerald,
        (pct - 35) / 40,
      )!;
    }
    return Color.lerp(
      AppColors.optimalEmerald,
      AppColors.recoveryFreshCyan,
      (pct - 75) / 25,
    )!;
  }

  static Color heatColorFor({
    required SubMuscleStats? stats,
    required HeatmapDisplayMode mode,
  }) {
    if (stats == null) {
      return mode == HeatmapDisplayMode.recovery
          ? AppColors.recoveryFreshCyan
          : AppColors.zeroSets;
    }
    if (mode == HeatmapDisplayMode.recovery) {
      return recoveryColor(stats.recoveryPercent);
    }
    return volumeColor(stats.status);
  }

  static String colorToHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static String volumeStatusLabel(VolumeStatus status) => switch (status) {
        VolumeStatus.zero => 'Zero Sets',
        VolumeStatus.low => 'Below Target',
        VolumeStatus.optimal => 'Optimal',
        VolumeStatus.high => 'High',
      };

  static String recoveryStatusLabel(double recoveryPercent) {
    if (recoveryPercent >= 80) return 'Fresh';
    if (recoveryPercent >= 45) return 'Recovering';
    return 'Fatigued';
  }

  static String formatSets(double sets) {
    if (sets == 0) return '0';
    if ((sets - sets.roundToDouble()).abs() < 0.05) {
      return sets.round().toString();
    }
    return sets.toStringAsFixed(1);
  }

  static String formatWeeklySetsLabel(double sets) {
    final formatted = formatSets(sets);
    return formatted == '1' ? '1 set' : '$formatted sets';
  }
}
