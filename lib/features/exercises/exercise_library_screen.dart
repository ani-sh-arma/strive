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
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        title: const Text('Exercises'),
        actions: [
          TextButton.icon(
            onPressed: () => _showCustomExerciseDialog(context),
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Custom'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search exercises, muscles, or equipment',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.inkMuted,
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
                  height: 36,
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
                                  ? AppColors.ink
                                  : AppColors.inkSecondary,
                            ),
                          ),
                          selected: active,
                          selectedColor: AppColors.surfaceControl,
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
                                ? AppColors.ink
                                : AppColors.inkMuted,
                          ),
                        ),
                        selected: active,
                        selectedColor: AppColors.surfaceControl,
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
          const Divider(height: 1, color: AppColors.borderSubtle),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No matching exercises found.',
                      style: AppTypography.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final ex = filtered[idx];
                      final primaryMuscle = ex.primaryWeights
                          .map(
                            (w) =>
                                AnatomyIds
                                    .subMuscleDisplayNames[w.subMuscleId] ??
                                w.subMuscleId,
                          )
                          .take(2)
                          .join(', ');
                      final eqLabel = _equipmentLabel(ex.equipment);
                      return FlatActionRow(
                        title: ex.name,
                        subtitle: primaryMuscle.isNotEmpty
                            ? '$primaryMuscle, $eqLabel'
                            : eqLabel,
                        trailingText: ex.isCustom ? 'Custom' : null,
                        showChevron: true,
                        showDivider: idx < filtered.length - 1,
                        onTap: () => context.push('/exercises/${ex.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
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
      backgroundColor: AppColors.surface,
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
                      hintText: 'e.g., Cable rear delt fly',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: primarySubId,
                    decoration: const InputDecoration(
                      labelText: 'Main muscle',
                    ),
                    dropdownColor: AppColors.surfaceRaised,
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
                      labelText: 'Secondary muscle (optional)',
                    ),
                    dropdownColor: AppColors.surfaceRaised,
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
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Equipment'),
                          dropdownColor: AppColors.surfaceRaised,
                          items: EquipmentType.values
                              .map(
                                (eq) => DropdownMenuItem(
                                  value: eq,
                                  child: Text(
                                    _equipmentLabel(eq),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Movement'),
                          dropdownColor: AppColors.surfaceRaised,
                          items: MovementPattern.values
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(
                                    _patternLabel(p),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
                    title: const Text('One arm or leg at a time'),
                    value: isUnilateral,
                    onChanged: (v) => setModalState(() => isUnilateral = v),
                  ),
                  TextField(
                    controller: cuesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Form tips (optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientAccentButton(
                    label: 'Save exercise',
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
          SnackBar(content: Text('Added "${created.name}" to exercises.')),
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
        EquipmentType.ezBar => 'EZ bar',
        EquipmentType.smithMachine => 'Smith machine',
        EquipmentType.other => 'Other',
      };

  static String _patternLabel(MovementPattern p) => switch (p) {
        MovementPattern.horizontalPush => 'Push (flat)',
        MovementPattern.horizontalPull => 'Row',
        MovementPattern.verticalPush => 'Press (overhead)',
        MovementPattern.verticalPull => 'Pulldown / pull-up',
        MovementPattern.hinge => 'Hip hinge',
        MovementPattern.squat => 'Squat',
        MovementPattern.lunge => 'Lunge',
        MovementPattern.carry => 'Carry',
        MovementPattern.isolation => 'Single-joint',
        MovementPattern.core => 'Core',
        MovementPattern.calfRaise => 'Calf raise',
      };
}
