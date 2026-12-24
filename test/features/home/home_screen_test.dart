import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/widgets/athletic_widgets.dart';
import 'package:myoforge/features/body_map/body_heatmap_3d_widget.dart';
import 'package:myoforge/features/body_map/muscle_inspector_sheet.dart';
import 'package:myoforge/features/home/home_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('HomeScreen (390×844)', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    Widget buildHarness() {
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
          home: const HomeScreen(),
        ),
      );
    }

    void configurePhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> pumpReady(WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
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
      'renders Strive header, ~70% non-rotatable 3D humanoid stage, fullscreen CTA, StatStrip, and Start workout above the fold with zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        expect(find.text('Strive'), findsOneWidget);
        final heatmapFinder = find.byType(BodyHeatmap3DWidget);
        expect(heatmapFinder, findsOneWidget);

        final heatmap = tester.widget<BodyHeatmap3DWidget>(heatmapFinder);
        expect(heatmap.allowOrbit, isFalse);
        expect(heatmap.allowZoom, isFalse);

        final stageRect = tester.getRect(heatmapFinder);
        expect(stageRect.height, greaterThanOrEqualTo(430.0));

        final fullscreenBtnFinder =
            find.byKey(const Key('home_fullscreen_3d_button'));
        expect(fullscreenBtnFinder, findsOneWidget);
        expect(find.byKey(const Key('home_front_back_toggle')), findsOneWidget);

        final fullscreenRect = tester.getRect(fullscreenBtnFinder);
        final frontBackRect = tester.getRect(
          find.byKey(const Key('home_front_back_toggle')),
        );
        expect(fullscreenRect.center.dx, greaterThan(frontBackRect.center.dx));
        expect(fullscreenRect.bottom, lessThanOrEqualTo(stageRect.bottom));
        expect(fullscreenRect.right, lessThanOrEqualTo(stageRect.right));

        expect(find.byType(StatStrip), findsOneWidget);
        expect(find.text('Sets this week'), findsOneWidget);
        expect(find.text('Muscles hit'), findsOneWidget);
        expect(find.text('Start workout'), findsOneWidget);
        expect(find.text('Tap any muscle to inspect'), findsOneWidget);

        // Ensure core elements are all inside the initial 844px viewport.
        for (final finder in [
          find.text('Strive'),
          heatmapFinder,
          find.byType(StatStrip),
          find.text('Start workout'),
        ]) {
          final rect = tester.getRect(finder);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(844));
        }

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'toggles Front/Back and Trained/Recovery cleanly without overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        // Initial state: Front + Trained + 7d time window visible.
        expect(find.text('Front'), findsOneWidget);
        expect(find.text('Trained'), findsOneWidget);
        expect(find.text('Recovery'), findsWidgets);
        expect(find.text('7d'), findsOneWidget);

        // Flip Front -> Back -> Front.
        await tester.tap(find.text('Front'));
        await tester.pumpAndSettle();
        expect(find.text('Back'), findsOneWidget);

        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();
        expect(find.text('Front'), findsOneWidget);

        // Switch Trained -> Recovery (time window pill hides in Recovery mode).
        await tester.tap(find.text('Recovery').first);
        await tester.pumpAndSettle();
        final heatmapRecovery = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(heatmapRecovery.displayMode, HeatmapDisplayMode.recovery);
        expect(find.text('7d'), findsNothing);

        // Switch back Recovery -> Trained.
        await tester.tap(find.text('Trained'));
        await tester.pumpAndSettle();
        final heatmapTrained = tester.widget<BodyHeatmap3DWidget>(
          find.byType(BodyHeatmap3DWidget),
        );
        expect(heatmapTrained.displayMode, HeatmapDisplayMode.volume);
        expect(find.text('7d'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'tapping an untrained muscle in Needs attention opens MuscleInspectorSheet',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        final exercisesRow = find.text('Exercises').first;
        await tester.scrollUntilVisible(
          exercisesRow,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(exercisesRow);
        await tester.pumpAndSettle();

        await tester.tap(exercisesRow);
        await tester.pumpAndSettle();

        expect(find.byType(MuscleInspectorSheet), findsOneWidget);
        expect(find.text('Not trained'), findsOneWidget);
        expect(find.text('Form tip'), findsOneWidget);
        expect(find.text('Log'), findsWidgets);

        // Dismiss sheet and verify selection clears & hint returns.
        Navigator.of(tester.element(find.byType(MuscleInspectorSheet))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(MuscleInspectorSheet), findsNothing);
        expect(find.text('Tap any muscle to inspect'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );
  });
}
