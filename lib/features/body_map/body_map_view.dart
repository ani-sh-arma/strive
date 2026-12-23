import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'body_heatmap_2d_widget.dart';
import 'body_heatmap_3d_widget.dart';
import 'body_map_colors.dart';
import 'body_map_providers.dart';
import 'muscle_inspector_sheet.dart';

/// Pure UI interactive 3D/2D anatomical body heatmap screen.
///
/// Decoupled completely from data/DI layers — consumes domain entities and
/// emits callbacks for time window, display mode, and quick exercise logging.
class BodyMapView extends StatefulWidget {
  const BodyMapView({
    super.key,
    required this.muscleGroups,
    required this.subMuscles,
    required this.subMuscleStats,
    required this.muscleGroupStats,
    required this.imbalanceAlerts,
    required this.preferences,
    required this.timeWindow,
    required this.displayMode,
    required this.exercisesForSubMuscle,
    required this.onTimeWindowChanged,
    required this.onDisplayModeChanged,
    required this.onQuickLogExercise,
    this.subMuscleMastery,
    this.physiquePreset,
    this.onPhysiquePresetChanged,
    this.isolatedGroupId,
    this.onIsolatedGroupChanged,
    this.showBlindSpotMarkers,
    this.onShowBlindSpotMarkersChanged,
    this.onSharePhysique,
  });

  final List<MuscleGroup> muscleGroups;
  final List<SubMuscle> subMuscles;
  final Map<String, SubMuscleStats> subMuscleStats;
  final List<MuscleGroupStats> muscleGroupStats;
  final List<ImbalanceAlert> imbalanceAlerts;
  final UserPreferences preferences;
  final HeatmapTimeWindow timeWindow;
  final HeatmapDisplayMode displayMode;
  final List<Exercise> Function(String subMuscleId) exercisesForSubMuscle;
  final ValueChanged<HeatmapTimeWindow> onTimeWindowChanged;
  final ValueChanged<HeatmapDisplayMode> onDisplayModeChanged;
  final ValueChanged<Exercise> onQuickLogExercise;

  /// Optional external mastery map (auto-wired via [subMuscleMasteryProvider]
  /// when mounted inside a [ProviderScope]).
  final Map<String, MuscleMasteryStats>? subMuscleMastery;

  /// Optional external silhouette preset override.
  final PhysiquePreset? physiquePreset;
  final ValueChanged<PhysiquePreset>? onPhysiquePresetChanged;

  /// Optional external isolated muscle group override.
  final String? isolatedGroupId;
  final ValueChanged<String?>? onIsolatedGroupChanged;

  /// Optional external blind-spot beacon visibility override.
  final bool? showBlindSpotMarkers;
  final ValueChanged<bool>? onShowBlindSpotMarkersChanged;

  /// Optional callback invoked when the user taps the physique share action.
  final VoidCallback? onSharePhysique;

  @override
  State<BodyMapView> createState() => _BodyMapViewState();
}

class _BodyMapViewState extends State<BodyMapView> {
  late bool _use2DView;
  bool _highlightGaps = true;
  late PhysiquePreset _localPhysiquePreset;
  String? _localIsolatedGroupId;
  bool _localShowBlindSpotMarkers = true;
  String? _selectedSubMuscleId;
  BodyCameraPreset _activeCameraPreset = BodyCameraPreset.front;
  int _cameraPresetVersion = 0;

  @override
  void initState() {
    super.initState();
    _use2DView = widget.preferences.prefer2dHeatmap;
    _localPhysiquePreset =
        widget.physiquePreset ?? widget.preferences.physiquePreset;
    _localIsolatedGroupId = widget.isolatedGroupId;
    _localShowBlindSpotMarkers = widget.showBlindSpotMarkers ?? true;
  }

