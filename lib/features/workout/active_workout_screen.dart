import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'exercise_picker_sheet.dart';

class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activeWorkoutControllerProvider);
    final controller = ref.read(activeWorkoutControllerProvider.notifier);
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final exerciseMap = {for (final e in exercises) e.id: e};

    final session = state.session;
    if (session == null) {
      return Scaffold(
        backgroundColor: AppColors.oledBackground,
        appBar: AppBar(title: const Text('Workout')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.fitness_center_rounded,
                  size: 40,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Text('No active workout', style: AppTypography.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Start a quick session or pick a routine to begin logging sets.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 20),
                GradientAccentButton(
                  label: 'Start workout',
                  expanded: false,
                  onPressed: () => controller.startEmptyWorkout(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: Column(
          children: [
            _LoggerHeader(
              workoutName: session.name,
              elapsedSeconds: state.elapsedSeconds,
              xpEarned: state.sessionXpEarned,
              completedSets: state.completedSetsCount,
              totalReps: state.totalCompletedReps,
              totalVolumeKg: state.totalVolumeKg,
              weightUnit: prefs.weightUnit,
              restActive: state.restActive,
              restRemainingSeconds: state.restRemainingSeconds,
              restDurationSeconds: state.restDurationSeconds,
              onBack: () => context.pop(),
              onRename: () => _showRenameDialog(context, session.name, controller),
              onRestTap: () => _showRestTimerSheet(context, ref),
              onAdjustRest: controller.adjustRestTimer,
              onFinish: () => _confirmFinish(context, ref),
              onDiscard: () => _confirmDiscard(context, controller),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
                children: [
                  if (state.exerciseOrder.isEmpty)
                    ObsidianCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: AppColors.accentEmerald,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Add your first exercise',
                            style: AppTypography.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Every completed working set automatically updates your 28 sub-muscle heatmap and awards XP.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: 16),
                          GradientAccentButton(
                            label: 'Add exercise',
                            icon: Icons.search_rounded,
                            expanded: false,
                            onPressed: () async {
                              final picked = await showExercisePickerSheet(context);
                              if (picked != null) {
                                await controller.addExercise(picked);
                              }
                            },
                          ),
                        ],
                      ),
                    )
                  else
                    ...state.exerciseOrder.map((exId) {
                      final ex = exerciseMap[exId];
                      if (ex == null) return const SizedBox.shrink();
                      final sets = state.setsForExercise(exId);
                      final prevSets =
                          state.previousSetsByExercise[exId] ?? const [];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _ExerciseLogCard(
                          exercise: ex,
                          sets: sets,
                          previousSets: prevSets,
                          weightUnit: prefs.weightUnit,
                          onTogglePerArm: (val) =>
                              controller.toggleExercisePerArm(exId, val),
                          onAddSet: () => controller.addSet(exId),
                          onCompleteAll: () =>
                              controller.completeAllSetsForExercise(exId),
                          onRemoveExercise: () =>
                              controller.removeExercise(exId),
                          onUpdateSet: controller.updateSet,
                          onToggleComplete: controller.toggleSetCompleted,
                          onDeleteSet: controller.deleteSet,
                        ),
                      );
                    }),
                  if (state.exerciseOrder.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showExercisePickerSheet(context);
                        if (picked != null) {
                          await controller.addExercise(picked);
                        }
                      },
                      icon: const Icon(
                        Icons.add_rounded,
                        color: AppColors.accentEmerald,
                      ),
                      label: const Text('Add exercise'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: state.exerciseOrder.isNotEmpty
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.accentEmerald,
              foregroundColor: AppColors.textOnAccent,
              elevation: 4,
              onPressed: state.isBusy ? null : () => _confirmFinish(context, ref),
              icon: const Icon(Icons.flag_rounded, size: 19),
              label: Text(
                'Finish',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textOnAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    String currentName,
    ActiveWorkoutController controller,
  ) async {
    final textController = TextEditingController(text: currentName);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename workout'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Workout name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(textController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated != null && updated.trim().isNotEmpty) {
      controller.renameSession(updated);
    }
  }

  void _showRestTimerSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceBase,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(activeWorkoutControllerProvider);
          final controller = ref.read(activeWorkoutControllerProvider.notifier);
          final presets = [60, 90, 120, 180];

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rest timer', style: AppTypography.headlineLarge),
                const SizedBox(height: 6),
                Text(
                  'Automatically starts when you complete a set and vibrates at 0:00.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    state.restActive
                        ? UnitConverter.formatDuration(
                            Duration(seconds: state.restRemainingSeconds),
                          )
                        : UnitConverter.formatDuration(
                            Duration(seconds: state.restDurationSeconds),
                          ),
                    style: AppTypography.metricLarge(
                      color: state.restActive
                          ? AppColors.accentEmerald
                          : AppColors.textPrimary,
                    ).copyWith(fontSize: 44),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: () => controller.adjustRestTimer(-15),
                      child: const Text('-15s'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (state.restActive) {
                          controller.stopRestTimer();
                        } else {
                          controller.startRestTimer();
                        }
                      },
                      icon: Icon(
                        state.restActive
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(state.restActive ? 'Stop' : 'Start'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => controller.adjustRestTimer(15),
                      child: const Text('+15s'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('Presets', style: AppTypography.labelMedium),
                const SizedBox(height: 8),
                Row(
                  children: presets.map((sec) {
                    final selected = state.restDurationSeconds == sec;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: sec == presets.last ? 0 : 8,
                        ),
                        child: ChoiceChip(
                          label: Center(child: Text('${sec}s')),
                          selected: selected,
                          onSelected: (_) {
                            controller.setRestDuration(sec);
                            controller.startRestTimer(sec);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDiscard(
    BuildContext context,
    ActiveWorkoutController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard workout?'),
        content: const Text(
          'This removes the active session and its sets from your log.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep training'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentCoral,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.discardWorkout();
      if (context.mounted) context.pop();
    }
  }

  Future<void> _confirmFinish(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(activeWorkoutControllerProvider.notifier);
    final prefs =
        ref.read(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final summary = await controller.finishWorkout();
    if (summary == null || !context.mounted) return;

    unawaited(HapticFeedback.mediumImpact());
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _FinishSummaryDialog(
        summary: summary,
        weightUnit: prefs.weightUnit,
      ),
    );
    if (context.mounted) context.pop();
  }
}

class _LoggerHeader extends StatelessWidget {
  const _LoggerHeader({
    required this.workoutName,
    required this.elapsedSeconds,
    required this.xpEarned,
    required this.completedSets,
    required this.totalReps,
    required this.totalVolumeKg,
    required this.weightUnit,
    required this.restActive,
    required this.restRemainingSeconds,
    required this.restDurationSeconds,
    required this.onBack,
    required this.onRename,
    required this.onRestTap,
    required this.onAdjustRest,
    required this.onFinish,
    required this.onDiscard,
  });

  final String workoutName;
  final int elapsedSeconds;
  final int xpEarned;
  final int completedSets;
  final int totalReps;
  final double totalVolumeKg;
  final WeightUnit weightUnit;
  final bool restActive;
  final int restRemainingSeconds;
  final int restDurationSeconds;
  final VoidCallback onBack;
  final VoidCallback onRename;
  final VoidCallback onRestTap;
  final ValueChanged<int> onAdjustRest;
  final VoidCallback onFinish;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final elapsed = UnitConverter.formatDuration(Duration(seconds: elapsedSeconds));
    final restText = restActive
        ? UnitConverter.formatDuration(Duration(seconds: restRemainingSeconds))
        : 'OFF (${restDurationSeconds}s)';

    return Container(
      color: AppColors.surfaceBase,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Minimize',
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 26),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onRename,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workoutName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineMedium,
                      ),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            elapsed,
                            style: AppTypography.metricSmall(
                              color: AppColors.textSecondary,
                            ).copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentEmerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.accentEmerald.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 13,
                      color: AppColors.accentEmerald,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'XP +$xpEarned',
                      style: AppTypography.metricSmall(
                        color: AppColors.accentEmerald,
                      ).copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'rename') onRename();
                  if (value == 'finish') onFinish();
                  if (value == 'discard') onDiscard();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'rename', child: Text('Rename workout')),
                  PopupMenuItem(value: 'finish', child: Text('Finish workout')),
                  PopupMenuItem(
                    value: 'discard',
                    child: Text(
                      'Discard workout',
                      style: TextStyle(color: AppColors.accentCoral),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$completedSets sets • $totalReps reps • ${UnitConverter.formatVolume(totalVolumeKg, weightUnit)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.metricSmall(
                      color: AppColors.textSecondary,
                    ).copyWith(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onRestTap,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: restActive
                          ? AppColors.accentCyan.withValues(alpha: 0.16)
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: restActive
                            ? AppColors.accentCyan.withValues(alpha: 0.5)
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 13,
                          color: restActive
                              ? AppColors.accentCyan
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          restText,
                          style: AppTypography.metricSmall(
                            color: restActive
                                ? AppColors.accentCyan
                                : AppColors.textSecondary,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
                if (restActive) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => onAdjustRest(15),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        '+15s',
                        style: AppTypography.metricSmall(
                          color: AppColors.accentCyan,
                        ).copyWith(fontSize: 10.5),
                      ),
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

class _ExerciseLogCard extends StatelessWidget {
  const _ExerciseLogCard({
    required this.exercise,
    required this.sets,
    required this.previousSets,
    required this.weightUnit,
    required this.onTogglePerArm,
    required this.onAddSet,
    required this.onCompleteAll,
    required this.onRemoveExercise,
    required this.onUpdateSet,
    required this.onToggleComplete,
    required this.onDeleteSet,
  });

  final Exercise exercise;
  final List<LoggedSet> sets;
  final List<LoggedSet> previousSets;
  final WeightUnit weightUnit;
  final ValueChanged<bool> onTogglePerArm;
  final VoidCallback onAddSet;
  final VoidCallback onCompleteAll;
  final VoidCallback onRemoveExercise;
  final ValueChanged<LoggedSet> onUpdateSet;
  final ValueChanged<LoggedSet> onToggleComplete;
  final ValueChanged<String> onDeleteSet;

  @override
  Widget build(BuildContext context) {
    final isPerArm = sets.isNotEmpty
        ? sets.first.isPerArm
        : exercise.isUnilateral;

    final primaryLabels = exercise.primaryWeights
        .map((w) => AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId)
        .toList();
    final secondaryLabels = exercise.secondaryWeights
        .map((w) => AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId)
        .take(2)
        .toList();

    String? ghostText;
    if (previousSets.isNotEmpty) {
      final first = previousSets.first;
      ghostText =
          'Last: ${previousSets.length}×${first.reps} @ ${UnitConverter.formatWeight(first.weightKg, weightUnit)}';
    }

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name, style: AppTypography.titleMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        ...primaryLabels.map(
                          (label) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentEmerald
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.accentEmerald
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              label,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.accentEmerald,
                                fontSize: 10,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        ),
                        ...secondaryLabels.map(
                          (label) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Text(
                              '$label · 0.5×',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 10,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ),
                      ],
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
                  if (v == 'perArm') onTogglePerArm(!isPerArm);
                  if (v == 'remove') onRemoveExercise();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'perArm',
                    child: Text(
                      isPerArm
                          ? 'Switch to bilateral load'
                          : 'Switch to per-arm load',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      'Remove exercise',
                      style: TextStyle(color: AppColors.accentCoral),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (ghostText != null)
                Expanded(
                  child: Text(
                    ghostText,
                    style: AppTypography.metricSmall(color: AppColors.textMuted)
                        .copyWith(fontSize: 11.5),
                  ),
                )
              else
                const Spacer(),
              InkWell(
                onTap: () => onTogglePerArm(!isPerArm),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPerArm
                        ? AppColors.accentCyan.withValues(alpha: 0.14)
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isPerArm
                          ? AppColors.accentCyan.withValues(alpha: 0.45)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    isPerArm ? 'Per arm (×2)' : 'Bilateral',
                    style: AppTypography.labelSmall.copyWith(
                      color: isPerArm
                          ? AppColors.accentCyan
                          : AppColors.textMuted,
                      fontSize: 10.5,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Table Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                const SizedBox(
                  width: 34,
                  child: Text('Set', style: AppTypography.labelSmall),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isPerArm
                        ? 'Weight/arm (${weightUnit.symbol})'
                        : 'Weight (${weightUnit.symbol})',
                    style: AppTypography.labelSmall,
                  ),
                ),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 62,
                  child: Text('Reps', style: AppTypography.labelSmall),
                ),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 52,
                  child: Center(
                    child: Text('RPE', style: AppTypography.labelSmall),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          const SizedBox(height: 2),
          ...List.generate(sets.length, (idx) {
            final set = sets[idx];
            return Dismissible(
              key: ValueKey(set.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentCoral.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.accentCoral,
                  size: 18,
                ),
              ),
              onDismissed: (_) => onDeleteSet(set.id),
              child: _SetRow(
                index: idx + 1,
                set: set,
                weightUnit: weightUnit,
                onUpdate: onUpdateSet,
                onToggleComplete: () => onToggleComplete(set),
              ),
            );
          }),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onAddSet,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.accentEmerald,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: AppColors.accentEmerald.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Add set'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton.icon(
                  onPressed: onCompleteAll,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.borderSubtle),
                    ),
                  ),
                  icon: const Icon(Icons.done_all_rounded, size: 17),
                  label: const Text('Complete all'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.weightUnit,
    required this.onUpdate,
    required this.onToggleComplete,
  });

  final int index;
  final LoggedSet set;
  final WeightUnit weightUnit;
  final ValueChanged<LoggedSet> onUpdate;
  final VoidCallback onToggleComplete;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late TextEditingController _weightCtrl;
  late TextEditingController _repsCtrl;
  final _weightFocus = FocusNode();
  final _repsFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(text: _displayWeight(widget.set.weightKg));
    _repsCtrl = TextEditingController(
      text: widget.set.reps > 0 ? widget.set.reps.toString() : '',
    );
  }

  @override
  void didUpdateWidget(covariant _SetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_weightFocus.hasFocus &&
        (oldWidget.set.weightKg != widget.set.weightKg ||
            oldWidget.weightUnit != widget.weightUnit)) {
      _weightCtrl.text = _displayWeight(widget.set.weightKg);
    }
    if (!_repsFocus.hasFocus && oldWidget.set.reps != widget.set.reps) {
      _repsCtrl.text = widget.set.reps > 0 ? widget.set.reps.toString() : '';
    }
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _repsCtrl.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  String _displayWeight(double kg) {
    if (kg <= 0) return '';
    return UnitConverter.formatWeight(kg, widget.weightUnit, includeUnit: false);
  }

  void _cycleSetType() {
    const order = [
      SetType.working,
      SetType.warmup,
      SetType.dropset,
      SetType.failure,
    ];
    final next = order[(order.indexOf(widget.set.setType) + 1) % order.length];
    widget.onUpdate(widget.set.copyWith(setType: next));
  }

  Future<void> _pickRpe() async {
    final chosen = await showModalBottomSheet<double?>(
      context: context,
      backgroundColor: AppColors.surfaceBase,
      builder: (context) {
        final values = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select RPE', style: AppTypography.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Proximity to failure (RPE 10 = 0 reps in reserve).',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: values.map((r) {
                  final active = widget.set.rpe == r;
                  final label = r % 1 == 0 ? r.toInt().toString() : r.toStringAsFixed(1);
                  return ChoiceChip(
                    label: Text(
                      '🔥 $label',
                      style: AppTypography.metricSmall(
                        color: active
                            ? AppColors.oledBackground
                            : AppColors.textPrimary,
                      ),
                    ),
                    selected: active,
                    selectedColor: AppColors.accentAmber,
                    onSelected: (_) => Navigator.of(context).pop(r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(-1.0),
                child: const Text('Clear RPE'),
              ),
            ],
          ),
        );
      },
    );
    if (chosen == null) return;
    if (chosen < 0) {
      widget.onUpdate(widget.set.copyWith(clearRpe: true));
    } else {
      widget.onUpdate(widget.set.copyWith(rpe: chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.set.isCompleted;
    final typeBadge = switch (widget.set.setType) {
      SetType.warmup => ('W', AppColors.accentCyan),
      SetType.dropset => ('D', AppColors.accentViolet),
      SetType.failure => ('F', AppColors.accentCoral),
      SetType.working => (widget.index.toString(), AppColors.textSecondary),
    };

    final rpeVal = widget.set.rpe;
    final rpeColor = rpeVal == null
        ? AppColors.textMuted
        : rpeVal >= 9.5
            ? AppColors.accentCoral
            : rpeVal >= 8.0
                ? AppColors.accentAmber
                : AppColors.accentCyan;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: completed
            ? AppColors.accentEmerald.withValues(alpha: 0.08)
            : AppColors.surfaceElevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: completed
              ? AppColors.accentEmerald.withValues(alpha: 0.35)
              : AppColors.borderSubtle.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: _cycleSetType,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 34,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                typeBadge.$1,
                style: AppTypography.metricSmall(color: typeBadge.$2),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: _weightCtrl,
                focusNode: _weightFocus,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                style: AppTypography.metricSmall(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: '0',
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  fillColor: AppColors.surfaceBase,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: const BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
                onChanged: (raw) {
                  final val = double.tryParse(raw.trim());
                  if (val == null || val < 0) return;
                  final canonicalKg =
                      UnitConverter.toCanonicalKg(val, widget.weightUnit);
                  widget.onUpdate(widget.set.copyWith(weightKg: canonicalKg));
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 62,
            height: 36,
            child: TextField(
              controller: _repsCtrl,
              focusNode: _repsFocus,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: AppTypography.metricSmall(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: '0',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                fillColor: AppColors.surfaceBase,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
              ),
              onChanged: (raw) {
                final val = int.tryParse(raw.trim());
                if (val == null || val < 0) return;
                widget.onUpdate(widget.set.copyWith(reps: val));
              },
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _pickRpe,
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 52,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rpeVal != null
                    ? rpeColor.withValues(alpha: 0.14)
                    : AppColors.surfaceBase,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: rpeVal != null
                      ? rpeColor.withValues(alpha: 0.45)
                      : AppColors.borderSubtle,
                ),
              ),
              child: Text(
                rpeVal == null
                    ? '🔥'
                    : '🔥${rpeVal % 1 == 0 ? rpeVal.toInt() : rpeVal.toStringAsFixed(1)}',
                style: AppTypography.metricSmall(color: rpeColor)
                    .copyWith(fontSize: 11),
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: widget.onToggleComplete,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: completed
                    ? AppColors.accentEmerald
                    : AppColors.surfaceHighest,
                border: Border.all(
                  color: completed
                      ? AppColors.accentEmerald
                      : AppColors.borderStrong,
                  width: 1.4,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 18,
                color: completed
                    ? AppColors.textOnAccent
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishSummaryDialog extends StatelessWidget {
  const _FinishSummaryDialog({
    required this.summary,
    required this.weightUnit,
  });

  final WorkoutFinishSummary summary;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.accentEmerald.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.kineticEmerald,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.textOnAccent,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text('Workout complete', style: AppTypography.headlineLarge),
            const SizedBox(height: 4),
            Text(summary.sessionName, style: AppTypography.bodyMedium),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                gradient: AppGradients.rankObsidian,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '+${summary.xpEarned} XP earned',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metricMedium(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (summary.zeroGapBonusAwarded) ...[
              const SizedBox(height: 10),
              const MetricPill(
                icon: Icons.verified_rounded,
                value: 'ZERO GAPS',
                label: 'Weekly bonus unlocked',
                accentColor: AppColors.accentEmerald,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: 'Duration',
                    value: UnitConverter.formatDuration(summary.duration),
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Sets',
                    value: summary.completedSets.toString(),
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Volume',
                    value: UnitConverter.formatVolume(
                      summary.totalVolumeKg,
                      weightUnit,
                      compact: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: 'Groups hit',
                    value: '${summary.musclesHitCount}/11',
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Gaps closed',
                    value: summary.newlyClosedBlindSpots.toString(),
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Total reps',
                    value: summary.totalReps.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GradientAccentButton(
              label: 'Done',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTypography.metricMedium()),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.bodySmall),
      ],
    );
  }
}
