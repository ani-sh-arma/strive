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
import '../../core/domain/entities/overload_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'exercise_picker_sheet.dart';
import 'plate_calculator_sheet.dart';

String _prPlainLabel(PrType type) => switch (type) {
      PrType.weight => 'Weight best',
      PrType.reps => 'Rep best',
      PrType.volume => 'Volume best',
      PrType.e1rm => 'Strength best',
    };

class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<PersonalRecordBannerEvent?>(
      activeWorkoutControllerProvider.select((s) => s.lastPrEvent),
      (previous, next) {
        if (next == null || next.sequence == previous?.sequence) return;
        final prLabels = next.records.map((r) => _prPlainLabel(r.type)).join(', ');
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.surfaceRaised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: AppColors.ochre.withValues(alpha: 0.45),
                ),
              ),
              duration: const Duration(seconds: 3),
              content: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: AppColors.ochre,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New best, ${next.exerciseName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.ochre,
                          ),
                        ),
                        Text(
                          '$prLabels (+${next.xpAwarded} XP)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.metricSmall(
                            color: AppColors.ink,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
      },
    );

    final state = ref.watch(activeWorkoutControllerProvider);
    final controller = ref.read(activeWorkoutControllerProvider.notifier);
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final exerciseMap = {for (final e in exercises) e.id: e};
    final supersetLabels = state.supersetLabels;

    final session = state.session;
    if (session == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.canvas,
          title: const Text('Workout'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.fitness_center_rounded,
                  size: 40,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(height: 12),
                Text('No active workout', style: AppTypography.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Start a quick workout or pick a routine to begin logging sets.',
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
      backgroundColor: AppColors.canvas,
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
              onRename: () =>
                  _showRenameDialog(context, session.name, controller),
              onRestTap: () => _showRestTimerSheet(context, ref),
              onAdjustRest: controller.adjustRestTimer,
              onFinish: () => _confirmFinish(context, ref),
              onDiscard: () => _confirmDiscard(context, controller),
            ),
            const Divider(height: 1, color: AppColors.borderSubtle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                              color: AppColors.surfaceRaised,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: AppColors.borderSubtle),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: AppColors.ink,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Add your first exercise',
                            style: AppTypography.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Every completed set updates your muscle map and awards XP.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          GradientAccentButton(
                            label: 'Add exercise',
                            icon: Icons.search_rounded,
                            expanded: false,
                            onPressed: () async {
                              final picked =
                                  await showExercisePickerSheet(context);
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
                      final rec = state.recommendationsByExercise[exId];
                      final supersetLabel = supersetLabels[exId];
                      final otherExercises = [
                        for (final otherId in state.exerciseOrder)
                          if (otherId != exId && exerciseMap[otherId] != null)
                            exerciseMap[otherId]!,
                      ];
                      final initialPlateKg = sets
                              .where((s) => !s.isCompleted && s.weightKg > 0)
                              .map((s) => s.weightKg)
                              .firstOrNull ??
                          (rec != null && rec.suggestedWeightKg > 0
                              ? rec.suggestedWeightKg
                              : 60.0);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _ExerciseLogCard(
                          exercise: ex,
                          sets: sets,
                          previousSets: prevSets,
                          recommendation: rec,
                          supersetLabel: supersetLabel,
                          prsBySetId: state.sessionPrsBySetId,
                          canLinkSuperset: otherExercises.isNotEmpty,
                          weightUnit: prefs.weightUnit,
                          onTogglePerArm: (val) =>
                              controller.toggleExercisePerArm(exId, val),
                          onAddSet: () => controller.addSet(exId),
                          onCompleteAll: () =>
                              controller.completeAllSetsForExercise(exId),
                          onRemoveExercise: () =>
                              controller.removeExercise(exId),
                          onOpenPlateCalculator: () => showPlateCalculatorSheet(
                            context,
                            initialUnit: prefs.weightUnit,
                            initialWeightKg: initialPlateKg,
                            exerciseName: ex.name,
                            onApplyWeightKg: (kg) => controller
                                .applyWeightToNextIncompleteSet(exId, kg),
                          ),
                          onLinkSuperset: () => _showSupersetLinkSheet(
                            context,
                            sourceExercise: ex,
                            candidates: otherExercises,
                            supersetLabels: supersetLabels,
                            onSelected: (targetId) =>
                                controller.linkSuperset(exId, targetId),
                          ),
                          onUnlinkSuperset: supersetLabel == null
                              ? null
                              : () => controller.unlinkSuperset(exId),
                          onApplyRecommendation: rec == null ||
                                  rec.suggestedWeightKg <= 0
                              ? null
                              : () => controller.applyWeightToNextIncompleteSet(
                                    exId,
                                    rec.suggestedWeightKg,
                                  ),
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
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 19),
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
              backgroundColor: AppColors.primaryCta,
              foregroundColor: AppColors.textOnAccent,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onPressed:
                  state.isBusy ? null : () => _confirmFinish(context, ref),
              icon: const Icon(Icons.check_rounded, size: 19),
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
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => _RenameWorkoutDialog(initialName: currentName),
    );
    if (updated != null && updated.trim().isNotEmpty) {
      controller.renameSession(updated);
    }
  }

  void _showRestTimerSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(activeWorkoutControllerProvider);
          final controller = ref.read(activeWorkoutControllerProvider.notifier);
          final presets = [60, 90, 120, 180];

          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rest timer', style: AppTypography.headlineLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Starts automatically after each set and vibrates when time is up.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
                    ),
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
                        color:
                            state.restActive ? AppColors.sageMint : AppColors.ink,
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
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryCta,
                          foregroundColor: AppColors.textOnAccent,
                        ),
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
                            showCheckmark: false,
                            checkmarkColor: AppColors.canvas,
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
          'This removes the current workout and all logged sets.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.mutedCoral,
              foregroundColor: AppColors.canvas,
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
    final prefs = ref.read(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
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

  Future<void> _showSupersetLinkSheet(
    BuildContext context, {
    required Exercise sourceExercise,
    required List<Exercise> candidates,
    required Map<String, String> supersetLabels,
    required ValueChanged<String> onSelected,
  }) async {
    final chosenId = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pair superset', style: AppTypography.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Pair ${sourceExercise.name} with another exercise to alternate sets with shorter rest.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (context, idx) {
                    final candidate = candidates[idx];
                    final label = supersetLabels[candidate.id];
                    return FlatActionRow(
                      title: candidate.name,
                      leadingIcon: Icons.link_rounded,
                      leadingColor: AppColors.inkSecondary,
                      trailingText: label,
                      showChevron: false,
                      showDivider: idx < candidates.length - 1,
                      onTap: () => Navigator.of(context).pop(candidate.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (chosenId != null) {
      onSelected(chosenId);
    }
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
    final elapsed =
        UnitConverter.formatDuration(Duration(seconds: elapsedSeconds));
    final restText = restActive
        ? UnitConverter.formatDuration(Duration(seconds: restRemainingSeconds))
        : 'Rest ${restDurationSeconds}s';

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Minimize',
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 26,
                  color: AppColors.ink,
                ),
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
                            color: AppColors.inkMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            elapsed,
                            style: AppTypography.metricSmall(
                              color: AppColors.inkSecondary,
                            ).copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: onRestTap,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: restActive
                        ? AppColors.focusBlue.withValues(alpha: 0.14)
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: restActive
                          ? AppColors.focusBlue.withValues(alpha: 0.45)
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
                            ? AppColors.focusBlue
                            : AppColors.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restText,
                        style: AppTypography.metricSmall(
                          color: restActive
                              ? AppColors.focusBlue
                              : AppColors.inkSecondary,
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
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      '+15s',
                      style: AppTypography.metricSmall(
                        color: AppColors.ink,
                      ).copyWith(fontSize: 10.5),
                    ),
                  ),
                ),
              ],
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.inkSecondary,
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
                      style: TextStyle(color: AppColors.mutedCoral),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatStrip(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
            dividerHeight: 22,
            items: [
              StatStripItem(
                value: '$completedSets',
                label: 'Sets',
              ),
              StatStripItem(
                value: '$totalReps',
                label: 'Reps',
              ),
              StatStripItem(
                value: UnitConverter.formatVolume(
                  totalVolumeKg,
                  weightUnit,
                  compact: true,
                ),
                label: 'Total lifted',
              ),
              StatStripItem(
                value: '+$xpEarned',
                label: 'XP',
                valueColor: xpEarned > 0 ? AppColors.sageMint : AppColors.ink,
              ),
            ],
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
    required this.onOpenPlateCalculator,
    required this.onLinkSuperset,
    required this.onUpdateSet,
    required this.onToggleComplete,
    required this.onDeleteSet,
    this.recommendation,
    this.supersetLabel,
    this.prsBySetId = const {},
    this.canLinkSuperset = false,
    this.onUnlinkSuperset,
    this.onApplyRecommendation,
  });

  final Exercise exercise;
  final List<LoggedSet> sets;
  final List<LoggedSet> previousSets;
  final OverloadRecommendation? recommendation;
  final String? supersetLabel;
  final Map<String, List<PersonalRecord>> prsBySetId;
  final bool canLinkSuperset;
  final WeightUnit weightUnit;
  final ValueChanged<bool> onTogglePerArm;
  final VoidCallback onAddSet;
  final VoidCallback onCompleteAll;
  final VoidCallback onRemoveExercise;
  final VoidCallback onOpenPlateCalculator;
  final VoidCallback onLinkSuperset;
  final VoidCallback? onUnlinkSuperset;
  final VoidCallback? onApplyRecommendation;
  final ValueChanged<LoggedSet> onUpdateSet;
  final ValueChanged<LoggedSet> onToggleComplete;
  final ValueChanged<String> onDeleteSet;

  bool get _showPlateCalculator =>
      exercise.equipment == EquipmentType.barbell ||
      exercise.equipment == EquipmentType.ezBar ||
      exercise.equipment == EquipmentType.smithMachine ||
      !exercise.isBodyweight;

  @override
  Widget build(BuildContext context) {
    final isPerArm =
        sets.isNotEmpty ? sets.first.isPerArm : exercise.isUnilateral;

    final primaryLabels = exercise.primaryWeights
        .map(
          (w) => AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId,
        )
        .toList();
    final secondaryLabels = exercise.secondaryWeights
        .map(
          (w) => AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId,
        )
        .take(2)
        .toList();
    final muscleSubtitle = [
      ...primaryLabels,
      ...secondaryLabels,
    ].join(', ');

    String? ghostText;
    if (previousSets.isNotEmpty) {
      final first = previousSets.first;
      ghostText =
          'Last time: ${previousSets.length}×${first.reps} at ${UnitConverter.formatWeight(first.weightKg, weightUnit)}';
    }

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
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
                    Row(
                      children: [
                        if (supersetLabel != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            margin: const EdgeInsets.only(right: 7),
                            decoration: BoxDecoration(
                              color: AppColors.accentViolet
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: AppColors.accentViolet
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              supersetLabel!,
                              style: AppTypography.metricSmall(
                                color: AppColors.accentViolet,
                              ).copyWith(fontSize: 10.5),
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            exercise.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    if (muscleSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        muscleSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_showPlateCalculator)
                IconButton(
                  tooltip: 'Plates',
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(6),
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: onOpenPlateCalculator,
                  icon: const Icon(
                    Icons.calculate_outlined,
                    size: 19,
                    color: AppColors.inkSecondary,
                  ),
                ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.inkMuted,
                ),
                onSelected: (v) {
                  if (v == 'perArm') onTogglePerArm(!isPerArm);
                  if (v == 'plates') onOpenPlateCalculator();
                  if (v == 'linkSuperset') onLinkSuperset();
                  if (v == 'unlinkSuperset') onUnlinkSuperset?.call();
                  if (v == 'remove') onRemoveExercise();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'perArm',
                    child: Text(
                      isPerArm
                          ? 'Switch to both sides'
                          : 'Switch to each side',
                    ),
                  ),
                  if (_showPlateCalculator)
                    const PopupMenuItem(
                      value: 'plates',
                      child: Text('Plates'),
                    ),
                  if (canLinkSuperset)
                    const PopupMenuItem(
                      value: 'linkSuperset',
                      child: Text('Pair superset'),
                    ),
                  if (onUnlinkSuperset != null)
                    const PopupMenuItem(
                      value: 'unlinkSuperset',
                      child: Text('Unpair superset'),
                    ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      'Remove exercise',
                      style: TextStyle(color: AppColors.mutedCoral),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (recommendation != null) ...[
            const SizedBox(height: 10),
            _OverloadChip(
              recommendation: recommendation!,
              weightUnit: weightUnit,
              onApply: onApplyRecommendation,
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              if (ghostText != null)
                Expanded(
                  child: Text(
                    ghostText,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkMuted,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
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
                        ? AppColors.focusBlue.withValues(alpha: 0.14)
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isPerArm
                          ? AppColors.focusBlue.withValues(alpha: 0.4)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    isPerArm ? 'Each side' : 'Both sides',
                    style: AppTypography.labelSmall.copyWith(
                      color: isPerArm
                          ? AppColors.focusBlue
                          : AppColors.inkSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                        ? 'Per side (${weightUnit.symbol})'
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
                  color: AppColors.mutedCoral.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.mutedCoral,
                  size: 18,
                ),
              ),
              onDismissed: (_) => onDeleteSet(set.id),
              child: _SetRow(
                index: idx + 1,
                set: set,
                weightUnit: weightUnit,
                prs: prsBySetId[set.id] ?? const [],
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
                    backgroundColor: AppColors.surfaceRaised,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: AppColors.borderSubtle),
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
                    backgroundColor: AppColors.surfaceRaised,
                    foregroundColor: AppColors.inkSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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

class _OverloadChip extends StatelessWidget {
  const _OverloadChip({
    required this.recommendation,
    required this.weightUnit,
    this.onApply,
  });

  final OverloadRecommendation recommendation;
  final WeightUnit weightUnit;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final formattedWeight = UnitConverter.formatWeight(
      recommendation.suggestedWeightKg,
      weightUnit,
    );
    final (color, icon, label) = switch (recommendation.action) {
      OverloadAction.increaseLoad => (
          AppColors.sageMint,
          Icons.trending_up_rounded,
          'Next target: Try $formattedWeight for ${recommendation.suggestedRepsMin} reps',
        ),
      OverloadAction.addReps => (
          AppColors.focusBlue,
          Icons.add_task_rounded,
          'Next target: Add 1 rep at $formattedWeight',
        ),
      OverloadAction.holdConsolidate => (
          AppColors.ochre,
          Icons.pause_circle_outline_rounded,
          'Next target: Keep weight at $formattedWeight',
        ),
      OverloadAction.startFresh => (
          AppColors.inkSecondary,
          Icons.flag_outlined,
          'Next target: Start light for ${recommendation.suggestedRepsMin}–${recommendation.suggestedRepsMax} reps',
        ),
    };

    return InkWell(
      onTap: onApply,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.ink,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ),
            if (onApply != null) ...[
              const SizedBox(width: 8),
              Text(
                'Apply',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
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
    this.prs = const [],
  });

  final int index;
  final LoggedSet set;
  final WeightUnit weightUnit;
  final List<PersonalRecord> prs;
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
    _weightCtrl =
        TextEditingController(text: _displayWeight(widget.set.weightKg));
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
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) {
        final values = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0];
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select RPE', style: AppTypography.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'How hard the set felt (10 means no reps left).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: values.map((r) {
                    final active = widget.set.rpe == r;
                    final label =
                        r % 1 == 0 ? r.toInt().toString() : r.toStringAsFixed(1);
                    return ChoiceChip(
                      showCheckmark: false,
                      checkmarkColor: AppColors.canvas,
                      label: Text(
                        'RPE $label',
                        style: AppTypography.metricSmall(
                          color: active ? AppColors.canvas : AppColors.ink,
                        ),
                      ),
                      selected: active,
                      selectedColor: AppColors.primaryCta,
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
          ),
        );
      },
    );
    if (chosen == null || !mounted) return;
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
      SetType.warmup => ('W', AppColors.focusBlue),
      SetType.dropset => ('D', AppColors.accentViolet),
      SetType.failure => ('F', AppColors.mutedCoral),
      SetType.working => (widget.index.toString(), AppColors.inkSecondary),
    };

    final rpeVal = widget.set.rpe;
    final rpeColor = rpeVal == null
        ? AppColors.inkMuted
        : rpeVal >= 9.5
            ? AppColors.mutedCoral
            : rpeVal >= 8.0
                ? AppColors.ochre
                : AppColors.focusBlue;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      decoration: BoxDecoration(
        color: completed
            ? AppColors.sageMint.withValues(alpha: 0.08)
            : AppColors.surfaceRaised.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: widget.prs.isNotEmpty
              ? AppColors.ochre.withValues(alpha: 0.5)
              : completed
                  ? AppColors.sageMint.withValues(alpha: 0.28)
                  : AppColors.borderSubtle.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              InkWell(
                onTap: _cycleSetType,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 34,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceControl,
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
                    style: AppTypography.metricSmall(color: AppColors.ink),
                    decoration: InputDecoration(
                      hintText: '0',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide:
                            const BorderSide(color: AppColors.borderSubtle),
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
                  style: AppTypography.metricSmall(color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: '0',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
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
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: rpeVal != null
                          ? rpeColor.withValues(alpha: 0.4)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    rpeVal == null
                        ? '—'
                        : (rpeVal % 1 == 0
                            ? rpeVal.toInt().toString()
                            : rpeVal.toStringAsFixed(1)),
                    style: AppTypography.metricSmall(color: rpeColor)
                        .copyWith(fontSize: 12),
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
                        ? AppColors.sageMint
                        : AppColors.surfaceControl,
                    border: Border.all(
                      color: completed
                          ? AppColors.sageMint
                          : AppColors.borderStrong,
                      width: 1.4,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: completed
                        ? AppColors.textOnAccent
                        : AppColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          if (widget.prs.isNotEmpty) ...[
            const SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    size: 12,
                    color: AppColors.ochre,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      widget.prs.map((pr) => _prPlainLabel(pr.type)).join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.ochre,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.sageMint.withValues(alpha: 0.14),
                border: Border.all(
                  color: AppColors.sageMint.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.sageMint,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text('Workout complete', style: AppTypography.headlineLarge),
            const SizedBox(height: 4),
            Text(summary.sessionName, style: AppTypography.bodyMedium),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.sageMint,
                    size: 19,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '+${summary.xpEarned} XP earned',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metricMedium(color: AppColors.ink),
                    ),
                  ),
                ],
              ),
            ),
            if (summary.prCount > 0) ...[
              const SizedBox(height: 10),
              MetricPill(
                icon: Icons.emoji_events_outlined,
                value: '${summary.prCount}',
                label: summary.prCount == 1 ? 'Personal best' : 'Personal bests',
                accentColor: AppColors.ochre,
              ),
            ],
            if (summary.zeroGapBonusAwarded) ...[
              const SizedBox(height: 10),
              const MetricPill(
                icon: Icons.verified_outlined,
                value: 'All hit',
                label: 'Weekly balance bonus',
                accentColor: AppColors.sageMint,
              ),
            ],
            const SizedBox(height: 14),
            StatStrip(
              padding: const EdgeInsets.symmetric(vertical: 8),
              dividerHeight: 26,
              items: [
                StatStripItem(
                  label: 'Duration',
                  value: UnitConverter.formatDuration(summary.duration),
                ),
                StatStripItem(
                  label: 'Sets',
                  value: summary.completedSets.toString(),
                ),
                StatStripItem(
                  label: 'Total lifted',
                  value: UnitConverter.formatVolume(
                    summary.totalVolumeKg,
                    weightUnit,
                    compact: true,
                  ),
                ),
              ],
            ),
            const Divider(height: 1, color: AppColors.borderSubtle),
            StatStrip(
              padding: const EdgeInsets.symmetric(vertical: 8),
              dividerHeight: 26,
              items: [
                StatStripItem(
                  label: 'Muscles hit',
                  value: '${summary.musclesHitCount}/11',
                ),
                StatStripItem(
                  label: 'Missed filled',
                  value: summary.newlyClosedBlindSpots.toString(),
                ),
                StatStripItem(
                  label: 'Total reps',
                  value: summary.totalReps.toString(),
                ),
              ],
            ),
            const SizedBox(height: 18),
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

class _RenameWorkoutDialog extends StatefulWidget {
  const _RenameWorkoutDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameWorkoutDialog> createState() => _RenameWorkoutDialogState();
}

class _RenameWorkoutDialogState extends State<_RenameWorkoutDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename workout'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Workout name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryCta,
            foregroundColor: AppColors.textOnAccent,
          ),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
