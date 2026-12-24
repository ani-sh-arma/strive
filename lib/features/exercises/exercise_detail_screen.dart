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

/// Detail view for a single exercise featuring an estimated 1-rep max
/// `LineChart`, muscles worked breakdown, form tips, session history, and a
/// quick-start CTA.
class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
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
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.canvas,
          title: const Text('Exercise'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ObsidianCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fitness_center_outlined,
                    color: AppColors.inkMuted,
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
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
                    ),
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
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        title: Text(
          resolvedExercise.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              MetricPill(
                label: 'Equipment',
                value: _equipmentLabel(resolvedExercise.equipment),
              ),
              MetricPill(
                label: 'Movement',
                value: _patternLabel(resolvedExercise.movementPattern),
              ),
              if (resolvedExercise.isUnilateral)
                const MetricPill(
                  label: 'Load',
                  value: 'Each side',
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderSubtle),
          StatStrip(
            padding: const EdgeInsets.symmetric(vertical: 14),
            crossAxisAlignment: CrossAxisAlignment.center,
            items: [
              StatStripItem(
                label: 'Est. 1-rep max',
                value: bestPoint != null && bestPoint.bestE1rmKg > 0
                    ? UnitConverter.formatWeight(bestPoint.bestE1rmKg, unit)
                    : '—',
                valueColor: bestPoint != null && bestPoint.bestE1rmKg > 0
                    ? AppColors.sageMint
                    : AppColors.ink,
              ),
              StatStripItem(
                label: 'Top set',
                value: bestPoint != null && bestPoint.topSetReps > 0
                    ? '${UnitConverter.formatWeight(bestPoint.topSetWeightKg, unit, includeUnit: false)} × ${bestPoint.topSetReps}'
                    : '—',
              ),
              StatStripItem(
                label: 'Sessions',
                value: '${progress.length}',
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: 22),
          const PlainSectionHeader(title: 'Est. 1-rep max trend'),
          const SizedBox(height: 2),
          Text(
            'Estimated max lift in ${unit.symbol} from your logged sets',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
            borderRadius: 16,
            child: _ProgressChartCardBody(
              points: progress,
              weightUnit: unit,
            ),
          ),
          const SizedBox(height: 24),
          const PlainSectionHeader(title: 'Muscles worked'),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 16,
            child: _MusclesWorkedBreakdown(
              weights: resolvedExercise.muscleWeights,
            ),
          ),
          if (resolvedExercise.instructions.isNotEmpty) ...[
            const SizedBox(height: 24),
            const PlainSectionHeader(title: 'Form tips'),
            const SizedBox(height: 10),
            ObsidianCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Text(
                resolvedExercise.instructions,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const PlainSectionHeader(title: 'Past sessions'),
          const SizedBox(height: 6),
          if (reverseProgress.isEmpty)
            ObsidianCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Text(
                'Log a set of ${resolvedExercise.name} to see your session history here.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            )
          else
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.borderSubtle, width: 1),
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < reverseProgress.length; i++)
                    _HistoryRow(
                      point: reverseProgress[i],
                      weightUnit: unit,
                      showDivider: i < reverseProgress.length - 1,
                    ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.canvas,
          border: Border(
            top: BorderSide(color: AppColors.borderSubtle, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: GradientAccentButton(
              label: 'Start with this exercise',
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
        EquipmentType.ezBar => 'EZ bar',
        EquipmentType.smithMachine => 'Smith machine',
        EquipmentType.other => 'Other',
      };

  static String _patternLabel(MovementPattern p) => switch (p) {
        MovementPattern.horizontalPush => 'Push (flat)',
        MovementPattern.horizontalPull => 'Row',
        MovementPattern.verticalPush => 'Press (overhead)',
        MovementPattern.verticalPull => 'Pulldown / pull-up',
        MovementPattern.hinge => 'Hip hinge',
        MovementPattern.squat => 'Squat',
        MovementPattern.lunge => 'Lunge',
        MovementPattern.carry => 'Carry',
        MovementPattern.isolation => 'Single-joint',
        MovementPattern.core => 'Core',
        MovementPattern.calfRaise => 'Calf raise',
      };
}

class _ProgressChartCardBody extends StatelessWidget {
  const _ProgressChartCardBody({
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
        height: 148,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Log a set with weight to see your progress chart.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.inkSecondary,
          ),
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

    final xStep =
        weightedPoints.length > 6 ? (weightedPoints.length / 4).ceil() : 1;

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
                  getTooltipColor: (_) => AppColors.surfaceControl,
                  tooltipRoundedRadius: 10,
                  tooltipBorder:
                      const BorderSide(color: AppColors.borderStrong),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final idx =
                          spot.x.round().clamp(0, weightedPoints.length - 1);
                      final point = weightedPoints[idx];
                      final dateStr = DateFormat('MMM d').format(point.date);
                      final maxStr = UnitConverter.formatWeight(
                        point.bestE1rmKg,
                        weightUnit,
                      );
                      final topSetStr =
                          '${UnitConverter.formatWeight(point.topSetWeightKg, weightUnit, includeUnit: false)} × ${point.topSetReps}';
                      return LineTooltipItem(
                        '$dateStr\nEst. 1-rep max $maxStr ($topSetStr)',
                        AppTypography.metricSmall(
                          color: AppColors.ink,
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
                          color: AppColors.inkMuted,
                        ).copyWith(fontSize: 10),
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
                      if (idx % xStep != 0 &&
                          idx != weightedPoints.length - 1) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          DateFormat('M/d').format(weightedPoints[idx].date),
                          style: AppTypography.metricSmall(
                            color: AppColors.inkMuted,
                          ).copyWith(fontSize: 10),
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
                  color: AppColors.sageMint,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) =>
                        FlDotCirclePainter(
                      radius: index == weightedPoints.length - 1 ? 4.2 : 3.0,
                      color: AppColors.sageMint,
                      strokeWidth: 1.5,
                      strokeColor: AppColors.surface,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: weightedPoints.length > 1,
                    color: AppColors.sageMint.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (weightedPoints.length == 1) ...[
          const SizedBox(height: 6),
          Text(
            'Log 2 or more sessions to see your trend line.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _MusclesWorkedBreakdown extends StatelessWidget {
  const _MusclesWorkedBreakdown({required this.weights});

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
        'No muscles assigned yet.',
        style: AppTypography.bodySmall.copyWith(color: AppColors.inkSecondary),
      );
    }

    return Column(
      children: List.generate(sorted.length, (i) {
        final mw = sorted[i];
        final isPrimary = mw.role == MuscleRole.primary;
        final accent = isPrimary ? AppColors.sageMint : AppColors.focusBlue;
        final name =
            AnatomyIds.subMuscleDisplayNames[mw.subMuscleId] ?? mw.subMuscleId;
        final shareLabel = isPrimary ? 'Main' : 'Helper';

        return Padding(
          padding: EdgeInsets.only(bottom: i == sorted.length - 1 ? 0 : 12),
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
                      style: AppTypography.titleSmall,
                    ),
                    Text(
                      isPrimary ? 'Main muscle' : 'Helper muscle',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                        fontSize: 11.5,
                      ),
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
                        const ColoredBox(color: AppColors.surfaceControl),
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
                width: 48,
                child: Text(
                  shareLabel,
                  textAlign: TextAlign.right,
                  style: AppTypography.labelSmall.copyWith(
                    color: isPrimary ? AppColors.sageMint : AppColors.inkMuted,
                  ),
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
    required this.showDivider,
  });

  final ExerciseProgressPoint point;
  final WeightUnit weightUnit;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(point.date);
    final weightStr =
        UnitConverter.formatWeight(point.topSetWeightKg, weightUnit);
    final maxStr = point.bestE1rmKg > 0
        ? UnitConverter.formatWeight(point.bestE1rmKg, weightUnit)
        : '—';
    final volumeStr =
        UnitConverter.formatVolume(point.totalVolumeKg, weightUnit);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
                  Text(
                    dateStr,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '$weightStr × ${point.topSetReps}${point.isPerArm ? ' each side' : ''}',
                        style: AppTypography.metricSmall(
                          color: AppColors.ink,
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
                  maxStr,
                  style: AppTypography.metricMedium(
                    color: point.bestE1rmKg > 0
                        ? AppColors.sageMint
                        : AppColors.inkMuted,
                  ).copyWith(fontSize: 15),
                ),
                Text(
                  'Est. 1-rep max',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${point.workingSetCount} sets, $volumeStr',
                  style: AppTypography.metricSmall(
                    color: AppColors.inkSecondary,
                  ).copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
