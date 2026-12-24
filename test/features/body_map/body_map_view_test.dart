import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/mastery_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_map/body_heatmap_2d_widget.dart';
import 'package:myoforge/features/body_map/body_map_view.dart';
import 'package:myoforge/features/body_map/muscle_inspector_sheet.dart';

void main() {
  late List<MuscleGroup> muscleGroups;
  late List<SubMuscle> subMuscles;
  late Map<String, SubMuscleStats> subMuscleStats;
  late List<MuscleGroupStats> muscleGroupStats;
  late List<ImbalanceAlert> imbalanceAlerts;
  late Exercise chestSupportedRow;

  setUp(() {
    chestSupportedRow = const Exercise(
      id: 'chest_supported_row',
      name: 'Chest-Supported Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.machine,
      muscleWeights: [
        ExerciseMuscleWeight(
          subMuscleId: AnatomyIds.midBack,
          weightFactor: 1.0,
          role: MuscleRole.primary,
        ),
        ExerciseMuscleWeight(
          subMuscleId: AnatomyIds.lats,
          weightFactor: 0.5,
          role: MuscleRole.secondary,
        ),
      ],
    );

    muscleGroups = const [
      MuscleGroup(
        id: AnatomyIds.back,
        name: 'Back',
        shortDescription: 'Posterior pulling complex',
        sortOrder: 0,
        isAnteriorDefault: false,
      ),
      MuscleGroup(
        id: AnatomyIds.chest,
        name: 'Chest',
        shortDescription: 'Anterior pressing complex',
        sortOrder: 1,
        isAnteriorDefault: true,
      ),
    ];

    subMuscles = const [
      SubMuscle(
        id: AnatomyIds.lats,
        muscleGroupId: AnatomyIds.back,
        name: 'Lats',
        functionCue: 'Drive elbows down toward your hips to maximize lat tension.',
        defaultWeeklyMinSets: 8,
        defaultWeeklyMaxSets: 18,
        recoveryHoursBase: 48,
        isFrontSide: false,
        isBackSide: true,
      ),
      SubMuscle(
        id: AnatomyIds.midBack,
        muscleGroupId: AnatomyIds.back,
        name: 'Mid Back',
        functionCue:
            'Pause at full scapular retraction to build upper-back thickness.',
        defaultWeeklyMinSets: 8,
        defaultWeeklyMaxSets: 16,
        recoveryHoursBase: 48,
        isFrontSide: false,
        isBackSide: true,
      ),
      SubMuscle(
        id: AnatomyIds.midChest,
        muscleGroupId: AnatomyIds.chest,
        name: 'Mid Chest',
        functionCue: 'Press smoothly with slightly tucked elbows and full stretch.',
        defaultWeeklyMinSets: 8,
        defaultWeeklyMaxSets: 16,
        recoveryHoursBase: 60,
        isFrontSide: true,
        isBackSide: false,
      ),
    ];

    subMuscleStats = {
      AnatomyIds.lats: const SubMuscleStats(
        subMuscleId: AnatomyIds.lats,
        muscleGroupId: AnatomyIds.back,
        effectiveWeeklySets: 10.0,
        directSets: 8.0,
        synergistSets: 2.0,
        recoveryPercent: 72.0,
        status: VolumeStatus.optimal,
        targetWeeklySets: 10,
      ),
      AnatomyIds.midBack: const SubMuscleStats(
        subMuscleId: AnatomyIds.midBack,
        muscleGroupId: AnatomyIds.back,
        effectiveWeeklySets: 0.0,
        directSets: 0.0,
        synergistSets: 0.0,
        recoveryPercent: 100.0,
        status: VolumeStatus.zero,
        targetWeeklySets: 10,
      ),
      AnatomyIds.midChest: const SubMuscleStats(
        subMuscleId: AnatomyIds.midChest,
        muscleGroupId: AnatomyIds.chest,
        effectiveWeeklySets: 12.0,
        directSets: 10.0,
        synergistSets: 2.0,
        recoveryPercent: 48.0,
        status: VolumeStatus.optimal,
        targetWeeklySets: 10,
      ),
    };

    muscleGroupStats = [
      MuscleGroupStats(
        muscleGroupId: AnatomyIds.back,
        effectiveWeeklySets: 10.0,
        directSets: 8.0,
        synergistSets: 2.0,
        averageRecoveryPercent: 86.0,
        status: VolumeStatus.optimal,
        subMuscles: [
          subMuscleStats[AnatomyIds.lats]!,
          subMuscleStats[AnatomyIds.midBack]!,
        ],
      ),
      MuscleGroupStats(
        muscleGroupId: AnatomyIds.chest,
        effectiveWeeklySets: 12.0,
        directSets: 10.0,
        synergistSets: 2.0,
        averageRecoveryPercent: 48.0,
        status: VolumeStatus.optimal,
        subMuscles: [subMuscleStats[AnatomyIds.midChest]!],
      ),
    ];

    imbalanceAlerts = const [
      ImbalanceAlert(
        id: 'vert_vs_horiz_pull',
        title: 'Vertical Pull dominant',
        description: 'Lats outpace mid-back retraction work.',
        recommendation: 'Add chest-supported rows.',
        severity: ImbalanceSeverity.high,
        dominantLabel: 'Lats',
        laggingLabel: 'Mid Back',
        dominantSets: 10.0,
        laggingSets: 0.0,
        ratio: double.infinity,
        laggingSubMuscleIds: [AnatomyIds.midBack],
      ),
    ];
  });

  Widget buildHarness({
    HeatmapTimeWindow timeWindow = HeatmapTimeWindow.thisWeek,
    HeatmapDisplayMode displayMode = HeatmapDisplayMode.volume,
    Map<String, MuscleMasteryStats>? subMuscleMastery,
    PhysiquePreset? physiquePreset,
    ValueChanged<PhysiquePreset>? onPhysiquePresetChanged,
    String? isolatedGroupId,
    ValueChanged<String?>? onIsolatedGroupChanged,
    bool? showBlindSpotMarkers,
    ValueChanged<bool>? onShowBlindSpotMarkersChanged,
    ValueChanged<HeatmapTimeWindow>? onTimeWindowChanged,
    ValueChanged<HeatmapDisplayMode>? onDisplayModeChanged,
    ValueChanged<Exercise>? onQuickLogExercise,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: BodyMapView(
          muscleGroups: muscleGroups,
          subMuscles: subMuscles,
          subMuscleStats: subMuscleStats,
          muscleGroupStats: muscleGroupStats,
          imbalanceAlerts: imbalanceAlerts,
          preferences: UserPreferences.defaults,
          timeWindow: timeWindow,
          displayMode: displayMode,
          subMuscleMastery: subMuscleMastery,
          physiquePreset: physiquePreset,
          onPhysiquePresetChanged: onPhysiquePresetChanged,
          isolatedGroupId: isolatedGroupId,
          onIsolatedGroupChanged: onIsolatedGroupChanged,
          showBlindSpotMarkers: showBlindSpotMarkers,
          onShowBlindSpotMarkersChanged: onShowBlindSpotMarkersChanged,
          exercisesForSubMuscle: (id) =>
              id == AnatomyIds.midBack ? [chestSupportedRow] : const [],
          onTimeWindowChanged: onTimeWindowChanged ?? (_) {},
          onDisplayModeChanged: onDisplayModeChanged ?? (_) {},
          onQuickLogExercise: onQuickLogExercise ?? (_) {},
        ),
      ),
    );
  }

  testWidgets('renders 2D fallback in headless test mode and surfaces Mid Back blind spot',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    expect(find.byType(BodyHeatmap2DWidget), findsOneWidget);
    expect(find.text('1 zero-set blind spot'), findsOneWidget);
    expect(find.text('AVERAGE WEEKLY SETS'), findsOneWidget);
    expect(find.text('Mid Back'), findsOneWidget);
    expect(find.text('— 0 sets'), findsOneWidget);
    expect(find.text('Blind spot'), findsOneWidget);
  });

  testWidgets('emits callbacks when switching time window and display mode',
      (tester) async {
    HeatmapTimeWindow? selectedWindow;
    HeatmapDisplayMode? selectedMode;

    await tester.pumpWidget(
      buildHarness(
        onTimeWindowChanged: (w) => selectedWindow = w,
        onDisplayModeChanged: (m) => selectedMode = m,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('30 Days'));
    await tester.pump();
    expect(selectedWindow, HeatmapTimeWindow.past30Days);

    await tester.tap(find.text('90 Days'));
    await tester.pump();
    expect(selectedWindow, HeatmapTimeWindow.past90Days);

    await tester.tap(find.text('Recovery'));
    await tester.pump();
    expect(selectedMode, HeatmapDisplayMode.recovery);
  });

  testWidgets('renders recovery legend gradient labels in recovery mode',
      (tester) async {
    await tester.pumpWidget(
      buildHarness(displayMode: HeatmapDisplayMode.recovery),
    );
    await tester.pumpAndSettle();

    expect(find.text('0%'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('opens MuscleInspectorSheet on callout tap and triggers quick log',
      (tester) async {
    Exercise? loggedExercise;

    await tester.pumpWidget(
      buildHarness(
        onQuickLogExercise: (ex) => loggedExercise = ex,
      ),
    );
    await tester.pumpAndSettle();

    final calloutFinder = find.text('AVERAGE WEEKLY SETS');
    await tester.ensureVisible(calloutFinder);
    await tester.tap(calloutFinder);
    await tester.pumpAndSettle();

    expect(find.byType(MuscleInspectorSheet), findsOneWidget);
    expect(find.text('Not trained'), findsOneWidget);
    expect(find.text('Form tip'), findsOneWidget);
    expect(
      find.text(
        'Pause at full scapular retraction to build upper-back thickness.',
      ),
      findsOneWidget,
    );
    final logFinder = find.text('Log');
    final sheetListFinder = find.descendant(
      of: find.byType(MuscleInspectorSheet),
      matching: find.byType(ListView),
    );
    await tester.drag(sheetListFinder, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Chest-Supported Row'), findsOneWidget);

    await tester.tap(logFinder);
    await tester.pumpAndSettle();

    expect(loggedExercise, chestSupportedRow);
    expect(find.byType(MuscleInspectorSheet), findsNothing);
  });

  testWidgets('imbalance alert pill opens inspector for lagging sub-muscle',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    final alertFinder = find.text('Vertical Pull dominant');
    await tester.ensureVisible(alertFinder);
    await tester.tap(alertFinder);
    await tester.pumpAndSettle();

    expect(find.byType(MuscleInspectorSheet), findsOneWidget);
    final sheetListFinder = find.descendant(
      of: find.byType(MuscleInspectorSheet),
      matching: find.byType(ListView),
    );
    await tester.drag(sheetListFinder, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Chest-Supported Row'), findsOneWidget);
  });

  testWidgets('390x844 toolbar toggles silhouette preset, blind-spot markers, and isolation spotlight with zero overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    PhysiquePreset? changedPreset;
    bool? changedMarkers;
    String? changedIso;

    await tester.pumpWidget(
      buildHarness(
        onPhysiquePresetChanged: (p) => changedPreset = p,
        onShowBlindSpotMarkersChanged: (m) => changedMarkers = m,
        onIsolatedGroupChanged: (g) => changedIso = g,
      ),
    );
    await tester.pumpAndSettle();

    // Silhouette toggle: Male -> Female
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    expect(changedPreset, PhysiquePreset.female);
    var map2d = tester.widget<BodyHeatmap2DWidget>(
      find.byType(BodyHeatmap2DWidget),
    );
    expect(map2d.physiquePreset, PhysiquePreset.female);

    // Blind-spot marker toggle: on -> off
    expect(map2d.showBlindSpotMarkers, isTrue);
    await tester.tap(find.text('Markers'));
    await tester.pumpAndSettle();
    expect(changedMarkers, isFalse);
    map2d = tester.widget<BodyHeatmap2DWidget>(
      find.byType(BodyHeatmap2DWidget),
    );
    expect(map2d.showBlindSpotMarkers, isFalse);

    // Isolation spotlight chip: tap Back -> spotlights Back, then tap All -> clears
    final backChip = find.text('Back');
    await tester.ensureVisible(backChip);
    await tester.tap(backChip);
    await tester.pumpAndSettle();
    expect(changedIso, AnatomyIds.back);
    map2d = tester.widget<BodyHeatmap2DWidget>(
      find.byType(BodyHeatmap2DWidget),
    );
    expect(map2d.isolatedGroupId, AnatomyIds.back);
    expect(find.text('Back · Clear'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(changedIso, isNull);
    map2d = tester.widget<BodyHeatmap2DWidget>(
      find.byType(BodyHeatmap2DWidget),
    );
    expect(map2d.isolatedGroupId, isNull);

    expect(tester.takeException(), isNull);
  });

  testWidgets('390x844 MuscleInspectorSheet renders plain-language stats and form tip with zero overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildHarness(
        subMuscleMastery: const {
          AnatomyIds.midBack: MuscleMasteryStats(
            muscleId: AnatomyIds.midBack,
            level: 12,
            currentXp: 215,
            xpForNextLevel: 480,
            totalXp: 3420,
            progress: 215 / 480,
            lifetimeEffectiveSets: 162.5,
          ),
        },
      ),
    );
    await tester.pumpAndSettle();

    final calloutFinder = find.text('AVERAGE WEEKLY SETS');
    await tester.ensureVisible(calloutFinder);
    await tester.tap(calloutFinder);
    await tester.pumpAndSettle();

    expect(find.byType(MuscleInspectorSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MuscleInspectorSheet),
        matching: find.text('Sets this week'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(MuscleInspectorSheet),
        matching: find.text('Recovery'),
      ),
      findsOneWidget,
    );
    expect(find.text('Form tip'), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
