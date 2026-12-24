import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/domain/entities/strength_analytics_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';

enum _VolumeTrendMetric { sets, tonnage }

/// `fl_chart` multi-week volume trend card with 4w / 8w / 12w selector and
/// Sets vs. Tonnage toggle converted strictly via [UnitConverter].
class WeeklyVolumeTrendChart extends StatefulWidget {
  const WeeklyVolumeTrendChart({
    super.key,
    required this.buckets,
    required this.selectedWeeks,
    required this.onWeeksChanged,
    required this.weightUnit,
  });

  final List<WeeklyVolumeBucket> buckets;
  final int selectedWeeks;
  final ValueChanged<int> onWeeksChanged;
  final WeightUnit weightUnit;

  @override
  State<WeeklyVolumeTrendChart> createState() => _WeeklyVolumeTrendChartState();
}

class _WeeklyVolumeTrendChartState extends State<WeeklyVolumeTrendChart> {
  static const _weekOptions = [4, 8, 12];
  _VolumeTrendMetric _metric = _VolumeTrendMetric.sets;

  @override
  Widget build(BuildContext context) {
    final buckets = widget.buckets;
    final hasData = buckets.any((b) => b.workingSets > 0);
    final totalSets = buckets.fold<int>(0, (sum, b) => sum + b.workingSets);
    final totalTonnageKg =
        buckets.fold<double>(0.0, (sum, b) => sum + b.tonnageKg);
    final weeksDivisor = buckets.isEmpty ? 1 : buckets.length;

    final primaryMetricText = _metric == _VolumeTrendMetric.sets
        ? '$totalSets sets'
        : UnitConverter.formatVolume(
            totalTonnageKg,
            widget.weightUnit,
            compact: true,
          );
    final avgMetricText = _metric == _VolumeTrendMetric.sets
        ? '${(totalSets / weeksDivisor).toStringAsFixed(1)} / wk'
        : '${UnitConverter.formatVolume(totalTonnageKg / weeksDivisor, widget.weightUnit, compact: true)} / wk';

    return ObsidianCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      primaryMetricText,
                      style: AppTypography.metricLarge(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Avg $avgMetricText over ${widget.selectedWeeks} weeks',
                      style: AppTypography.tabular(AppTypography.bodySmall)
                          .copyWith(color: AppColors.inkSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _RangeSelector(
                options: _weekOptions,
                selected: widget.selectedWeeks,
                onSelected: widget.onWeeksChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricToggleChip(
                label: 'Working sets',
                selected: _metric == _VolumeTrendMetric.sets,
                onTap: () => setState(() => _metric = _VolumeTrendMetric.sets),
              ),
              _MetricToggleChip(
                label: 'Tonnage (${widget.weightUnit.symbol})',
                selected: _metric == _VolumeTrendMetric.tonnage,
                onTap: () =>
                    setState(() => _metric = _VolumeTrendMetric.tonnage),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasData || buckets.isEmpty)
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Log workouts to chart your weekly sets and tonnage trend.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
            )
          else
            SizedBox(
              height: 184,
              child: _buildLineChart(buckets),
            ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<WeeklyVolumeBucket> buckets) {
    final isSets = _metric == _VolumeTrendMetric.sets;
    final accent = isSets ? AppColors.sageMint : AppColors.focusBlue;

    final values = buckets.map((b) {
      if (isSets) return b.workingSets.toDouble();
      return UnitConverter.fromCanonicalKg(b.tonnageKg, widget.weightUnit);
    }).toList(growable: false);

    final rawMax = values.fold<double>(0.0, math.max);
    final maxY = rawMax <= 0 ? (isSets ? 10.0 : 1000.0) : rawMax * 1.2;
    final yInterval = _niceInterval(maxY);
    final xStep = buckets.length > 8 ? 2 : 1;

    final spots = List<FlSpot>.generate(
      buckets.length,
      (i) => FlSpot(i.toDouble(), values[i]),
      growable: false,
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: math.max(1, buckets.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.borderSubtle,
            strokeWidth: 0.8,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceControl,
            tooltipRoundedRadius: 10,
            tooltipBorder: const BorderSide(color: AppColors.borderStrong),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.round().clamp(0, buckets.length - 1);
                final bucket = buckets[idx];
                final weekLabel = DateFormat('MMM d').format(bucket.weekStartUtc);
                final valueLabel = isSets
                    ? '${bucket.workingSets} sets'
                    : UnitConverter.formatVolume(
                        bucket.tonnageKg,
                        widget.weightUnit,
                      );
                return LineTooltipItem(
                  '$weekLabel\n$valueLabel',
                  AppTypography.metricSmall(color: accent).copyWith(
                    fontSize: 11.5,
                  ),
                );
              }).toList();
            },
          ),
        ),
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
              reservedSize: isSets ? 30 : 42,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                if (value < 0) return const SizedBox.shrink();
                final label = isSets
                    ? value.round().toString()
                    : (value >= 1000
                        ? '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}k'
                        : value.round().toString());
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    label,
                    style: AppTypography.metricSmall(color: AppColors.inkMuted)
                        .copyWith(fontSize: 9.5),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= buckets.length) {
                  return const SizedBox.shrink();
                }
                if (idx % xStep != 0 && idx != buckets.length - 1) {
                  return const SizedBox.shrink();
                }
                final label = DateFormat('M/d').format(buckets[idx].weekStartUtc);
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    label,
                    style: AppTypography.metricSmall(color: AppColors.inkMuted)
                        .copyWith(fontSize: 9.5),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.28,
            preventCurveOverShooting: true,
            color: accent,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: index == buckets.length - 1 ? 4.0 : 2.8,
                color: accent,
                strokeWidth: 1.5,
                strokeColor: AppColors.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: accent.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  static double _niceInterval(double maxY) {
    final rough = maxY / 3.0;
    if (rough <= 1) return 1;
    if (rough <= 5) return rough.ceilToDouble();
    if (rough <= 10) return (rough / 2).ceil() * 2.0;
    if (rough <= 50) return (rough / 5).ceil() * 5.0;
    if (rough <= 250) return (rough / 25).ceil() * 25.0;
    if (rough <= 1000) return (rough / 100).ceil() * 100.0;
    return (rough / 500).ceil() * 500.0;
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<int> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(7);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((w) {
          final isActive = w == selected;
          return Semantics(
            button: true,
            selected: isActive,
            label: '$w weeks',
            child: Material(
              color: AppColors.transparent,
              borderRadius: radius,
              child: Ink(
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.surfaceControl
                      : AppColors.transparent,
                  borderRadius: radius,
                  border: isActive
                      ? Border.all(color: AppColors.borderStrong, width: 0.8)
                      : null,
                ),
                child: InkWell(
                  borderRadius: radius,
                  onTap: () => onSelected(w),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 38,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        child: Text(
                          '${w}w',
                          style: AppTypography.metricSmall(
                            color: isActive
                                ? AppColors.sageMint
                                : AppColors.inkMuted,
                          ).copyWith(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MetricToggleChip extends StatelessWidget {
  const _MetricToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.sageMint.withValues(alpha: 0.14)
                : AppColors.surfaceRaised,
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? AppColors.sageMint.withValues(alpha: 0.45)
                  : AppColors.borderSubtle,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: selected
                          ? AppColors.sageMint
                          : AppColors.inkSecondary,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
