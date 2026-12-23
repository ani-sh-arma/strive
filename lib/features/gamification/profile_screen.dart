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
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/strength_analytics_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../quests/widgets/weekly_quests_card.dart';
import 'analytics_providers.dart';
import 'widgets/consistency_heatmap_card.dart';
import 'widgets/weekly_volume_trend_chart.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rank = ref.watch(rankProgressProvider);
    final xpEvents = ref.watch(xpEventsProvider).valueOrNull ?? const [];
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final deloadAlerts = ref.watch(deloadAlertsProvider);
    final selectedWeeks = ref.watch(selectedVolumeWeeksProvider);
    final weeklyBuckets = ref.watch(weeklyVolumeBucketsProvider(selectedWeeks));
    final consistencyHeatmap = ref.watch(consistencyHeatmapProvider);

    final completedSessions = sessions
        .where((s) => !s.isActive)
        .toList()
      ..sort((a, b) => (b.endedAt ?? b.startedAt).compareTo(a.endedAt ?? a.startedAt));

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Profile', style: AppTypography.displayMedium),
                ),
                IconButton(
                  onPressed: () => context.push('/share'),
                  tooltip: 'Share & export',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceBase,
                    side: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  icon: const Icon(
                    Icons.share_outlined,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => context.push('/settings'),
                  tooltip: 'Settings',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceBase,
                    side: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _RankProgressionCard(rank: rank),
            if (deloadAlerts.isNotEmpty) ...[
              const SizedBox(height: 16),
              _DeloadAlertsBanner(alerts: deloadAlerts),
            ],
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Weekly volume distribution',
              subtitle: 'Effective sets across all 11 muscle groups',
            ),
            const SizedBox(height: 10),
            ObsidianCard(
              padding: const EdgeInsets.fromLTRB(12, 18, 14, 12),
              borderRadius: 18,
              child: _VolumeBarChart(groupStats: groupStats),
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: 'XP ledger',
              subtitle: 'Recent rank progression events',
            ),
            const SizedBox(height: 10),
            if (xpEvents.isEmpty)
              ObsidianCard(
                child: Text(
                  'Complete working sets to start earning XP and climb from Bronze to Apex.',
                  style: AppTypography.bodySmall,
                ),
              )
            else
              ObsidianCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: xpEvents.take(6).map((event) {
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        _xpIcon(event.type),
                        size: 18,
                        color: AppColors.accentEmerald,
                      ),
                      title: Text(
                        event.description,
                        style: AppTypography.titleSmall.copyWith(fontSize: 13),
                      ),
                      subtitle: Text(
                        DateFormat('MMM d • h:mm a').format(event.createdAt),
                        style: AppTypography.bodySmall,
                      ),
                      trailing: Text(
                        '+${event.amount} XP',
                        style: AppTypography.metricSmall(
                          color: AppColors.accentEmerald,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Weekly training trend',
              subtitle: 'Sets and tonnage across Monday-anchored weeks',
            ),
            const SizedBox(height: 10),
            WeeklyVolumeTrendChart(
              buckets: weeklyBuckets,
              selectedWeeks: selectedWeeks,
              onWeeksChanged: (weeks) {
                ref.read(selectedVolumeWeeksProvider.notifier).state = weeks;
              },
              weightUnit: prefs.weightUnit,
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: '12-week consistency',
              subtitle: 'Daily working sets logged',
            ),
            const SizedBox(height: 10),
            ConsistencyHeatmapCard(heatmap: consistencyHeatmap),
            const SizedBox(height: 22),
            const WeeklyQuestsCard(),
            const SizedBox(height: 22),
            SectionHeader(
              title: 'Workout history',
              subtitle: '${completedSessions.length} completed sessions',
            ),
            const SizedBox(height: 10),
            if (completedSessions.isEmpty)
              ObsidianCard(
                child: Text(
                  'Your completed workouts will appear here.',
                  style: AppTypography.bodySmall,
                ),
              )
            else
              ...completedSessions.take(15).map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HistoryTile(
                        session: session,
                        weightUnit: prefs.weightUnit,
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete session?'),
                              content: Text(
                                'Permanently delete "${session.name}"?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accentCoral,
                                    foregroundColor: AppColors.textPrimary,
                                  ),
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await ref
                                .read(workoutRepositoryProvider)
                                .deleteSession(session.id);
                          }
                        },
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  static IconData _xpIcon(XpEventType type) => switch (type) {
        XpEventType.workingSet => Icons.check_circle_outline_rounded,
        XpEventType.personalRecord => Icons.emoji_events_rounded,
        XpEventType.workoutCompleted => Icons.flag_rounded,
        XpEventType.zeroGapBonus => Icons.verified_rounded,
        XpEventType.streakBonus => Icons.local_fire_department_rounded,
        XpEventType.auditCompleted => Icons.fact_check_rounded,
        XpEventType.cardioSession => Icons.directions_run_rounded,
        XpEventType.proteinGoal => Icons.restaurant_rounded,
        XpEventType.stepGoal => Icons.directions_walk_rounded,
        XpEventType.mobilitySession => Icons.self_improvement_rounded,
        XpEventType.weeklyQuest => Icons.workspace_premium_rounded,
        XpEventType.manual => Icons.star_rounded,
      };
}

class _DeloadAlertsBanner extends StatelessWidget {
  const _DeloadAlertsBanner({required this.alerts});

  final List<DeloadAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final primary = alerts.first;
    final extraAlerts = alerts.skip(1).take(1).toList(growable: false);
    final hiddenCount = alerts.length - 1 - extraAlerts.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DeloadAlertCard(alert: primary),
        for (final extra in extraAlerts) ...[
          const SizedBox(height: 8),
          _DeloadAlertCard(alert: extra, compact: true),
        ],
        if (hiddenCount > 0) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              '+$hiddenCount more plateau ${hiddenCount == 1 ? 'alert' : 'alerts'} active',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DeloadAlertCard extends StatelessWidget {
  const _DeloadAlertCard({
    required this.alert,
    this.compact = false,
  });

  final DeloadAlert alert;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isFatigue = alert.reason == DeloadReason.fatigue;
    final accent = isFatigue ? AppColors.accentCoral : AppColors.accentAmber;
    final icon = isFatigue
        ? Icons.battery_alert_rounded
        : Icons.trending_flat_rounded;
    final canOpenExercise = !isFatigue && alert.exerciseId != null;

    return ObsidianCard(
      padding: EdgeInsets.all(compact ? 12 : 14),
      borderRadius: 16,
      color: AppColors.surfaceBase,
      borderColor: accent.withValues(alpha: 0.48),
      onTap: canOpenExercise
          ? () => context.push('/exercises/${alert.exerciseId}')
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: AppTypography.titleSmall.copyWith(color: accent),
                      ),
                    ),
                    if (canOpenExercise)
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  alert.description,
                  style: AppTypography.tabular(AppTypography.bodySmall)
                      .copyWith(color: AppColors.textSecondary),
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    alert.recommendation,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary,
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

class _RankProgressionCard extends StatelessWidget {
  const _RankProgressionCard({required this.rank});

  final RankProgress rank;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.rankObsidian,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        margin: const EdgeInsets.all(1),
        padding: const EdgeInsets.all(18),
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
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppGradients.rankObsidian,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${rank.tier.displayName} • Level ${rank.level}',
                        style: AppTypography.headlineLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${rank.totalXp} XP • ${rank.streakWeeks}w streak (+${rank.xpBoostPercent}%)',
                        style: AppTypography.metricSmall(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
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
            const SizedBox(height: 8),
            Text(
              '${rank.currentXp} / ${rank.xpForNextLevel} XP to Level ${rank.level + 1}',
              style: AppTypography.metricSmall(color: AppColors.textSecondary)
                  .copyWith(fontSize: 11.5),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: RankTier.values.map((tier) {
                final unlocked = rank.totalXp >= tier.minTotalXp;
                final isCurrent = rank.tier == tier;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.accentEmerald.withValues(alpha: 0.16)
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isCurrent
                          ? AppColors.accentEmerald
                          : unlocked
                              ? AppColors.borderStrong
                              : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    tier.displayName,
                    style: AppTypography.labelSmall.copyWith(
                      color: isCurrent
                          ? AppColors.accentEmerald
                          : unlocked
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                      fontSize: 10,
                      letterSpacing: 0.1,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _VolumeBarChart extends StatelessWidget {
  const _VolumeBarChart({required this.groupStats});

  final List<MuscleGroupStats> groupStats;

  static const _shortLabels = {
    AnatomyIds.shoulders: 'Shd',
    AnatomyIds.chest: 'Chs',
    AnatomyIds.back: 'Bck',
    AnatomyIds.biceps: 'Bic',
    AnatomyIds.triceps: 'Tri',
    AnatomyIds.forearms: 'Frm',
    AnatomyIds.abs: 'Abs',
    AnatomyIds.glutes: 'Glt',
    AnatomyIds.quads: 'Qds',
    AnatomyIds.hamstrings: 'Ham',
    AnatomyIds.calves: 'Clv',
  };

  @override
  Widget build(BuildContext context) {
    final maxSets = groupStats.fold<double>(
      12.0,
      (max, g) => g.effectiveWeeklySets > max ? g.effectiveWeeklySets : max,
    );

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (maxSets * 1.15).ceilToDouble(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: (maxSets / 3).ceilToDouble().clamp(4, 20),
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderSubtle,
              strokeWidth: 0.8,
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
                reservedSize: 28,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: AppTypography.metricSmall(color: AppColors.textMuted)
                      .copyWith(fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= groupStats.length) {
                    return const SizedBox.shrink();
                  }
                  final id = groupStats[idx].muscleGroupId;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _shortLabels[id] ?? id.substring(0, 3),
                      style: AppTypography.labelSmall.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 0,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(groupStats.length, (i) {
            final g = groupStats[i];
            final color = switch (g.status) {
              VolumeStatus.zero => AppColors.zeroSets,
              VolumeStatus.low => AppColors.lowAmber,
              VolumeStatus.optimal => AppColors.optimalEmerald,
              VolumeStatus.high => AppColors.highCoral,
            };
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: g.effectiveWeeklySets,
                  color: color,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.session,
    required this.weightUnit,
    required this.onDelete,
  });

  final WorkoutSession session;
  final WeightUnit weightUnit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('EEE, MMM d • h:mm a').format(session.endedAt ?? session.startedAt);
    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.name, style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(dateStr, style: AppTypography.bodySmall),
                const SizedBox(height: 4),
                Text(
                  '${session.completedWorkingSetCount} sets • ${UnitConverter.formatVolume(session.totalVolumeLoadKg, weightUnit)} • ${UnitConverter.formatDuration(session.duration)}',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete session',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}
