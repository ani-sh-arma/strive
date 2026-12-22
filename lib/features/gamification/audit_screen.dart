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
import '../../core/widgets/athletic_widgets.dart';

class AuditScreen extends ConsumerWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceScore = ref.watch(liveBalanceScoreProvider);
    final timeWindow = ref.watch(selectedTimeWindowProvider);
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final imbalanceAlerts = ref.watch(imbalanceAlertsProvider);
    final exercisesForSubMuscle = ref.watch(exercisesForSubMuscleProvider);

    final zeroGroupsCount =
        groupStats.where((g) => g.effectiveWeeklySets <= 0.001).length;
    final zeroSubCount = groupStats.fold<int>(
      0,
      (sum, g) => sum + g.zeroSetSubMuscleCount,
    );

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            Text('Coverage audit', style: AppTypography.displayMedium),
            const SizedBox(height: 2),
            Text(
              '11-muscle balance checklist & imbalance diagnostics.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 14),
            // Time window selector
            Row(
              children: HeatmapTimeWindow.values.map((window) {
                final selected = window == timeWindow;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: window == HeatmapTimeWindow.values.last ? 0 : 6,
                    ),
                    child: ChoiceChip(
                      label: Center(child: Text(window.shortLabel)),
                      selected: selected,
                      onSelected: (_) {
                        ref.read(selectedTimeWindowProvider.notifier).state =
                            window;
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            _BalanceScoreBanner(
              score: balanceScore,
              zeroGroups: zeroGroupsCount,
              zeroSubMuscles: zeroSubCount,
            ),
            if (imbalanceAlerts.isNotEmpty) ...[
              const SizedBox(height: 22),
              SectionHeader(
                title: 'Structural imbalances',
                subtitle:
                    '${imbalanceAlerts.length} ratio alerts detected in ${timeWindow.shortLabel}',
              ),
              const SizedBox(height: 10),
              ...imbalanceAlerts.map(
                (alert) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ImbalanceAlertCard(alert: alert),
                ),
              ),
            ],
            const SizedBox(height: 22),
            const SectionHeader(
              title: '11-muscle checklist',
              subtitle: 'Tap any group to inspect all 28 sub-muscles',
            ),
            const SizedBox(height: 10),
            ...groupStats.map(
              (group) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MuscleGroupChecklistCard(
                  group: group,
                  onAddRecommendedForSubMuscle: (subMuscleId) async {
                    final candidates = exercisesForSubMuscle(subMuscleId);
                    if (candidates.isEmpty) {
                      await context.push('/exercises?sub=$subMuscleId');
                      return;
                    }
                    final picked = candidates.first;
                    await ref
                        .read(activeWorkoutControllerProvider.notifier)
                        .startWithExercise(picked);
                    if (context.mounted) {
                      await context.push('/workout/active');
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
}

class _BalanceScoreBanner extends StatelessWidget {
  const _BalanceScoreBanner({
    required this.score,
    required this.zeroGroups,
    required this.zeroSubMuscles,
  });

  final int score;
  final int zeroGroups;
  final int zeroSubMuscles;

  Color get _scoreColor {
    if (score >= 80) return AppColors.accentEmerald;
    if (score >= 50) return AppColors.accentAmber;
    return AppColors.accentCoral;
  }

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      useHeroGradient: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: (score / 100.0).clamp(0.0, 1.0),
                  strokeWidth: 7,
                  backgroundColor: AppColors.surfaceHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(_scoreColor),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    score.toString(),
                    style: AppTypography.metricLarge(color: _scoreColor)
                        .copyWith(fontSize: 22),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Physique balance score',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  zeroSubMuscles == 0
                      ? 'All 28 sub-muscles stimulated. Eligible for the weekly Zero-Gap XP bonus!'
                      : '$zeroGroups groups and $zeroSubMuscles sub-muscle heads have 0 effective sets.',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImbalanceAlertCard extends StatelessWidget {
  const _ImbalanceAlertCard({required this.alert});

  final ImbalanceAlert alert;

  Color get _color => switch (alert.severity) {
        ImbalanceSeverity.high => AppColors.accentCoral,
        ImbalanceSeverity.moderate => AppColors.accentAmber,
        ImbalanceSeverity.mild => AppColors.accentCyan,
      };

  String get _severityLabel => switch (alert.severity) {
        ImbalanceSeverity.high => 'High',
        ImbalanceSeverity.moderate => 'Moderate',
        ImbalanceSeverity.mild => 'Mild',
      };

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      borderColor: _color.withValues(alpha: 0.42),
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(alert.title, style: AppTypography.titleSmall),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _color.withValues(alpha: 0.45)),
                ),
                child: Text(
                  _severityLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: _color,
                    fontSize: 10,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(alert.description, style: AppTypography.bodyMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 16,
                  color: AppColors.accentEmerald,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alert.recommendation,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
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

class _MuscleGroupChecklistCard extends StatelessWidget {
  const _MuscleGroupChecklistCard({
    required this.group,
    required this.onAddRecommendedForSubMuscle,
  });

  final MuscleGroupStats group;
  final ValueChanged<String> onAddRecommendedForSubMuscle;

  @override
  Widget build(BuildContext context) {
    final name =
        AnatomyIds.groupDisplayNames[group.muscleGroupId] ?? group.muscleGroupId;
    final hasGap = group.zeroSetSubMuscleCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasGap
              ? AppColors.accentAmber.withValues(alpha: 0.35)
              : AppColors.borderSubtle,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          initiallyExpanded: hasGap,
          leading: Icon(
            hasGap
                ? Icons.radio_button_unchecked_rounded
                : Icons.check_circle_rounded,
            color: hasGap ? AppColors.accentAmber : AppColors.accentEmerald,
            size: 22,
          ),
          title: Text(name, style: AppTypography.titleSmall),
          subtitle: Text(
            '${UnitConverter.formatSetCount(group.effectiveWeeklySets)} sets • ${group.averageRecoveryPercent.round()}% recovered',
            style: AppTypography.metricSmall(color: AppColors.textSecondary)
                .copyWith(fontSize: 11.5),
          ),
          trailing: HeatStatusPill(status: group.status),
          children: group.subMuscles.map((sm) {
            final smName = AnatomyIds.subMuscleDisplayNames[sm.subMuscleId] ??
                sm.subMuscleId;
            final isZero = sm.status == VolumeStatus.zero;
            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isZero
                      ? AppColors.accentAmber.withValues(alpha: 0.35)
                      : AppColors.borderSubtle,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(smName, style: AppTypography.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          '${UnitConverter.formatSetCount(sm.effectiveWeeklySets)} / ${sm.targetWeeklySets} sets (${UnitConverter.formatSetCount(sm.directSets)} direct)',
                          style: AppTypography.metricSmall(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  if (isZero)
                    TextButton.icon(
                      onPressed: () =>
                          onAddRecommendedForSubMuscle(sm.subMuscleId),
                      style: TextButton.styleFrom(
                        backgroundColor:
                            AppColors.accentEmerald.withValues(alpha: 0.14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: const Text(
                        'Log fix',
                        style: TextStyle(fontSize: 12),
                      ),
                    )
                  else
                    HeatStatusPill(status: sm.status),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      ),
    );
  }
}
