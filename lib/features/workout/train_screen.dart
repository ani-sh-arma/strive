import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'program_library_sheet.dart';

class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider).valueOrNull ?? const [];
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final activeSession = ref.watch(activeWorkoutSessionProvider);
    final exerciseMap = {for (final e in exercises) e.id: e};

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text('Workouts', style: AppTypography.displayMedium),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/routines/builder'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New routine'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GradientAccentButton(
              label: activeSession != null
                  ? 'Resume workout'
                  : 'Start empty workout',
              icon: Icons.play_arrow_rounded,
              onPressed: () async {
                final controller =
                    ref.read(activeWorkoutControllerProvider.notifier);
                if (activeSession != null) {
                  if (ref.read(activeWorkoutControllerProvider).session == null) {
                    await controller.resumeSession(activeSession);
                  }
                } else {
                  await controller.startEmptyWorkout();
                }
                if (context.mounted) await context.push('/workout/active');
              },
            ),
            const SizedBox(height: 28),
            const PlainSectionHeader(title: 'Your routines'),
            const SizedBox(height: 8),
            if (routines.isEmpty)
              ObsidianCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    Text(
                      'No routines yet',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Save your favorite workouts so you can start logging in one tap.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GradientAccentButton(
                      label: 'Create your first routine',
                      expanded: false,
                      height: 44,
                      onPressed: () => context.push('/routines/builder'),
                    ),
                  ],
                ),
              )
            else
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.borderSubtle, width: 1),
                  ),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < routines.length; i++)
                      _RoutineRow(
                        routine: routines[i],
                        muscleSummary: _muscleSummaryFor(
                          routines[i],
                          exerciseMap,
                        ),
                        showDivider: true,
                        onStart: () async {
                          await ref
                              .read(activeWorkoutControllerProvider.notifier)
                              .startFromRoutine(routines[i]);
                          if (context.mounted) {
                            await context.push('/workout/active');
                          }
                        },
                        onEdit: () => context.push(
                          '/routines/builder?id=${routines[i].id}',
                        ),
                        onDelete: () =>
                            _confirmDeleteRoutine(context, ref, routines[i]),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 28),
            const PlainSectionHeader(title: 'Tools'),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.borderSubtle, width: 1),
                ),
              ),
              child: Column(
                children: [
                  FlatActionRow(
                    title: 'Exercises',
                    subtitle: '${exercises.length} exercises by muscle',
                    leadingIcon: Icons.menu_book_outlined,
                    showDivider: true,
                    onTap: () => context.push('/exercises'),
                  ),
                  FlatActionRow(
                    key: const Key('browse_programs_card'),
                    title: 'Training plans',
                    subtitle: 'Ready-made weekly plans',
                    leadingIcon: Icons.calendar_view_week_outlined,
                    showDivider: true,
                    onTap: () => showProgramLibrarySheet(context),
                  ),
                  FlatActionRow(
                    key: const Key('warmup_mobility_card'),
                    title: 'Warm-up & stretches',
                    subtitle: 'Quick warm-up and stretch guide',
                    leadingIcon: Icons.self_improvement_outlined,
                    showDivider: false,
                    onTap: () => context.push('/mobility'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _muscleSummaryFor(
    WorkoutRoutine routine,
    Map<String, Exercise> exerciseMap,
  ) {
    final groupIds = <String>{};
    for (final item in routine.exercises) {
      final ex = exerciseMap[item.exerciseId];
      if (ex == null) continue;
      for (final mw in ex.primaryWeights) {
        final g = AnatomyIds.subMuscleToGroup[mw.subMuscleId];
        if (g != null) groupIds.add(g);
      }
    }
    final names = groupIds
        .map((id) => AnatomyIds.groupDisplayNames[id] ?? id)
        .toList(growable: false);
    final exerciseCount = routine.exercises.length;
    final exerciseLabel =
        '$exerciseCount ${exerciseCount == 1 ? 'exercise' : 'exercises'}';
    if (names.isEmpty) {
      return exerciseLabel;
    }
    final shown = names.take(4).join(', ');
    final extra = names.length > 4 ? ', +${names.length - 4} more' : '';
    return '$exerciseLabel, $shown$extra';
  }

  static Future<void> _confirmDeleteRoutine(
    BuildContext context,
    WidgetRef ref,
    WorkoutRoutine routine,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete routine?'),
        content: Text('Remove "${routine.name}" from your saved routines?'),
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
      await ref.read(workoutRepositoryProvider).deleteRoutine(routine.id);
    }
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({
    required this.routine,
    required this.muscleSummary,
    required this.showDivider,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkoutRoutine routine;
  final String muscleSummary;
  final bool showDivider;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onEdit,
        splashColor: AppColors.ink.withValues(alpha: 0.06),
        highlightColor: AppColors.surfaceControl.withValues(alpha: 0.25),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: showDivider
                ? const Border(
                    bottom: BorderSide(
                      color: AppColors.borderSubtle,
                      width: 1,
                    ),
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        muscleSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: AppColors.inkMuted,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit routine')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: AppColors.mutedCoral),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                FilledButton(
                  onPressed: onStart,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryCta,
                    foregroundColor: AppColors.textOnAccent,
                    minimumSize: const Size(64, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
