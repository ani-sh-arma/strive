import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/strength_analytics_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../gamification/analytics_providers.dart';

/// Detail view for a single exercise featuring an Epley e1RM `LineChart`,
/// top-set session history, anatomy muscle weight breakdown, and quick-log CTA.
class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final progress = ref.watch(exerciseProgressProvider(exerciseId));

    Exercise? exercise;
    for (final item in exercises) {
      if (item.id == exerciseId) {
        exercise = item;
        break;
      }
    }

    if (exercise == null) {
      return Scaffold(
        backgroundColor: AppColors.oledBackground,
        appBar: AppBar(title: const Text('Exercise')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ObsidianCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fitness_center_outlined,
                    color: AppColors.textMuted,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Exercise not found',
                    style: AppTypography.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'This exercise may have been removed or is still loading.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final resolvedExercise = exercise;
    final unit = prefs.weightUnit;
    final bestPoint = progress.isEmpty
        ? null
        : progress.reduce(
            (a, b) => b.bestE1rmKg > a.bestE1rmKg ? b : a,
          );
    final reverseProgress = progress.reversed.toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      appBar: AppBar(
        title: Text(
          resolvedExercise.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              MetricPill(
                label: 'Equipment',
                value: _equipmentLabel(resolvedExercise.equipment),
                accentColor: AppColors.accentCyan,
              ),
              MetricPill(
                label: 'Pattern',
                value: _patternLabel(resolvedExercise.movementPattern),
              ),
              if (resolvedExercise.isUnilateral)
                const MetricPill(
                  label: 'Load',
                  value: 'Per arm',
                  accentColor: AppColors.accentAmber,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  label: 'Best e1RM',
                  value: bestPoint != null && bestPoint.bestE1rmKg > 0
                      ? UnitConverter.formatWeight(bestPoint.bestE1rmKg, unit)
                      : '—',
                  accentColor: bestPoint != null && bestPoint.bestE1rmKg > 0
                      ? AppColors.accentEmerald
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiTile(
                  label: 'Top set',
                  value: bestPoint != null && bestPoint.topSetReps > 0
                      ? '${UnitConverter.formatWeight(bestPoint.topSetWeightKg, unit, includeUnit: false)} × ${bestPoint.topSetReps}'
                      : '—',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiTile(
                  label: 'Sessions',
                  value: '${progress.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Estimated 1RM trend',
            subtitle: 'Epley formula in ${unit.symbol} across working sets',
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
            borderRadius: 18,
            child: _E1rmChartCardBody(
              points: progress,
              weightUnit: unit,
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Anatomy weight breakdown',
            subtitle: 'Fractional hypertrophy credit per working set',
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.all(14),
            borderRadius: 16,
            child: _AnatomyBreakdown(weights: resolvedExercise.muscleWeights),
          ),
          if (resolvedExercise.instructions.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeader(title: 'Form cues'),
            const SizedBox(height: 10),
            ObsidianCard(
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              child: Text(
                resolvedExercise.instructions,
                style: AppTypography.bodyMedium,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Top-set history',
            subtitle: reverseProgress.isEmpty
                ? 'No completed sets logged yet'
                : '${reverseProgress.length} logged ${reverseProgress.length == 1 ? 'session' : 'sessions'}',
          ),
          const SizedBox(height: 10),
          if (reverseProgress.isEmpty)
            ObsidianCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Text(
                'Log a completed working set for ${resolvedExercise.name} to track your top sets and session volume.',
                style: AppTypography.bodySmall,
              ),
            )
          else
            ...reverseProgress.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HistoryRow(
                  point: point,
                  weightUnit: unit,
                ),
              ),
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
              label: 'Quick log this exercise',
              icon: Icons.play_arrow_rounded,
              onPressed: () async {
                await ref
                    .read(activeWorkoutControllerProvider.notifier)
                    .startWithExercise(resolvedExercise);
                if (context.mounted) {
                  await context.push('/workout/active');
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  static String _equipmentLabel(EquipmentType eq) => switch (eq) {
        EquipmentType.barbell => 'Barbell',
        EquipmentType.dumbbell => 'Dumbbell',
        EquipmentType.cable => 'Cable',
        EquipmentType.machine => 'Machine',
        EquipmentType.bodyweight => 'Bodyweight',
        EquipmentType.kettlebell => 'Kettlebell',
        EquipmentType.band => 'Band',
        EquipmentType.ezBar => 'EZ Bar',
        EquipmentType.smithMachine => 'Smith',
        EquipmentType.other => 'Other',
      };

  static String _patternLabel(MovementPattern p) => switch (p) {
        MovementPattern.horizontalPush => 'Horiz. Push',
        MovementPattern.horizontalPull => 'Horiz. Pull',
        MovementPattern.verticalPush => 'Vert. Push',
        MovementPattern.verticalPull => 'Vert. Pull',
        MovementPattern.hinge => 'Hinge',
        MovementPattern.squat => 'Squat',
        MovementPattern.lunge => 'Lunge',
        MovementPattern.carry => 'Carry',
        MovementPattern.isolation => 'Isolation',
        MovementPattern.core => 'Core',
        MovementPattern.calfRaise => 'Calf Raise',
      };
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    this.accentColor = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricMedium(color: accentColor)
                .copyWith(fontSize: 16),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              fontSize: 10,
              letterSpacing: 0.1,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _E1rmChartCardBody extends StatelessWidget {
  const _E1rmChartCardBody({
    required this.points,
    required this.weightUnit,
  });

  final List<ExerciseProgressPoint> points;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final weightedPoints =
        points.where((p) => p.bestE1rmKg > 0).toList(growable: false);

    if (weightedPoints.isEmpty) {
      return Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Log a completed working set with load to unlock your e1RM curve.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall,
        ),
      );
    }

    final e1rms = weightedPoints
        .map((p) => UnitConverter.fromCanonicalKg(p.bestE1rmKg, weightUnit))
        .toList(growable: false);

    final minVal = e1rms.reduce(math.min);
    final maxVal = e1rms.reduce(math.max);
    final spread = math.max(maxVal - minVal, minVal * 0.15);
    final minY = math.max(0.0, (minVal - spread * 0.35).floorToDouble());
    final maxY = (maxVal + spread * 0.35).ceilToDouble();
    final yInterval = math.max(1.0, ((maxY - minY) / 3.0).ceilToDouble());

    final spots = List<FlSpot>.generate(
      weightedPoints.length,
      (i) => FlSpot(i.toDouble(), e1rms[i]),
      growable: false,
    );

    final xStep = weightedPoints.length > 6
        ? (weightedPoints.length / 4).ceil()
        : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 184,
          child: LineChart(
            LineChartData(
              minX: weightedPoints.length == 1 ? -0.5 : 0,
              maxX: weightedPoints.length == 1
                  ? 0.5
                  : (weightedPoints.length - 1).toDouble(),
              minY: minY,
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
                  getTooltipColor: (_) => AppColors.surfaceHighest,
                  tooltipRoundedRadius: 10,
                  tooltipBorder:
                      const BorderSide(color: AppColors.borderStrong),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final idx =
                          spot.x.round().clamp(0, weightedPoints.length - 1);
                      final point = weightedPoints[idx];
                      final dateStr = DateFormat('MMM d').format(point.date);
                      final e1rmStr = UnitConverter.formatWeight(
                        point.bestE1rmKg,
                        weightUnit,
                      );
                      final topSetStr =
                          '${UnitConverter.formatWeight(point.topSetWeightKg, weightUnit, includeUnit: false)} × ${point.topSetReps}';
                      return LineTooltipItem(
                        '$dateStr\ne1RM $e1rmStr ($topSetStr)',
                        AppTypography.metricSmall(
                          color: AppColors.accentEmerald,
                        ).copyWith(fontSize: 11),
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
                    reservedSize: 38,
                    interval: yInterval,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        value.round().toString(),
                        style: AppTypography.metricSmall(
                          color: AppColors.textMuted,
                        ).copyWith(fontSize: 9.5),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      if ((value - value.round()).abs() > 0.01) {
                        return const SizedBox.shrink();
                      }
                      final idx = value.round();
                      if (idx < 0 || idx >= weightedPoints.length) {
                        return const SizedBox.shrink();
                      }
                      if (idx % xStep != 0 && idx != weightedPoints.length - 1) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          DateFormat('M/d').format(weightedPoints[idx].date),
                          style: AppTypography.metricSmall(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 9.5),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: weightedPoints.length > 2,
                  curveSmoothness: 0.25,
                  preventCurveOverShooting: true,
                  color: AppColors.accentEmerald,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) =>
                        FlDotCirclePainter(
                      radius: index == weightedPoints.length - 1 ? 4.2 : 3.0,
                      color: AppColors.accentEmerald,
                      strokeWidth: 1.5,
                      strokeColor: AppColors.surfaceBase,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: weightedPoints.length > 1,
                    color: AppColors.accentEmerald.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (weightedPoints.length == 1) ...[
          const SizedBox(height: 6),
          Text(
            'Log 2+ sessions to chart your progression trend.',
            style: AppTypography.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _AnatomyBreakdown extends StatelessWidget {
  const _AnatomyBreakdown({required this.weights});

  final List<ExerciseMuscleWeight> weights;

  @override
  Widget build(BuildContext context) {
    final sorted = [...weights]..sort((a, b) {
        final byRole = a.role.index.compareTo(b.role.index);
        if (byRole != 0) return byRole;
        return b.weightFactor.compareTo(a.weightFactor);
      });

    if (sorted.isEmpty) {
      return Text(
        'No muscle weight mappings configured.',
        style: AppTypography.bodySmall,
      );
    }

    return Column(
      children: List.generate(sorted.length, (i) {
        final mw = sorted[i];
        final isPrimary = mw.role == MuscleRole.primary;
        final accent = isPrimary
            ? AppColors.accentEmerald
            : AppColors.accentCyan;
        final name =
            AnatomyIds.subMuscleDisplayNames[mw.subMuscleId] ?? mw.subMuscleId;

        return Padding(
          padding: EdgeInsets.only(bottom: i == sorted.length - 1 ? 0 : 10),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(fontSize: 13),
                    ),
                    Text(
                      isPrimary ? 'Primary mover' : 'Secondary synergist',
                      style: AppTypography.bodySmall.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: AppColors.surfaceHighest),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: mw.weightFactor.clamp(0.0, 1.0),
                          child: ColoredBox(color: accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 36,
                child: Text(
                  '${mw.weightFactor.toStringAsFixed(1)}×',
                  textAlign: TextAlign.right,
                  style: AppTypography.metricSmall(color: accent),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.point,
    required this.weightUnit,
  });

  final ExerciseProgressPoint point;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(point.date);
    final weightStr =
        UnitConverter.formatWeight(point.topSetWeightKg, weightUnit);
    final e1rmStr = point.bestE1rmKg > 0
        ? UnitConverter.formatWeight(point.bestE1rmKg, weightUnit)
        : '—';
    final volumeStr =
        UnitConverter.formatVolume(point.totalVolumeKg, weightUnit);

    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  point.sessionName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(dateStr, style: AppTypography.bodySmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '$weightStr × ${point.topSetReps}${point.isPerArm ? '/arm' : ''}',
                      style: AppTypography.metricSmall(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (point.topSetRpe != null)
                      RpeBadge(rpe: point.topSetRpe!, compact: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                e1rmStr,
                style: AppTypography.metricMedium(
                  color: point.bestE1rmKg > 0
                      ? AppColors.accentEmerald
                      : AppColors.textMuted,
                ).copyWith(fontSize: 15),
              ),
              Text(
                'e1RM',
                style: AppTypography.labelSmall.copyWith(
                  fontSize: 9.5,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${point.workingSetCount} sets • $volumeStr',
                style: AppTypography.metricSmall(
                  color: AppColors.textSecondary,
                ).copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
