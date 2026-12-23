import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/nutrition_engine.dart';
import 'package:myoforge/core/domain/engines/readiness_and_cardio_engine.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/health_sync_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_metrics/body_metrics_screen.dart';
import 'package:myoforge/features/cardio/cardio_screen.dart';
import 'package:myoforge/features/health/health_hub_screen.dart';
import 'package:myoforge/features/nutrition/nutrition_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('HealthHubScreen widget tests', () {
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

    Widget buildTestApp() {
      final router = GoRouter(
        initialLocation: '/health',
        routes: [
          GoRoute(
            path: '/health',
            builder: (context, state) => const HealthHubScreen(),
          ),
          GoRoute(
            path: '/health/nutrition',
            builder: (context, state) => const NutritionScreen(),
          ),
          GoRoute(
            path: '/health/body-metrics',
            builder: (context, state) => const BodyMetricsScreen(),
          ),
          GoRoute(
            path: '/health/cardio',
            builder: (context, state) => const CardioScreen(),
          ),
        ],
      );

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
        child: MaterialApp.router(
          theme: AppTheme.dark,
          routerConfig: router,
        ),
      );
    }

    Future<void> pumpReady(WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> unmountApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    }

    Future<void> seedPopulatedHealthData() async {
      final now = DateTime.now();
      final todayUtc = NutritionEngine.localDayAsUtcMidnight(now);
      final yesterdayUtc =
          DateTime.utc(todayUtc.year, todayUtc.month, todayUtc.day - 1);

      // Nutrition + hydration + yesterday protein goal hit for streak badge.
      await bundle.nutritionRepository.upsertEntry(
        NutritionEntry(
          id: 'n_yesterday',
          loggedAt: yesterdayUtc.add(const Duration(hours: 13)),
          mealType: MealType.lunch,
          name: 'Steak bowl',
          caloriesKcal: 1850,
          proteinG: 175,
          carbsG: 160,
          fatG: 55,
        ),
      );
      await bundle.nutritionRepository.upsertEntry(
        NutritionEntry(
          id: 'n_today',
          loggedAt: todayUtc.add(const Duration(hours: 12)),
          mealType: MealType.lunch,
          name: 'Chicken & rice bowl',
          caloriesKcal: 620,
          proteinG: 52,
          carbsG: 68,
          fatG: 14,
        ),
      );
      await bundle.nutritionRepository.addWaterMl(todayUtc, 1500);

      // Body weight logs (7 days apart) for trend weight, weekly rate, BF%.
      await bundle.bodyMetricsRepository.upsertWeightLog(
        BodyWeightLog(
          id: 'bw_1',
          loggedAt: now.toUtc().subtract(const Duration(days: 7)),
          weightKg: 82.0,
          bodyFatPercent: 15.0,
        ),
      );
      await bundle.bodyMetricsRepository.upsertWeightLog(
        BodyWeightLog(
          id: 'bw_2',
          loggedAt: now.toUtc().subtract(const Duration(hours: 2)),
          weightKg: 80.8,
          bodyFatPercent: 14.4,
        ),
      );

      // Cardio sessions (Zone 2 + HIIT) and today's steps.
      await bundle.cardioRepository.upsertCardioSession(
        CardioSession(
          id: 'c_z2',
          startedAt: now.toUtc().subtract(const Duration(days: 2)),
          durationSeconds: 40 * 60,
          modality: CardioModality.run,
          zone: CardioZone.zone2Aerobic,
          distanceKm: 6.0,
          caloriesKcal: 420,
        ),
      );
      await bundle.cardioRepository.upsertCardioSession(
        CardioSession(
          id: 'c_hiit',
          startedAt: now.toUtc().subtract(const Duration(days: 1)),
          durationSeconds: 15 * 60,
          modality: CardioModality.hiit,
          zone: CardioZone.zone5Hiit,
          distanceKm: 2.5,
          caloriesKcal: 210,
        ),
      );
      final dayKey = ReadinessAndCardioEngine.utcDayKey(now);
      await bundle.cardioRepository.upsertDailyActivity(
        DailyActivitySummary(
          dayKey: dayKey,
          date: ReadinessAndCardioEngine.utcMidnight(now),
          steps: 8500,
          activeCaloriesKcal: 360,
          stepGoal: 10000,
          source: 'manual',
        ),
      );

      // Health readiness snapshot with sleep & HRV.
      await bundle.healthSyncService.saveManualSnapshot(
        HealthReadinessSnapshot(
          id: 'snap_today',
          date: ReadinessAndCardioEngine.utcMidnight(now),
          sleep: const SleepSummary(totalHours: 8.0),
          hrv: HrvReading(rmssdMs: 70, recordedAt: now.toUtc()),
          restingHeartRateBpm: 54,
          steps: 8500,
          source: HealthPlatform.manualOnly,
          syncedAt: now.toUtc(),
        ),
      );
    }

    testWidgets(
      'renders empty state cleanly at 390x844 with zero overflow',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpReady(tester);

        expect(find.text('Health OS'), findsOneWidget);
        expect(find.text('Daily readiness'), findsOneWidget);
        expect(find.text('/ 100'), findsOneWidget);
        expect(find.text('Nutrition & macros'), findsOneWidget);
        expect(find.text('0'), findsOneWidget);
        expect(find.text('/ 2,400 kcal'), findsOneWidget);
        expect(find.text('0g / 170g'), findsOneWidget);
        expect(find.text('0.0 / 3.0 L'), findsOneWidget);
        expect(find.text('Body composition'), findsOneWidget);
        expect(find.text('No weigh-ins yet'), findsOneWidget);
        expect(find.text('Cardio & activity'), findsOneWidget);
        expect(find.text('0 / 10,000'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'renders populated readiness, macros, trend weight, and cardio metrics',
      (tester) async {
        await configurePhoneViewport(tester);
        await tester.runAsync(seedPopulatedHealthData);
        await pumpReady(tester);

        expect(find.text('Health OS'), findsOneWidget);
        // Readiness components visible.
        expect(find.text('Sleep'), findsOneWidget);
        expect(find.text('HRV'), findsOneWidget);
        expect(find.text('Muscles'), findsOneWidget);

        // Nutrition card reflects today's entry, hydration, and streak badge.
        expect(find.text('620'), findsOneWidget);
        expect(find.text('/ 2,400 kcal'), findsOneWidget);
        expect(find.text('52g / 170g'), findsOneWidget);
        expect(find.text('1.5 / 3.0 L'), findsOneWidget);
        expect(find.text('1d streak'), findsOneWidget);

        // Body composition card reflects smoothed EMA weight, rate, BF%, lean mass.
        expect(find.text('81.7 kg'), findsOneWidget);
        expect(find.text('-0.3 kg/wk'), findsOneWidget);
        expect(find.text('14.4%'), findsOneWidget);
        expect(find.text('69.9 kg'), findsOneWidget);

        // Cardio card reflects rolling 7-day totals and today's steps.
        expect(find.text('40 min'), findsOneWidget);
        expect(find.text('15 min'), findsOneWidget);
        expect(find.text('8.5 km'), findsOneWidget);
        expect(find.text('8,500 / 10,000'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'formats health metrics using UserPreferences display units (lb, mi, kJ)',
      (tester) async {
        await configurePhoneViewport(tester);
        await tester.runAsync(() async {
          await seedPopulatedHealthData();
          await bundle.preferencesRepository.updatePreferences(
            UserPreferences.defaults.copyWith(
              weightUnit: WeightUnit.lb,
              distanceUnit: DistanceUnit.mi,
              energyUnit: EnergyUnit.kj,
            ),
          );
        });
        await pumpReady(tester);

        expect(find.textContaining('kJ'), findsOneWidget);
        expect(find.textContaining('lb/wk'), findsOneWidget);
        expect(find.text('5.3 mi'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'tapping each module card opens its dedicated Health route',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpReady(tester);

        // Nutrition card -> /health/nutrition
        await tester.tap(find.byKey(const Key('health_hub_nutrition_card')));
        await tester.pumpAndSettle();
        expect(find.text('Meal log'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Body composition card -> /health/body-metrics
        final bodyCard = find.byKey(const Key('health_hub_body_card'));
        await tester.ensureVisible(bodyCard);
        await tester.tap(bodyCard);
        await tester.pumpAndSettle();
        expect(find.text('Weight trend'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Cardio card -> /health/cardio
        final cardioCard = find.byKey(const Key('health_hub_cardio_card'));
        await tester.scrollUntilVisible(
          cardioCard,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(cardioCard);
        await tester.pumpAndSettle();
        expect(find.text('Cardio & readiness'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Readiness hero card -> /health/cardio
        await tester.scrollUntilVisible(
          find.byKey(const Key('health_hub_readiness_card')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('health_hub_readiness_card')));
        await tester.pumpAndSettle();
        expect(find.text('Cardio & readiness'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );

    testWidgets(
      'app bar check-in icon opens ReadinessCheckinSheet without overflow',
      (tester) async {
        await configurePhoneViewport(tester);
        await pumpReady(tester);

        await tester.tap(find.byTooltip('Readiness check-in'));
        await tester.pumpAndSettle();
        expect(find.text('Readiness check-in'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmountApp(tester);
      },
    );
  });
}
