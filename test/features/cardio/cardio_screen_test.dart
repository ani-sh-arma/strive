import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/readiness_and_cardio_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/cardio/cardio_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('CardioScreen 390x844 widget tests', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    Future<void> configurePhoneViewport(WidgetTester tester) async {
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
          home: const CardioScreen(),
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

    testWidgets('renders empty state cleanly with zero overflow at 390x844',
        (tester) async {
      await configurePhoneViewport(tester);
      await pumpReady(tester);

      expect(find.text('Cardio & readiness'), findsOneWidget);
      expect(find.text('Daily readiness'), findsOneWidget);
      expect(find.text('Offline manual'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Log cardio'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Log cardio'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('No cardio sessions yet'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No cardio sessions yet'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });

    testWidgets(
        'logging a Zone 2 Run in miles persists canonical km and awards cardioSession XP',
        (tester) async {
      await configurePhoneViewport(tester);
      await bundle.preferencesRepository.updatePreferences(
        UserPreferences.defaults.copyWith(distanceUnit: DistanceUnit.mi),
      );
      await pumpReady(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('log_cardio_cta')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('log_cardio_cta')));
      await tester.pumpAndSettle();

      expect(find.text('Distance (mi)'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('cardio_duration_field')),
        '30',
      );
      await tester.enterText(
        find.byKey(const Key('cardio_distance_field')),
        '3.1',
      );
      await tester.enterText(
        find.byKey(const Key('cardio_hr_field')),
        '142',
      );
      await tester.pumpAndSettle();

      // Verify live pace preview updates in min/mi
      final paceText = tester
          .widget<Text>(find.byKey(const Key('cardio_pace_preview')))
          .data;
      expect(paceText, contains('/mi'));

      final saveBtn = find.byKey(const Key('save_cardio_button'));
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();

      final sessions = await bundle.cardioRepository.getCardioSessionsInRange(
        DateTime.now().toUtc().subtract(const Duration(days: 1)),
        DateTime.now().toUtc().add(const Duration(days: 1)),
      );
      expect(sessions, hasLength(1));
      expect(sessions.first.modality, CardioModality.run);
      expect(sessions.first.zone, CardioZone.zone2Aerobic);
      expect(sessions.first.durationSeconds, 1800);
      // 3.1 mi converted to canonical km (~4.989 km)
      expect(sessions.first.distanceKm, closeTo(4.989, 0.01));
      expect(sessions.first.avgHeartRateBpm, 142);

      final xpEvents = await bundle.gamificationRepository.getXpEvents();
      final cardioXp = xpEvents
          .where((e) => e.type == XpEventType.cardioSession)
          .toList();
      expect(cardioXp, hasLength(1));
      expect(cardioXp.first.amount, greaterThanOrEqualTo(15));
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });

    testWidgets(
        'readiness check-in updates score, steps bar, and awards deduplicated stepGoal XP',
        (tester) async {
      await configurePhoneViewport(tester);
      await pumpReady(tester);

      await tester.tap(find.byKey(const Key('readiness_checkin_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('checkin_sleep_field')),
        '8',
      );
      await tester.enterText(
        find.byKey(const Key('checkin_hrv_field')),
        '75',
      );
      await tester.enterText(
        find.byKey(const Key('checkin_steps_field')),
        '10500',
      );
      await tester.pumpAndSettle();

      final saveBtn = find.byKey(const Key('save_checkin_button'));
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      // Readiness should reflect Peak (muscle default 85 + sleep 100 + hrv 100 => 93)
      final scoreText = tester
          .widget<Text>(find.byKey(const Key('readiness_score_value')))
          .data;
      expect(int.parse(scoreText!), greaterThanOrEqualTo(85));
      expect(find.text('Peak'), findsOneWidget);
      expect(find.text('10,500 / 10,000'), findsOneWidget);
      expect(find.text('Goal met'), findsOneWidget);

      // Step goal XP awarded exactly once
      var xpEvents = await bundle.gamificationRepository.getXpEvents();
      var stepGoalEvents =
          xpEvents.where((e) => e.type == XpEventType.stepGoal).toList();
      expect(stepGoalEvents, hasLength(1));
      expect(
        stepGoalEvents.first.amount,
        ReadinessAndCardioEngine.dailyStepGoalXp,
      );

      // Quick-adding +1,000 steps updates count without duplicating stepGoal XP
      final quickAddBtn = find.byKey(const Key('quick_add_steps_button'));
      await tester.scrollUntilVisible(
        quickAddBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(quickAddBtn);
      await tester.pumpAndSettle();
      await tester.tap(quickAddBtn);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      expect(find.text('11,500 / 10,000'), findsOneWidget);
      xpEvents = await bundle.gamificationRepository.getXpEvents();
      stepGoalEvents =
          xpEvents.where((e) => e.type == XpEventType.stepGoal).toList();
      expect(stepGoalEvents, hasLength(1));
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });
  });
}
