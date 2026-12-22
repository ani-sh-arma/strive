import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/anatomy_ids.dart';
import '../../../core/domain/engines/routine_simulator_engine.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/domain/entities/workout_entities.dart';
import '../../../core/domain/program_templates_catalog.dart';

const _uuid = Uuid();

/// Opens the curated multi-day program library modal bottom sheet.
Future<void> showProgramLibrarySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceBase,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const ProgramLibrarySheet(),
  );
}

/// Modal bottom sheet presenting all 4 multi-day program templates with live
/// simulated weekly coverage scores, split breakdowns, and 1-tap cloning via
/// `WorkoutRepository.saveRoutine`.
class ProgramLibrarySheet extends ConsumerStatefulWidget {
  const ProgramLibrarySheet({super.key});

  @override
  ConsumerState<ProgramLibrarySheet> createState() =>
      _ProgramLibrarySheetState();
}

class _ProgramLibrarySheetState extends ConsumerState<ProgramLibrarySheet> {
  static const _simulator = RoutineSimulatorEngine();
  String? _importingProgramId;

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;

    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.86;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            // Sheet header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Program library',
                          style: AppTypography.headlineLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Clone a balanced multi-day split into your routines in one tap.',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderSubtle),
            // Template cards
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                shrinkWrap: true,
                itemCount: ProgramTemplatesCatalog.templates.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final template = ProgramTemplatesCatalog.templates[index];
                  final simulation = _simulator.simulate(
                    candidateExercises: const [],
                    siblingRoutines: template.days,
                    exercises: exercises,
                    subMuscles: subMuscles,
                    countingMode: prefs.volumeCountingMode,
                    defaultWeeklySetTarget: prefs.defaultWeeklySetTarget,
                  );
                  return _ProgramTemplateCard(
                    template: template,
                    simulation: simulation,
                    isImporting: _importingProgramId == template.id,
                    anyImporting: _importingProgramId != null,
                    onImport: () => _importProgram(template),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importProgram(ProgramTemplate template) async {
    setState(() => _importingProgramId = template.id);
    try {
      final repo = ref.read(workoutRepositoryProvider);
      final now = DateTime.now();
      for (final day in template.days) {
        final cloned = WorkoutRoutine(
          id: _uuid.v4(),
          name: day.name,
          description: day.description,
          colorHex: day.colorHex,
          exercises: [
            for (var i = 0; i < day.exercises.length; i++)
              day.exercises[i].copyWith(orderIndex: i),
          ],
          createdAt: now,
          updatedAt: now,
        );
        await repo.saveRoutine(cloned);
      }

      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${template.name} (${template.dayCount} routines).',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _importingProgramId = null);
      }
    }
  }
}

class _ProgramTemplateCard extends StatelessWidget {
  const _ProgramTemplateCard({
    required this.template,
    required this.simulation,
    required this.isImporting,
    required this.anyImporting,
    required this.onImport,
  });

  final ProgramTemplate template;
  final RoutineSimulationResult simulation;
  final bool isImporting;
  final bool anyImporting;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final scoreColor = simulation.coverageScore >= 85
        ? AppColors.accentEmerald
        : simulation.coverageScore >= 60
            ? AppColors.accentCyan
            : AppColors.accentAmber;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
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
                    Text(template.name, style: AppTypography.titleMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MetaTag(
                          icon: Icons.calendar_today_rounded,
                          label: template.frequencyLabel,
                        ),
                        _MetaTag(
                          icon: Icons.layers_outlined,
                          label: '${template.dayCount} days',
                        ),
                        _MetaTag(
                          icon: Icons.fitness_center_rounded,
                          label: '${template.totalWeeklySets} sets/wk',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: scoreColor.withValues(alpha: 0.42),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${simulation.coverageScore}%',
                      style: AppTypography.metricMedium(color: scoreColor),
                    ),
                    Text(
                      '${simulation.coveredSubMuscleCount}/${AnatomyIds.allSubMuscles.length}',
                      style: AppTypography.labelSmall.copyWith(
                        color: scoreColor,
                        fontSize: 9.5,
                        letterSpacing: 0,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            template.summary,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          // Split day breakdown chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: template.days.map((day) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBase,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  '${day.name} • ${day.exercises.length} ex',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    letterSpacing: 0,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  simulation.imbalanceAlerts.isEmpty
                      ? 'Balanced push/pull & lower ratios'
                      : '${simulation.imbalanceAlerts.length} minor ratio ${simulation.imbalanceAlerts.length == 1 ? 'note' : 'notes'}',
                  style: AppTypography.bodySmall.copyWith(
                    color: simulation.imbalanceAlerts.isEmpty
                        ? AppColors.accentEmerald
                        : AppColors.textMuted,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                key: Key('import_${template.id}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentEmerald,
                  foregroundColor: AppColors.textOnAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                onPressed: anyImporting ? null : onImport,
                icon: isImporting
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textOnAccent,
                        ),
                      )
                    : const Icon(Icons.download_rounded, size: 17),
                label: Text(isImporting ? 'Importing...' : 'Import split'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              letterSpacing: 0,
              fontFeatures: AppTypography.tabularFeatures,
            ),
          ),
        ],
      ),
    );
  }
}
