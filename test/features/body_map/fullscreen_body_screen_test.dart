import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_map/body_heatmap_3d_widget.dart';
import 'package:myoforge/features/body_map/fullscreen_body_screen.dart';
import 'package:myoforge/features/body_map/muscle_inspector_sheet.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('FullScreenBodyScreen (390×844)', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    void configurePhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget buildHarness({
      BodyCameraPreset initialCameraPreset = BodyCameraPreset.front,
    }) {
      return ProviderScope(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: FullScreenBodyScreen(
            initialCameraPreset: initialCameraPreset,
          ),
        ),
      );
    }

    Future<void> pumpReady(
      WidgetTester tester, {
      Widget? home,
    }) async {
      await tester.pumpWidget(home ?? buildHarness());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets(
      'renders edge-to-edge with allowOrbit + allowZoom, no AppBar or NavigationBar, and zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(
          tester,
          home: buildHarness(initialCameraPreset: BodyCameraPreset.back),
        );

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
        expect(
          find.byKey(const Key('fullscreen_body_close_button')),
          findsOneWidget,
        );

        final heatmap = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(heatmap.allowOrbit, isTrue);
        expect(heatmap.allowZoom, isTrue);
        expect(heatmap.cameraPreset, BodyCameraPreset.back);

        // Camera angle strip & idle hint
        for (final label in ['Front', 'Back', 'Left', 'Right', 'Reset']) {
          expect(find.text(label), findsOneWidget);
        }
        expect(
          find.text('Drag to rotate, pinch to zoom, tap any muscle'),
          findsOneWidget,
        );

        // Top toggles work cleanly
        await tester.tap(find.text('Recovery'));
        await tester.pumpAndSettle();
        final recoveryHeatmap = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(recoveryHeatmap.displayMode, HeatmapDisplayMode.recovery);
        expect(find.text('7d'), findsNothing);

        await tester.tap(find.text('Trained'));
        await tester.pumpAndSettle();
        expect(find.text('7d'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets('camera angle buttons update preset and version',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      final initialVersion = tester
          .widget<BodyHeatmap3DWidget>(find.byType(BodyHeatmap3DWidget))
          .cameraPresetVersion;

      var expectedVersion = initialVersion;
      for (final entry in {
        'Back': BodyCameraPreset.back,
        'Left': BodyCameraPreset.left,
        'Right': BodyCameraPreset.right,
        'Reset': BodyCameraPreset.reset,
        'Front': BodyCameraPreset.front,
      }.entries) {
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();
        expectedVersion++;
        final heatmap = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(heatmap.cameraPreset, entry.value);
        expect(heatmap.cameraPresetVersion, expectedVersion);
      }

      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets(
      'selecting a muscle displays detailed floating card with Isolate and Exercises actions',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        final heatmap = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        heatmap.onSelectSubMuscle(AnatomyIds.upperChest);
        await tester.pumpAndSettle();

        expect(find.text('Upper Chest'), findsOneWidget);
        expect(find.text('Chest'), findsOneWidget);
        expect(find.text('Not trained'), findsOneWidget);
        expect(find.text('Sets'), findsOneWidget);
        expect(find.text('Recovery'), findsWidgets);
        expect(find.text('Group sets'), findsOneWidget);
        expect(
          find.byKey(const Key('fullscreen_isolate_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('fullscreen_exercises_button')),
          findsOneWidget,
        );

        // Toggle Isolate spotlight on
        await tester.tap(find.byKey(const Key('fullscreen_isolate_button')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<BodyHeatmap3DWidget>(find.byType(BodyHeatmap3DWidget))
              .isolatedGroupId,
          AnatomyIds.chest,
        );

        // Open MuscleInspectorSheet via Exercises button
        await tester.tap(find.byKey(const Key('fullscreen_exercises_button')));
        await tester.pumpAndSettle();
        expect(find.byType(MuscleInspectorSheet), findsOneWidget);

        // Dismiss sheet
        Navigator.of(tester.element(find.byType(MuscleInspectorSheet))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(MuscleInspectorSheet), findsNothing);

        // Dismiss floating muscle card -> clears selection & isolate
        await tester.tap(find.byKey(const Key('fullscreen_muscle_card_close')));
        await tester.pumpAndSettle();
        final clearedHeatmap = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(clearedHeatmap.selectedSubMuscleId, isNull);
        expect(clearedHeatmap.isolatedGroupId, isNull);
        expect(
          find.text('Drag to rotate, pinch to zoom, tap any muscle'),
          findsOneWidget,
        );

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets('close button pops FullScreenBodyScreen cleanly',
        (tester) async {
      configurePhoneViewport(tester);
      final harness = ProviderScope(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FullScreenBodyScreen(),
                    ),
                  ),
                  child: const Text('Open Fullscreen'),
                ),
              ),
            ),
          ),
        ),
      );

      await pumpReady(tester, home: harness);
      await tester.tap(find.text('Open Fullscreen'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenBodyScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('fullscreen_body_close_button')));
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenBodyScreen), findsNothing);
      expect(find.text('Open Fullscreen'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}
