import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';

/// Searchable modal bottom sheet for picking an [Exercise] by name,
/// 11 muscle groups, 28 sub-muscles, or equipment type.
Future<Exercise?> showExercisePickerSheet(
  BuildContext context, {
  String title = 'Add exercise',
  String? initialGroupId,
  String? initialSubMuscleId,
}) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surfaceBase,
    builder: (context) => _ExercisePickerSheet(
      title: title,
      initialGroupId: initialGroupId,
      initialSubMuscleId: initialSubMuscleId,
    ),
  );
}

class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet({
    required this.title,
    this.initialGroupId,
    this.initialSubMuscleId,
  });

  final String title;
  final String? initialGroupId;
  final String? initialSubMuscleId;

  @override
  ConsumerState<_ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedGroupId;
  String? _selectedSubMuscleId;
  EquipmentType? _selectedEquipment;

  @override
  void initState() {
    super.initState();
    _selectedGroupId = widget.initialGroupId;
    _selectedSubMuscleId = widget.initialSubMuscleId;
    if (_selectedSubMuscleId != null && _selectedGroupId == null) {
      _selectedGroupId = AnatomyIds.subMuscleToGroup[_selectedSubMuscleId!];
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allExercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final q = _query.trim().toLowerCase();

    final filtered = allExercises.where((ex) {
      if (_selectedEquipment != null && ex.equipment != _selectedEquipment) {
        return false;
      }
      if (_selectedSubMuscleId != null &&
          !ex.muscleWeights.any((w) => w.subMuscleId == _selectedSubMuscleId)) {
        return false;
      } else if (_selectedGroupId != null &&
          !ex.muscleWeights.any(
            (w) => AnatomyIds.subMuscleToGroup[w.subMuscleId] == _selectedGroupId,
          )) {
        return false;
      }
      if (q.isNotEmpty) {
        final nameHit = ex.name.toLowerCase().contains(q);
        final equipHit = ex.equipment.name.toLowerCase().contains(q);
        final muscleHit = ex.muscleWeights.any((w) {
          final smName =
              (AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ?? '')
                  .toLowerCase();
          final gId = AnatomyIds.subMuscleToGroup[w.subMuscleId] ?? '';
          final gName = (AnatomyIds.groupDisplayNames[gId] ?? '').toLowerCase();
          return smName.contains(q) || gName.contains(q);
        });
        if (!nameHit && !equipHit && !muscleHit) return false;
      }
      return true;
    }).toList();

    final subIds = _selectedGroupId != null
        ? (AnatomyIds.groupToSubMuscles[_selectedGroupId!] ?? const <String>[])
        : const <String>[];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: AppTypography.headlineLarge,
                        ),
                      ),
                      if (_selectedGroupId != null ||
                          _selectedSubMuscleId != null ||
                          _selectedEquipment != null)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedGroupId = null;
                              _selectedSubMuscleId = null;
                              _selectedEquipment = null;
                            });
                          },
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search exercise, muscle head, or equipment…',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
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
                          final active = _selectedGroupId == null;
                          return ChoiceChip(
                            label: const Text('All'),
                            selected: active,
                            onSelected: (_) => setState(() {
                              _selectedGroupId = null;
                              _selectedSubMuscleId = null;
                            }),
                          );
                        }
                        final id = AnatomyIds.allGroups[i - 1];
                        final active = _selectedGroupId == id;
                        return ChoiceChip(
                          label: Text(AnatomyIds.groupDisplayNames[id] ?? id),
                          selected: active,
                          onSelected: (_) => setState(() {
                            _selectedGroupId = active ? null : id;
                            _selectedSubMuscleId = null;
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
                          final smId = subIds[i];
                          final active = _selectedSubMuscleId == smId;
                          return FilterChip(
                            label: Text(
                              AnatomyIds.subMuscleDisplayNames[smId] ?? smId,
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
                              _selectedSubMuscleId = active ? null : smId;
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
                        final active = _selectedEquipment == eq;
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
                            _selectedEquipment = active ? null : eq;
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
                        'No exercises match your filters.',
                        style: AppTypography.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final ex = filtered[index];
                        final primaryNames = ex.primaryWeights
                            .map((w) =>
                                AnatomyIds.subMuscleDisplayNames[w.subMuscleId] ??
                                w.subMuscleId)
                            .take(2)
                            .join(', ');
                        return Material(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => Navigator.of(context).pop(ex),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ex.name,
                                          style: AppTypography.titleSmall,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '$primaryNames • ${_equipmentLabel(ex.equipment)}',
                                          style: AppTypography.bodySmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.add_circle_outline_rounded,
                                    color: AppColors.accentEmerald,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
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
}
