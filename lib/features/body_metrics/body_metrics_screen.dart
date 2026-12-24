import 'dart:io';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/body_composition_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/body_metrics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'body_metrics_providers.dart';
import 'widgets/log_measurement_sheet.dart';
import 'widgets/log_weight_sheet.dart';
import 'widgets/progress_photo_sheet.dart';

/// Body composition dashboard featuring a 7-day EMA weight trend chart,
/// composition KPIs, body circumference deltas & aesthetic ratios, and a
/// private local progress photo comparison vault.
class BodyMetricsScreen extends ConsumerWidget {
  const BodyMetricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final weightUnit = prefs.weightUnit;
    final lengthUnit = prefs.bodyLengthUnit;

    final summary = ref.watch(bodyCompositionSummaryProvider);
    final allTrendPoints = ref.watch(weightTrendPointsProvider);
    final selectedRangeDays = ref.watch(selectedWeightRangeDaysProvider);
    final deltas = ref.watch(measurementDeltasProvider);
    final photos = ref.watch(progressPhotosProvider).valueOrNull ?? const [];

    final filteredTrend = _filterTrendByRange(allTrendPoints, selectedRangeDays);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Body weight'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          _HeroSummaryCard(
            summary: summary,
            weightUnit: weightUnit,
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Weight trend',
            subtitle: 'Daily weigh-ins and smoothed trend in ${weightUnit.symbol}',
          ),
          const SizedBox(height: 10),
          _RangeSelectorRow(
            selectedDays: selectedRangeDays,
            onSelect: (days) =>
                ref.read(selectedWeightRangeDaysProvider.notifier).state = days,
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
            borderRadius: 18,
            child: _WeightTrendChart(
              points: filteredTrend,
              weightUnit: weightUnit,
              rangeDays: selectedRangeDays,
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Body circumferences',
            subtitle: 'Latest values & deltas in ${lengthUnit.symbol}',
            actionLabel: '+ Log measurements',
            onAction: () => showLogMeasurementSheet(context),
          ),
          const SizedBox(height: 10),
          if (summary.shoulderToWaistRatio != null ||
              summary.waistToChestRatio != null) ...[
            _AestheticRatiosRow(
              shoulderToWaistRatio: summary.shoulderToWaistRatio,
              waistToChestRatio: summary.waistToChestRatio,
            ),
            const SizedBox(height: 10),
          ],
          _MeasurementsSection(
            deltas: deltas,
            lengthUnit: lengthUnit,
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Progress photo vault',
            subtitle: 'Private local comparisons by pose',
            actionLabel: '+ Add photo entry',
            onAction: () => showProgressPhotoSheet(context),
          ),
          const SizedBox(height: 10),
          _ProgressPhotoVault(
            photos: photos,
            weightUnit: weightUnit,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceBase,
          border: Border(
            top: BorderSide(color: AppColors.borderSubtle, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: GradientAccentButton(
              key: const Key('log_weigh_in_cta'),
              label: 'Log weigh-in',
              icon: Icons.monitor_weight_outlined,
              onPressed: () => showLogWeightSheet(context),
            ),
          ),
        ),
      ),
    );
  }

  static List<WeightTrendPoint> _filterTrendByRange(
    List<WeightTrendPoint> allPoints,
    int rangeDays,
  ) {
    if (allPoints.isEmpty) return const [];
    final anchor = allPoints.last.date;
    final now = DateTime.now().toUtc();
    final reference = anchor.isAfter(now) ? anchor : now;
    final cutoff = reference.subtract(Duration(days: rangeDays));
    final filtered =
        allPoints.where((p) => !p.date.toUtc().isBefore(cutoff)).toList();
    return filtered;
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.summary,
    required this.weightUnit,
  });

  final BodyCompositionSummary summary;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final hasWeight = summary.latestSmoothedWeightKg != null;
    final trendDisplay = hasWeight
        ? UnitConverter.formatWeight(
            summary.latestSmoothedWeightKg!,
            weightUnit,
            decimals: 1,
          )
        : '—';
    final rawDisplay = summary.latestWeightKg != null
        ? UnitConverter.formatWeight(
            summary.latestWeightKg!,
            weightUnit,
            decimals: 1,
          )
        : '—';

    final weeklyRate = summary.weeklyRateKg;
    final rateColor = _rateColor(weeklyRate);
    final rateLabel =
        weeklyRate == null ? null : _formatWeeklyRate(weeklyRate, weightUnit);

    return ObsidianCard(
      useHeroGradient: false,
      borderColor: AppColors.borderSubtle,
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '7-day weight trend',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHighest.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  '${summary.totalWeightLogs} ${summary.totalWeightLogs == 1 ? 'log' : 'logs'}',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                trendDisplay,
                key: const Key('hero_trend_weight'),
                style: AppTypography.metricLarge(
                  color: hasWeight
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ).copyWith(fontSize: 34),
              ),
              if (rateLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: rateColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: rateColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    rateLabel,
                    style: AppTypography.metricSmall(color: rateColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hasWeight
                ? 'Latest raw weigh-in: $rawDisplay'
                : 'Log your first weigh-in to start smoothing daily fluctuations.',
            style: hasWeight
                ? AppTypography.tabular(AppTypography.bodySmall)
                    .copyWith(color: AppColors.textSecondary)
                : AppTypography.bodySmall,
          ),
          if (summary.latestBodyFatPercent != null ||
              summary.estimatedLeanMassKg != null ||
              summary.estimatedFatMassKg != null) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.borderSubtle, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                if (summary.latestBodyFatPercent != null)
                  Expanded(
                    child: _HeroMiniStat(
                      label: 'Body fat',
                      value:
                          '${summary.latestBodyFatPercent!.toStringAsFixed(1)}%',
                      accentColor: AppColors.accentAmber,
                    ),
                  ),
                if (summary.estimatedLeanMassKg != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HeroMiniStat(
                      label: 'Est. lean mass',
                      value: UnitConverter.formatWeight(
                        summary.estimatedLeanMassKg!,
                        weightUnit,
                        decimals: 1,
                      ),
                      accentColor: AppColors.accentEmerald,
                    ),
                  ),
                ],
                if (summary.estimatedFatMassKg != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HeroMiniStat(
                      label: 'Est. fat mass',
                      value: UnitConverter.formatWeight(
                        summary.estimatedFatMassKg!,
                        weightUnit,
                        decimals: 1,
                      ),
                      accentColor: AppColors.accentCyan,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  static Color _rateColor(double? rateKg) {
    if (rateKg == null || rateKg.abs() < 0.05) return AppColors.accentCyan;
    if (rateKg.abs() <= 0.75) return AppColors.accentEmerald;
    return AppColors.accentAmber;
  }

  static String _formatWeeklyRate(double rateKg, WeightUnit unit) {
    final converted = UnitConverter.fromCanonicalKg(rateKg, unit);
    final rounded = converted.abs() < 0.05 ? 0.0 : converted;
    final sign = rounded > 0 ? '+' : '';
    return '$sign${rounded.toStringAsFixed(1)} ${unit.symbol}/wk';
  }
}

class _HeroMiniStat extends StatelessWidget {
  const _HeroMiniStat({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricSmall(color: accentColor),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _RangeSelectorRow extends StatelessWidget {
  const _RangeSelectorRow({
    required this.selectedDays,
    required this.onSelect,
  });

  final int selectedDays;
  final ValueChanged<int> onSelect;

  static const _options = <(int days, String label)>[
    (30, '30d'),
    (90, '90d'),
    (365, '1y'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in _options)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  label: Text(option.$2),
                  selected: selectedDays == option.$1,
                  onSelected: (_) => onSelect(option.$1),
                  selectedColor: AppColors.accentCyan.withValues(alpha: 0.16),
                  backgroundColor: AppColors.surfaceBase,
                  side: BorderSide(
                    color: selectedDays == option.$1
                        ? AppColors.accentCyan
                        : AppColors.borderSubtle,
                  ),
                  labelStyle: AppTypography.metricSmall(
                    color: selectedDays == option.$1
                        ? AppColors.accentCyan
                        : AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _LegendDot(
                color: AppColors.accentCyan,
                label: 'Trend',
              ),
              const SizedBox(width: 8),
              _LegendDot(
                color: AppColors.textSecondary.withValues(alpha: 0.75),
                label: 'Raw',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}

class _WeightTrendChart extends StatelessWidget {
  const _WeightTrendChart({
    required this.points,
    required this.weightUnit,
    required this.rangeDays,
  });

  final List<WeightTrendPoint> points;
  final WeightUnit weightUnit;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.show_chart_rounded,
                color: AppColors.textMuted,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                'No weigh-ins in the last ${rangeDays == 365 ? '1y' : '${rangeDays}d'}',
                style: AppTypography.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Tap "Log weigh-in" below to plot your trend.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    final rawValues = [
      for (final p in points)
        UnitConverter.fromCanonicalKg(p.rawWeightKg, weightUnit),
    ];
    final emaValues = [
      for (final p in points)
        UnitConverter.fromCanonicalKg(p.smoothedWeightKg, weightUnit),
    ];

    final allValues = [...rawValues, ...emaValues];
    final dataMin = allValues.reduce(math.min);
    final dataMax = allValues.reduce(math.max);
    final span = math.max(dataMax - dataMin, 1.0);
    final minY = (dataMin - span * 0.25).floorToDouble();
    final maxY = (dataMax + span * 0.25).ceilToDouble();
    final yInterval = math.max((maxY - minY) / 4.0, 0.5);

    final rawSpots = <FlSpot>[
      for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), rawValues[i]),
    ];
    final emaSpots = <FlSpot>[
      for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), emaValues[i]),
    ];

    final isSinglePoint = points.length == 1;
    final minX = isSinglePoint ? -0.5 : 0.0;
    final maxX = isSinglePoint ? 0.5 : (points.length - 1).toDouble();
    final xInterval =
        points.length <= 2 ? 1.0 : math.max(((points.length - 1) / 3).roundToDouble(), 1.0);

    return SizedBox(
      height: 205,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          clipData: const FlClipData.all(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderSubtle,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: yInterval,
                getTitlesWidget: (value, meta) {
                  if (value == meta.min || value == meta.max) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      value.toStringAsFixed(0),
                      textAlign: TextAlign.right,
                      style: AppTypography.metricSmall(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 10.5),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: xInterval,
                getTitlesWidget: (value, meta) {
                  final idx = value.round();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  if ((value - idx).abs() > 0.01) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('M/d').format(points[idx].date.toLocal()),
                      style: AppTypography.metricSmall(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceHighest,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final idx = spot.x.round().clamp(0, points.length - 1);
                  final isEma = spot.barIndex == 1;
                  final dateLabel =
                      DateFormat('MMM d').format(points[idx].date.toLocal());
                  final prefix = isEma ? 'Trend' : 'Raw';
                  return LineTooltipItem(
                    isEma
                        ? '$prefix ${spot.y.toStringAsFixed(1)} ${weightUnit.symbol}'
                        : '$dateLabel\n$prefix ${spot.y.toStringAsFixed(1)} ${weightUnit.symbol}',
                    AppTypography.metricSmall(
                      color: isEma
                          ? AppColors.accentCyan
                          : AppColors.textSecondary,
                    ).copyWith(fontSize: 11),
                  );
                }).toList(growable: false);
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: rawSpots,
              isCurved: false,
              color: AppColors.textSecondary.withValues(alpha: 0.35),
              barWidth: 1.2,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                  radius: 3.0,
                  color: AppColors.textSecondary.withValues(alpha: 0.85),
                  strokeWidth: 1,
                  strokeColor: AppColors.surfaceBase,
                ),
              ),
            ),
            LineChartBarData(
              spots: emaSpots,
              isCurved: points.length > 2,
              curveSmoothness: 0.28,
              color: AppColors.accentCyan,
              barWidth: 2.6,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: points.length == 1,
                getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                  radius: 4.5,
                  color: AppColors.accentEmerald,
                  strokeWidth: 1.5,
                  strokeColor: AppColors.surfaceBase,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.accentCyan.withValues(alpha: 0.22),
                    AppColors.accentEmerald.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AestheticRatiosRow extends StatelessWidget {
  const _AestheticRatiosRow({
    required this.shoulderToWaistRatio,
    required this.waistToChestRatio,
  });

  final double? shoulderToWaistRatio;
  final double? waistToChestRatio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (shoulderToWaistRatio != null)
          Expanded(
            child: ObsidianCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shoulderToWaistRatio!.toStringAsFixed(2),
                    style: AppTypography.metricMedium(
                      color: AppColors.accentEmerald,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Shoulder:Waist',
                    style: AppTypography.labelSmall.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        if (shoulderToWaistRatio != null && waistToChestRatio != null)
          const SizedBox(width: 10),
        if (waistToChestRatio != null)
          Expanded(
            child: ObsidianCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    waistToChestRatio!.toStringAsFixed(2),
                    style: AppTypography.metricMedium(
                      color: AppColors.accentCyan,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Waist:Chest',
                    style: AppTypography.labelSmall.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MeasurementsSection extends StatelessWidget {
  const _MeasurementsSection({
    required this.deltas,
    required this.lengthUnit,
  });

  final List<MeasurementDelta> deltas;
  final BodyLengthUnit lengthUnit;

  @override
  Widget build(BuildContext context) {
    if (deltas.isEmpty) {
      return ObsidianCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Row(
          children: [
            const Icon(
              Icons.straighten_rounded,
              color: AppColors.textMuted,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No measurements logged yet',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Track waist, chest, shoulders, and limbs to monitor proportions and deltas.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < deltas.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _MeasurementDeltaTile(
            delta: deltas[i],
            lengthUnit: lengthUnit,
          ),
        ],
      ],
    );
  }
}

class _MeasurementDeltaTile extends StatelessWidget {
  const _MeasurementDeltaTile({
    required this.delta,
    required this.lengthUnit,
  });

  final MeasurementDelta delta;
  final BodyLengthUnit lengthUnit;

  @override
  Widget build(BuildContext context) {
    final latestText =
        UnitConverter.formatBodyLength(delta.latestCm, lengthUnit, decimals: 1);
    final diffCm = delta.deltaCm;

    Color badgeColor = AppColors.textMuted;
    String badgeText = 'Baseline';
    if (diffCm != null) {
      final converted = UnitConverter.fromCanonicalCm(diffCm, lengthUnit);
      final rounded = converted.abs() < 0.05 ? 0.0 : converted;
      final sign = rounded > 0 ? '+' : '';
      badgeText = '$sign${rounded.toStringAsFixed(1)} ${lengthUnit.symbol}';
      if (rounded == 0.0) {
        badgeColor = AppColors.accentCyan;
      } else {
        badgeColor = rounded > 0 ? AppColors.accentEmerald : AppColors.accentAmber;
      }
    }

    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(delta.label, style: AppTypography.titleSmall),
                if (delta.previousCm != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Prev ${UnitConverter.formatBodyLength(delta.previousCm!, lengthUnit, decimals: 1)}',
                    style: AppTypography.tabular(AppTypography.bodySmall),
                  ),
                ],
              ],
            ),
          ),
          Text(
            latestText,
            style: AppTypography.metricMedium(),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              badgeText,
              style: AppTypography.metricSmall(color: badgeColor)
                  .copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPhotoVault extends StatelessWidget {
  const _ProgressPhotoVault({
    required this.photos,
    required this.weightUnit,
  });

  final List<ProgressPhotoMeta> photos;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return ObsidianCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.accentCyan,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vault is empty',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Store private on-device progress photo references grouped by pose.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final grouped = <PhotoPose, List<ProgressPhotoMeta>>{};
    for (final pose in PhotoPose.values) {
      final matching = photos
          .where((p) => p.pose == pose)
          .toList()
        ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
      if (matching.isNotEmpty) {
        grouped[pose] = matching;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceBase,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: AppColors.accentEmerald,
              ),
              const SizedBox(width: 6),
              Text(
                'Private local-only vault',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _PoseComparisonGroup(
              pose: entry.key,
              photos: entry.value,
              weightUnit: weightUnit,
            ),
          ),
        ],
      ],
    );
  }
}

class _PoseComparisonGroup extends StatelessWidget {
  const _PoseComparisonGroup({
    required this.pose,
    required this.photos,
    required this.weightUnit,
  });

  final PhotoPose pose;
  final List<ProgressPhotoMeta> photos;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final earliest = photos.first;
    final latest = photos.last;
    final hasComparison = photos.length >= 2;

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(pose.displayName, style: AppTypography.titleMedium),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  '${photos.length} ${photos.length == 1 ? 'entry' : 'entries'}',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 10.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasComparison)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PhotoCard(
                    photo: earliest,
                    tag: 'Before',
                    weightUnit: weightUnit,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PhotoCard(
                    photo: latest,
                    tag: 'Latest',
                    weightUnit: weightUnit,
                    highlightTag: true,
                  ),
                ),
              ],
            )
          else
            _PhotoCard(
              photo: latest,
              tag: 'Latest',
              weightUnit: weightUnit,
              highlightTag: true,
            ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photo,
    required this.tag,
    required this.weightUnit,
    this.highlightTag = false,
  });

  final ProgressPhotoMeta photo;
  final String tag;
  final WeightUnit weightUnit;
  final bool highlightTag;

  IconData get _poseIcon => switch (photo.pose) {
        PhotoPose.front => Icons.accessibility_new_rounded,
        PhotoPose.back => Icons.accessibility_rounded,
        PhotoPose.sideLeft => Icons.directions_walk_rounded,
        PhotoPose.sideRight => Icons.directions_walk_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final trimmedPath = photo.localPath.trim();
    final fileName = photo.localPath.split('/').last;
    final tagColor =
        highlightTag ? AppColors.accentEmerald : AppColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 118,
            width: double.infinity,
            child: trimmedPath.isNotEmpty
                ? Image.file(
                    File(photo.localPath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _AthleticPosePlaceholder(
                      icon: _poseIcon,
                      poseLabel: photo.pose.displayName,
                    ),
                  )
                : _AthleticPosePlaceholder(
                    icon: _poseIcon,
                    poseLabel: photo.pose.displayName,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tagColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: tagColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.labelSmall.copyWith(
                          color: tagColor,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('MMM d').format(photo.capturedAt.toLocal()),
                      style: AppTypography.metricSmall(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (photo.weightKgSnapshot != null)
                  Text(
                    UnitConverter.formatWeight(
                      photo.weightKgSnapshot!,
                      weightUnit,
                      decimals: 1,
                    ),
                    style: AppTypography.metricSmall(
                      color: AppColors.textPrimary,
                    ),
                  ),
                Text(
                  fileName.isEmpty ? photo.localPath : fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(fontSize: 11),
                ),
                if (photo.notes != null && photo.notes!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    photo.notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AthleticPosePlaceholder extends StatelessWidget {
  const _AthleticPosePlaceholder({
    required this.icon,
    required this.poseLabel,
  });

  final IconData icon;
  final String poseLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceHighest.withValues(alpha: 0.8),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: Icon(
                icon,
                color: AppColors.accentCyan,
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              poseLabel,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
