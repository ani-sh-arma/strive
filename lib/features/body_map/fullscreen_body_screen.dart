import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'body_heatmap_3d_widget.dart';
import 'body_map_colors.dart';
import 'muscle_inspector_sheet.dart';

/// True edge-to-edge full-screen interactive 3D anatomy explorer.
///
/// Renders with no `AppBar` and no bottom navigation bar. Users can orbit
/// 360°, pinch to zoom, switch camera angles, toggle Male/Female and
/// Trained/Recovery views, isolate muscle groups, and inspect detailed stats
/// for any tapped muscle.
class FullScreenBodyScreen extends ConsumerStatefulWidget {
  const FullScreenBodyScreen({
    super.key,
    this.initialCameraPreset = BodyCameraPreset.front,
  });

  final BodyCameraPreset initialCameraPreset;

  @override
  ConsumerState<FullScreenBodyScreen> createState() =>
      _FullScreenBodyScreenState();
}

class _FullScreenBodyScreenState extends ConsumerState<FullScreenBodyScreen> {
  String? _selectedSubMuscleId;
  String? _isolatedGroupId;
  late BodyCameraPreset _cameraPreset;
  int _cameraPresetVersion = 0;

  @override
  void initState() {
    super.initState();
    _cameraPreset = widget.initialCameraPreset;
  }

