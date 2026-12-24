import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../quests/widgets/weekly_quests_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rank = ref.watch(rankProgressProvider);
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];

    final completedSessions = sessions
        .where((s) => !s.isActive)
        .toList()
      ..sort(
        (a, b) => (b.endedAt ?? b.startedAt).compareTo(a.endedAt ?? a.startedAt),
      );
    final totalWorkingSets = completedSessions.fold<int>(
      0,
      (sum, s) => sum + s.completedWorkingSetCount,
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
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
                  onPressed: () => context.push('/settings'),
                  tooltip: 'Settings',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.ink,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _AthleteSummaryCard(
              rank: rank,
              workoutCount: completedSessions.length,
              totalWorkingSets: totalWorkingSets,
            ),
            const SizedBox(height: 22),
            const WeeklyQuestsCard(),
            const SizedBox(height: 24),
            const PlainSectionHeader(title: 'Workout history'),
            const SizedBox(height: 6),
            if (completedSessions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Your finished workouts will appear here.',
                  style: AppTypography.bodyMedium,
                ),
              )
            else
              for (var i = 0; i < completedSessions.take(10).length; i++)
                _buildHistoryRow(
                  context,
                  ref,
                  completedSessions[i],
                  showDivider: i < completedSessions.take(10).length - 1,
                ),
            const SizedBox(height: 24),
            const PlainSectionHeader(title: 'Data & sharing'),
            const SizedBox(height: 4),
            FlatActionRow(
              leadingIcon: Icons.share_outlined,
              leadingColor: AppColors.inkSecondary,
              title: 'Share summary & export',
              subtitle: 'Physique card, coach code, and CSV files',
              showDivider: true,
              onTap: () => context.push('/share'),
            ),
            FlatActionRow(
              leadingIcon: Icons.settings_outlined,
              leadingColor: AppColors.inkSecondary,
              title: 'Settings',
              subtitle: 'Units, weekly goals, backup, and sync',
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryRow(
    BuildContext context,
    WidgetRef ref,
    WorkoutSession session, {
    required bool showDivider,
  }) {
    final dateStr =
        DateFormat('EEE, MMM d').format(session.endedAt ?? session.startedAt);
    final minutes = session.duration.inMinutes;
    final durationStr = minutes < 1
        ? 'under 1 min'
        : minutes >= 60
            ? '${minutes ~/ 60}h ${minutes.remainder(60)}m'
            : '$minutes min';

    return FlatActionRow(
      title: session.name,
      subtitle: '$dateStr, $durationStr',
      showChevron: false,
      showDivider: showDivider,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${session.completedWorkingSetCount} sets',
            style: AppTypography.tabular(
              AppTypography.bodyMedium.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: () => _confirmDeleteSession(context, ref, session),
            tooltip: 'Delete workout',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteSession(
    BuildContext context,
    WidgetRef ref,
    WorkoutSession session,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text('Remove "${session.name}" from your history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mutedCoral,
              foregroundColor: AppColors.canvas,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await ref.read(workoutRepositoryProvider).deleteSession(session.id);
    }
  }
}

class _AthleteSummaryCard extends StatelessWidget {
  const _AthleteSummaryCard({
    required this.rank,
    required this.workoutCount,
    required this.totalWorkingSets,
  });

  final RankProgress rank;
  final int workoutCount;
  final int totalWorkingSets;

  @override
  Widget build(BuildContext context) {
    final progress = rank.levelProgress.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Level ${rank.level}',
                style: AppTypography.headlineLarge,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  rank.tier.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.surfaceRaised),
                  if (progress > 0)
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.02, 1.0),
                      child: const ColoredBox(color: AppColors.sageMint),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${rank.currentXp} of ${rank.xpForNextLevel} XP to Level ${rank.level + 1}',
            style: AppTypography.tabular(
              AppTypography.bodySmall.copyWith(color: AppColors.inkSecondary),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.borderSubtle, height: 1),
          StatStrip(
            padding: const EdgeInsets.symmetric(vertical: 14),
            items: [
              StatStripItem(
                value: '$workoutCount',
                label: 'Workouts',
              ),
              StatStripItem(
                value: '${rank.streakWeeks}w',
                label: 'Streak',
              ),
              StatStripItem(
                value: '$totalWorkingSets',
                label: 'Total sets',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
