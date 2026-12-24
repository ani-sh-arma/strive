import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/routine_simulator_engine.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'exercise_picker_sheet.dart';
import 'widgets/routine_balance_simulator_card.dart';

const _uuid = Uuid();

class RoutineBuilderScreen extends ConsumerStatefulWidget {
  const RoutineBuilderScreen({super.key, this.routineId});

  final String? routineId;

  @override
  ConsumerState<RoutineBuilderScreen> createState() =>
      _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends ConsumerState<RoutineBuilderScreen> {
  static const _simulator = RoutineSimulatorEngine();

  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  List<RoutineExercise> _items = [];
  DateTime? _existingCreatedAt;
  bool _includeSiblings = false;
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _initIfNeeded(AsyncValue<List<WorkoutRoutine>> routinesAsync) {
    if (_loaded) return;
    if (widget.routineId == null) {
      _loaded = true;
      return;
    }
    if (!routinesAsync.hasValue) return;
    _loaded = true;
    final routines = routinesAsync.requireValue;
    for (final r in routines) {
      if (r.id == widget.routineId) {
        _nameController.text = r.name;
        _descController.text = r.description;
        _items = [...r.exercises]
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        _existingCreatedAt = r.createdAt;
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final routinesAsync = ref.watch(routinesProvider);
    final routines = routinesAsync.valueOrNull ?? const [];
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    _initIfNeeded(routinesAsync);
    final exerciseMap = {for (final e in exercises) e.id: e};

    final siblingRoutines = routines
        .where((r) => widget.routineId == null || r.id != widget.routineId)
        .toList(growable: false);
    final activeSiblings =
        _includeSiblings ? siblingRoutines : const <WorkoutRoutine>[];

    final simulation = _simulator.simulate(
      candidateExercises: _items,
      siblingRoutines: activeSiblings,
      exercises: exercises,
      subMuscles: subMuscles,
      countingMode: prefs.volumeCountingMode,
      defaultWeeklySetTarget: prefs.defaultWeeklySetTarget,
    );

    final suggestedFixes = _simulator.suggestGapFixes(
      candidateExercises: _items,
      siblingRoutines: activeSiblings,
      exercises: exercises,
      subMuscles: subMuscles,
      countingMode: prefs.volumeCountingMode,
      defaultWeeklySetTarget: prefs.defaultWeeklySetTarget,
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        title: Text(widget.routineId == null ? 'New routine' : 'Edit routine'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: FilledButton(
                onPressed: _saving ? null : _saveRoutine,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryCta,
                  foregroundColor: AppColors.textOnAccent,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Save routine'),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Routine name',
              hintText: 'e.g., Upper body A',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'e.g., Focus on chest and upper back',
            ),
          ),
          const SizedBox(height: 20),
          RoutineBalanceSimulatorCard(
            result: simulation,
            siblingRoutineCount: siblingRoutines.length,
            includeSiblings: _includeSiblings,
            onIncludeSiblingsChanged: (value) {
              setState(() => _includeSiblings = value);
            },
            hasSuggestedFixes: suggestedFixes.isNotEmpty,
            suggestedFixCount: suggestedFixes.length,
            onAutoFixGaps: suggestedFixes.isEmpty
                ? null
                : () {
                    setState(() {
                      _items = [..._items, ...suggestedFixes];
                      _reindex();
                    });
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Added ${suggestedFixes.length} ${suggestedFixes.length == 1 ? 'exercise' : 'exercises'} to fill missed muscles.',
                        ),
                      ),
                    );
                  },
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Exercises',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                '${_items.length} added',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkSecondary,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_items.isEmpty)
            ObsidianCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Center(
                child: Text(
                  'Add an exercise below to start building this routine.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            )
          else
            ...List.generate(_items.length, (idx) {
              final item = _items[idx];
              final ex = exerciseMap[item.exerciseId];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ObsidianCard(
                  padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
                  borderRadius: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ex?.name ?? item.exerciseId,
                              style: AppTypography.titleSmall,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _items.removeAt(idx);
                                _reindex();
                              });
                            },
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Row(
                          children: [
                            _StepperPill(
                              label: 'Sets',
                              value: item.targetSets,
                              min: 1,
                              max: 12,
                              onChanged: (v) => setState(() {
                                _items[idx] = item.copyWith(targetSets: v);
                              }),
                            ),
                            const SizedBox(width: 8),
                            _StepperPill(
                              label: 'Reps',
                              value: item.targetRepsMin,
                              min: 1,
                              max: 30,
                              onChanged: (v) => setState(() {
                                _items[idx] = item.copyWith(
                                  targetRepsMin: v,
                                  targetRepsMax: (v + 2).clamp(v, 40),
                                );
                              }),
                            ),
                            const SizedBox(width: 8),
                            _StepperPill(
                              label: 'Rest (s)',
                              value: item.restSeconds,
                              step: 15,
                              min: 30,
                              max: 300,
                              onChanged: (v) => setState(() {
                                _items[idx] = item.copyWith(restSeconds: v);
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showExercisePickerSheet(context);
              if (picked == null || !mounted) return;
              setState(() {
                _items.add(
                  RoutineExercise(
                    exerciseId: picked.id,
                    orderIndex: _items.length,
                    targetSets: 3,
                    targetRepsMin: 8,
                    targetRepsMax: 12,
                    restSeconds: 90,
                  ),
                );
              });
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
          const SizedBox(height: 20),
          GradientAccentButton(
            label: 'Save routine',
            isLoading: _saving,
            onPressed: _saving ? null : _saveRoutine,
          ),
        ],
      ),
    );
  }

  void _reindex() {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(orderIndex: i);
    }
  }

  Future<void> _saveRoutine() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a routine name.')),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final routine = WorkoutRoutine(
      id: widget.routineId ?? _uuid.v4(),
      name: name,
      description: _descController.text.trim(),
      exercises: _items,
      createdAt: _existingCreatedAt ?? now,
      updatedAt: now,
    );
    await ref.read(workoutRepositoryProvider).saveRoutine(routine);
    if (mounted) {
      context.pop();
    }
  }
}

class _StepperPill extends StatelessWidget {
  const _StepperPill({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: value - step >= min ? () => onChanged(value - step) : null,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.remove_rounded,
                  size: 16,
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value.toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.metricSmall(color: AppColors.ink),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 10,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: value + step <= max ? () => onChanged(value + step) : null,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
