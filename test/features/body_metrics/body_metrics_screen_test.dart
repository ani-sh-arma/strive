import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/unit_converter.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/body_metrics/body_metrics_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  void configurePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrapScreen({
    required DataLayerBundle bundle,
    UserPreferences preferences = UserPreferences.defaults,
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
        nutritionRepositoryProvider
            .overrideWithValue(bundle.nutritionRepository),
        bodyMetricsRepositoryProvider
            .overrideWithValue(bundle.bodyMetricsRepository),
        cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
        healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
        userPreferencesProvider.overrideWith((ref) => Stream.value(preferences)),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: const BodyMetricsScreen(),
      ),
    );
  }

  Future<void> flushDrift(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmountApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> scrollToCenter(WidgetTester tester, Finder finder) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(finder, 150, scrollable: scrollable);
    // Nudge further upward so the target sits well clear of the bottom CTA bar.
    await tester.drag(scrollable, const Offset(0, -180));
    await tester.pumpAndSettle();
  }

  group('BodyMetricsScreen at 390x844', () {
    testWidgets('renders empty state cleanly with zero overflow', (tester) async {
      configurePhoneViewport(tester);
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      await tester.pumpWidget(wrapScreen(bundle: bundle));
      await flushDrift(tester);

      expect(find.text('Body composition'), findsOneWidget);
      expect(find.text('7-day EMA trend weight'), findsOneWidget);
      expect(find.text('No weigh-ins in the last 30d'), findsOneWidget);
      expect(find.text('Log weigh-in'), findsOneWidget);

      await scrollToCenter(tester, find.text('No measurements logged yet'));
      expect(find.text('No measurements logged yet'), findsOneWidget);

      await scrollToCenter(tester, find.text('Vault is empty'));
      expect(find.text('Vault is empty'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmountApp(tester);
    });

    testWidgets('logging weigh-in in lb persists canonical kg and renders chart',
        (tester) async {
      configurePhoneViewport(tester);
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      await tester.pumpWidget(
        wrapScreen(
          bundle: bundle,
          preferences: UserPreferences.defaults.copyWith(
            weightUnit: WeightUnit.lb,
          ),
        ),
      );
      await flushDrift(tester);

      await tester.tap(find.byKey(const Key('log_weigh_in_cta')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('weight_input')), '180');
      await tester.enterText(find.byKey(const Key('body_fat_input')), '15.0');
      await tester.tap(find.byKey(const Key('save_weight_button')));
      await flushDrift(tester);

      final savedLogs = await tester.runAsync(
        () => bundle.bodyMetricsRepository.watchWeightLogs().first,
      );
      expect(savedLogs, isNotNull);
      expect(savedLogs!.length, 1);
      expect(
        savedLogs.single.weightKg,
        closeTo(UnitConverter.lbToKg(180), 0.001),
      );
      expect(savedLogs.single.bodyFatPercent, 15.0);

      expect(find.byType(LineChart), findsOneWidget);
      expect(find.text('180 lb'), findsWidgets);
      expect(find.text('15.0%'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmountApp(tester);
    });

    testWidgets(
        'logging measurements in inches converts to canonical cm and displays deltas',
        (tester) async {
      configurePhoneViewport(tester);
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      // Seed a baseline measurement at 32 in waist (81.28 cm).
      await tester.runAsync(
        () => bundle.bodyMetricsRepository.upsertMeasurement(
          BodyMeasurementLog(
            id: 'baseline_m',
            loggedAt: DateTime.now().toUtc().subtract(const Duration(days: 14)),
            waistCm: UnitConverter.inToCm(32.0),
            shouldersCm: UnitConverter.inToCm(48.0),
          ),
        ),
      );

      await tester.pumpWidget(
        wrapScreen(
          bundle: bundle,
          preferences: UserPreferences.defaults.copyWith(
            bodyLengthUnit: BodyLengthUnit.inch,
          ),
        ),
      );
      await flushDrift(tester);

      await scrollToCenter(tester, find.text('+ Log measurements'));
      await tester.tap(find.text('+ Log measurements'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('m_waist')), '31.0');
      await tester.enterText(find.byKey(const Key('m_chest')), '41.0');
      await tester.ensureVisible(find.byKey(const Key('save_measurement_button')));
      await tester.tap(find.byKey(const Key('save_measurement_button')));
      await flushDrift(tester);

      final saved = await tester.runAsync(
        () => bundle.bodyMetricsRepository.watchMeasurements().first,
      );
      expect(saved, isNotNull);
      expect(saved!.length, 2);
      final newest = saved.first; // ordered desc by Drift
      expect(newest.waistCm, closeTo(UnitConverter.inToCm(31.0), 0.001));
      expect(newest.chestCm, closeTo(UnitConverter.inToCm(41.0), 0.001));

      expect(find.text('31 in'), findsOneWidget);
      expect(find.text('-1.0 in'), findsOneWidget);
      expect(find.text('Shoulder:Waist'), findsOneWidget);
      expect(find.text('Waist:Chest'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmountApp(tester);
    });

    testWidgets(
        'saving progress photo metadata renders pose placeholder card with zero overflow',
        (tester) async {
      configurePhoneViewport(tester);
      final bundle = await DataLayerBundle.openInMemory();
      addTearDown(bundle.dispose);

      // Seed one earlier front photo to verify side-by-side comparison layout.
      await tester.runAsync(
        () => bundle.bodyMetricsRepository.savePhotoMeta(
          ProgressPhotoMeta(
            id: 'p_before',
            capturedAt: DateTime.now().toUtc().subtract(const Duration(days: 30)),
            pose: PhotoPose.front,
            localPath: '/nonexistent/front_week1.jpg',
            weightKgSnapshot: 81.0,
            notes: 'Start of cut',
          ),
        ),
      );

      await tester.pumpWidget(wrapScreen(bundle: bundle));
      await flushDrift(tester);

      await scrollToCenter(tester, find.text('+ Add photo entry'));
      await tester.tap(find.text('+ Add photo entry'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('photo_path_input')),
        '/nonexistent/front_week5.jpg',
      );
      await tester.enterText(find.byKey(const Key('photo_weight_input')), '79.2');
      await tester.enterText(
        find.byKey(const Key('photo_notes_input')),
        'Morning check-in',
      );
      await tester.ensureVisible(find.byKey(const Key('save_photo_button')));
      await tester.tap(find.byKey(const Key('save_photo_button')));
      await flushDrift(tester);

      final savedPhotos = await tester.runAsync(
        () => bundle.bodyMetricsRepository.watchPhotos().first,
      );
      expect(savedPhotos, isNotNull);
      expect(savedPhotos!.length, 2);

      // Scroll down to ensure comparison cards are built and verified.
      await scrollToCenter(tester, find.text('front_week5.jpg'));

      expect(find.text('Before'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
      expect(find.text('front_week1.jpg'), findsOneWidget);
      expect(find.text('front_week5.jpg'), findsOneWidget);
      expect(find.text('79.2 kg'), findsOneWidget);
      expect(find.text('2 entries'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmountApp(tester);
    });
  });
}
