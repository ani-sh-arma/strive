import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'exercise_picker_sheet.dart';

const _uuid = Uuid();

class RoutineBuilderScreen extends ConsumerStatefulWidget {
  const RoutineBuilderScreen({super.key, this.routineId});

  final String? routineId;

  @override
  ConsumerState<RoutineBuilderScreen> createState() =>
      _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends ConsumerState<RoutineBuilderScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  List<RoutineExercise> _items = [];
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _initIfNeeded(List<WorkoutRoutine> routines) {
    if (_loaded) return;
    _loaded = true;
    if (widget.routineId != null) {
      for (final r in routines) {
        if (r.id == widget.routineId) {
          _nameController.text = r.name;
          _descController.text = r.description;
          _items = [...r.exercises]
            ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final routines = ref.watch(routinesProvider).valueOrNull ?? const [];
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    _initIfNeeded(routines);
    final exerciseMap = {for (final e in exercises) e.id: e};

    // Live 11-muscle coverage calculation
    final coveredGroups = <String>{};
    final primaryGroups = <String>{};
    for (final item in _items) {
      final ex = exerciseMap[item.exerciseId];
      if (ex == null) continue;
      for (final mw in ex.muscleWeights) {
        final g = AnatomyIds.subMuscleToGroup[mw.subMuscleId];
        if (g == null) continue;
        coveredGroups.add(g);
        if (mw.role == MuscleRole.primary) primaryGroups.add(g);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      appBar: AppBar(
        title: Text(widget.routineId == null ? 'New routine' : 'Edit routine'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saving ? null : _saveRoutine,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Routine name',
              hintText: 'e.g., Upper A — Hypertrophy',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes / focus (optional)',
              hintText: 'e.g., Emphasize upper chest & rear delts',
            ),
          ),
          const SizedBox(height: 18),
          ObsidianCard(
            padding: const EdgeInsets.all(14),
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Live 11-muscle coverage',
                        style: AppTypography.titleSmall,
                      ),
                    ),
                    Text(
                      '${coveredGroups.length}/11 groups',
                      style: AppTypography.metricSmall(
                        color: coveredGroups.length == 11
                            ? AppColors.accentEmerald
                            : AppColors.accentCyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AnatomyIds.allGroups.map((groupId) {
                    final isPrimary = primaryGroups.contains(groupId);
                    final isSecondary =
                        !isPrimary && coveredGroups.contains(groupId);
                    final Color color = isPrimary
                        ? AppColors.accentEmerald
                        : isSecondary
                            ? AppColors.accentAmber
                            : AppColors.textMuted;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isPrimary || isSecondary
                            ? color.withValues(alpha: 0.14)
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isPrimary || isSecondary
                              ? color.withValues(alpha: 0.45)
                              : AppColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        AnatomyIds.groupDisplayNames[groupId] ?? groupId,
                        style: AppTypography.labelSmall.copyWith(
                          color: color,
                          fontSize: 10.5,
                          letterSpacing: 0,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Exercises',
            subtitle: '${_items.length} movements added',
          ),
          const SizedBox(height: 10),
          if (_items.isEmpty)
            ObsidianCard(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Tap "Add exercise" below to build this split.',
                  style: AppTypography.bodySmall,
                ),
              ),
            )
          else
            ...List.generate(_items.length, (idx) {
              final item = _items[idx];
              final ex = exerciseMap[item.exerciseId];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ObsidianCard(
                  padding: const EdgeInsets.all(12),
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
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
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
                            label: 'Rest s',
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
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showExercisePickerSheet(context);
              if (picked == null) return;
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
            icon: const Icon(Icons.add_rounded, color: AppColors.accentEmerald),
            label: const Text('Add exercise'),
          ),
          const SizedBox(height: 18),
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
      createdAt: now,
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: value - step >= min ? () => onChanged(value - step) : null,
              child: const Icon(
                Icons.remove_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value.toString(),
                  style: AppTypography.metricSmall(color: AppColors.textPrimary),
                ),
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(fontSize: 9.5),
                ),
              ],
            ),
            InkWell(
              onTap: value + step <= max ? () => onChanged(value + step) : null,
              child: const Icon(
                Icons.add_rounded,
                size: 16,
                color: AppColors.accentEmerald,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
