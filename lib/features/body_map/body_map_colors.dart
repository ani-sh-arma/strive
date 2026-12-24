import 'package:flutter/material.dart';

import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';

/// Shared color & plain-language formatting helpers so the native 3D anatomy
/// viewer, 2D silhouette fallback, inspector sheet, and callout cards stay
/// visually locked to the same calm dark-studio athletic palette.
abstract final class BodyMapColors {
  /// Sculpted neutral anatomical clay-slate for untrained muscles.
  static const Color untrainedColor = Color(0xFF3E4452);

  /// Warm ochre for light / low volume.
  static const Color lowColor = Color(0xFFE5A93C);

  /// Refined sage-mint for on-target / optimal volume.
  static const Color optimalColor = Color(0xFF34B88A);

  /// Muted athletic coral-red for high volume.
  static const Color highColor = Color(0xFFE05A5A);

  /// Clear athletic sky-blue for fresh recovery (>= 80%).
  static const Color recoveryFreshColor = Color(0xFF4DA8DA);

  /// Warm ochre for recovering muscles (50-79%).
  static const Color recoveryRecoveringColor = Color(0xFFE5A93C);

  /// Muted athletic coral-red for tired muscles (< 50%).
  static const Color recoveryTiredColor = Color(0xFFE05A5A);

  /// Muted slate for non-isolated muscles when a group spotlight is active.
  static const Color dimmedColor = Color(0xFF232730);

  /// Neutral clay-charcoal for non-selectable base anatomy (head, hands, feet).
  static const Color baseAnatomyColor = Color(0xFF2F3440);

  static Color volumeColor(VolumeStatus status) => switch (status) {
        VolumeStatus.zero => untrainedColor,
        VolumeStatus.low => lowColor,
        VolumeStatus.optimal => optimalColor,
        VolumeStatus.high => highColor,
      };

  static Color recoveryColor(double recoveryPercent) {
    final pct = recoveryPercent.clamp(0.0, 100.0);
    if (pct >= 80) return recoveryFreshColor;
    if (pct >= 50) return recoveryRecoveringColor;
    return recoveryTiredColor;
  }

  static Color heatColorFor({
    required SubMuscleStats? stats,
    required HeatmapDisplayMode mode,
  }) {
    if (stats == null) {
      return mode == HeatmapDisplayMode.recovery
          ? recoveryFreshColor
          : untrainedColor;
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
        VolumeStatus.zero => 'Not trained',
        VolumeStatus.low => 'Light',
        VolumeStatus.optimal => 'On target',
        VolumeStatus.high => 'High',
      };

  static String recoveryStatusLabel(double recoveryPercent) {
    if (recoveryPercent >= 80) return 'Fresh';
    if (recoveryPercent >= 50) return 'Recovering';
    return 'Tired';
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
