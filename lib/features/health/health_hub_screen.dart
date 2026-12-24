import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/body_composition_engine.dart';
import '../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/nutrition_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../body_metrics/body_metrics_providers.dart';
import '../cardio/cardio_providers.dart';
import '../cardio/widgets/readiness_checkin_sheet.dart';
import '../nutrition/nutrition_providers.dart';

/// Unified holistic Fitness OS hub combining daily readiness, nutrition,
/// body composition, and cardio/activity into one OLED dashboard.
class HealthHubScreen extends ConsumerWidget {
  const HealthHubScreen({super.key});

  Future<void> _openCheckinSheet(BuildContext context) async {
    final result = await ReadinessCheckinSheet.show(context);
    if (result == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.stepGoalXpAwarded
              ? 'Readiness updated, +${ReadinessAndCardioEngine.dailyStepGoalXp} XP step goal!'
              : 'Readiness check-in saved.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final readiness = ref.watch(dailyReadinessProvider);
    final nutrition = ref.watch(todayNutritionSummaryProvider);
    final proteinStreakDays = ref.watch(proteinStreakDaysProvider);
    final bodySummary = ref.watch(bodyCompositionSummaryProvider);
    final cardioSummary = ref.watch(weeklyCardioSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Daily habits'),
        actions: [
          IconButton(
            tooltip: 'Readiness check-in',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _openCheckinSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _DailyReadinessHeroCard(
            readiness: readiness,
            onTap: () => context.push('/health/cardio'),
          ),
          const SizedBox(height: 14),
          _NutritionSummaryCard(
            summary: nutrition,
            streakDays: proteinStreakDays,
            energyUnit: prefs.energyUnit,
            onTap: () => context.push('/health/nutrition'),
          ),
          const SizedBox(height: 14),
          _BodyCompositionCard(
            summary: bodySummary,
            weightUnit: prefs.weightUnit,
            onTap: () => context.push('/health/body-metrics'),
          ),
          const SizedBox(height: 14),
          _CardioActivityCard(
            summary: cardioSummary,
            distanceUnit: prefs.distanceUnit,
            onTap: () => context.push('/health/cardio'),
          ),
        ],
      ),
    );
  }
}

class _DailyReadinessHeroCard extends StatelessWidget {
  const _DailyReadinessHeroCard({
    required this.readiness,
    required this.onTap,
  });

  final DailyReadinessScore readiness;
  final VoidCallback onTap;

  Color get _bandColor => switch (readiness.band) {
        ReadinessBand.peak => AppColors.accentEmerald,
        ReadinessBand.ready => AppColors.accentCyan,
        ReadinessBand.moderate => AppColors.accentAmber,
        ReadinessBand.recover => AppColors.accentCoral,
      };

