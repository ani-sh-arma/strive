import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/domain/program_templates_catalog.dart';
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
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Train', style: AppTypography.displayMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Start a session or craft a balanced split.',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/routines/builder'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New split'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GradientAccentButton(
              label: activeSession != null
                  ? 'Resume active workout'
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
            const SizedBox(height: 12),
            ObsidianCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 14,
              onTap: () => context.push('/exercises'),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentCyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.accentCyan,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exercise & anatomy library',
                          style: AppTypography.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercises.length} exercises mapped across 28 sub-muscles',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ObsidianCard(
              key: const Key('browse_programs_card'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 14,
              onTap: () => showProgramLibrarySheet(context),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentEmerald.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_mosaic_rounded,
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
                          'Browse programs',
                          style: AppTypography.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${ProgramTemplatesCatalog.templates.length} proven splits — Upper/Lower, PPL, Full Body & Torso/Limbs',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ObsidianCard(
              key: const Key('warmup_mobility_card'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 14,
              onTap: () => context.push('/mobility'),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.self_improvement_rounded,
                      color: AppColors.accentAmber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Warm-up & mobility',
                          style: AppTypography.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Dynamic prep, ramp-up sets & joint pain check-ins',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: 'Routines',
              subtitle: '${routines.length} saved splits',
              actionLabel: '+ Create',
              onAction: () => context.push('/routines/builder'),
            ),
            const SizedBox(height: 10),
            if (routines.isEmpty)
              ObsidianCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('No routines yet', style: AppTypography.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Create a custom routine and check its live 11-muscle coverage.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              )
            else
              ...routines.map((routine) {
                final groupIds = <String>{};
                for (final item in routine.exercises) {
                  final ex = exerciseMap[item.exerciseId];
                  if (ex == null) continue;
                  for (final mw in ex.primaryWeights) {
                    final g = AnatomyIds.subMuscleToGroup[mw.subMuscleId];
                    if (g != null) groupIds.add(g);
                  }
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RoutineCard(
                    routine: routine,
                    groupIds: groupIds.toList(),
                    onStart: () async {
                      await ref
                          .read(activeWorkoutControllerProvider.notifier)
                          .startFromRoutine(routine);
                      if (context.mounted) {
                        await context.push('/workout/active');
                      }
                    },
                    onEdit: () =>
                        context.push('/routines/builder?id=${routine.id}'),
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete routine?'),
                          content: Text(
                            'Remove "${routine.name}" from your saved routines?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentCoral,
                                foregroundColor: AppColors.textPrimary,
                              ),
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await ref
                            .read(workoutRepositoryProvider)
                            .deleteRoutine(routine.id);
                      }
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.groupIds,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkoutRoutine routine;
  final List<String> groupIds;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.all(15),
      borderRadius: 16,
      onTap: onStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(routine.name, style: AppTypography.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${routine.exercises.length} exercises • ${routine.totalTargetSets} target sets',
                      style: AppTypography.metricSmall(
                        color: AppColors.textSecondary,
                      ).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textMuted,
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
                      style: TextStyle(color: AppColors.accentCoral),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (routine.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              routine.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall,
            ),
          ],
          if (groupIds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: groupIds
                  .take(6)
                  .map(
                    (id) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        AnatomyIds.groupDisplayNames[id] ?? id,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                          letterSpacing: 0,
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
                child: OutlinedButton(
                  onPressed: onEdit,
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Start'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
