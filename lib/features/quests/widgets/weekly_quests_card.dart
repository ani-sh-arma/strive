import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/entities/quest_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../quests_providers.dart';

/// Matte graphite summary of all weekly goals with live progress bars and
/// deduplicated XP claim actions.
class WeeklyQuestsCard extends ConsumerWidget {
  const WeeklyQuestsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(weeklyQuestsProvider);
    final claimableCount = ref.watch(claimableQuestCountProvider);
    final completedCount = quests.where((q) => q.isCompleted).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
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
                      'Weekly goals',
                      style: AppTypography.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$completedCount of ${quests.length} completed',
                      style: AppTypography.tabular(
                        AppTypography.bodySmall.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _HeaderStatusBadge(
                completedCount: completedCount,
                totalCount: quests.length,
                claimableCount: claimableCount,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < quests.length; i++)
            _GoalRow(
              quest: quests[i],
              showDivider: i < quests.length - 1,
            ),
        ],
      ),
    );
  }
}

class _HeaderStatusBadge extends StatelessWidget {
  const _HeaderStatusBadge({
    required this.completedCount,
    required this.totalCount,
    required this.claimableCount,
  });

  final int completedCount;
  final int totalCount;
  final int claimableCount;

  @override
  Widget build(BuildContext context) {
    final hasClaimable = claimableCount > 0;
    final accent = hasClaimable ? AppColors.sageMint : AppColors.inkSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasClaimable
            ? AppColors.sageMint.withValues(alpha: 0.14)
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: hasClaimable
              ? AppColors.sageMint.withValues(alpha: 0.45)
              : AppColors.borderSubtle,
        ),
      ),
      child: Text(
        hasClaimable
            ? '$claimableCount to claim'
            : '$completedCount / $totalCount',
        style: AppTypography.metricSmall(color: accent).copyWith(fontSize: 12),
      ),
    );
  }
}

class _GoalRow extends ConsumerStatefulWidget {
  const _GoalRow({
    required this.quest,
    required this.showDivider,
  });

  final WeeklyQuest quest;
  final bool showDivider;

  @override
  ConsumerState<_GoalRow> createState() => _GoalRowState();
}

class _GoalRowState extends ConsumerState<_GoalRow> {
  bool _isClaiming = false;

  IconData get _icon => switch (widget.quest.category) {
        WeeklyQuestCategory.coverage => Icons.accessibility_new_rounded,
        WeeklyQuestCategory.strength => Icons.fitness_center_rounded,
        WeeklyQuestCategory.conditioning => Icons.directions_run_rounded,
        WeeklyQuestCategory.nutrition => Icons.restaurant_rounded,
        WeeklyQuestCategory.mobility => Icons.self_improvement_rounded,
      };

  Color get _iconColor => switch (widget.quest.category) {
        WeeklyQuestCategory.coverage => AppColors.sageMint,
        WeeklyQuestCategory.strength => AppColors.focusBlue,
        WeeklyQuestCategory.conditioning => AppColors.ochre,
        WeeklyQuestCategory.nutrition => AppColors.recoveryFreshCyan,
        WeeklyQuestCategory.mobility => AppColors.sageMint,
      };

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  Future<void> _handleClaim() async {
    if (_isClaiming) return;
    setState(() => _isClaiming = true);
    try {
      final awarded =
          await ref.read(questActionsProvider).claimQuest(widget.quest);
      if (awarded > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Claimed +$awarded XP for "${widget.quest.title}".',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isClaiming = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final canClaim = quest.isCompleted && !quest.isClaimed;
    final progressText =
        '${_formatNumber(quest.currentValue)} / ${_formatNumber(quest.targetValue)} ${quest.unitLabel}';

    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(_icon, size: 19, color: _iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: AppTypography.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        progressText,
                        style: AppTypography.tabular(
                          AppTypography.bodySmall.copyWith(
                            color: quest.isCompleted
                                ? AppColors.sageMint
                                : AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (quest.isClaimed)
                  const _ClaimedPill()
                else if (!canClaim)
                  Text(
                    '+${quest.xpReward} XP',
                    style: AppTypography.metricSmall(
                      color: AppColors.inkSecondary,
                    ).copyWith(fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 5,
                width: double.infinity,
                color: AppColors.surfaceRaised,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: quest.progress.clamp(0.0, 1.0),
                  child: const ColoredBox(color: AppColors.sageMint),
                ),
              ),
            ),
            if (canClaim) ...[
              const SizedBox(height: 10),
              GradientAccentButton(
                label: _isClaiming
                    ? 'Claiming...'
                    : 'Claim +${quest.xpReward} XP',
                height: 40,
                borderRadius: 10,
                expanded: false,
                isLoading: _isClaiming,
                onPressed: _isClaiming ? null : _handleClaim,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClaimedPill extends StatelessWidget {
  const _ClaimedPill();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 14,
          color: AppColors.sageMint,
        ),
        const SizedBox(width: 4),
        Text(
          'Claimed',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.sageMint,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
