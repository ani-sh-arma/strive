import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../body_map/body_heatmap_3d_widget.dart';
import '../body_map/body_map_colors.dart';
import '../body_map/muscle_inspector_sheet.dart';

/// Flagship Home tab featuring the floating 3D sculpted humanoid centerpiece,
/// compact weekly stat strip, primary workout action, and quiet attention rows.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedSubMuscleId;
  BodyCameraPreset _cameraPreset = BodyCameraPreset.front;
  int _cameraPresetVersion = 0;

  void _flipView() {
    setState(() {
      _cameraPreset = _cameraPreset == BodyCameraPreset.back
          ? BodyCameraPreset.front
          : BodyCameraPreset.back;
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

  String _windowPhrase(HeatmapTimeWindow window) {
    switch (window) {
      case HeatmapTimeWindow.thisWeek:
        return 'this week';
      case HeatmapTimeWindow.past30Days:
        return 'in the last 30 days';
      case HeatmapTimeWindow.past90Days:
        return 'in the last 90 days';
      case HeatmapTimeWindow.allTime:
        return 'yet';
    }
  }

  Future<void> _inspectSubMuscle({
    required String subMuscleId,
    required List<MuscleGroup> muscleGroups,
    required List<SubMuscle> subMuscles,
    required Map<String, SubMuscleStats> subStats,
    required List<Exercise> Function(String) exercisesForSubMuscle,
    required int defaultTargetSets,
  }) async {
    setState(() => _selectedSubMuscleId = subMuscleId);
    final sub = _findSubMuscle(subMuscleId, subMuscles, defaultTargetSets);
    if (sub == null) return;

    await MuscleInspectorSheet.show(
      context: context,
      subMuscle: sub,
      stats: subStats[sub.id],
      muscleGroupName: _groupNameFor(sub.muscleGroupId, muscleGroups),
      exercises: exercisesForSubMuscle(sub.id),
      onQuickLogExercise: (exercise) async {
        await ref
            .read(activeWorkoutControllerProvider.notifier)
            .startWithExercise(exercise);
        if (mounted) {
          GoRouter.maybeOf(context)?.push('/workout/active');
        }
      },
    );

    if (!mounted) return;
    if (_selectedSubMuscleId == subMuscleId) {
      setState(() => _selectedSubMuscleId = null);
    }
  }

  String? _firstUntrainedSubMuscleId(MuscleGroupStats group) {
    for (final sub in group.subMuscles) {
      if (sub.effectiveWeeklySets <= 0.001) return sub.subMuscleId;
    }
    if (group.subMuscles.isNotEmpty) {
      return group.subMuscles.first.subMuscleId;
    }
    final fallbackIds = AnatomyIds.groupToSubMuscles[group.muscleGroupId];
    return (fallbackIds != null && fallbackIds.isNotEmpty)
        ? fallbackIds.first
        : null;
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
    final sessions =
        ref.watch(sessionsProvider).valueOrNull ?? const <WorkoutSession>[];
    final activeSession = ref.watch(activeWorkoutSessionProvider);
    final rank = ref.watch(rankProgressProvider);
    final exercisesForSubMuscle = ref.watch(exercisesForSubMuscleProvider);

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final recentCompleted = sessions.where((s) => !s.isActive).toList()
      ..sort(
        (a, b) => (b.endedAt ?? b.startedAt).compareTo(a.endedAt ?? a.startedAt),
      );
    final weekSets = recentCompleted.where((s) {
      final t = s.endedAt ?? s.startedAt;
      return !t.isBefore(weekAgo);
    }).fold<int>(0, (sum, s) => sum + s.completedWorkingSetCount);

    final coveredGroups =
        groupStats.where((g) => g.effectiveWeeklySets > 0.001).length;
    final zeroGroups = groupStats
        .where((g) => g.effectiveWeeklySets <= 0.001)
        .take(3)
        .toList(growable: false);
    final avgRecovery = subStats.isEmpty
        ? 100.0
        : (subStats.values
                    .fold<double>(0.0, (sum, s) => sum + s.recoveryPercent) /
                subStats.length)
            .clamp(0.0, 100.0);

    final safeHeight = MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        MediaQuery.paddingOf(context).bottom -
        64;
    final stageHeight = (safeHeight * 0.68).clamp(430.0, 580.0);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Minimal single-row header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
                child: Row(
                  children: [
                    Text(
                      'Strive',
                      style: AppTypography.headlineMedium.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const Spacer(),
                    _PhysiqueTogglePill(
                      selected: prefs.physiquePreset,
                      onChanged: (next) => _setPhysiquePreset(prefs, next),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () =>
                          GoRouter.maybeOf(context)?.push('/settings'),
                      tooltip: 'Settings',
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: AppColors.inkSecondary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Full-bleed floating 3D humanoid hero stage (~70% of usable screen)
            SliverToBoxAdapter(
              child: SizedBox(
                height: stageHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BodyHeatmap3DWidget(
                      subMuscleStats: subStats,
                      displayMode: displayMode,
                      selectedSubMuscleId: _selectedSubMuscleId,
                      highlightGaps: true,
                      physiquePreset: prefs.physiquePreset,
                      cameraPreset: _cameraPreset,
                      cameraPresetVersion: _cameraPresetVersion,
                      allowOrbit: false,
                      allowZoom: false,
                      onSelectSubMuscle: (id) {
                        if (id == null) {
                          setState(() => _selectedSubMuscleId = null);
                          return;
                        }
                        _inspectSubMuscle(
                          subMuscleId: id,
                          muscleGroups: muscleGroups,
                          subMuscles: subMuscles,
                          subStats: subStats,
                          exercisesForSubMuscle: exercisesForSubMuscle,
                          defaultTargetSets: prefs.defaultWeeklySetTarget,
                        );
                      },
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _StagePillButton(
                                      key: const Key('home_front_back_toggle'),
                                      label: _cameraPreset ==
                                              BodyCameraPreset.back
                                          ? 'Back'
                                          : 'Front',
                                      icon: Icons.flip_camera_android_outlined,
                                      tooltip: 'Switch front or back view',
                                      onTap: _flipView,
                                    ),
                                    const SizedBox(width: 6),
                                    _StageModeToggle(
                                      mode: displayMode,
                                      onChanged: _setDisplayMode,
                                    ),
                                    if (displayMode ==
                                        HeatmapDisplayMode.volume) ...[
                                      const SizedBox(width: 6),
                                      _StagePillButton(
                                        label: timeWindow.shortLabel,
                                        tooltip: 'Change time range',
                                        onTap: () =>
                                            _cycleTimeWindow(timeWindow),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StageIconButton(
                            key: const Key('home_fullscreen_3d_button'),
                            icon: Icons.open_in_full_rounded,
                            tooltip: 'Full screen 3D view',
                            onTap: () => GoRouter.maybeOf(context)?.push(
                              '/body-fullscreen',
                              extra: _cameraPreset,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Subtle 1-line hint when no muscle is selected
            if (_selectedSubMuscleId == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  child: Center(
                    child: Text(
                      'Tap any muscle to inspect',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),

            // Compact 3-column stat strip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: StatStrip(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  items: [
                    StatStripItem(
                      value: weekSets.toString(),
                      label: 'Sets this week',
                    ),
                    StatStripItem(
                      value: '$coveredGroups / 11',
                      label: 'Muscles hit',
                    ),
                    if (rank.streakWeeks > 0)
                      StatStripItem(
                        value: '${rank.streakWeeks}w',
                        label: 'Streak',
                        valueColor: AppColors.ochre,
                      )
                    else
                      StatStripItem(
                        value: '${avgRecovery.round()}%',
                        label: 'Recovery',
                        valueColor: BodyMapColors.recoveryColor(avgRecovery),
                      ),
                  ],
                ),
              ),
            ),

            // Primary workout action
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: GradientAccentButton(
                  label: activeSession != null
                      ? 'Resume workout'
                      : 'Start workout',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () async {
                    final notifier =
                        ref.read(activeWorkoutControllerProvider.notifier);
                    if (activeSession != null) {
                      final live =
                          ref.read(activeWorkoutControllerProvider).session;
                      if (live == null) {
                        await notifier.resumeSession(activeSession);
                      }
                    } else {
                      await notifier.startEmptyWorkout();
                    }
                    if (context.mounted) {
                      GoRouter.maybeOf(context)?.push('/workout/active');
                    }
                  },
                ),
              ),
            ),

            // Below the fold: Needs attention
            SliverToBoxAdapter(
              child: PlainSectionHeader(
                title: 'Needs attention',
                actionLabel: 'Balance',
                onAction: () => GoRouter.maybeOf(context)?.go('/progress'),
                padding: const EdgeInsets.fromLTRB(20, 14, 10, 4),
              ),
            ),
            if (zeroGroups.isEmpty && groupStats.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: AppColors.sageMint,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All ${AnatomyIds.allGroups.length} muscle groups trained ${_windowPhrase(timeWindow)}.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: zeroGroups.length,
                itemBuilder: (context, index) {
                  final group = zeroGroups[index];
                  final groupName =
                      _groupNameFor(group.muscleGroupId, muscleGroups);
                  return FlatActionRow(
                    title: groupName,
                    subtitle: 'Not trained ${_windowPhrase(timeWindow)}',
                    trailingText: 'Exercises',
                    showChevron: true,
                    showDivider: index < zeroGroups.length - 1,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    onTap: () {
                      final subId = _firstUntrainedSubMuscleId(group);
                      if (subId == null) return;
                      _inspectSubMuscle(
                        subMuscleId: subId,
                        muscleGroups: muscleGroups,
                        subMuscles: subMuscles,
                        subStats: subStats,
                        exercisesForSubMuscle: exercisesForSubMuscle,
                        defaultTargetSets: prefs.defaultWeeklySetTarget,
                      );
                    },
                  );
                },
              ),

            // Last workout summary
            if (recentCompleted.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: PlainSectionHeader(
                  title: 'Last workout',
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
                ),
              ),
              SliverToBoxAdapter(
                child: Builder(
                  builder: (context) {
                    final last = recentCompleted.first;
                    final setCount = last.completedWorkingSetCount;
                    return FlatActionRow(
                      title: last.name,
                      subtitle: _formatWorkoutSubtitle(last, now),
                      trailingText:
                          '$setCount ${setCount == 1 ? 'set' : 'sets'}',
                      showChevron: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    );
                  },
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  static String _formatWorkoutSubtitle(WorkoutSession session, DateTime now) {
    final completedAt = session.endedAt ?? session.startedAt;
    final today = DateTime(now.year, now.month, now.day);
    final sessionDay =
        DateTime(completedAt.year, completedAt.month, completedAt.day);
    final dayDiff = today.difference(sessionDay).inDays;

    final String dateLabel;
    if (dayDiff == 0) {
      dateLabel = 'Today';
    } else if (dayDiff == 1) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('MMM d').format(completedAt);
    }

    final minutes = session.duration.inMinutes;
    if (minutes <= 0) return dateLabel;
    return '$dateLabel, $minutes min';
  }
}

class _PhysiqueTogglePill extends StatelessWidget {
  const _PhysiqueTogglePill({
    required this.selected,
    required this.onChanged,
  });

  final PhysiquePreset selected;
  final ValueChanged<PhysiquePreset> onChanged;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Switch body model',
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final preset in PhysiquePreset.values)
              _MiniSegment(
                label: preset.label,
                isSelected: selected == preset,
                onTap: () => onChanged(preset),
              ),
          ],
        ),
      ),
    );
  }
}

class _StagePillButton extends StatelessWidget {
  const _StagePillButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.icon,
  });

  final String label;
  final String tooltip;
  final VoidCallback onTap;
  final IconData? icon;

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
            color: AppColors.surface.withValues(alpha: 0.92),
            borderRadius: radius,
            border: Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: AppColors.ink.withValues(alpha: 0.08),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 14, color: AppColors.inkSecondary),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      label,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.ink,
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
    );
  }
}

class _StageIconButton extends StatelessWidget {
  const _StageIconButton({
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
    final radius = BorderRadius.circular(12);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.92),
            borderRadius: radius,
            border: Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: AppColors.ink.withValues(alpha: 0.08),
            child: Icon(icon, size: 19, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _StageModeToggle extends StatelessWidget {
  const _StageModeToggle({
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
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniSegment(
            label: 'Trained',
            isSelected: mode == HeatmapDisplayMode.volume,
            minHeight: 34,
            onTap: () => onChanged(HeatmapDisplayMode.volume),
          ),
          _MiniSegment(
            label: 'Recovery',
            isSelected: mode == HeatmapDisplayMode.recovery,
            minHeight: 34,
            onTap: () => onChanged(HeatmapDisplayMode.recovery),
          ),
        ],
      ),
    );
  }
}

class _MiniSegment extends StatelessWidget {
  const _MiniSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.minHeight = 32,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);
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
            constraints: BoxConstraints(minHeight: minHeight),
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
