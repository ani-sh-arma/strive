import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/entities/quest_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../quests_providers.dart';

/// Reusable OLED card summarizing all 5 canonical weekly quests with live
/// progress bars and deduplicated XP claim actions.
class WeeklyQuestsCard extends ConsumerWidget {
  const WeeklyQuestsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(weeklyQuestsProvider);
    final claimableCount = ref.watch(claimableQuestCountProvider);
    final completedCount = quests.where((q) => q.isCompleted).length;
    final weekKey = quests.isNotEmpty ? quests.first.weekKey : '';

    return ObsidianCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly quests',
                      style: AppTypography.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weekKey.isEmpty
                          ? '$completedCount / ${quests.length} completed'
                          : '$weekKey · $completedCount / ${quests.length} completed',
                      style: AppTypography.tabular(AppTypography.bodySmall),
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
          const SizedBox(height: 14),
          for (var i = 0; i < quests.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _QuestTile(quest: quests[i]),
          ],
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
    final accent =
        hasClaimable ? AppColors.accentEmerald : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasClaimable
            ? AppColors.accentEmerald.withValues(alpha: 0.14)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: hasClaimable
              ? AppColors.accentEmerald.withValues(alpha: 0.45)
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

class _QuestTile extends ConsumerStatefulWidget {
  const _QuestTile({required this.quest});

  final WeeklyQuest quest;

  @override
  ConsumerState<_QuestTile> createState() => _QuestTileState();
}

class _QuestTileState extends ConsumerState<_QuestTile> {
  bool _isClaiming = false;

  IconData get _icon => switch (widget.quest.category) {
        WeeklyQuestCategory.coverage => Icons.accessibility_new_rounded,
        WeeklyQuestCategory.strength => Icons.fitness_center_rounded,
        WeeklyQuestCategory.conditioning => Icons.directions_run_rounded,
        WeeklyQuestCategory.nutrition => Icons.restaurant_rounded,
        WeeklyQuestCategory.mobility => Icons.self_improvement_rounded,
      };

  Color get _iconColor => switch (widget.quest.category) {
        WeeklyQuestCategory.coverage => AppColors.accentEmerald,
        WeeklyQuestCategory.strength => AppColors.accentCyan,
        WeeklyQuestCategory.conditioning => AppColors.accentAmber,
        WeeklyQuestCategory.nutrition => AppColors.accentViolet,
        WeeklyQuestCategory.mobility => AppColors.accentEmerald,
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

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canClaim
              ? AppColors.accentEmerald.withValues(alpha: 0.45)
              : AppColors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _iconColor.withValues(alpha: 0.28),
                  ),
                ),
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
                    const SizedBox(height: 3),
                    Text(
                      progressText,
                      style: AppTypography.tabular(
                        AppTypography.bodySmall.copyWith(
                          color: quest.isCompleted
                              ? AppColors.accentEmerald
                              : AppColors.textSecondary,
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
                _XpTag(xpReward: quest.xpReward),
            ],
          ),
          const SizedBox(height: 10),
          _EmeraldProgressBar(
            progress: quest.progress,
            highlightComplete: quest.isCompleted,
          ),
          if (canClaim) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: _ClaimQuestButton(
                label: _isClaiming
                    ? 'Claiming...'
                    : 'Claim +${quest.xpReward} XP',
                onPressed: _isClaiming ? () {} : _handleClaim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmeraldProgressBar extends StatelessWidget {
  const _EmeraldProgressBar({
    required this.progress,
    required this.highlightComplete,
  });

  final double progress;
  final bool highlightComplete;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 5,
        width: double.infinity,
        color: AppColors.surfaceHighest,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: clamped,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: highlightComplete ? null : AppColors.accentEmerald,
              gradient:
                  highlightComplete ? AppGradients.kineticEmerald : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ClaimQuestButton extends StatelessWidget {
  const _ClaimQuestButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Material(
      color: AppColors.transparent,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          gradient: AppGradients.kineticEmerald,
          borderRadius: radius,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              label,
              style: AppTypography.metricSmall(
                color: AppColors.textOnAccent,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClaimedPill extends StatelessWidget {
  const _ClaimedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentEmerald.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.accentEmerald.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 13,
            color: AppColors.accentEmerald,
          ),
          const SizedBox(width: 4),
          Text(
            'Claimed',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.accentEmerald,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _XpTag extends StatelessWidget {
  const _XpTag({required this.xpReward});

  final int xpReward;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Text(
        '+$xpReward XP',
        style: AppTypography.metricSmall(color: AppColors.textSecondary)
            .copyWith(fontSize: 11.5),
      ),
    );
  }
}