  @override
  Widget build(BuildContext context) {
    final accent = _bandColor;
    return ObsidianCard(
      key: const Key('health_hub_readiness_card'),
      useHeroGradient: false,
      borderColor: AppColors.borderSubtle,
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Daily check-in',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Text(
                  readiness.band.displayName,
                  style: AppTypography.labelSmall.copyWith(
                    color: accent,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                readiness.score.toString(),
                style: AppTypography.metricLarge(color: accent)
                    .copyWith(fontSize: 36, height: 1.0),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '/ 100',
                  style: AppTypography.metricSmall(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        readiness.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        readiness.guidance,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              MetricPill(
                label: 'Muscles',
                value: '${readiness.muscleRecoveryComponent.round()}%',
                accentColor: AppColors.accentCyan,
                backgroundColor: AppColors.canvas.withValues(alpha: 0.45),
              ),
              if (readiness.sleepComponent != null)
                MetricPill(
                  label: 'Sleep',
                  value: '${readiness.sleepComponent!.round()}%',
                  accentColor: AppColors.accentEmerald,
                  backgroundColor:
                      AppColors.canvas.withValues(alpha: 0.45),
                ),
              if (readiness.hrvComponent != null)
                MetricPill(
                  label: 'HRV',
                  value: '${readiness.hrvComponent!.round()}%',
                  accentColor: AppColors.accentViolet,
                  backgroundColor:
                      AppColors.canvas.withValues(alpha: 0.45),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NutritionSummaryCard extends StatelessWidget {
  const _NutritionSummaryCard({
    required this.summary,
    required this.streakDays,
    required this.energyUnit,
    required this.onTap,
  });

  final DailyNutritionSummary summary;
  final int streakDays;
  final EnergyUnit energyUnit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final consumed = UnitConverter.formatEnergy(
      summary.totalCaloriesKcal,
      energyUnit,
      includeUnit: false,
    );
    final target = UnitConverter.formatEnergy(
      summary.targets.caloriesKcal,
      energyUnit,
    );
    final proteinCurrent = summary.totalProteinG.round();
    final proteinTarget = summary.targets.proteinG.round();
    final waterL = (summary.waterMl / 1000.0).toStringAsFixed(1);
    final waterTargetL = (summary.targets.waterMl / 1000.0).toStringAsFixed(1);

    return ObsidianCard(
      key: const Key('health_hub_nutrition_card'),
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ModuleIconBadge(
                icon: Icons.restaurant_rounded,
                accent: AppColors.accentEmerald,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Food & water',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              if (streakDays > 0) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.accentAmber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 12,
                        color: AppColors.accentAmber,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${streakDays}d streak',
                        style: AppTypography.metricSmall(
                          color: AppColors.accentAmber,
                        ).copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                consumed,
                style: AppTypography.metricLarge(color: AppColors.textPrimary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '/ $target',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metricSmall(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ProgressBarRow(
            label: 'Protein',
            valueText: '${proteinCurrent}g / ${proteinTarget}g',
            progress: summary.proteinProgress,
            color: AppColors.accentEmerald,
          ),
          const SizedBox(height: 10),
          _ProgressBarRow(
            label: 'Hydration',
            valueText: '$waterL / $waterTargetL L',
            progress: summary.waterProgress,
            color: AppColors.accentCyan,
          ),
        ],
      ),
    );
  }
}

class _BodyCompositionCard extends StatelessWidget {
  const _BodyCompositionCard({
    required this.summary,
    required this.weightUnit,
    required this.onTap,
  });

  final BodyCompositionSummary summary;
  final WeightUnit weightUnit;
  final VoidCallback onTap;

  String? _formatWeeklyRate() {
    final rateKg = summary.weeklyRateKg;
    if (rateKg == null) return null;
    final converted = UnitConverter.fromCanonicalKg(rateKg, weightUnit);
    final sign = converted > 0.005 ? '+' : '';
    final formatted = converted.abs() < 0.05
        ? '0.0'
        : converted.toStringAsFixed(1);
    return '$sign$formatted ${weightUnit.symbol}/wk';
  }

  @override
  Widget build(BuildContext context) {
    final smoothedKg = summary.latestSmoothedWeightKg;
    final trendLabel = smoothedKg != null
        ? UnitConverter.formatWeight(smoothedKg, weightUnit, decimals: 1)
        : 'No weigh-ins yet';
    final rateText = _formatWeeklyRate();
    final bodyFat = summary.latestBodyFatPercent;

    return ObsidianCard(
      key: const Key('health_hub_body_card'),
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ModuleIconBadge(
                icon: Icons.monitor_weight_outlined,
                accent: AppColors.accentCyan,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Body weight',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7-day weight trend',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trendLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: smoothedKg != null
                          ? AppTypography.metricLarge(
                              color: AppColors.textPrimary,
                            )
                          : AppTypography.titleMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                    ),
                  ],
                ),
              ),
              if (rateText != null) ...[
                const SizedBox(width: 8),
                _RateBadge(
                  text: rateText,
                  rateKg: summary.weeklyRateKg!,
                ),
              ],
            ],
          ),
          if (bodyFat != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                MetricPill(
                  label: 'Body fat',
                  value: '${bodyFat.toStringAsFixed(1)}%',
                  accentColor: AppColors.accentViolet,
                ),
                if (summary.estimatedLeanMassKg != null)
                  MetricPill(
                    label: 'Lean mass',
                    value: UnitConverter.formatWeight(
                      summary.estimatedLeanMassKg!,
                      weightUnit,
                      decimals: 1,
                    ),
                    accentColor: AppColors.accentEmerald,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CardioActivityCard extends StatelessWidget {
  const _CardioActivityCard({
    required this.summary,
    required this.distanceUnit,
    required this.onTap,
  });

  final WeeklyCardioSummary summary;
  final DistanceUnit distanceUnit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.decimalPattern();
    final stepsText = numberFormat.format(summary.todaySteps);
    final goalText = numberFormat.format(summary.todayStepGoal);
    final distanceText = UnitConverter.formatDistance(
      summary.totalDistanceKm,
      distanceUnit,
      decimals: 1,
    );

    return ObsidianCard(
      key: const Key('health_hub_cardio_card'),
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ModuleIconBadge(
                icon: Icons.directions_run_rounded,
                accent: AppColors.accentAmber,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cardio & sleep',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CompactMetricStat(
                  label: 'Zone 2',
                  value: '${summary.zone2Minutes} min',
                  accent: AppColors.accentEmerald,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactMetricStat(
                  label: 'HIIT',
                  value: '${summary.hiitMinutes} min',
                  accent: AppColors.accentCoral,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactMetricStat(
                  label: 'Distance',
                  value: distanceText,
                  accent: AppColors.accentCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ProgressBarRow(
            label: "Today's steps",
            valueText: '$stepsText / $goalText',
            progress: summary.stepProgress,
            color: summary.isStepGoalMet
                ? AppColors.accentEmerald
                : AppColors.accentAmber,
          ),
        ],
      ),
    );
  }
}

class _ModuleIconBadge extends StatelessWidget {
  const _ModuleIconBadge({
    required this.icon,
    required this.accent,
  });

  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Icon(icon, size: 18, color: accent),
    );
  }
}

class _ProgressBarRow extends StatelessWidget {
  const _ProgressBarRow({
    required this.label,
    required this.valueText,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: AppTypography.metricSmall(color: AppColors.textPrimary)
                  .copyWith(fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 7,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.surfaceHighest),
                if (clamped > 0)
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: clamped.clamp(0.02, 1.0),
                    child: ColoredBox(color: color),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({
    required this.text,
    required this.rateKg,
  });

  final String text;
  final double rateKg;

  @override
  Widget build(BuildContext context) {
    final color = rateKg.abs() < 0.05
        ? AppColors.textSecondary
        : (rateKg < 0 ? AppColors.accentCyan : AppColors.accentAmber);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: AppTypography.metricSmall(color: color).copyWith(fontSize: 11.5),
      ),
    );
  }
}

class _CompactMetricStat extends StatelessWidget {
  const _CompactMetricStat({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricMedium(color: accent)
                .copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