  void _exitFullScreen() {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _selectCameraPreset(BodyCameraPreset preset) {
    setState(() {
      _cameraPreset = preset;
      _cameraPresetVersion++;
    });
  }

  void _cycleTimeWindow(HeatmapTimeWindow current) {
    final values = HeatmapTimeWindow.values;
    final nextIndex = (values.indexOf(current) + 1) % values.length;
    ref.read(selectedTimeWindowProvider.notifier).state = values[nextIndex];
  }

  void _setDisplayMode(HeatmapDisplayMode mode) {
    ref.read(selectedHeatmapModeProvider.notifier).state = mode;
  }

  Future<void> _setPhysiquePreset(
    UserPreferences prefs,
    PhysiquePreset preset,
  ) async {
    if (prefs.physiquePreset == preset) return;
    await ref
        .read(preferencesRepositoryProvider)
        .updatePreferences(prefs.copyWith(physiquePreset: preset));
  }

  void _onSelectSubMuscle(String? subMuscleId) {
    setState(() {
      _selectedSubMuscleId = subMuscleId;
      if (subMuscleId == null) {
        _isolatedGroupId = null;
      } else if (_isolatedGroupId != null) {
        _isolatedGroupId = AnatomyIds.subMuscleToGroup[subMuscleId];
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedSubMuscleId = null;
      _isolatedGroupId = null;
    });
  }

  void _toggleIsolateGroup(String groupId) {
    setState(() {
      _isolatedGroupId = _isolatedGroupId == groupId ? null : groupId;
    });
  }

  SubMuscle? _findSubMuscle(
    String subMuscleId,
    List<SubMuscle> subMuscles,
    int defaultTargetSets,
  ) {
    for (final s in subMuscles) {
      if (s.id == subMuscleId) return s;
    }
    final groupId = AnatomyIds.subMuscleToGroup[subMuscleId];
    if (groupId == null) return null;
    return SubMuscle(
      id: subMuscleId,
      muscleGroupId: groupId,
      name: AnatomyIds.subMuscleDisplayNames[subMuscleId] ?? subMuscleId,
      functionCue: '',
      defaultWeeklyMinSets: defaultTargetSets,
      defaultWeeklyMaxSets: defaultTargetSets + 8,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
    );
  }

  String _groupNameFor(String groupId, List<MuscleGroup> groups) {
    for (final g in groups) {
      if (g.id == groupId) return g.name;
    }
    return AnatomyIds.groupDisplayNames[groupId] ?? groupId;
  }

  double _groupSetsFor({
    required String groupId,
    required List<MuscleGroupStats> groupStats,
    required Map<String, SubMuscleStats> subStats,
  }) {
    for (final g in groupStats) {
      if (g.muscleGroupId == groupId) {
        return g.effectiveWeeklySets;
      }
    }
    var sum = 0.0;
    for (final entry in subStats.entries) {
      if (entry.value.muscleGroupId == groupId) {
        sum += entry.value.effectiveWeeklySets;
      }
    }
    return sum;
  }

  Future<void> _openInspectorSheet({
    required SubMuscle subMuscle,
    required String muscleGroupName,
    required Map<String, SubMuscleStats> subStats,
    required List<Exercise> Function(String) exercisesForSubMuscle,
  }) async {
    await MuscleInspectorSheet.show(
      context: context,
      subMuscle: subMuscle,
      stats: subStats[subMuscle.id],
      muscleGroupName: muscleGroupName,
      exercises: exercisesForSubMuscle(subMuscle.id),
      onQuickLogExercise: (exercise) async {
        await ref
            .read(activeWorkoutControllerProvider.notifier)
            .startWithExercise(exercise);
        if (mounted) {
          GoRouter.maybeOf(context)?.push('/workout/active');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final muscleGroups =
        ref.watch(muscleGroupsProvider).valueOrNull ?? const <MuscleGroup>[];
    final subMuscles =
        ref.watch(subMusclesProvider).valueOrNull ?? const <SubMuscle>[];
    final subStats = ref.watch(subMuscleStatsProvider);
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final displayMode = ref.watch(selectedHeatmapModeProvider);
    final timeWindow = ref.watch(selectedTimeWindowProvider);
    final exercisesForSubMuscle = ref.watch(exercisesForSubMuscleProvider);

    final selectedSub = _selectedSubMuscleId == null
        ? null
        : _findSubMuscle(
            _selectedSubMuscleId!,
            subMuscles,
            prefs.defaultWeeklySetTarget,
          );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Edge-to-edge interactive 3D anatomy canvas
          Positioned.fill(
            child: BodyHeatmap3DWidget(
              subMuscleStats: subStats,
              displayMode: displayMode,
              selectedSubMuscleId: _selectedSubMuscleId,
              highlightGaps: true,
              physiquePreset: prefs.physiquePreset,
              isolatedGroupId: _isolatedGroupId,
              cameraPreset: _cameraPreset,
              cameraPresetVersion: _cameraPresetVersion,
              allowOrbit: true,
              allowZoom: true,
              onSelectSubMuscle: _onSelectSubMuscle,
            ),
          ),

          // Minimal floating controls inside SafeArea
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Top floating bar: Close on left, compact toggles on right
                Positioned(
                  top: 8,
                  left: 12,
                  right: 12,
                  child: Row(
                    children: [
                      _FloatingIconButton(
                        key: const Key('fullscreen_body_close_button'),
                        icon: Icons.close_fullscreen_rounded,
                        tooltip: 'Exit full screen',
                        onTap: _exitFullScreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _FloatingPhysiqueToggle(
                                  selected: prefs.physiquePreset,
                                  onChanged: (next) =>
                                      _setPhysiquePreset(prefs, next),
                                ),
                                const SizedBox(width: 6),
                                if (displayMode ==
                                    HeatmapDisplayMode.volume) ...[
                                  _FloatingChipButton(
                                    label: timeWindow.shortLabel,
                                    tooltip: 'Change time range',
                                    onTap: () => _cycleTimeWindow(timeWindow),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                _FloatingModeToggle(
                                  mode: displayMode,
                                  onChanged: _setDisplayMode,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom floating area: camera strip or detailed muscle card
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.06),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: selectedSub == null
                        ? Column(
                            key: const ValueKey('fullscreen_idle_controls'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CameraPresetStrip(
                                selected: _cameraPreset,
                                onSelected: _selectCameraPreset,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Drag to rotate, pinch to zoom, tap any muscle',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            key: ValueKey('fullscreen_detail_${selectedSub.id}'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CameraPresetStrip(
                                selected: _cameraPreset,
                                onSelected: _selectCameraPreset,
                              ),
                              const SizedBox(height: 10),
                              _SelectedMuscleCard(
                                subMuscle: selectedSub,
                                groupName: _groupNameFor(
                                  selectedSub.muscleGroupId,
                                  muscleGroups,
                                ),
                                stats: subStats[selectedSub.id],
                                groupEffectiveSets: _groupSetsFor(
                                  groupId: selectedSub.muscleGroupId,
                                  groupStats: groupStats,
                                  subStats: subStats,
                                ),
                                isIsolated: _isolatedGroupId ==
                                    selectedSub.muscleGroupId,
                                onDismiss: _clearSelection,
                                onToggleIsolate: () => _toggleIsolateGroup(
                                  selectedSub.muscleGroupId,
                                ),
                                onOpenExercises: () => _openInspectorSheet(
                                  subMuscle: selectedSub,
                                  muscleGroupName: _groupNameFor(
                                    selectedSub.muscleGroupId,
                                    muscleGroups,
                                  ),
                                  subStats: subStats,
                                  exercisesForSubMuscle: exercisesForSubMuscle,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingIconButton extends StatelessWidget {
  const _FloatingIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.90),
            borderRadius: radius,
            border: Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: AppColors.ink.withValues(alpha: 0.08),
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _FloatingChipButton extends StatelessWidget {
  const _FloatingChipButton({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.90),
            borderRadius: radius,
            border: Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: AppColors.ink.withValues(alpha: 0.08),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingPhysiqueToggle extends StatelessWidget {
  const _FloatingPhysiqueToggle({
    required this.selected,
    required this.onChanged,
  });

  final PhysiquePreset selected;
  final ValueChanged<PhysiquePreset> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final preset in PhysiquePreset.values)
            _FloatingSegment(
              label: preset.label,
              isSelected: selected == preset,
              onTap: () => onChanged(preset),
            ),
        ],
      ),
    );
  }
}

class _FloatingModeToggle extends StatelessWidget {
  const _FloatingModeToggle({
    required this.mode,
    required this.onChanged,
  });

  final HeatmapDisplayMode mode;
  final ValueChanged<HeatmapDisplayMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FloatingSegment(
            label: 'Trained',
            isSelected: mode == HeatmapDisplayMode.volume,
            onTap: () => onChanged(HeatmapDisplayMode.volume),
          ),
          _FloatingSegment(
            label: 'Recovery',
            isSelected: mode == HeatmapDisplayMode.recovery,
            onTap: () => onChanged(HeatmapDisplayMode.recovery),
          ),
        ],
      ),
    );
  }
}

class _FloatingSegment extends StatelessWidget {
  const _FloatingSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(9);
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 34),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.surfaceControl
                  : AppColors.transparent,
              borderRadius: radius,
            ),
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: isSelected ? AppColors.ink : AppColors.inkSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraPresetStrip extends StatelessWidget {
  const _CameraPresetStrip({
    required this.selected,
    required this.onSelected,
  });

  final BodyCameraPreset selected;
  final ValueChanged<BodyCameraPreset> onSelected;

  static String _labelFor(BodyCameraPreset preset) => switch (preset) {
        BodyCameraPreset.front => 'Front',
        BodyCameraPreset.back => 'Back',
        BodyCameraPreset.left => 'Left',
        BodyCameraPreset.right => 'Right',
        BodyCameraPreset.reset => 'Reset',
      };

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final preset in BodyCameraPreset.values) ...[
              _FloatingSegment(
                label: _labelFor(preset),
                isSelected: preset != BodyCameraPreset.reset &&
                    selected == preset,
                onTap: () => onSelected(preset),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectedMuscleCard extends StatelessWidget {
  const _SelectedMuscleCard({
    required this.subMuscle,
    required this.groupName,
    required this.stats,
    required this.groupEffectiveSets,
    required this.isIsolated,
    required this.onDismiss,
    required this.onToggleIsolate,
    required this.onOpenExercises,
  });

  final SubMuscle subMuscle;
  final String groupName;
  final SubMuscleStats? stats;
  final double groupEffectiveSets;
  final bool isIsolated;
  final VoidCallback onDismiss;
  final VoidCallback onToggleIsolate;
  final VoidCallback onOpenExercises;

  @override
  Widget build(BuildContext context) {
    final effectiveSets = stats?.effectiveWeeklySets ?? 0.0;
    final targetSets = stats?.targetWeeklySets ?? subMuscle.defaultWeeklyMinSets;
    final recovery = (stats?.recoveryPercent ?? 100.0).clamp(0.0, 100.0);
    final status = stats?.status ?? VolumeStatus.zero;
    final volumeColor = BodyMapColors.volumeColor(status);
    final recoveryColor = BodyMapColors.recoveryColor(recovery);
    final progress =
        targetSets > 0 ? (effectiveSets / targetSets).clamp(0.0, 1.0) : 0.0;
    final formattedSets = BodyMapColors.formatSets(effectiveSets);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderStrong, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: parent group, muscle name, status pill, dismiss button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      groupName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subMuscle.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineMedium.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: HeatStatusPill(
                  status: status,
                  labelOverride: BodyMapColors.volumeStatusLabel(status),
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                key: const Key('fullscreen_muscle_card_close'),
                onPressed: onDismiss,
                tooltip: 'Clear selection',
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 3-metric strip
          StatStrip(
            padding: const EdgeInsets.symmetric(vertical: 4),
            dividerHeight: 24,
            items: [
              StatStripItem(
                value: '$formattedSets / $targetSets',
                label: 'Sets',
                valueColor:
                    status == VolumeStatus.zero ? AppColors.ink : volumeColor,
              ),
              StatStripItem(
                value: '${recovery.round()}%',
                label: 'Recovery',
                valueColor: recoveryColor,
              ),
              StatStripItem(
                value: BodyMapColors.formatSets(groupEffectiveSets),
                label: 'Group sets',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Subtle weekly progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppColors.surfaceControl,
              valueColor: AlwaysStoppedAnimation<Color>(
                status == VolumeStatus.zero
                    ? AppColors.surfaceControl
                    : volumeColor,
              ),
            ),
          ),

          if (subMuscle.functionCue.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              subMuscle.functionCue,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Action row: Isolate toggle pill + chalk-white Exercises button
          Row(
            children: [
              Material(
                color: AppColors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  decoration: BoxDecoration(
                    color: isIsolated
                        ? AppColors.surfaceControl
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isIsolated
                          ? AppColors.inkSecondary
                          : AppColors.borderSubtle,
                      width: 1,
                    ),
                  ),
                  child: InkWell(
                    key: const Key('fullscreen_isolate_button'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: onToggleIsolate,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isIsolated
                                  ? Icons.visibility_rounded
                                  : Icons.center_focus_weak_rounded,
                              size: 15,
                              color: isIsolated
                                  ? AppColors.ink
                                  : AppColors.inkSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Isolate',
                              style: AppTypography.labelMedium.copyWith(
                                color: isIsolated
                                    ? AppColors.ink
                                    : AppColors.inkSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Material(
                color: AppColors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  decoration: BoxDecoration(
                    color: AppColors.primaryCta,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    key: const Key('fullscreen_exercises_button'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: onOpenExercises,
                    splashColor: AppColors.textOnAccent.withValues(alpha: 0.12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Exercises',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.textOnAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: AppColors.textOnAccent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
