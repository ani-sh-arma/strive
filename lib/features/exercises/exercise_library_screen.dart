import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/widgets/athletic_widgets.dart';

const _uuid = Uuid();

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({
    super.key,
    this.initialMuscleGroupId,
    this.initialSubMuscleId,
  });

  final String? initialMuscleGroupId;
  final String? initialSubMuscleId;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _groupId;
  String? _subMuscleId;
  EquipmentType? _equipment;

  @override
  void initState() {
    super.initState();
    _groupId = widget.initialMuscleGroupId;
    _subMuscleId = widget.initialSubMuscleId;
    if (_subMuscleId != null && _groupId == null) {
      _groupId = AnatomyIds.subMuscleToGroup[_subMuscleId!];
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final q = _query.trim().toLowerCase();

    final filtered = exercises.where((ex) {
      if (_equipment != null && ex.equipment != _equipment) return false;
      if (_subMuscleId != null &&
          !ex.muscleWeights.any((w) => w.subMuscleId == _subMuscleId)) {
        return false;
      } else if (_groupId != null &&
          !ex.muscleWeights.any(
            (w) => AnatomyIds.subMuscleToGroup[w.subMuscleId] == _groupId,
          )) {
        return false;
      }
      if (q.isNotEmpty) {
        final nameHit = ex.name.toLowerCase().contains(q);
        final eqHit = ex.equipment.name.toLowerCase().contains(q);
        final patternHit = ex.movementPattern.name.toLowerCase().contains(q);
        final muscleHit = ex.muscleWeights.any((w) {
          final sm = (AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? '')
              .toLowerCase();
          final gId = AnatomyIds.subMuscleToGroup[w.subMuscleId] ?? '';
          final g = (AnatomyIds.groupDisplayNames[gId] ?? '').toLowerCase();
          return sm.contains(q) || g.contains(q);
        });
        if (!nameHit && !eqHit && !patternHit && !muscleHit) return false;
      }
      return true;
    }).toList();

    final subIds = _groupId != null
        ? (AnatomyIds.groupToSubMuscles[_groupId!] ?? const <String>[])
        : const <String>[];

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      appBar: AppBar(
        title: const Text('Exercise library'),
        actions: [
          TextButton.icon(
            onPressed: () => _showCustomExerciseDialog(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Custom'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search 11 groups, 28 heads, or movement…',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AnatomyIds.allGroups.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return ChoiceChip(
                          label: const Text('All'),
                          selected: _groupId == null,
                          onSelected: (_) => setState(() {
                            _groupId = null;
                            _subMuscleId = null;
                          }),
                        );
                      }
                      final id = AnatomyIds.allGroups[i - 1];
                      final active = _groupId == id;
                      return ChoiceChip(
                        label: Text(AnatomyIds.groupDisplayNames[id] ?? id),
                        selected: active,
                        onSelected: (_) => setState(() {
                          _groupId = active ? null : id;
                          _subMuscleId = null;
                        }),
                      );
                    },
                  ),
                ),
                if (subIds.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: subIds.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final id = subIds[i];
                        final active = _subMuscleId == id;
                        return FilterChip(
                          label: Text(
                            AnatomyIds.subMuscleDisplayNames[id] ?? id,
                            style: AppTypography.labelSmall.copyWith(
                              color: active
                                  ? AppColors.accentCyan
                                  : AppColors.textSecondary,
                            ),
                          ),
                          selected: active,
                          selectedColor:
                              AppColors.accentCyan.withValues(alpha: 0.14),
                          onSelected: (_) => setState(() {
                            _subMuscleId = active ? null : id;
                          }),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: EquipmentType.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, i) {
                      final eq = EquipmentType.values[i];
                      final active = _equipment == eq;
                      return FilterChip(
                        label: Text(
                          _equipmentLabel(eq),
                          style: AppTypography.labelSmall.copyWith(
                            color: active
                                ? AppColors.accentEmerald
                                : AppColors.textMuted,
                          ),
                        ),
                        selected: active,
                        onSelected: (_) => setState(() {
                          _equipment = active ? null : eq;
                        }),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No matching exercises found.',
                      style: AppTypography.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final ex = filtered[idx];
                      final primaries = ex.primaryWeights
                          .map((w) =>
                              AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ??
                              w.subMuscleId)
                          .take(2)
                          .join(', ');
                      final secondaries = ex.secondaryWeights.length;
                      return ObsidianCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: 14,
                        onTap: () => _showExerciseDetails(context, ex),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          ex.name,
                                          style: AppTypography.titleSmall,
                                        ),
                                      ),
                                      if (ex.isCustom) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.accentViolet
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Custom',
                                            style: AppTypography.labelSmall
                                                .copyWith(
                                              color: AppColors.accentViolet,
                                              fontSize: 9.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$primaries${secondaries > 0 ? ' +$secondaries sec' : ''}',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: AppColors.borderSubtle),
                              ),
                              child: Text(
                                _equipmentLabel(ex.equipment),
                                style: AppTypography.labelSmall.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showExerciseDetails(BuildContext context, Exercise ex) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceBase,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ex.name, style: AppTypography.headlineLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  MetricPill(
                    label: 'Equipment',
                    value: _equipmentLabel(ex.equipment),
                    accentColor: AppColors.accentCyan,
                  ),
                  MetricPill(
                    label: 'Pattern',
                    value: _patternLabel(ex.movementPattern),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Primary muscles (1.0×)', style: AppTypography.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ex.primaryWeights
                    .map(
                      (w) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.accentEmerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color:
                                AppColors.accentEmerald.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          '${AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId} · ${w.weightFactor.toStringAsFixed(1)}×',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.accentEmerald,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (ex.secondaryWeights.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Secondary synergists (0.5×)',
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ex.secondaryWeights
                      .map(
                        (w) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            '${AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? w.subMuscleId} · ${w.weightFactor.toStringAsFixed(1)}×',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (ex.instructions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Form cues', style: AppTypography.titleSmall),
                const SizedBox(height: 4),
                Text(ex.instructions, style: AppTypography.bodyMedium),
              ],
              const SizedBox(height: 20),
              GradientAccentButton(
                label: 'Quick log this exercise',
                icon: Icons.play_arrow_rounded,
                onPressed: () async {
                  Navigator.of(context).pop();
                  await ref
                      .read(activeWorkoutControllerProvider.notifier)
                      .startWithExercise(ex);
                  if (mounted) {
                    await this.context.push('/workout/active');
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showCustomExerciseDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final cuesCtrl = TextEditingController();
    var primarySubId = AnatomyIds.rearDelt;
    String? secondarySubId;
    var equipment = EquipmentType.cable;
    var pattern = MovementPattern.isolation;
    var isUnilateral = false;

    final created = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceBase,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create custom exercise',
                    style: AppTypography.headlineLarge,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Exercise name',
                      hintText: 'e.g., Cable Rear Delt Fly',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: primarySubId,
                    decoration: const InputDecoration(
                      labelText: 'Primary sub-muscle (1.0×)',
                    ),
                    dropdownColor: AppColors.surfaceElevated,
                    items: AnatomyIds.allSubMuscles
                        .map(
                          (id) => DropdownMenuItem(
                            value: id,
                            child: Text(
                              AnatomyIds.subMuscleDisplayNames[id] ?? id,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => primarySubId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: secondarySubId,
                    decoration: const InputDecoration(
                      labelText: 'Secondary sub-muscle (0.5×, optional)',
                    ),
                    dropdownColor: AppColors.surfaceElevated,
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...AnatomyIds.allSubMuscles
                          .where((id) => id != primarySubId)
                          .map(
                            (id) => DropdownMenuItem<String?>(
                              value: id,
                              child: Text(
                                AnatomyIds.subMuscleDisplayNames[id] ?? id,
                              ),
                            ),
                          ),
                    ],
                    onChanged: (v) => setModalState(() => secondarySubId = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<EquipmentType>(
                          initialValue: equipment,
                          decoration:
                              const InputDecoration(labelText: 'Equipment'),
                          dropdownColor: AppColors.surfaceElevated,
                          items: EquipmentType.values
                              .map(
                                (eq) => DropdownMenuItem(
                                  value: eq,
                                  child: Text(_equipmentLabel(eq)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => equipment = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<MovementPattern>(
                          initialValue: pattern,
                          decoration:
                              const InputDecoration(labelText: 'Pattern'),
                          dropdownColor: AppColors.surfaceElevated,
                          items: MovementPattern.values
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(_patternLabel(p)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => pattern = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Unilateral / per-arm load'),
                    value: isUnilateral,
                    onChanged: (v) => setModalState(() => isUnilateral = v),
                  ),
                  TextField(
                    controller: cuesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Form cues (optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientAccentButton(
                    label: 'Save custom exercise',
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;
                      final weights = <ExerciseMuscleWeight>[
                        ExerciseMuscleWeight(
                          subMuscleId: primarySubId,
                          weightFactor: 1.0,
                          role: MuscleRole.primary,
                        ),
                        if (secondarySubId != null)
                          ExerciseMuscleWeight(
                            subMuscleId: secondarySubId!,
                            weightFactor: 0.5,
                            role: MuscleRole.secondary,
                          ),
                      ];
                      Navigator.of(context).pop(
                        Exercise(
                          id: 'custom_${_uuid.v4()}',
                          name: name,
                          movementPattern: pattern,
                          equipment: equipment,
                          muscleWeights: weights,
                          instructions: cuesCtrl.text.trim(),
                          isUnilateral: isUnilateral,
                          isCustom: true,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (created != null) {
      await ref.read(anatomyRepositoryProvider).upsertCustomExercise(created);
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text('Added "${created.name}" to library.')),
        );
      }
    }
  }

  static String _equipmentLabel(EquipmentType eq) => switch (eq) {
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

  static String _patternLabel(MovementPattern p) => switch (p) {
        MovementPattern.horizontalPush => 'Horiz. Push',
        MovementPattern.horizontalPull => 'Horiz. Pull',
        MovementPattern.verticalPush => 'Vert. Push',
        MovementPattern.verticalPull => 'Vert. Pull',
        MovementPattern.hinge => 'Hinge',
        MovementPattern.squat => 'Squat',
        MovementPattern.lunge => 'Lunge',
        MovementPattern.carry => 'Carry',
        MovementPattern.isolation => 'Isolation',
        MovementPattern.core => 'Core',
        MovementPattern.calfRaise => 'Calf Raise',
      };
}
