import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/app_brand.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/muscle_volume_engine.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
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
      'navigates cleanly across all 5 shell tabs with zero errors or overflows',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Tab 0: Today
        expect(find.text(AppBrand.name), findsWidgets);
        expect(find.text('Start workout'), findsOneWidget);

        // Tab 1: Body Map
        await tester.tap(find.text('Body Map'));
        await tester.pumpAndSettle();
        expect(find.text('Recovery'), findsOneWidget);
        expect(find.text('30 Days'), findsOneWidget);

        // Tab 2: Train
        await tester.tap(find.text('Train'));
        await tester.pumpAndSettle();
        expect(find.text('Start empty workout'), findsOneWidget);
        expect(find.text('Balanced Full Body'), findsOneWidget);

        // Tab 3: Audit
        await tester.tap(find.text('Audit'));
        await tester.pumpAndSettle();
        expect(find.text('Coverage audit'), findsOneWidget);
        expect(find.text('11-muscle checklist'), findsOneWidget);

        // Tab 4: Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Weekly volume distribution'), findsOneWidget);
        expect(find.text('XP ledger'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'Settings persists weight unit and volume counting mode changes',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Initial defaults check.
        final initialPrefs = await tester.runAsync(
          () => bundle.preferencesRepository.getPreferences(),
        );
        expect(initialPrefs!.weightUnit, WeightUnit.kg);
        expect(initialPrefs.volumeCountingMode, VolumeCountingMode.fractional);

        // Open Settings from the Today screen header button.
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Measurement units'), findsOneWidget);

        // Switch weight unit: kg -> lb
        await tester.tap(find.text('lb'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        // Scroll to volume counting mode and switch: fractional -> directOnly
        final directOnlyFinder = find.text('Direct only (1.0)');
        await tester.scrollUntilVisible(
          directOnlyFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(directOnlyFinder);
        await tester.pumpAndSettle();
        await tester.tap(directOnlyFinder);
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

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'logs and finishes a Barbell Row set, awarding XP and updating MuscleVolumeEngine',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // Verify starting XP is 0.
        final initialXp = await tester.runAsync(
          () => bundle.gamificationRepository.watchTotalXp().first,
        );
        expect(initialXp, 0);

        // Navigate to Train tab and start an empty workout.
        await tester.tap(find.text('Train'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Start empty workout'));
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
      'Phase 3 E2E: Today Health OS -> Health Hub -> log meal -> synced back',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // TodayScreen shows the Health OS summary strip with initial 0g protein.
        final healthCard = find.byKey(const Key('today_health_os_card'));
        expect(healthCard, findsOneWidget);
        expect(
          find.descendant(of: healthCard, matching: find.text('0g')),
          findsOneWidget,
        );

        // Navigate from Today -> Health OS hub.
        await tester.tap(find.text('Open Health OS'));
        await tester.pumpAndSettle();
        expect(find.text('Health OS'), findsOneWidget);
        expect(find.text('Daily readiness'), findsOneWidget);
        expect(find.text('Nutrition & macros'), findsOneWidget);
        expect(find.text('Body composition'), findsOneWidget);
        expect(find.text('Cardio & activity'), findsOneWidget);

        // Open Nutrition & macros module.
        await tester.tap(find.byKey(const Key('health_hub_nutrition_card')));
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

        // Navigate back to HealthHubScreen and verify updated calories & protein.
        await tester.pageBack();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        expect(find.text('620'), findsOneWidget);
        expect(find.text('52g / 170g'), findsOneWidget);

        // Navigate back to TodayScreen and verify Health OS strip updated.
        await tester.pageBack();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('today_health_os_card')),
            matching: find.text('52g'),
          ),
          findsOneWidget,
        );

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'Phase 4 E2E: Mobility -> Profile WeeklyQuests live update -> Share -> Settings CloudSyncSheet',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpAppReady(tester);

        // 1. Train -> Warm-up & mobility -> mark a drill done -> back.
        await tester.tap(find.text('Train'));
        await tester.pumpAndSettle();

        final mobilityCard = find.byKey(const Key('warmup_mobility_card'));
        await tester.ensureVisible(mobilityCard);
        await tester.tap(mobilityCard);
        await tester.pumpAndSettle();

        expect(find.byType(MobilityScreen), findsOneWidget);
        expect(find.text('Warm-up & mobility'), findsOneWidget);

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

        // 2. Profile -> scroll to WeeklyQuestsCard -> verify '1 / 4 drills' live.
        await tester.tap(find.text('Profile'));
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

        // Scroll back to top of Profile header and open Share & export.
        final shareButton = find.byTooltip('Share & export');
        await tester.scrollUntilVisible(
          shareButton,
          -300,
          scrollable: profileScrollable,
        );
        await tester.ensureVisible(shareButton);
        await tester.pumpAndSettle();
        await tester.tap(shareButton);
        await tester.pumpAndSettle();

        expect(find.byType(ShareAndExportScreen), findsOneWidget);
        expect(find.byType(PhysiqueShareCard), findsOneWidget);
        expect(find.textContaining('strive://share/v1/'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        // 3. Today -> Settings -> Cloud sync & data export -> CloudSyncSheet.
        await tester.tap(find.text('Today'));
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

        expect(find.text('Cloud sync & data export'), findsOneWidget);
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
