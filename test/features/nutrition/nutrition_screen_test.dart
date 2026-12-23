import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/unit_converter.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/nutrition/nutrition_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('NutritionScreen at 390x844', () {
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

    Widget wrapScreen() {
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
          home: const NutritionScreen(),
        ),
      );
    }

    Future<void> flushDrift(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> pumpReady(WidgetTester tester) async {
      await tester.pumpWidget(wrapScreen());
      await flushDrift(tester);
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('renders empty state cleanly with zero overflow',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      expect(find.text('Nutrition & macros'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('0 kcal'), findsOneWidget);
      expect(find.text('/ 2,400 kcal'), findsOneWidget);
      expect(find.text('0 d protein streak'), findsOneWidget);
      expect(find.text('0 ml'), findsOneWidget);
      expect(find.text('No meals logged yet'), findsOneWidget);
      expect(find.text('Log meal'), findsOneWidget);

      for (final slot in ['Breakfast', 'Lunch', 'Dinner', 'Snack']) {
        await tester.scrollUntilVisible(
          find.text(slot),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(slot), findsOneWidget);
      }

      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets(
        'quick-adding preset meals updates totals and awards deduplicated proteinGoal XP',
        (tester) async {
      configurePhoneViewport(tester);

      // Set a 50g protein target so a single Chicken & rice bowl (52g P) crosses 90%.
      await tester.runAsync(
        () => bundle.nutritionRepository.updateMacroTargets(
          const MacroTargets(
            caloriesKcal: 2000,
            proteinG: 50,
            carbsG: 200,
            fatG: 65,
            waterMl: 2500,
          ),
        ),
      );

      await pumpReady(tester);

      // Log first preset meal crossing protein target -> awards 30 XP.
      await tester.tap(find.text('Log meal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chicken & rice bowl'));
      await flushDrift(tester);

      expect(find.text('620 kcal'), findsWidgets);
      expect(find.text('52 / 50 g'), findsOneWidget);
      expect(find.text('1 d protein streak'), findsOneWidget);
      expect(
        find.textContaining('Protein goal hit (+30 XP)'),
        findsOneWidget,
      );

      final xpAfterFirst = await tester.runAsync(
        () => bundle.gamificationRepository.getXpEvents(),
      );
      final proteinXpFirst = xpAfterFirst!
          .where((e) => e.type == XpEventType.proteinGoal)
          .toList();
      expect(proteinXpFirst, hasLength(1));
      expect(proteinXpFirst.first.amount, 30);

      // Log a second preset meal on the same day -> MUST NOT duplicate proteinGoal XP.
      await tester.tap(find.text('Log meal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Whey protein shake'));
      await flushDrift(tester);

      expect(find.text('750 kcal'), findsOneWidget);
      expect(find.text('77 / 50 g'), findsOneWidget);

      final xpAfterSecond = await tester.runAsync(
        () => bundle.gamificationRepository.getXpEvents(),
      );
      final proteinXpSecond = xpAfterSecond!
          .where((e) => e.type == XpEventType.proteinGoal)
          .toList();
      expect(proteinXpSecond, hasLength(1));
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });

    testWidgets('+250 ml hydration button persists water volume',
        (tester) async {
      configurePhoneViewport(tester);
      await pumpReady(tester);

      expect(find.text('0 ml'), findsOneWidget);

      await tester.tap(find.text('+250 ml'));
      await flushDrift(tester);
      expect(find.text('250 ml'), findsOneWidget);

      await tester.tap(find.text('+500 ml'));
      await flushDrift(tester);
      expect(find.text('750 ml'), findsOneWidget);

      final today = DateTime.now();
      final todayUtc = DateTime.utc(today.year, today.month, today.day);
      final persisted = await tester.runAsync(
        () => bundle.nutritionRepository.watchWaterMlForDay(todayUtc).first,
      );
      expect(persisted, 750);
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });

    testWidgets(
        'MacroTargetsSheet saves updated targets and honors EnergyUnit.kj conversion',
        (tester) async {
      configurePhoneViewport(tester);

      await tester.runAsync(
        () => bundle.preferencesRepository.updatePreferences(
          UserPreferences.defaults.copyWith(energyUnit: EnergyUnit.kj),
        ),
      );

      await pumpReady(tester);

      // Default 2,400 kcal formatted in kJ.
      expect(find.text('/ 10,042 kJ'), findsOneWidget);

      await tester.tap(find.byTooltip('Macro targets'));
      await tester.pumpAndSettle();

      expect(find.text('Daily macro targets'), findsOneWidget);
      expect(find.text('Daily energy target (kJ)'), findsOneWidget);
      expect(find.textContaining('kJ'), findsWidgets);

      // Edit energy target to 12,552 kJ (~3,000 kcal) and save.
      final energyField = find.widgetWithText(
        TextFormField,
        'Daily energy target (kJ)',
      );
      await tester.enterText(energyField, '12552');
      await tester.tap(find.text('Save targets'));
      await flushDrift(tester);

      final saved = await tester.runAsync(
        () => bundle.nutritionRepository.getMacroTargets(),
      );
      expect(
        saved!.caloriesKcal,
        closeTo(UnitConverter.toCanonicalKcal(12552, EnergyUnit.kj), 0.1),
      );
      expect(saved.caloriesKcal, closeTo(3000.0, 0.5));
      expect(find.text('/ 12,552 kJ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });
  });
}
