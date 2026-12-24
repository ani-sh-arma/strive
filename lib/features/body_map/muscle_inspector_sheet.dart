import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'body_map_colors.dart';

/// Slides up when tapping any muscle in the 3D/2D body map or attention list.
/// Displays plain weekly set progress, recovery freshness, a concise form tip,
/// and exercises with quick chalk-white `Log` actions.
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

  /// Presents this sheet using the warm matte graphite modal style.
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
      showDragHandle: false,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.scrim,
      builder: (sheetContext) => MuscleInspectorSheet(
        subMuscle: subMuscle,
        stats: stats,
        muscleGroupName: muscleGroupName,
        exercises: exercises,
        mastery: mastery,
        onQuickLogExercise: (exercise) {
          Navigator.of(sheetContext).pop();
          onQuickLogExercise(exercise);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSets = stats?.effectiveWeeklySets ?? 0.0;
    final targetSets = stats?.targetWeeklySets ?? subMuscle.defaultWeeklyMinSets;
    final recovery = (stats?.recoveryPercent ?? 100.0).clamp(0.0, 100.0);
    final status = stats?.status ?? VolumeStatus.zero;
    final recoveryColor = BodyMapColors.recoveryColor(recovery);
    final volumeColor = BodyMapColors.volumeColor(status);
    final targetProgress =
        targetSets > 0 ? (effectiveSets / targetSets).clamp(0.0, 1.0) : 0.0;
    final formattedSets = effectiveSets % 1 == 0
        ? effectiveSets.toInt().toString()
        : effectiveSets.toStringAsFixed(1);

    return DraggableScrollableSheet(
      initialChildSize: 0.66,
      minChildSize: 0.44,
      maxChildSize: 0.90,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppColors.borderSubtle, width: 1),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: Container(
                  width: 36,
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
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  children: [
                    // Header: Muscle name, parent group caption, plain status pill
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                muscleGroupName,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subMuscle.name,
                                style: AppTypography.headlineLarge.copyWith(
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: HeatStatusPill(
                            status: status,
                            labelOverride:
                                BodyMapColors.volumeStatusLabel(status),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Clean 2-metric stat strip
                    StatStrip(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      items: [
                        StatStripItem(
                          value: '$formattedSets / $targetSets',
                          label: 'Sets this week',
                          valueColor: status == VolumeStatus.zero
                              ? AppColors.ink
                              : volumeColor,
                        ),
                        StatStripItem(
                          value: '${recovery.round()}%',
                          label: 'Recovery',
                          valueColor: recoveryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Subtle weekly progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: targetProgress,
                        minHeight: 5,
                        backgroundColor: AppColors.surfaceControl,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          status == VolumeStatus.zero
                              ? AppColors.surfaceControl
                              : volumeColor,
                        ),
                      ),
                    ),

                    // Plain form tip block
                    if (subMuscle.functionCue.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Divider(
                        height: 1,
                        color: AppColors.borderSubtle,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Form tip',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subMuscle.functionCue,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    const Divider(
                      height: 1,
                      color: AppColors.borderSubtle,
                    ),
                    const SizedBox(height: 16),

                    // Targeted exercises list
                    const PlainSectionHeader(title: 'Exercises'),
                    const SizedBox(height: 6),
                    if (exercises.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No exercises found for this muscle.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < exercises.length; i++)
                        _ExerciseQuickLogRow(
                          exercise: exercises[i],
                          showDivider: i < exercises.length - 1,
                          onQuickLog: () => onQuickLogExercise(exercises[i]),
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

class _ExerciseQuickLogRow extends StatelessWidget {
  const _ExerciseQuickLogRow({
    required this.exercise,
    required this.showDivider,
    required this.onQuickLog,
  });

  final Exercise exercise;
  final bool showDivider;
  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _equipmentLabel(exercise.equipment),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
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
                color: AppColors.primaryCta,
                borderRadius: BorderRadius.circular(10),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onQuickLog,
                splashColor: AppColors.textOnAccent.withValues(alpha: 0.12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 38),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        'Log',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textOnAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!showDivider) return row;

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: row,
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
        EquipmentType.smithMachine => 'Smith machine',
        EquipmentType.other => 'Other',
      };
}
