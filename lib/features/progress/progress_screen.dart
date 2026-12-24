import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/strength_analytics_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../body_metrics/body_metrics_providers.dart';
import '../cardio/cardio_providers.dart';
import '../gamification/analytics_providers.dart';
import '../gamification/widgets/consistency_heatmap_card.dart';
import '../gamification/widgets/weekly_volume_trend_chart.dart';
import '../nutrition/nutrition_providers.dart';

enum _ProgressTab {
  strength,
  muscles,
  body,
}

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  _ProgressTab _selectedTab = _ProgressTab.strength;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            Text('Progress', style: AppTypography.displayMedium),
            const SizedBox(height: 16),
            SegmentPillBar<_ProgressTab>(
              selected: _selectedTab,
              onChanged: (tab) => setState(() => _selectedTab = tab),
              items: const [
                SegmentPillItem(
                  value: _ProgressTab.strength,
                  label: 'Strength',
                ),
                SegmentPillItem(
                  value: _ProgressTab.muscles,
                  label: 'Muscles',
                ),
                SegmentPillItem(
                  value: _ProgressTab.body,
                  label: 'Body',
                ),
              ],
            ),
            const SizedBox(height: 20),
            switch (_selectedTab) {
              _ProgressTab.strength => const _StrengthView(),
              _ProgressTab.muscles => const _MusclesView(),
              _ProgressTab.body => const _BodyView(),
            },
          ],
        ),
      ),
    );
  }
}

class _StrengthView extends ConsumerWidget {
  const _StrengthView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final deloadAlerts = ref.watch(deloadAlertsProvider);
    final consistencyHeatmap = ref.watch(consistencyHeatmapProvider);
    final selectedWeeks = ref.watch(selectedVolumeWeeksProvider);
    final weeklyBuckets = ref.watch(weeklyVolumeBucketsProvider(selectedWeeks));
    final groupStats = ref.watch(muscleGroupStatsProvider);

    final maxSets = groupStats.fold<double>(
      10.0,
      (max, g) => g.effectiveWeeklySets > max ? g.effectiveWeeklySets : max,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (deloadAlerts.isNotEmpty) ...[
          _LighterWeekCallout(alert: deloadAlerts.first),
          const SizedBox(height: 18),
        ],
        ConsistencyHeatmapCard(heatmap: consistencyHeatmap),
        const SizedBox(height: 16),
        WeeklyVolumeTrendChart(
          buckets: weeklyBuckets,
          selectedWeeks: selectedWeeks,
          weightUnit: prefs.weightUnit,
          onWeeksChanged: (weeks) {
            ref.read(selectedVolumeWeeksProvider.notifier).state = weeks;
          },
        ),
        const SizedBox(height: 24),
        const PlainSectionHeader(title: 'Sets by muscle group'),
        const SizedBox(height: 8),
        for (var i = 0; i < groupStats.length; i++)
          _MuscleGroupBarRow(
            group: groupStats[i],
            maxSets: maxSets,
            showDivider: i < groupStats.length - 1,
          ),
      ],
    );
  }
}

class _LighterWeekCallout extends StatelessWidget {
  const _LighterWeekCallout({required this.alert});

  final DeloadAlert alert;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ochre.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.battery_3_bar_rounded,
              size: 19,
              color: AppColors.ochre,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time for a lighter week',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.ochre,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.recommendation,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleGroupBarRow extends StatelessWidget {
  const _MuscleGroupBarRow({
    required this.group,
    required this.maxSets,
    required this.showDivider,
  });

  final MuscleGroupStats group;
  final double maxSets;
  final bool showDivider;

  Color get _barColor => switch (group.status) {
        VolumeStatus.zero => AppColors.zeroSets,
        VolumeStatus.low => AppColors.ochre,
        VolumeStatus.optimal => AppColors.sageMint,
        VolumeStatus.high => AppColors.mutedCoral,
      };

