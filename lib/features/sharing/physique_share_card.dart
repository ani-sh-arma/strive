import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/share_export_entities.dart';
import '../body_map/body_heatmap_2d_widget.dart';

/// Safely captures a widget wrapped in a [RepaintBoundary] as PNG bytes.
///
/// Returns `null` if the boundary is not mounted or cannot be rasterized in the
/// current environment (for example, headless widget tests without a surface).
Future<Uint8List?> captureShareCardPng(
  GlobalKey boundaryKey, {
  double pixelRatio = 2.5,
}) async {
  try {
    final context = boundaryKey.currentContext;
    if (context == null) return null;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    final image = await renderObject.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } catch (_) {
    return null;
  }
}

/// Exportable OLED Dark Athletic physique summary card designed for clean
/// [RepaintBoundary] PNG capture and coach previews.
class PhysiqueShareCard extends StatelessWidget {
  const PhysiqueShareCard({
    super.key,
    required this.summary,
    required this.subMuscleStats,
    required this.preferences,
    this.displayMode = HeatmapDisplayMode.volume,
  });

  final CoachShareSummary summary;
  final Map<String, SubMuscleStats> subMuscleStats;
  final UserPreferences preferences;
  final HeatmapDisplayMode displayMode;

  @override
  Widget build(BuildContext context) {
    final rankColor = _rankAccent(summary.rankTierName);
    final tonnage = UnitConverter.formatVolume(
      summary.weeklyVolumeKg,
      preferences.weightUnit,
      compact: true,
    );
    final readinessColor = _readinessAccent(summary.dailyReadinessScore);

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.obsidianHero,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: AppGradients.surfaceSheen),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(rankColor),
                  const SizedBox(height: 12),
                  _buildHeatmapStage(),
                  const SizedBox(height: 12),
                  _buildKpiGrid(tonnage),
                  const SizedBox(height: 12),
                  _buildFooterPills(readinessColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Color rankColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderStrong),
          ),
          alignment: Alignment.center,
          child: const Text(
            'S',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.accentEmerald,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                summary.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Train every muscle. Master every metric.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: rankColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: rankColor.withValues(alpha: 0.45)),
              ),
              child: Text(
                '${summary.rankTierName} · Lvl ${summary.level}',
                style: AppTypography.metricSmall(color: rankColor).copyWith(
                  fontSize: 11,
                ),
              ),
            ),
            if (summary.streakWeeks > 0) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppGradients.moltenAmber,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 12,
                      color: AppColors.textOnAccent,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${summary.streakWeeks}w streak',
                      style: AppTypography.metricSmall(
                        color: AppColors.textOnAccent,
                      ).copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildHeatmapStage() {
    return Container(
      height: 192,
      decoration: BoxDecoration(
        color: AppColors.oledBackground.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: IgnorePointer(
        child: BodyHeatmap2DWidget(
          subMuscleStats: subMuscleStats,
          displayMode: displayMode,
          selectedSubMuscleId: null,
          highlightGaps: true,
          onSelectSubMuscle: _noopSelect,
          physiquePreset: preferences.physiquePreset,
          showBlindSpotMarkers: true,
        ),
      ),
    );
  }

  Widget _buildKpiGrid(String tonnage) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ShareKpiTile(
                label: 'Coverage',
                value: '${summary.weeklyCoverageScore}%',
                accent: AppColors.accentEmerald,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ShareKpiTile(
                label: 'Balance',
                value: '${summary.liveBalanceScore}%',
                accent: AppColors.accentCyan,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ShareKpiTile(
                label: 'Weekly sets',
                value: '${summary.weeklyWorkingSets}',
                accent: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ShareKpiTile(
                label: 'Weekly tonnage',
                value: tonnage,
                accent: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooterPills(Color readinessColor) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: readinessColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: readinessColor.withValues(alpha: 0.42)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 13, color: readinessColor),
              const SizedBox(width: 4),
              Text(
                'Readiness ${summary.dailyReadinessScore}',
                style: AppTypography.metricSmall(color: readinessColor).copyWith(
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        for (final entry in summary.topMasteryGroups.entries)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              '${entry.key} · Lvl ${entry.value}',
              style: AppTypography.metricSmall(color: AppColors.textSecondary)
                  .copyWith(fontSize: 11),
            ),
          ),
      ],
    );
  }

  static void _noopSelect(String? _) {}

  static Color _rankAccent(String tierName) {
    return switch (tierName.toLowerCase()) {
      'silver' => AppColors.rankSilver,
      'gold' => AppColors.rankGold,
      'platinum' => AppColors.rankPlatinum,
      'diamond' => AppColors.rankDiamond,
      'obsidian' => AppColors.rankObsidian,
      'apex' => AppColors.rankApex,
      _ => AppColors.rankBronze,
    };
  }

  static Color _readinessAccent(int score) {
    if (score >= 85) return AppColors.accentCyan;
    if (score >= 70) return AppColors.accentEmerald;
    if (score >= 50) return AppColors.accentAmber;
    return AppColors.accentCoral;
  }
}

class _ShareKpiTile extends StatelessWidget {
  const _ShareKpiTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
              letterSpacing: 0.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricMedium(color: accent),
          ),
        ],
      ),
    );
  }
}
