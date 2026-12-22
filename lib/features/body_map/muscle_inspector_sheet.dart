import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'body_map_colors.dart';

/// Slides up when tapping any sub-muscle in the 3D or 2D heatmap.
/// Displays weekly volume breakdown, recovery freshness, biomechanics cue,
/// and targeted exercises with instant `+ Log` quick actions.
class MuscleInspectorSheet extends StatelessWidget {
  const MuscleInspectorSheet({
    super.key,
    required this.subMuscle,
    required this.stats,
    required this.muscleGroupName,
    required this.exercises,
    required this.onQuickLogExercise,
    this.mastery,
  });

  final SubMuscle subMuscle;
  final SubMuscleStats? stats;
  final String muscleGroupName;
  final List<Exercise> exercises;
  final ValueChanged<Exercise> onQuickLogExercise;
  final MuscleMasteryStats? mastery;

  /// Convenience helper to present this sheet in the standard OLED style.
  static Future<void> show({
    required BuildContext context,
    required SubMuscle subMuscle,
    required SubMuscleStats? stats,
    required String muscleGroupName,
    required List<Exercise> exercises,
    required ValueChanged<Exercise> onQuickLogExercise,
    MuscleMasteryStats? mastery,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.scrim,
      builder: (_) => MuscleInspectorSheet(
        subMuscle: subMuscle,
        stats: stats,
        muscleGroupName: muscleGroupName,
        exercises: exercises,
        mastery: mastery,
        onQuickLogExercise: (exercise) {
          Navigator.of(context).pop();
          onQuickLogExercise(exercise);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSets = stats?.effectiveWeeklySets ?? 0.0;
    final directSets = stats?.directSets ?? 0.0;
    final synergistSets = stats?.synergistSets ?? 0.0;
    final targetSets = stats?.targetWeeklySets ?? subMuscle.defaultWeeklyMinSets;
    final recovery = (stats?.recoveryPercent ?? 100.0).clamp(0.0, 100.0);
    final status = stats?.status ?? VolumeStatus.zero;
    final recoveryColor = BodyMapColors.recoveryColor(recovery);
    final volumeColor = BodyMapColors.volumeColor(status);
    final targetProgress =
        targetSets > 0 ? (effectiveSets / targetSets).clamp(0.0, 1.0) : 0.0;

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.46,
      maxChildSize: 0.90,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceBase,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.fromBorderSide(
              BorderSide(color: AppColors.borderStrong, width: 1),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  children: [
                    // Header: Name + Parent Group Chip + Status Pill
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceHighest,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  muscleGroupName,
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subMuscle.name,
                                style: AppTypography.headlineLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        HeatStatusPill(
                          status: status,
                          labelOverride: BodyMapColors.volumeStatusLabel(status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Volume + Recovery Metrics Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ObsidianCard(
                            color: AppColors.surfaceElevated,
                            padding: const EdgeInsets.all(14),
                            borderRadius: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AVERAGE WEEKLY SETS',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelSmall.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 0.55,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      BodyMapColors.formatSets(effectiveSets),
                                      style: AppTypography.metricLarge(
                                        color: status == VolumeStatus.zero
                                            ? AppColors.textPrimary
                                            : volumeColor,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        '/ $targetSets target',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySmall.copyWith(
                                          fontFeatures:
                                              AppTypography.tabularFeatures,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: targetProgress,
                                    minHeight: 5,
                                    backgroundColor: AppColors.surfaceHighest,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      status == VolumeStatus.zero
                                          ? AppColors.borderStrong
                                          : volumeColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${BodyMapColors.formatSets(directSets)} direct · ${BodyMapColors.formatSets(synergistSets)} synergist',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    fontFeatures: AppTypography.tabularFeatures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ObsidianCard(
                            color: AppColors.surfaceElevated,
                            padding: const EdgeInsets.all(14),
                            borderRadius: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RECOVERY FRESHNESS',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelSmall.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 0.55,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${recovery.round()}%',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.metricLarge(
                                          color: recoveryColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Stack(
                                    children: [
                                      Container(
                                        height: 5,
                                        color: AppColors.surfaceHighest,
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: recovery / 100.0,
                                        child: Container(
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: recoveryColor,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  BodyMapColors.recoveryStatusLabel(recovery),
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 11,
                                    color: recoveryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Per-Muscle Mastery Badge (Lvl 1–50)
                    if (mastery != null) ...[
                      _MuscleMasteryCard(mastery: mastery!),
                      const SizedBox(height: 14),
                    ],

                    // Biomechanics & Form Insight Card
                    ObsidianCard(
                      useHeroGradient: true,
                      borderColor: AppColors.borderStrong.withValues(alpha: 0.7),
                      padding: const EdgeInsets.all(15),
                      borderRadius: 16,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.accentCyan.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.accentCyan
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: const Icon(
                              Icons.biotech_rounded,
                              size: 18,
                              color: AppColors.accentCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Biomechanics & form insight',
                                  style: AppTypography.titleSmall.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subMuscle.functionCue.isNotEmpty
                                      ? subMuscle.functionCue
                                      : 'Target ${AnatomyIds.subMuscleDisplayNames[subMuscle.id] ?? subMuscle.name} through its full active range of motion with controlled eccentrics.',
                                  style: AppTypography.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Top Targeted Exercises
                    SectionHeader(
                      title: 'Targeted exercises',
                      subtitle: exercises.isEmpty
                          ? 'No mapped movements yet'
                          : 'Tap + Log to record a set immediately',
                    ),
                    const SizedBox(height: 12),
                    if (exercises.isEmpty)
                      ObsidianCard(
                        color: AppColors.surfaceElevated,
                        padding: const EdgeInsets.all(16),
                        borderRadius: 14,
                        child: Text(
                          'No exercises are currently tagged for ${subMuscle.name}.',
                          style: AppTypography.bodyMedium,
                        ),
                      )
                    else
                      ...exercises.map(
                        (exercise) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ExerciseQuickLogTile(
                            exercise: exercise,
                            subMuscleId: subMuscle.id,
                            onQuickLog: () => onQuickLogExercise(exercise),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExerciseQuickLogTile extends StatelessWidget {
  const _ExerciseQuickLogTile({
    required this.exercise,
    required this.subMuscleId,
    required this.onQuickLog,
  });

  final Exercise exercise;
  final String subMuscleId;
  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final matchingWeight = exercise.muscleWeights
        .where((w) => w.subMuscleId == subMuscleId)
        .firstOrNull;
    final isPrimary = matchingWeight?.role == MuscleRole.primary;
    final equipLabel = _equipmentLabel(exercise.equipment);

    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _MiniTag(
                      label: isPrimary ? 'Primary' : 'Synergist',
                      color: isPrimary
                          ? AppColors.accentEmerald
                          : AppColors.textSecondary,
                      tintBackground: isPrimary,
                    ),
                    _MiniTag(
                      label: equipLabel,
                      color: AppColors.textMuted,
                    ),
                    if (exercise.isUnilateral)
                      const _MiniTag(
                        label: 'Unilateral',
                        color: AppColors.accentCyan,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: AppColors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              decoration: BoxDecoration(
                gradient: AppGradients.kineticEmerald,
                borderRadius: BorderRadius.circular(10),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onQuickLog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.textOnAccent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Log',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textOnAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _equipmentLabel(EquipmentType type) => switch (type) {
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
}

class _MuscleMasteryCard extends StatelessWidget {
  const _MuscleMasteryCard({required this.mastery});

  final MuscleMasteryStats mastery;

  @override
  Widget build(BuildContext context) {
    final isHighTier = mastery.level >= 25;
    final badgeGradient =
        isHighTier ? AppGradients.rankObsidian : AppGradients.kineticEmerald;
    final barGradient =
        isHighTier ? AppGradients.rankObsidian : AppGradients.kineticEmerald;
    final xpReadout = mastery.isMaxLevel
        ? 'Max level · ${mastery.totalXp} XP'
        : '${mastery.currentXp} / ${mastery.xpForNextLevel} XP';

    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderColor: isHighTier
          ? AppColors.accentViolet.withValues(alpha: 0.42)
          : AppColors.accentEmerald.withValues(alpha: 0.34),
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: badgeGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.military_tech_rounded,
                      size: 14,
                      color: isHighTier
                          ? AppColors.textPrimary
                          : AppColors.textOnAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Lvl ${mastery.level}',
                      style: AppTypography.labelMedium.copyWith(
                        color: isHighTier
                            ? AppColors.textPrimary
                            : AppColors.textOnAccent,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Muscle mastery',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          xpReadout,
                          style: AppTypography.labelSmall.copyWith(
                            color: isHighTier
                                ? AppColors.accentViolet
                                : AppColors.accentEmerald,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${BodyMapColors.formatSets(mastery.lifetimeEffectiveSets)} lifetime effective sets',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              children: [
                Container(
                  height: 6,
                  color: AppColors.surfaceHighest,
                ),
                FractionallySizedBox(
                  widthFactor: mastery.progress.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: barGradient,
                      borderRadius: BorderRadius.circular(999),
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

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.label,
    required this.color,
    this.tintBackground = false,
  });

  final String label;
  final Color color;
  final bool tintBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: tintBackground
            ? color.withValues(alpha: 0.14)
            : AppColors.surfaceHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: tintBackground
              ? color.withValues(alpha: 0.35)
              : AppColors.borderSubtle,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          fontSize: 10.5,
          color: color,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
