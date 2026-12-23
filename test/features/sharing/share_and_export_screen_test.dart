import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/export_and_share_engine.dart';
import 'package:myoforge/core/domain/entities/share_export_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';
import 'package:myoforge/features/sharing/physique_share_card.dart';
import 'package:myoforge/features/sharing/share_and_export_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('ShareAndExportScreen 390x844 widget tests', () {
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

    Widget buildScreen() {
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
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ShareAndExportScreen(),
        ),
      );
    }

    Future<void> pumpReady(WidgetTester tester) async {
      await tester.pumpWidget(buildScreen());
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
        'renders PhysiqueShareCard, share code, and CSV export section with zero overflow',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      expect(find.text('Share & export'), findsOneWidget);
      expect(find.byType(PhysiqueShareCard), findsOneWidget);
      expect(find.text('Copy coach report'), findsOneWidget);
      expect(find.text('Capture card PNG'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Coach read-only share link'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Coach read-only share link'), findsOneWidget);
      expect(find.textContaining('strive://share/v1/'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Full JSON backup (v4)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Workouts CSV'), findsOneWidget);
      expect(find.text('Nutrition CSV'), findsOneWidget);
      expect(find.text('Body weight CSV'), findsOneWidget);
      expect(find.text('Cardio CSV'), findsOneWidget);
      expect(find.text('Full JSON backup (v4)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });

    testWidgets('previews decoded strive://share/v1 coach code and rejects invalid code',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      final customSummary = CoachShareSummary(
        appName: 'STRIVE',
        generatedAt: DateTime.utc(2026, 3, 15, 10),
        rankTierName: 'Platinum',
        level: 19,
        totalXp: 11200,
        streakWeeks: 5,
        weeklyCoverageScore: 92,
        liveBalanceScore: 88,
        weeklyWorkingSets: 64,
        weeklyVolumeKg: 14500,
        zeroSetSubMuscles: const ['Soleus'],
        imbalanceHeadlines: const ['Quad dominates Hamstring'],
        topMasteryGroups: const {'Back': 12, 'Chest': 10},
        dailyReadinessScore: 87,
        proteinStreakDays: 9,
        latestWeightKg: 79.2,
      );
      final encoded = const ExportAndShareEngine().encodeShareCode(customSummary);

      await tester.scrollUntilVisible(
        find.byKey(const Key('preview_coach_code_cta')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('preview_coach_code_cta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('preview_coach_code_cta')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('decoded_coach_summary_card')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('coach_code_input')),
        'invalid-code',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid share code'), findsOneWidget);
      expect(find.byKey(const Key('decoded_coach_summary_card')), findsNothing);

      await tester.enterText(
        find.byKey(const Key('coach_code_input')),
        encoded,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('decoded_coach_summary_card')), findsOneWidget);
      expect(find.text('STRIVE · Platinum Lvl 19'), findsOneWidget);
      expect(find.text('11200 XP'), findsOneWidget);
      expect(find.textContaining('Soleus'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets('previews Workouts CSV output cleanly with seeded workout data',
        (tester) async {
      configurePhoneViewport(tester);

      final exercises = await bundle.anatomyRepository.searchExercises('');
      final firstExercise = exercises.first;
      final session = await bundle.workoutRepository.startSession(
        name: 'Upper Power',
        startedAt: DateTime.utc(2026, 3, 14, 9),
      );
      await bundle.workoutRepository.upsertSet(
        LoggedSet(
          id: 'test_set_1',
          sessionId: session.id,
          exerciseId: firstExercise.id,
          orderIndex: 0,
          setType: SetType.working,
          weightKg: 80.0,
          reps: 8,
          rpe: 8.5,
          isCompleted: true,
        ),
      );

      await pumpReady(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('export_workouts_csv_row')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('export_workouts_csv_row')));
      await tester.pumpAndSettle();

      final previewBtn = find.descendant(
        of: find.byKey(const Key('export_workouts_csv_row')),
        matching: find.text('Preview'),
      );
      await tester.tap(previewBtn);
      await tester.pumpAndSettle();

      expect(find.text('1 data row'), findsOneWidget);
      expect(find.textContaining('session_id,session_name,started_at'), findsOneWidget);
      expect(find.textContaining('Upper Power'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets('Capture card PNG button handles headless mode safely',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      await tester.tap(find.byKey(const Key('capture_card_png_cta')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Share card PNG ready'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });
  });
}