  @override
  void didUpdateWidget(covariant BodyMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preferences.prefer2dHeatmap !=
        widget.preferences.prefer2dHeatmap) {
      _use2DView = widget.preferences.prefer2dHeatmap;
    }
    if (oldWidget.preferences.physiquePreset !=
            widget.preferences.physiquePreset &&
        widget.physiquePreset == null) {
      _localPhysiquePreset = widget.preferences.physiquePreset;
    }
    if (oldWidget.physiquePreset != widget.physiquePreset &&
        widget.physiquePreset != null) {
      _localPhysiquePreset = widget.physiquePreset!;
    }
    if (oldWidget.isolatedGroupId != widget.isolatedGroupId) {
      _localIsolatedGroupId = widget.isolatedGroupId;
    }
    if (oldWidget.showBlindSpotMarkers != widget.showBlindSpotMarkers &&
        widget.showBlindSpotMarkers != null) {
      _localShowBlindSpotMarkers = widget.showBlindSpotMarkers!;
    }
  }

  int get _zeroSetCount => widget.subMuscleStats.values
      .where((s) => s.status == VolumeStatus.zero)
      .length;

  /// Picks the currently selected sub-muscle, or automatically surfaces the
  /// most urgent blind spot (`status == zero`) for the callout card.
  SubMuscle? get _calloutSubMuscle {
    if (_selectedSubMuscleId != null) {
      return _findSubMuscle(_selectedSubMuscleId!);
    }

    // Prioritize zero-set blind spots in canonical list order.
    for (final sub in widget.subMuscles) {
      final stat = widget.subMuscleStats[sub.id];
      if ((stat?.status ?? VolumeStatus.zero) == VolumeStatus.zero) {
        return sub;
      }
    }

    // Otherwise highlight lowest-volume muscle.
    SubMuscle? lowest;
    double lowestSets = double.infinity;
    for (final sub in widget.subMuscles) {
      final sets = widget.subMuscleStats[sub.id]?.effectiveWeeklySets ?? 0.0;
      if (sets < lowestSets) {
        lowestSets = sets;
        lowest = sub;
      }
    }
    return lowest ?? (widget.subMuscles.isNotEmpty ? widget.subMuscles.first : null);
  }

  SubMuscle? _findSubMuscle(String id) {
    for (final s in widget.subMuscles) {
      if (s.id == id) return s;
    }
    final groupId = AnatomyIds.subMuscleToGroup[id];
    if (groupId == null) return null;
    return SubMuscle(
      id: id,
      muscleGroupId: groupId,
      name: AnatomyIds.subMuscleDisplayNames[id] ?? id,
      functionCue: '',
      defaultWeeklyMinSets: widget.preferences.defaultWeeklySetTarget,
      defaultWeeklyMaxSets: widget.preferences.defaultWeeklySetTarget + 8,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
    );
  }

  String _groupNameFor(String groupId) {
    for (final g in widget.muscleGroups) {
      if (g.id == groupId) return g.name;
    }
    return AnatomyIds.groupDisplayNames[groupId] ?? groupId;
  }

  void _selectAndInspect(
    String? subMuscleId, {
    bool openSheet = true,
    Map<String, MuscleMasteryStats>? masteryMap,
  }) {
    setState(() => _selectedSubMuscleId = subMuscleId);
    if (openSheet && subMuscleId != null) {
      final sub = _findSubMuscle(subMuscleId);
      if (sub != null) {
        _openInspector(sub, masteryMap: masteryMap);
      }
    }
  }

  void _openInspector(
    SubMuscle subMuscle, {
    Map<String, MuscleMasteryStats>? masteryMap,
  }) {
    final effectiveMastery = masteryMap ?? widget.subMuscleMastery;
    MuscleInspectorSheet.show(
      context: context,
      subMuscle: subMuscle,
      stats: widget.subMuscleStats[subMuscle.id],
      muscleGroupName: _groupNameFor(subMuscle.muscleGroupId),
      exercises: widget.exercisesForSubMuscle(subMuscle.id),
      mastery: effectiveMastery?[subMuscle.id] ??
          MuscleMasteryStats.baseline(subMuscle.id),
      onQuickLogExercise: widget.onQuickLogExercise,
    );
  }

  void _triggerPreset(BodyCameraPreset preset) {
    setState(() {
      _activeCameraPreset = preset;
      _cameraPresetVersion++;
    });
  }

  void _selectMuscleGroupChip(
    String groupId, {
    required String? currentIsolatedGroupId,
    required ValueChanged<String?> onIsolateChanged,
  }) {
    final childIds = AnatomyIds.groupToSubMuscles[groupId] ?? const [];
    if (childIds.isEmpty) return;

    // Toggle spotlight isolation off when tapping the currently isolated group.
    if (currentIsolatedGroupId == groupId) {
      onIsolateChanged(null);
      return;
    }

    onIsolateChanged(groupId);

    // Prioritize zero-set or lowest-volume head inside the spotlighted group.
    String picked = childIds.first;
    double lowest = double.infinity;
    for (final id in childIds) {
      final stat = widget.subMuscleStats[id];
      final sets = stat?.effectiveWeeklySets ?? 0.0;
      if (sets < lowest) {
        lowest = sets;
        picked = id;
      }
    }

    _selectAndInspect(picked, openSheet: false);
  }

  @override
  Widget build(BuildContext context) {
    final hasProviderScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
            null;

    if (hasProviderScope) {
      return _BodyMapProviderBridge(
        preferences: widget.preferences,
        externalMastery: widget.subMuscleMastery,
        externalPhysiquePreset: widget.physiquePreset,
        externalOnPhysiquePresetChanged: widget.onPhysiquePresetChanged,
        externalIsolatedGroupId: widget.isolatedGroupId,
        externalOnIsolatedGroupChanged: widget.onIsolatedGroupChanged,
        externalShowBlindSpotMarkers: widget.showBlindSpotMarkers,
        externalOnShowBlindSpotMarkersChanged:
            widget.onShowBlindSpotMarkersChanged,
        builder: (
          context, {
          required masteryMap,
          required physiquePreset,
          required onPhysiquePresetChanged,
          required isolatedGroupId,
          required onIsolatedGroupChanged,
          required showBlindSpotMarkers,
          required onShowBlindSpotMarkersChanged,
        }) {
          return _buildBody(
            context,
            masteryMap: masteryMap,
            physiquePreset: physiquePreset,
            onPhysiquePresetChanged: onPhysiquePresetChanged,
            isolatedGroupId: isolatedGroupId,
            onIsolatedGroupChanged: onIsolatedGroupChanged,
            showBlindSpotMarkers: showBlindSpotMarkers,
            onShowBlindSpotMarkersChanged: onShowBlindSpotMarkersChanged,
          );
        },
      );
    }

    return _buildBody(
      context,
      masteryMap: widget.subMuscleMastery,
      physiquePreset: widget.physiquePreset ?? _localPhysiquePreset,
      onPhysiquePresetChanged: (next) {
        setState(() => _localPhysiquePreset = next);
        widget.onPhysiquePresetChanged?.call(next);
      },
      isolatedGroupId: widget.isolatedGroupId ?? _localIsolatedGroupId,
      onIsolatedGroupChanged: (next) {
        setState(() => _localIsolatedGroupId = next);
        widget.onIsolatedGroupChanged?.call(next);
      },
      showBlindSpotMarkers:
          widget.showBlindSpotMarkers ?? _localShowBlindSpotMarkers,
      onShowBlindSpotMarkersChanged: (next) {
        setState(() => _localShowBlindSpotMarkers = next);
        widget.onShowBlindSpotMarkersChanged?.call(next);
      },
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required Map<String, MuscleMasteryStats>? masteryMap,
    required PhysiquePreset physiquePreset,
    required ValueChanged<PhysiquePreset> onPhysiquePresetChanged,
    required String? isolatedGroupId,
    required ValueChanged<String?> onIsolatedGroupChanged,
    required bool showBlindSpotMarkers,
    required ValueChanged<bool> onShowBlindSpotMarkersChanged,
  }) {
    final calloutSub = _calloutSubMuscle;
    final calloutStats =
        calloutSub != null ? widget.subMuscleStats[calloutSub.id] : null;
    final isWebView3DActive =
        !_use2DView && BodyHeatmap3DWidget.isPlatformWebViewSupported;

    return ColoredBox(
      color: AppColors.oledBackground,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // -------------------- HEADER --------------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Body map', style: AppTypography.headlineLarge),
                        const SizedBox(height: 2),
                        Text(
                          _zeroSetCount == 0
                              ? 'All 28 sub-muscles active'
                              : '$_zeroSetCount zero-set blind ${_zeroSetCount == 1 ? 'spot' : 'spots'}',
                          style: AppTypography.bodySmall.copyWith(
                            color: _zeroSetCount == 0
                                ? AppColors.accentEmerald
                                : AppColors.accentAmber,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onSharePhysique != null) ...[
                    IconButton(
                      onPressed: widget.onSharePhysique,
                      tooltip: 'Share physique card',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceBase,
                        side: const BorderSide(color: AppColors.borderSubtle),
                      ),
                      icon: const Icon(
                        Icons.share_outlined,
                        color: AppColors.textPrimary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _CompactSegmentedSwitch<bool>(
                    value: _use2DView,
                    leftValue: false,
                    leftLabel: '3D',
                    rightValue: true,
                    rightLabel: '2D',
                    onChanged: (next) => setState(() => _use2DView = next),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // -------------------- TIME WINDOW + MODE BAR --------------------
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final window in HeatmapTimeWindow.values) ...[
                            _TimeWindowPill(
                              label: _windowLabel(window),
                              selected: widget.timeWindow == window,
                              onTap: () => widget.onTimeWindowChanged(window),
                            ),
                            if (window != HeatmapTimeWindow.values.last)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Volume / Recovery Mode Toggle
              _ModeToggleBar(
                displayMode: widget.displayMode,
                onChanged: widget.onDisplayModeChanged,
              ),
              const SizedBox(height: 10),

              // Silhouette Preset + Blind-Spot Marker Controls
              Row(
                children: [
                  _CompactSegmentedSwitch<PhysiquePreset>(
                    value: physiquePreset,
                    leftValue: PhysiquePreset.male,
                    leftLabel: 'Male',
                    rightValue: PhysiquePreset.female,
                    rightLabel: 'Female',
                    onChanged: onPhysiquePresetChanged,
                  ),
                  const Spacer(),
                  _ToolbarTogglePill(
                    icon: Icons.location_searching_rounded,
                    label: 'Markers',
                    active: showBlindSpotMarkers,
                    activeColor: AppColors.accentAmber,
                    onTap: () =>
                        onShowBlindSpotMarkersChanged(!showBlindSpotMarkers),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // -------------------- HERO 3D/2D ANATOMY STAGE --------------------
              Container(
                height: 416,
                decoration: BoxDecoration(
                  color: AppColors.surfaceBase,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Subtle top studio rim sheen
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppGradients.surfaceSheen,
                      ),
                    ),

                    // Interactive 3D WebGL or 2D Companion Silhouette
                    _use2DView
                        ? BodyHeatmap2DWidget(
                            subMuscleStats: widget.subMuscleStats,
                            displayMode: widget.displayMode,
                            selectedSubMuscleId: _selectedSubMuscleId,
                            highlightGaps: _highlightGaps,
                            physiquePreset: physiquePreset,
                            isolatedGroupId: isolatedGroupId,
                            showBlindSpotMarkers: showBlindSpotMarkers,
                            onSelectSubMuscle: (id) => _selectAndInspect(
                              id,
                              openSheet: id != null,
                              masteryMap: masteryMap,
                            ),
                          )
                        : BodyHeatmap3DWidget(
                            subMuscleStats: widget.subMuscleStats,
                            displayMode: widget.displayMode,
                            selectedSubMuscleId: _selectedSubMuscleId,
                            highlightGaps: _highlightGaps,
                            physiquePreset: physiquePreset,
                            isolatedGroupId: isolatedGroupId,
                            showBlindSpotMarkers: showBlindSpotMarkers,
                            cameraPreset: _activeCameraPreset,
                            cameraPresetVersion: _cameraPresetVersion,
                            onSelectSubMuscle: (id) => _selectAndInspect(
                              id,
                              openSheet: id != null,
                              masteryMap: masteryMap,
                            ),
                          ),

                    // Top-left Highlight Gaps toggle + active spotlight indicator
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _FloatingStagePill(
                            icon: Icons.radar_rounded,
                            label: 'Highlight Gaps',
                            active: _highlightGaps,
                            activeColor: AppColors.accentAmber,
                            onTap: () => setState(
                              () => _highlightGaps = !_highlightGaps,
                            ),
                          ),
                          if (isolatedGroupId != null) ...[
                            const SizedBox(height: 6),
                            _FloatingStagePill(
                              icon: Icons.center_focus_strong_rounded,
                              label:
                                  '${_groupNameFor(isolatedGroupId)} · Clear',
                              active: true,
                              activeColor: AppColors.accentCyan,
                              onTap: () => onIsolatedGroupChanged(null),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Top-right Reset / Drag hint
                    if (isWebView3DActive)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _FloatingStagePill(
                          icon: Icons.refresh_rounded,
                          label: 'Reset',
                          active: false,
                          onTap: () => _triggerPreset(BodyCameraPreset.reset),
                        ),
                      ),

                    // Bottom floating camera presets (3D mode) + semantic legend
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Row(
                        children: [
                          if (isWebView3DActive)
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.surfaceBase.withValues(alpha: 0.84),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.borderStrong
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final preset in const [
                                    BodyCameraPreset.front,
                                    BodyCameraPreset.back,
                                    BodyCameraPreset.left,
                                    BodyCameraPreset.right,
                                  ])
                                    _CameraPresetPill(
                                      label: preset.label,
                                      selected: _activeCameraPreset == preset,
                                      onTap: () => _triggerPreset(preset),
                                    ),
                                ],
                              ),
                            )
                          else
                            const Spacer(),
                          const Spacer(),
                          _HeatmapLegendPill(mode: widget.displayMode),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // -------------------- AVERAGE WEEKLY SETS --------------------
              if (calloutSub != null)
                _WeeklySetsCalloutCard(
                  subMuscle: calloutSub,
                  stats: calloutStats,
                  isExplicitlySelected: _selectedSubMuscleId == calloutSub.id,
                  muscleGroupName: _groupNameFor(calloutSub.muscleGroupId),
                  onInspect: () =>
                      _openInspector(calloutSub, masteryMap: masteryMap),
                ),
              const SizedBox(height: 14),

              // -------------------- MUSCLE GROUP SPOTLIGHT CHIPS --------------------
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (isolatedGroupId != null) ...[
                      _SpotlightResetChip(
                        onTap: () => onIsolatedGroupChanged(null),
                      ),
                      const SizedBox(width: 8),
                    ],
                    for (final group in widget.muscleGroups) ...[
                      _MuscleGroupChip(
                        group: group,
                        stats: _groupStatsFor(group.id),
                        displayMode: widget.displayMode,
                        selected: isolatedGroupId == group.id ||
                            (isolatedGroupId == null &&
                                _selectedSubMuscleId != null &&
                                AnatomyIds.subMuscleToGroup[
                                        _selectedSubMuscleId!] ==
                                    group.id),
                        isSpotlighted: isolatedGroupId == group.id,
                        onTap: () => _selectMuscleGroupChip(
                          group.id,
                          currentIsolatedGroupId: isolatedGroupId,
                          onIsolateChanged: onIsolatedGroupChanged,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),

              // -------------------- IMBALANCE ALERTS --------------------
              if (widget.imbalanceAlerts.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Imbalance alerts',
                  subtitle: 'Tap any alert to inspect the lagging muscle',
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final alert in widget.imbalanceAlerts) ...[
                        _ImbalanceAlertPill(
                          alert: alert,
                          onTap: () {
                            final lagging = alert.laggingSubMuscleIds.isNotEmpty
                                ? alert.laggingSubMuscleIds.first
                                : null;
                            if (lagging != null) {
                              _selectAndInspect(
                                lagging,
                                openSheet: true,
                                masteryMap: masteryMap,
                              );
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  MuscleGroupStats? _groupStatsFor(String groupId) {
    for (final s in widget.muscleGroupStats) {
      if (s.muscleGroupId == groupId) return s;
    }
    return null;
  }

  static String _windowLabel(HeatmapTimeWindow window) => switch (window) {
        HeatmapTimeWindow.thisWeek => 'This Week',
        HeatmapTimeWindow.past30Days => '30 Days',
        HeatmapTimeWindow.past90Days => '90 Days',
        HeatmapTimeWindow.allTime => 'All Time',
      };
}

class _BodyMapProviderBridge extends ConsumerWidget {
  const _BodyMapProviderBridge({
    required this.preferences,
    required this.externalMastery,
    required this.externalPhysiquePreset,
    required this.externalOnPhysiquePresetChanged,
    required this.externalIsolatedGroupId,
    required this.externalOnIsolatedGroupChanged,
    required this.externalShowBlindSpotMarkers,
    required this.externalOnShowBlindSpotMarkersChanged,
    required this.builder,
  });

  final UserPreferences preferences;
  final Map<String, MuscleMasteryStats>? externalMastery;
  final PhysiquePreset? externalPhysiquePreset;
  final ValueChanged<PhysiquePreset>? externalOnPhysiquePresetChanged;
  final String? externalIsolatedGroupId;
  final ValueChanged<String?>? externalOnIsolatedGroupChanged;
  final bool? externalShowBlindSpotMarkers;
  final ValueChanged<bool>? externalOnShowBlindSpotMarkersChanged;

  final Widget Function(
    BuildContext context, {
    required Map<String, MuscleMasteryStats>? masteryMap,
    required PhysiquePreset physiquePreset,
    required ValueChanged<PhysiquePreset> onPhysiquePresetChanged,
    required String? isolatedGroupId,
    required ValueChanged<String?> onIsolatedGroupChanged,
    required bool showBlindSpotMarkers,
    required ValueChanged<bool> onShowBlindSpotMarkersChanged,
  }) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchedMastery = ref.watch(subMuscleMasteryProvider);
    final watchedPreset = ref.watch(physiquePresetProvider);
    final watchedIsolated = ref.watch(isolatedMuscleGroupProvider);
    final watchedMarkers = ref.watch(showBlindSpotMarkersProvider);

    final masteryMap = externalMastery ?? watchedMastery;
    final physiquePreset = externalPhysiquePreset ?? watchedPreset;
    final isolatedGroupId = externalIsolatedGroupId ?? watchedIsolated;
    final showBlindSpotMarkers = externalShowBlindSpotMarkers ?? watchedMarkers;

    return builder(
      context,
      masteryMap: masteryMap,
      physiquePreset: physiquePreset,
      onPhysiquePresetChanged: (next) {
        if (externalOnPhysiquePresetChanged != null) {
          externalOnPhysiquePresetChanged!(next);
          return;
        }
        final current = ref.read(userPreferencesProvider).valueOrNull ??
            preferences;
        ref
            .read(preferencesRepositoryProvider)
            .updatePreferences(current.copyWith(physiquePreset: next));
      },
      isolatedGroupId: isolatedGroupId,
      onIsolatedGroupChanged: (next) {
        if (externalOnIsolatedGroupChanged != null) {
          externalOnIsolatedGroupChanged!(next);
          return;
        }
        ref.read(isolatedMuscleGroupProvider.notifier).state = next;
      },
      showBlindSpotMarkers: showBlindSpotMarkers,
      onShowBlindSpotMarkersChanged: (next) {
        if (externalOnShowBlindSpotMarkersChanged != null) {
          externalOnShowBlindSpotMarkersChanged!(next);
          return;
        }
        ref.read(showBlindSpotMarkersProvider.notifier).state = next;
      },
    );
  }
}

class _ToolbarTogglePill extends StatelessWidget {
  const _ToolbarTogglePill({
    required this.icon,
    required this.label,
    required this.active,
    this.activeColor = AppColors.accentAmber,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.14)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? activeColor.withValues(alpha: 0.62)
                : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? activeColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: active ? activeColor : AppColors.textSecondary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightResetChip extends StatelessWidget {
  const _SpotlightResetChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.accentCyan.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.accentCyan,
            ),
            const SizedBox(width: 4),
            Text(
              'All',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentCyan,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactSegmentedSwitch<T> extends StatelessWidget {
  const _CompactSegmentedSwitch({
    required this.value,
    required this.leftValue,
    required this.leftLabel,
    required this.rightValue,
    required this.rightLabel,
    required this.onChanged,
  });

  final T value;
  final T leftValue;
  final String leftLabel;
  final T rightValue;
  final String rightLabel;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _item(leftValue, leftLabel),
          _item(rightValue, rightLabel),
        ],
      ),
    );
  }

  Widget _item(T itemValue, String label) {
    final active = value == itemValue;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(itemValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          gradient: active ? AppGradients.kineticEmerald : null,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: active ? AppColors.textOnAccent : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TimeWindowPill extends StatelessWidget {
  const _TimeWindowPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceHighest : AppColors.surfaceBase,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.accentEmerald.withValues(alpha: 0.6)
                : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: selected ? AppColors.accentEmerald : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ModeToggleBar extends StatelessWidget {
  const _ModeToggleBar({
    required this.displayMode,
    required this.onChanged,
  });

  final HeatmapDisplayMode displayMode;
  final ValueChanged<HeatmapDisplayMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          _ModeSegment(
            label: 'Volume',
            icon: Icons.bar_chart_rounded,
            active: displayMode == HeatmapDisplayMode.volume,
            activeGradient: AppGradients.kineticEmerald,
            activeColor: AppColors.textOnAccent,
            onTap: () => onChanged(HeatmapDisplayMode.volume),
          ),
          const SizedBox(width: 4),
          _ModeSegment(
            label: 'Recovery',
            icon: Icons.bolt_rounded,
            active: displayMode == HeatmapDisplayMode.recovery,
            activeGradient: const LinearGradient(
              colors: [AppColors.accentCyan, Color(0xFF0EA5E9)],
            ),
            activeColor: AppColors.textOnAccent,
            onTap: () => onChanged(HeatmapDisplayMode.recovery),
          ),
        ],
      ),
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeGradient,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Gradient activeGradient;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: active ? activeGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? activeColor : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: active ? activeColor : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingStagePill extends StatelessWidget {
  const _FloatingStagePill({
    required this.icon,
    required this.label,
    required this.active,
    this.activeColor = AppColors.accentEmerald,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.18)
              : AppColors.surfaceBase.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? activeColor.withValues(alpha: 0.65)
                : AppColors.borderStrong.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: active ? activeColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: active ? activeColor : AppColors.textSecondary,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraPresetPill extends StatelessWidget {
  const _CameraPresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceHighest : AppColors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _HeatmapLegendPill extends StatelessWidget {
  const _HeatmapLegendPill({required this.mode});

  final HeatmapDisplayMode mode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.borderSubtle.withValues(alpha: 0.85),
        ),
      ),
      child: mode == HeatmapDisplayMode.volume
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                _LegendDot(color: AppColors.zeroSets, label: '0'),
                SizedBox(width: 7),
                _LegendDot(color: AppColors.lowAmber, label: 'Low'),
                SizedBox(width: 7),
                _LegendDot(color: AppColors.optimalEmerald, label: 'Opt'),
                SizedBox(width: 7),
                _LegendDot(color: AppColors.highCoral, label: 'High'),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '0%',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    color: AppColors.highCoral,
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  width: 52,
                  height: 5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.highCoral,
                        AppColors.lowAmber,
                        AppColors.optimalEmerald,
                        AppColors.recoveryFreshCyan,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '100%',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    color: AppColors.recoveryFreshCyan,
                  ),
                ),
              ],
            ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            fontSize: 10,
            color: AppColors.textSecondary,
            letterSpacing: 0.0,
          ),
        ),
      ],
    );
  }
}

/// Reel-inspired AVERAGE WEEKLY SETS spotlight card docked right beneath
/// the interactive 3D/2D stage.
class _WeeklySetsCalloutCard extends StatelessWidget {
  const _WeeklySetsCalloutCard({
    required this.subMuscle,
    required this.stats,
    required this.isExplicitlySelected,
    required this.muscleGroupName,
    required this.onInspect,
  });

  final SubMuscle subMuscle;
  final SubMuscleStats? stats;
  final bool isExplicitlySelected;
  final String muscleGroupName;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final sets = stats?.effectiveWeeklySets ?? 0.0;
    final status = stats?.status ?? VolumeStatus.zero;
    final recovery = (stats?.recoveryPercent ?? 100.0).round();
    final isBlindSpot = status == VolumeStatus.zero;
    final accent = isBlindSpot
        ? AppColors.accentAmber
        : BodyMapColors.volumeColor(status);

    return ObsidianCard(
      useHeroGradient: true,
      borderColor: accent.withValues(alpha: 0.38),
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onInspect,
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
                        'AVERAGE WEEKLY SETS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.7,
                          color: isBlindSpot && !isExplicitlySelected
                              ? AppColors.accentAmber
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                    if (isBlindSpot && !isExplicitlySelected) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Blind spot',
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 9.5,
                            color: AppColors.accentAmber,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        subMuscle.name,
                        style: AppTypography.headlineMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '— ${BodyMapColors.formatWeeklySetsLabel(sets)}',
                      style: AppTypography.metricMedium(color: accent),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '$muscleGroupName · $recovery% recovered · Tap to inspect & log',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: isBlindSpot ? AppGradients.moltenAmber : AppGradients.kineticEmerald,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isBlindSpot ? Icons.add_rounded : Icons.chevron_right_rounded,
              color: AppColors.textOnAccent,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleGroupChip extends StatelessWidget {
  const _MuscleGroupChip({
    required this.group,
    required this.stats,
    required this.displayMode,
    required this.selected,
    this.isSpotlighted = false,
    required this.onTap,
  });

  final MuscleGroup group;
  final MuscleGroupStats? stats;
  final HeatmapDisplayMode displayMode;
  final bool selected;
  final bool isSpotlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = displayMode == HeatmapDisplayMode.recovery
        ? BodyMapColors.recoveryColor(stats?.averageRecoveryPercent ?? 100.0)
        : BodyMapColors.volumeColor(stats?.status ?? VolumeStatus.zero);
    final gaps = stats?.zeroSetSubMuscleCount ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceHighest : AppColors.surfaceBase,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSpotlighted
                ? AppColors.accentCyan.withValues(alpha: 0.78)
                : selected
                    ? color.withValues(alpha: 0.72)
                    : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSpotlighted) ...[
              const Icon(
                Icons.center_focus_strong_rounded,
                size: 13,
                color: AppColors.accentCyan,
              ),
              const SizedBox(width: 5),
            ] else ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
            ],
            Text(
              group.name,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isSpotlighted ? FontWeight.w700 : null,
              ),
            ),
            if (gaps > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$gaps',
                  style: AppTypography.metricSmall(
                    color: AppColors.accentAmber,
                  ).copyWith(fontSize: 10),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImbalanceAlertPill extends StatelessWidget {
  const _ImbalanceAlertPill({
    required this.alert,
    required this.onTap,
  });

  final ImbalanceAlert alert;
  final VoidCallback onTap;

  Color get _severityColor => switch (alert.severity) {
        ImbalanceSeverity.high => AppColors.accentCoral,
        ImbalanceSeverity.moderate => AppColors.accentAmber,
        ImbalanceSeverity.mild => AppColors.accentCyan,
      };

  @override
  Widget build(BuildContext context) {
    final ratioText = alert.ratio.isInfinite
        ? '${BodyMapColors.formatSets(alert.dominantSets)} : 0'
        : '${alert.ratio.toStringAsFixed(1)} : 1';

    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderColor: _severityColor.withValues(alpha: 0.42),
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: _severityColor,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                alert.title,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${alert.dominantLabel} vs ${alert.laggingLabel} · $ratioText',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11,
                  color: _severityColor,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
