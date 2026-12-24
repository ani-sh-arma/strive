import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/features/progress/progress_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('ProgressScreen 390x844 widget tests', () {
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

    Widget buildTestApp() {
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
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ProgressScreen(),
        ),
      );
    }

    Future<void> pumpSettled(WidgetTester tester) async {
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
      'renders Strength tab cleanly with zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await tester.pumpWidget(buildTestApp());
        await pumpSettled(tester);

        expect(find.text('Progress'), findsOneWidget);
        expect(find.text('Strength'), findsOneWidget);
        expect(find.text('Muscles'), findsOneWidget);
        expect(find.text('Body'), findsOneWidget);
        expect(find.text('Sets by muscle group'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'switches to Muscles tab and displays summary and all 11 muscle groups',
      (tester) async {
        configurePhoneViewport(tester);
        await tester.pumpWidget(buildTestApp());
        await pumpSettled(tester);

        await tester.tap(find.text('Muscles'));
        await tester.pumpAndSettle();

        expect(find.text('Balance'), findsOneWidget);
        expect(find.text('Groups hit'), findsOneWidget);
        expect(find.text('Untrained'), findsOneWidget);
        expect(find.text('All muscle groups'), findsOneWidget);

        for (final groupName in AnatomyIds.groupDisplayNames.values) {
          final finder = find.text(groupName);
          await tester.scrollUntilVisible(
            finder,
            250,
            scrollable: find.byType(Scrollable).first,
          );
          expect(finder, findsOneWidget);
        }

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'switches to Body tab and displays daily tracking rows with zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await tester.pumpWidget(buildTestApp());
        await pumpSettled(tester);

        await tester.tap(find.text('Body'));
        await tester.pumpAndSettle();

        expect(find.text('Daily tracking'), findsOneWidget);
        expect(
          find.byKey(const Key('progress_body_nutrition_row')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('progress_body_weight_row')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('progress_body_cardio_row')),
          findsOneWidget,
        );
        expect(find.text('Food & water'), findsOneWidget);
        expect(find.text('Body weight'), findsOneWidget);
        expect(find.text('Cardio & sleep'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );
  });
}
