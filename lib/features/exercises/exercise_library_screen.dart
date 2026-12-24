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
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 42),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          showCheckmark: false,
                          selected: _groupId == null,
                          onSelected: (_) => setState(() {
                            _groupId = null;
                            _subMuscleId = null;
                          }),
                        ),
                        for (final id in AnatomyIds.allGroups) ...[
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: Text(
                              AnatomyIds.groupDisplayNames[id] ?? id,
                            ),
                            showCheckmark: false,
                            selected: _groupId == id,
                            onSelected: (_) => setState(() {
                              _groupId = _groupId == id ? null : id;
                              _subMuscleId = null;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (subIds.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 42),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < subIds.length; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            FilterChip(
                              label: Text(
                                AnatomyIds.subMuscleDisplayNames[subIds[i]] ??
                                    subIds[i],
                                style: AppTypography.labelSmall.copyWith(
                                  color: _subMuscleId == subIds[i]
                                      ? AppColors.ink
                                      : AppColors.inkSecondary,
                                ),
                              ),
                              showCheckmark: false,
                              selected: _subMuscleId == subIds[i],
                              selectedColor: AppColors.surfaceControl,
                              onSelected: (_) => setState(() {
                                _subMuscleId =
                                    _subMuscleId == subIds[i] ? null : subIds[i];
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 42),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0;
                            i < EquipmentType.values.length;
                            i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          FilterChip(
                            label: Text(
                              _equipmentLabel(EquipmentType.values[i]),
                              style: AppTypography.labelSmall.copyWith(
                                color: _equipment == EquipmentType.values[i]
                                    ? AppColors.ink
                                    : AppColors.inkMuted,
                              ),
                            ),
                            showCheckmark: false,
                            selected: _equipment == EquipmentType.values[i],
                            selectedColor: AppColors.surfaceControl,
                            onSelected: (_) => setState(() {
                              _equipment = _equipment == EquipmentType.values[i]
                                  ? null
                                  : EquipmentType.values[i];
                            }),
                          ),
                        ],
                      ],
                    ),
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
    final created = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (context) => const _CustomExerciseSheet(),
    );

    if (created != null && mounted) {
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

class _CustomExerciseSheet extends StatefulWidget {
  const _CustomExerciseSheet();

  @override
  State<_CustomExerciseSheet> createState() => _CustomExerciseSheetState();
}

class _CustomExerciseSheetState extends State<_CustomExerciseSheet> {
  final _nameCtrl = TextEditingController();
  final _cuesCtrl = TextEditingController();
  String _primarySubId = AnatomyIds.rearDelt;
  String? _secondarySubId;
  EquipmentType _equipment = EquipmentType.cable;
  MovementPattern _pattern = MovementPattern.isolation;
  bool _isUnilateral = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cuesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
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
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g., Cable rear delt fly',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _primarySubId,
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
                  if (v != null) setState(() => _primarySubId = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _secondarySubId,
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
                      .where((id) => id != _primarySubId)
                      .map(
                        (id) => DropdownMenuItem<String?>(
                          value: id,
                          child: Text(
                            AnatomyIds.subMuscleDisplayNames[id] ?? id,
                          ),
                        ),
                      ),
                ],
                onChanged: (v) => setState(() => _secondarySubId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<EquipmentType>(
                      initialValue: _equipment,
                      isExpanded: true,
                      decoration:
                          const InputDecoration(labelText: 'Equipment'),
                      dropdownColor: AppColors.surfaceRaised,
                      items: EquipmentType.values
                          .map(
                            (eq) => DropdownMenuItem(
                              value: eq,
                              child: Text(
                                _ExerciseLibraryScreenState._equipmentLabel(eq),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _equipment = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<MovementPattern>(
                      initialValue: _pattern,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Movement'),
                      dropdownColor: AppColors.surfaceRaised,
                      items: MovementPattern.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(
                                _ExerciseLibraryScreenState._patternLabel(p),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _pattern = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('One arm or leg at a time'),
                value: _isUnilateral,
                onChanged: (v) => setState(() => _isUnilateral = v),
              ),
              TextField(
                controller: _cuesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Form tips (optional)',
                ),
              ),
              const SizedBox(height: 16),
              GradientAccentButton(
                label: 'Save exercise',
                onPressed: () {
                  final name = _nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final weights = <ExerciseMuscleWeight>[
                    ExerciseMuscleWeight(
                      subMuscleId: _primarySubId,
                      weightFactor: 1.0,
                      role: MuscleRole.primary,
                    ),
                    if (_secondarySubId != null)
                      ExerciseMuscleWeight(
                        subMuscleId: _secondarySubId!,
                        weightFactor: 0.5,
                        role: MuscleRole.secondary,
                      ),
                  ];
                  Navigator.of(context).pop(
                    Exercise(
                      id: 'custom_${_uuid.v4()}',
                      name: name,
                      movementPattern: _pattern,
                      equipment: _equipment,
                      muscleWeights: weights,
                      instructions: _cuesCtrl.text.trim(),
                      isUnilateral: _isUnilateral,
                      isCustom: true,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