  @override
  Widget build(BuildContext context) {
    final name =
        AnatomyIds.groupDisplayNames[group.muscleGroupId] ?? group.muscleGroupId;
    final ratio = maxSets <= 0
        ? 0.0
        : (group.effectiveWeeklySets / maxSets).clamp(0.0, 1.0);
    final setLabel = UnitConverter.formatSetCount(group.effectiveWeeklySets);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 7,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: AppColors.surfaceRaised),
                      if (ratio > 0)
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: ratio.clamp(0.03, 1.0),
                          child: ColoredBox(color: _barColor),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 36),
              child: Text(
                setLabel,
                textAlign: TextAlign.right,
                style: AppTypography.metricSmall(
                  color: group.effectiveWeeklySets > 0
                      ? AppColors.ink
                      : AppColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MusclesView extends ConsumerWidget {
  const _MusclesView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeWindow = ref.watch(selectedTimeWindowProvider);
    final balanceScore = ref.watch(liveBalanceScoreProvider);
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final imbalanceAlerts = ref.watch(imbalanceAlertsProvider);
    final exercisesForSubMuscle = ref.watch(exercisesForSubMuscleProvider);

    final zeroGroupsCount =
        groupStats.where((g) => g.effectiveWeeklySets <= 0.001).length;
    final zeroSubCount = groupStats.fold<int>(
      0,
      (sum, g) => sum + g.zeroSetSubMuscleCount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentPillBar<HeatmapTimeWindow>(
          height: 44,
          selected: timeWindow,
          onChanged: (window) {
            ref.read(selectedTimeWindowProvider.notifier).state = window;
          },
          items: [
            for (final window in HeatmapTimeWindow.values)
              SegmentPillItem(
                value: window,
                label: window.shortLabel,
              ),
          ],
        ),
        const SizedBox(height: 16),
        StatStrip(
          padding: const EdgeInsets.symmetric(vertical: 14),
          items: [
            StatStripItem(
              value: '$balanceScore%',
              label: 'Balance',
            ),
            StatStripItem(
              value: '${11 - zeroGroupsCount} / 11',
              label: 'Groups hit',
            ),
            StatStripItem(
              value: '$zeroSubCount',
              label: 'Untrained',
              valueColor: zeroSubCount > 0
                  ? AppColors.ochre
                  : AppColors.sageMint,
            ),
          ],
        ),
        const Divider(color: AppColors.borderSubtle, height: 1),
        if (imbalanceAlerts.isNotEmpty) ...[
          const SizedBox(height: 22),
          const PlainSectionHeader(title: 'Balance notes'),
          const SizedBox(height: 8),
          for (var i = 0; i < imbalanceAlerts.length; i++) ...[
            _BalanceNoteRow(
              alert: imbalanceAlerts[i],
              showDivider: i < imbalanceAlerts.length - 1,
            ),
          ],
        ],
        const SizedBox(height: 22),
        const PlainSectionHeader(title: 'All muscle groups'),
        const SizedBox(height: 6),
        for (var i = 0; i < groupStats.length; i++)
          _ExpandableMuscleGroupRow(
            group: groupStats[i],
            showDivider: i < groupStats.length - 1,
            onLogSubMuscle: (subMuscleId) async {
              final candidates = exercisesForSubMuscle(subMuscleId);
              if (candidates.isEmpty) {
                await context.push('/exercises?sub=$subMuscleId');
                return;
              }
              await ref
                  .read(activeWorkoutControllerProvider.notifier)
                  .startWithExercise(candidates.first);
              if (context.mounted) {
                await context.push('/workout/active');
              }
            },
          ),
      ],
    );
  }
}

class _BalanceNoteRow extends StatelessWidget {
  const _BalanceNoteRow({
    required this.alert,
    required this.showDivider,
  });

  final ImbalanceAlert alert;
  final bool showDivider;

