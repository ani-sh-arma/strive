import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/muscle_volume_engine.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_map/body_heatmap_3d_widget.dart';
import 'package:myoforge/features/mobility/mobility_screen.dart';
import 'package:myoforge/features/quests/widgets/weekly_quests_card.dart';
import 'package:myoforge/features/sharing/physique_share_card.dart';
import 'package:myoforge/features/sharing/share_and_export_screen.dart';
import 'package:myoforge/features/sync/cloud_sync_sheet.dart';
import 'package:myoforge/main.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('STRIVE end-to-end integration tests', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    Widget buildApp() {
      return ProviderScope(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
          nutritionRepositoryProvider
              .overrideWithValue(bundle.nutritionRepository),
          bodyMetricsRepositoryProvider
              .overrideWithValue(bundle.bodyMetricsRepository),
          cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
          healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
          mobilityRepositoryProvider
              .overrideWithValue(bundle.mobilityRepository),
          cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
        ],
        child: const StriveApp(),
      );
    }

    Future<void> configurePhoneViewport(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> pumpAppReady(WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      // Allow initial Drift/SQLite streams to emit inside the widget tree.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> unmountApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      // Flush Drift StreamQueryStore.markAsClosed zero-duration cleanup timer.
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets(
      'navigates cleanly across all 4 bottom nav tabs with zero errors or overflows',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Verify exactly 4 NavigationDestinations.
        final destinations = find.byType(NavigationDestination);
        expect(destinations, findsNWidgets(4));
        expect(
          find.descendant(of: destinations, matching: find.text('Home')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: destinations, matching: find.text('Workouts')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: destinations, matching: find.text('Progress')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: destinations, matching: find.text('Profile')),
          findsOneWidget,
        );

        // Tab 0: Home
        expect(find.text('Strive'), findsOneWidget);
        expect(find.byType(BodyHeatmap3DWidget), findsOneWidget);
        expect(find.text('Sets this week'), findsOneWidget);
        expect(find.text('Muscles hit'), findsOneWidget);
        expect(find.text('Start workout'), findsOneWidget);

        // Tab 1: Workouts
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Workouts')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Workouts'), findsWidgets);
        expect(find.text('Your routines'), findsOneWidget);
        expect(find.text('Tools'), findsOneWidget);

        // Tab 2: Progress (Strength -> Muscles -> Body)
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Progress')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Strength'), findsOneWidget);

        await tester.tap(find.text('Muscles'));
        await tester.pumpAndSettle();
        expect(find.text('Balance'), findsOneWidget);
        expect(find.text('All muscle groups'), findsOneWidget);

        await tester.tap(find.text('Body'));
        await tester.pumpAndSettle();
        expect(find.text('Food & water'), findsOneWidget);
        expect(find.text('Body weight'), findsOneWidget);
        expect(find.text('Cardio & sleep'), findsOneWidget);

        // Tab 3: Profile
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Profile'), findsWidgets);
        expect(find.text('Weekly goals'), findsOneWidget);

        final profileScrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Workout history'),
          250,
          scrollable: profileScrollable,
        );
        expect(find.text('Workout history'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Share summary & export'),
          250,
          scrollable: profileScrollable,
        );
        expect(find.text('Share summary & export'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'Settings persists weight unit and set counting mode and shows CC BY 4.0 credit',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Initial defaults check.
        final initialPrefs = await tester.runAsync(
          () => bundle.preferencesRepository.getPreferences(),
        );
        expect(initialPrefs!.weightUnit, WeightUnit.kg);
        expect(initialPrefs.volumeCountingMode, VolumeCountingMode.fractional);

        // Open Settings from the Home screen header button.
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Measurement units'), findsOneWidget);

        // Switch weight unit: kg -> lb
        await tester.tap(find.text('lb'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        // Scroll to set counting mode and switch: fractional -> directOnly
        final mainMusclesFinder = find.text('Main muscles only');
        await tester.scrollUntilVisible(
          mainMusclesFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(mainMusclesFinder);
        await tester.pumpAndSettle();
        await tester.tap(mainMusclesFinder);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        // Verify persisted preferences.
        final updatedPrefs = await tester.runAsync(
          () => bundle.preferencesRepository.getPreferences(),
        );
        expect(updatedPrefs!.weightUnit, WeightUnit.lb);
        expect(updatedPrefs.volumeCountingMode, VolumeCountingMode.directOnly);

        // Scroll to About & credits and verify CC BY 4.0 attribution.
        final creditFinder = find.textContaining('BodyParts3D');
        await tester.scrollUntilVisible(
          creditFinder,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(creditFinder);
        await tester.pumpAndSettle();
        expect(find.textContaining('BodyParts3D'), findsOneWidget);
        expect(find.textContaining('human-muscle-rig'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'logs and finishes a Barbell Row set from Home, awarding XP and updating MuscleVolumeEngine',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Verify starting XP is 0.
        final initialXp = await tester.runAsync(
          () => bundle.gamificationRepository.watchTotalXp().first,
        );
        expect(initialXp, 0);

        // Start a workout directly from Home.
        await tester.tap(find.text('Start workout'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 400));

        // Open exercise picker and select Barbell Bent-Over Row.
        await tester.tap(find.text('Add exercise'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.enterText(
          find.byType(TextField).first,
          'Barbell Bent-Over Row',
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(
          find.descendant(
            of: find.byType(InkWell),
            matching: find.text('Barbell Bent-Over Row'),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Pump long enough for the bottom sheet pop animation to complete
        // without hanging on the active workout's periodic elapsed timer.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Verify the exercise card rendered.
        expect(find.text('Barbell Bent-Over Row'), findsOneWidget);

        // Enter weight (80 kg) and reps (10) on the first set row.
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), '80');
        await tester.enterText(fields.at(1), '10');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Complete the first working set.
        await tester.tap(find.byIcon(Icons.check_rounded).first);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // Finish the workout via FAB.
        await tester.tap(find.text('Finish'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        // Confirm finish summary dialog and close it.
        expect(find.text('Workout complete'), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        // Verify gamification XP was awarded (> 0).
        final totalXp = await tester.runAsync(
          () => bundle.gamificationRepository.watchTotalXp().first,
        );
        expect(totalXp, greaterThan(0));

        // Verify MuscleVolumeEngine reflects trained Mid Back sets > 0.
        final sessions = await tester.runAsync(
          () => bundle.workoutRepository.watchSessions().first,
        );
        final exercises = await tester.runAsync(
          () => bundle.anatomyRepository.watchExercises().first,
        );
        final subMuscles = await tester.runAsync(
          () => bundle.anatomyRepository.getSubMuscles(),
        );

        const volumeEngine = MuscleVolumeEngine();
        final stats = volumeEngine.computeSubMuscleStats(
          sessions: sessions!,
          exercises: exercises!,
          subMuscles: subMuscles!,
          window: HeatmapTimeWindow.thisWeek,
          countingMode: VolumeCountingMode.fractional,
          defaultWeeklySetTarget: 10,
        );

        expect(
          stats[AnatomyIds.midBack]!.effectiveWeeklySets,
          greaterThan(0),
        );
        expect(stats[AnatomyIds.midBack]!.directSets, equals(1.0));
        expect(stats[AnatomyIds.lats]!.synergistSets, equals(0.5));

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'Progress (Body) -> Food & water -> log meal -> synced back to Progress (Body)',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Navigate to Progress -> Body.
        final destinations = find.byType(NavigationDestination);
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Progress')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Body'));
        await tester.pumpAndSettle();

        final nutritionRow = find.byKey(const Key('progress_body_nutrition_row'));
        expect(nutritionRow, findsOneWidget);
        expect(find.text('Food & water'), findsOneWidget);
        expect(find.text('Log meals, protein, and water'), findsOneWidget);

        // Open Food & water module.
        await tester.tap(nutritionRow);
        await tester.pumpAndSettle();
        expect(find.text('Meal log'), findsOneWidget);

        // Log a quick preset meal ('Chicken & rice bowl': 620 kcal, 52g protein).
        await tester.tap(find.text('Log meal'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chicken & rice bowl'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        // Confirm NutritionScreen reflects the logged meal.
        expect(find.text('Chicken & rice bowl'), findsOneWidget);

        // Navigate back to Progress (Body) and verify updated calories & protein.
        await tester.pageBack();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('620 kcal eaten, 52g protein'),
          findsOneWidget,
        );

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'Phase 4 E2E: Workouts -> Warm-up & stretches -> Profile Weekly goals -> Share -> Settings CloudSyncSheet',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        final destinations = find.byType(NavigationDestination);

        // 1. Workouts -> Warm-up & stretches -> mark a drill done -> back.
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Workouts')),
        );
        await tester.pumpAndSettle();

        final mobilityCard = find.byKey(const Key('warmup_mobility_card'));
        await tester.ensureVisible(mobilityCard);
        await tester.tap(mobilityCard);
        await tester.pumpAndSettle();

        expect(find.byType(MobilityScreen), findsOneWidget);
        expect(find.text('Warm-up & stretches'), findsOneWidget);

        final markDoneFinder = find.text('Mark done').first;
        await tester.scrollUntilVisible(
          markDoneFinder,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(markDoneFinder);
        await tester.pumpAndSettle();
        await tester.tap(markDoneFinder);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Done today'), findsOneWidget);

        await tester.pageBack();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        // 2. Profile -> Weekly goals live update ('1 / 4 drills').
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();

        final profileScrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;
        final questsFinder = find.byType(WeeklyQuestsCard);
        await tester.scrollUntilVisible(
          questsFinder,
          300,
          scrollable: profileScrollable,
        );
        await tester.ensureVisible(questsFinder);
        await tester.pumpAndSettle();

        expect(questsFinder, findsOneWidget);
        expect(
          find.descendant(
            of: questsFinder,
            matching: find.text('1 / 4 drills'),
          ),
          findsOneWidget,
        );

        // Open Share summary & export from Profile.
        final shareRow = find.text('Share summary & export');
        await tester.scrollUntilVisible(
          shareRow,
          300,
          scrollable: profileScrollable,
        );
        await tester.ensureVisible(shareRow);
        await tester.pumpAndSettle();
        await tester.tap(shareRow);
        await tester.pumpAndSettle();

        expect(find.byType(ShareAndExportScreen), findsOneWidget);
        expect(find.byType(PhysiqueShareCard), findsOneWidget);
        expect(find.textContaining('strive://share/v1/'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        // 3. Home -> Settings -> Cloud sync & export -> CloudSyncSheet.
        await tester.tap(
          find.descendant(of: destinations, matching: find.text('Home')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();

        final configureSyncBtn =
            find.byKey(const Key('settings_configure_cloud_sync_button'));
        await tester.scrollUntilVisible(
          configureSyncBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(configureSyncBtn);
        await tester.pumpAndSettle();

        expect(find.text('Cloud sync & export'), findsOneWidget);
        await tester.tap(configureSyncBtn);
        await tester.pumpAndSettle();

        expect(find.byType(CloudSyncSheet), findsOneWidget);
        expect(find.text('Enable Supabase sync'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );
  });
}
