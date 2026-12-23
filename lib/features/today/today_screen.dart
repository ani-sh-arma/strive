import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app_brand.dart';
import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/body_composition_engine.dart';
import '../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/nutrition_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../body_metrics/body_metrics_providers.dart';
import '../cardio/cardio_providers.dart';
import '../nutrition/nutrition_providers.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rank = ref.watch(rankProgressProvider);
    final activeSession = ref.watch(activeWorkoutSessionProvider);
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
    final routines = ref.watch(routinesProvider).valueOrNull ?? const [];
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final subStats = ref.watch(subMuscleStatsProvider);
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final readiness = ref.watch(dailyReadinessProvider);
    final nutrition = ref.watch(todayNutritionSummaryProvider);
    final bodySummary = ref.watch(bodyCompositionSummaryProvider);
    final cardioSummary = ref.watch(weeklyCardioSummaryProvider);

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final recentCompleted = sessions
        .where((s) => !s.isActive)
        .toList()
      ..sort((a, b) => (b.endedAt ?? b.startedAt).compareTo(a.endedAt ?? a.startedAt));

    final weekSessions = recentCompleted.where((s) {
      final t = s.endedAt ?? s.startedAt;
      return !t.isBefore(weekAgo);
    });
    final weekSets = weekSessions.fold<int>(
      0,
      (sum, s) => sum + s.completedWorkingSetCount,
    );
    final weekVolumeKg = weekSessions.fold<double>(
      0.0,
      (sum, s) => sum + s.totalVolumeLoadKg,
    );

    final coveredGroups =
        groupStats.where((g) => g.effectiveWeeklySets > 0.001).length;
    final zeroSubMuscles = subStats.values
        .where((s) => s.status == VolumeStatus.zero)
        .toList()
      ..sort((a, b) => a.muscleGroupId.compareTo(b.muscleGroupId));
    final zeroGroups = groupStats
        .where((g) => g.effectiveWeeklySets <= 0.001)
        .toList();

    final exerciseMap = {for (final e in exercises) e.id: e};

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              sliver: SliverList.list(
                children: [
                  _TopBrandRow(
                    onSettingsTap: () => context.push('/settings'),
                  ),
                  const SizedBox(height: 16),
                  _RankHeroBanner(rank: rank),
                  const SizedBox(height: 16),
                  if (activeSession != null)
                    _ResumeWorkoutCard(
                      session: activeSession,
                      weightUnit: prefs.weightUnit,
                      onResume: () async {
                        final live =
                            ref.read(activeWorkoutControllerProvider).session;
                        if (live == null) {
                          await ref
                              .read(activeWorkoutControllerProvider.notifier)
                              .resumeSession(activeSession);
                        }
                        if (context.mounted) {
                          await context.push('/workout/active');
                        }
                      },
                    )
                  else
                    GradientAccentButton(
                      label: 'Start workout',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () async {
                        await ref
                            .read(activeWorkoutControllerProvider.notifier)
                            .startEmptyWorkout();
                        if (context.mounted) {
                          await context.push('/workout/active');
                        }
                      },
                    ),
                  const SizedBox(height: 16),
                  _HealthOsSummaryCard(
                    readiness: readiness,
                    nutrition: nutrition,
                    bodySummary: bodySummary,
                    cardioSummary: cardioSummary,
                    weightUnit: prefs.weightUnit,
                    onOpenHealthOs: () => context.push('/health'),
                    onOpenNutrition: () => context.push('/health/nutrition'),
                    onOpenBody: () => context.push('/health/body-metrics'),
                    onOpenCardio: () => context.push('/health/cardio'),
                  ),
                  if (routines.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    SectionHeader(
                      title: 'Quick start',
                      subtitle: 'Jump straight into a split',
                      actionLabel: 'All routines',
                      onAction: () => context.go('/train'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 148,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: routines.length.clamp(0, 6),
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final routine = routines[index];
                          final targetGroups = <String>{};
                          for (final item in routine.exercises) {
                            final ex = exerciseMap[item.exerciseId];
                            if (ex == null) continue;
                            for (final mw in ex.primaryWeights) {
                              final g =
                                  AnatomyIds.subMuscleToGroup[mw.subMuscleId];
                              if (g != null) targetGroups.add(g);
                            }
                          }
                          return _QuickRoutineCard(
                            routine: routine,
                            muscleLabels: targetGroups
                                .take(3)
                                .map((id) => AnatomyIds.groupDisplayNames[id] ?? id)
                                .toList(),
                            onTap: () async {
                              await ref
                                  .read(activeWorkoutControllerProvider.notifier)
                                  .startFromRoutine(routine);
                              if (context.mounted) {
                                await context.push('/workout/active');
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _BlindSpotAlertCard(
                    zeroGroups: zeroGroups
                        .map((g) => g.muscleGroupId)
                        .toList(growable: false),
                    zeroSubMuscleCount: zeroSubMuscles.length,
                    onInspectBodyMap: () => context.go('/body-map'),
                    onOpenAudit: () => context.go('/audit'),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(
                    title: 'This week',
                    subtitle: '7-day rolling training snapshot',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SnapshotMetricTile(
                          label: 'Sets completed',
                          value: weekSets.toString(),
                          icon: Icons.check_circle_outline_rounded,
                          accent: AppColors.accentEmerald,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SnapshotMetricTile(
                          label: 'Muscle coverage',
                          value: '$coveredGroups/11',
                          icon: Icons.accessibility_new_rounded,
                          accent: coveredGroups == 11
                              ? AppColors.accentEmerald
                              : AppColors.accentCyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SnapshotMetricTile(
                          label: 'Total volume',
                          value: UnitConverter.formatVolume(
                            weekVolumeKg,
                            prefs.weightUnit,
                            compact: true,
                          ),
                          icon: Icons.fitness_center_rounded,
                          accent: AppColors.accentCyan,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SnapshotMetricTile(
                          label: 'Active streak',
                          value: '${rank.streakWeeks}w',
                          icon: Icons.local_fire_department_rounded,
                          accent: AppColors.accentAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: 'Recent workouts',
                    actionLabel: recentCompleted.isNotEmpty ? 'History' : null,
                    onAction: recentCompleted.isNotEmpty
                        ? () => context.go('/profile')
                        : null,
                  ),
                  const SizedBox(height: 10),
                  if (recentCompleted.isEmpty)
                    ObsidianCard(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: const Icon(
                              Icons.bolt_rounded,
                              color: AppColors.accentEmerald,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No workouts logged yet',
                                  style: AppTypography.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Log your first session to light up the 3D muscle heatmap.',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...recentCompleted.take(4).map(
                          (session) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _RecentSessionTile(
                              session: session,
                              weightUnit: prefs.weightUnit,
                              onTap: () => context.go('/profile'),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBrandRow extends StatelessWidget {
  const _TopBrandRow({required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, MMM d').format(DateTime.now());
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dateStr, style: AppTypography.bodySmall),
              const SizedBox(height: 2),
              Text(AppBrand.name, style: AppTypography.displayMedium),
            ],
          ),
        ),
        IconButton(
          onPressed: onSettingsTap,
          tooltip: 'Settings',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceBase,
            side: const BorderSide(color: AppColors.borderSubtle),
          ),
          icon: const Icon(
            Icons.tune_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _RankHeroBanner extends StatelessWidget {
  const _RankHeroBanner({required this.rank});

  final RankProgress rank;

  Color get _tierColor => switch (rank.tier) {
        RankTier.bronze => AppColors.rankBronze,
        RankTier.silver => AppColors.rankSilver,
        RankTier.gold => AppColors.rankGold,
        RankTier.platinum => AppColors.rankPlatinum,
        RankTier.diamond => AppColors.rankDiamond,
        RankTier.obsidian => AppColors.rankObsidian,
        RankTier.apex => AppColors.rankApex,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.rankObsidian,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.14),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.all(1),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppGradients.obsidianHero,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppGradients.rankObsidian,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${rank.tier.displayName} • Lvl ${rank.level}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headlineMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: _tierColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${rank.totalXp} total XP',
                        style: AppTypography.metricSmall(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: rank.xpBoostPercent > 0
                        ? AppGradients.moltenAmber
                        : null,
                    color: rank.xpBoostPercent > 0
                        ? null
                        : AppColors.surfaceHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: rank.xpBoostPercent > 0
                            ? AppColors.oledBackground
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '+${rank.xpBoostPercent}% Boost',
                        style: AppTypography.metricSmall(
                          color: rank.xpBoostPercent > 0
                              ? AppColors.oledBackground
                              : AppColors.textSecondary,
                        ).copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 7,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: AppColors.surfaceHighest),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: rank.levelProgress.clamp(0.03, 1.0),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppGradients.kineticEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${rank.currentXp} / ${rank.xpForNextLevel} XP to Lvl ${rank.level + 1}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.metricSmall(
                      color: AppColors.textSecondary,
                    ).copyWith(fontSize: 11.5),
                  ),
                ),
                if (rank.nextTier != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Next: ${rank.nextTier!.displayName}',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.accentCyan,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumeWorkoutCard extends StatelessWidget {
  const _ResumeWorkoutCard({
    required this.session,
    required this.weightUnit,
    required this.onResume,
  });

  final WorkoutSession session;
  final WeightUnit weightUnit;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      borderColor: AppColors.accentEmerald.withValues(alpha: 0.55),
      color: AppColors.accentEmerald.withValues(alpha: 0.08),
      onTap: onResume,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppGradients.kineticEmerald,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: AppColors.textOnAccent,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Session in progress',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.accentEmerald,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(session.name, style: AppTypography.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${session.completedWorkingSetCount} sets • ${UnitConverter.formatVolume(session.totalVolumeLoadKg, weightUnit)}',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.accentEmerald,
          ),
        ],
      ),
    );
  }
}

class _HealthOsSummaryCard extends StatelessWidget {
  const _HealthOsSummaryCard({
    required this.readiness,
    required this.nutrition,
    required this.bodySummary,
    required this.cardioSummary,
    required this.weightUnit,
    required this.onOpenHealthOs,
    required this.onOpenNutrition,
    required this.onOpenBody,
    required this.onOpenCardio,
  });

  final DailyReadinessScore readiness;
  final DailyNutritionSummary nutrition;
  final BodyCompositionSummary bodySummary;
  final WeeklyCardioSummary cardioSummary;
  final WeightUnit weightUnit;
  final VoidCallback onOpenHealthOs;
  final VoidCallback onOpenNutrition;
  final VoidCallback onOpenBody;
  final VoidCallback onOpenCardio;

  Color get _readinessAccent => switch (readiness.band) {
        ReadinessBand.peak => AppColors.accentEmerald,
        ReadinessBand.ready => AppColors.accentCyan,
        ReadinessBand.moderate => AppColors.accentAmber,
        ReadinessBand.recover => AppColors.accentCoral,
      };

  String _formatStepsCompact(int steps) {
    if (steps >= 1000) {
      final k = steps / 1000.0;
      return '${k.toStringAsFixed(1)}k';
    }
    return steps.toString();
  }

  @override
  Widget build(BuildContext context) {
    final trendWeight = bodySummary.latestSmoothedWeightKg != null
        ? UnitConverter.formatWeight(
            bodySummary.latestSmoothedWeightKg!,
            weightUnit,
            decimals: 1,
          )
        : '--';

    return ObsidianCard(
      key: const Key('today_health_os_card'),
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_border_rounded,
                size: 16,
                color: AppColors.accentCyan,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Health OS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: onOpenHealthOs,
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.chevron_right_rounded, size: 16),
                iconAlignment: IconAlignment.end,
                label: const Text('Open Health OS'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HealthMiniMetric(
                  label: 'Readiness',
                  value: readiness.score.toString(),
                  accent: _readinessAccent,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _HealthMiniMetric(
                  label: 'Protein',
                  value: '${nutrition.totalProteinG.round()}g',
                  accent: AppColors.accentEmerald,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _HealthMiniMetric(
                  label: 'Trend',
                  value: trendWeight,
                  accent: AppColors.accentCyan,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _HealthMiniMetric(
                  label: 'Steps',
                  value: _formatStepsCompact(cardioSummary.todaySteps),
                  accent: AppColors.accentAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _HealthQuickChip(
                  label: 'Nutrition',
                  icon: Icons.restaurant_rounded,
                  onTap: onOpenNutrition,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HealthQuickChip(
                  label: 'Body',
                  icon: Icons.monitor_weight_outlined,
                  onTap: onOpenBody,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HealthQuickChip(
                  label: 'Cardio',
                  icon: Icons.directions_run_rounded,
                  onTap: onOpenCardio,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HealthMiniMetric extends StatelessWidget {
  const _HealthMiniMetric({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricSmall(color: accent)
                .copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _HealthQuickChip extends StatelessWidget {
  const _HealthQuickChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surfaceHighest.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textPrimary,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickRoutineCard extends StatelessWidget {
  const _QuickRoutineCard({
    required this.routine,
    required this.muscleLabels,
    required this.onTap,
  });

  final WorkoutRoutine routine;
  final List<String> muscleLabels;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
      child: ObsidianCard(
        padding: const EdgeInsets.all(13),
        borderRadius: 16,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    routine.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleSmall,
                  ),
                ),
                const Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.accentEmerald,
                  size: 19,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${routine.exercises.length} exercises • ${routine.totalTargetSets} sets',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metricSmall(color: AppColors.textSecondary)
                  .copyWith(fontSize: 11.5),
            ),
            const Spacer(),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: muscleLabels
                  .map(
                    (label) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        label,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlindSpotAlertCard extends StatelessWidget {
  const _BlindSpotAlertCard({
    required this.zeroGroups,
    required this.zeroSubMuscleCount,
    required this.onInspectBodyMap,
    required this.onOpenAudit,
  });

  final List<String> zeroGroups;
  final int zeroSubMuscleCount;
  final VoidCallback onInspectBodyMap;
  final VoidCallback onOpenAudit;

  @override
  Widget build(BuildContext context) {
    final allCovered = zeroSubMuscleCount == 0;
    final accent = allCovered ? AppColors.accentEmerald : AppColors.accentAmber;

    return ObsidianCard(
      borderColor: accent.withValues(alpha: 0.42),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  allCovered
                      ? Icons.verified_rounded
                      : Icons.warning_amber_rounded,
                  color: accent,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allCovered
                          ? 'Zero blind spots this week'
                          : '$zeroSubMuscleCount sub-muscle blind spots',
                      style: AppTypography.titleSmall,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      allCovered
                          ? 'Every head across all 11 muscle groups has weekly volume.'
                          : zeroGroups.isNotEmpty
                              ? '${zeroGroups.length} major groups at 0 sets this week.'
                              : 'Some secondary heads still have 0 direct or synergist sets.',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (zeroGroups.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: zeroGroups
                  .take(6)
                  .map(
                    (id) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.zeroSets.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.accentAmber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        AnatomyIds.groupDisplayNames[id] ?? id,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textPrimary,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onInspectBodyMap,
                  icon: const Icon(Icons.accessibility_new_rounded, size: 16),
                  label: const Text('Body map'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenAudit,
                  icon: const Icon(Icons.fact_check_rounded, size: 16),
                  label: const Text('Run audit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SnapshotMetricTile extends StatelessWidget {
  const _SnapshotMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 16, color: accent),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTypography.metricLarge(color: AppColors.textPrimary)
                .copyWith(fontSize: 24),
          ),
        ],
      ),
    );
  }
}

class _RecentSessionTile extends StatelessWidget {
  const _RecentSessionTile({
    required this.session,
    required this.weightUnit,
    required this.onTap,
  });

  final WorkoutSession session;
  final WeightUnit weightUnit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEE, MMM d').format(session.endedAt ?? session.startedAt);
    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.accentEmerald,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.name, style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '$date • ${UnitConverter.formatDuration(session.duration)}',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${session.completedWorkingSetCount} sets',
                style: AppTypography.metricSmall(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                UnitConverter.formatVolume(
                  session.totalVolumeLoadKg,
                  weightUnit,
                  compact: true,
                ),
                style: AppTypography.metricSmall(color: AppColors.textMuted)
                    .copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