  Color get _dotColor => switch (alert.severity) {
        ImbalanceSeverity.high => AppColors.mutedCoral,
        ImbalanceSeverity.moderate => AppColors.ochre,
        ImbalanceSeverity.mild => AppColors.focusBlue,
      };

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.title, style: AppTypography.titleSmall),
                  const SizedBox(height: 3),
                  Text(
                    alert.recommendation,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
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

class _ExpandableMuscleGroupRow extends StatefulWidget {
  const _ExpandableMuscleGroupRow({
    required this.group,
    required this.showDivider,
    required this.onLogSubMuscle,
  });

  final MuscleGroupStats group;
  final bool showDivider;
  final ValueChanged<String> onLogSubMuscle;

  @override
  State<_ExpandableMuscleGroupRow> createState() =>
      _ExpandableMuscleGroupRowState();
}

class _ExpandableMuscleGroupRowState extends State<_ExpandableMuscleGroupRow> {
  bool _expanded = false;

  String _plainStatus(VolumeStatus status) => switch (status) {
        VolumeStatus.zero => 'Not trained',
        VolumeStatus.low => 'Light',
        VolumeStatus.optimal => 'On target',
        VolumeStatus.high => 'High',
      };

  Color _statusColor(VolumeStatus status) => switch (status) {
        VolumeStatus.zero => AppColors.inkMuted,
        VolumeStatus.low => AppColors.ochre,
        VolumeStatus.optimal => AppColors.sageMint,
        VolumeStatus.high => AppColors.mutedCoral,
      };

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final name =
        AnatomyIds.groupDisplayNames[group.muscleGroupId] ?? group.muscleGroupId;
    final totalSets = UnitConverter.formatSetCount(group.effectiveWeeklySets);
    final hasUntrained = group.zeroSetSubMuscleCount > 0;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              )
            : null,
      ),
      child: Column(
        children: [
          Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              splashColor: AppColors.ink.withValues(alpha: 0.05),
              highlightColor: AppColors.surfaceControl.withValues(alpha: 0.25),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _statusColor(group.status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: AppTypography.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            hasUntrained
                                ? '${group.zeroSetSubMuscleCount} untrained'
                                : _plainStatus(group.status),
                            style: AppTypography.bodySmall.copyWith(
                              color: hasUntrained
                                  ? AppColors.ochre
                                  : AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$totalSets sets',
                      style: AppTypography.metricSmall(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 0, 0, 12),
              child: Column(
                children: [
                  for (final sm in group.subMuscles)
                    _SubMuscleDetailRow(
                      subMuscle: sm,
                      statusLabel: _plainStatus(sm.status),
                      statusColor: _statusColor(sm.status),
                      onLog: () => widget.onLogSubMuscle(sm.subMuscleId),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SubMuscleDetailRow extends StatelessWidget {
  const _SubMuscleDetailRow({
    required this.subMuscle,
    required this.statusLabel,
    required this.statusColor,
    required this.onLog,
  });

  final SubMuscleStats subMuscle;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final smName = AnatomyIds.subMuscleDisplayNames[subMuscle.subMuscleId] ??
        subMuscle.subMuscleId;
    final setsLabel =
        UnitConverter.formatSetCount(subMuscle.effectiveWeeklySets);
    final isUntrained = subMuscle.status == VolumeStatus.zero;

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUntrained
              ? AppColors.ochre.withValues(alpha: 0.35)
              : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  smName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  '$setsLabel sets, $statusLabel',
                  style: AppTypography.tabular(
                    AppTypography.bodySmall.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onLog,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: AppColors.surfaceControl,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(52, 42),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: const Text(
              'Log',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyView extends ConsumerWidget {
  const _BodyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final nutrition = ref.watch(todayNutritionSummaryProvider);
    final bodySummary = ref.watch(bodyCompositionSummaryProvider);
    final cardio = ref.watch(weeklyCardioSummaryProvider);
    final readiness = ref.watch(dailyReadinessProvider);

    final nutritionSubtitle = nutrition.totalCaloriesKcal > 0
        ? '${UnitConverter.formatEnergy(nutrition.totalCaloriesKcal, prefs.energyUnit)} eaten, ${nutrition.totalProteinG.round()}g protein'
        : 'Log meals, protein, and water';

    final smoothedWeight = bodySummary.latestSmoothedWeightKg;
    final weightTrailing = smoothedWeight != null
        ? UnitConverter.formatWeight(
            smoothedWeight,
            prefs.weightUnit,
            decimals: 1,
          )
        : 'Log';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PlainSectionHeader(title: 'Daily tracking'),
        const SizedBox(height: 4),
        FlatActionRow(
          key: const Key('progress_body_nutrition_row'),
          leadingIcon: Icons.restaurant_outlined,
          leadingColor: AppColors.sageMint,
          title: 'Food & water',
          subtitle: nutritionSubtitle,
          trailingText: '${nutrition.waterMl} ml',
          showDivider: true,
          onTap: () => context.push('/health/nutrition'),
        ),
        FlatActionRow(
          key: const Key('progress_body_weight_row'),
          leadingIcon: Icons.monitor_weight_outlined,
          leadingColor: AppColors.focusBlue,
          title: 'Body weight',
          subtitle: smoothedWeight != null
              ? 'Weight trend'
              : 'Track weight and body measurements',
          trailingText: weightTrailing,
          showDivider: true,
          onTap: () => context.push('/health/body-metrics'),
        ),
        FlatActionRow(
          key: const Key('progress_body_cardio_row'),
          leadingIcon: Icons.directions_run_rounded,
          leadingColor: AppColors.recoveryFreshCyan,
          title: 'Cardio & sleep',
          subtitle: '${cardio.totalDurationMinutes} min cardio this week',
          trailingText:
              readiness.score > 0 ? '${readiness.score}% ready' : 'Check in',
          onTap: () => context.push('/health/cardio'),
        ),
        if (readiness.score > 0) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  readiness.headline,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  readiness.guidance,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
