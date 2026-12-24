import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/providers/phase3_providers.dart';
import 'package:myoforge/app/providers/phase4_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/engines/mobility_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/mobility_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/features/mobility/mobility_providers.dart';
import 'package:myoforge/features/mobility/mobility_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('MobilityScreen 390x844 widget tests', () {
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
          mobilityRepositoryProvider
              .overrideWithValue(bundle.mobilityRepository),
          cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const MobilityScreen(),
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
      'renders protocol, ramp-up calculator, and empty check-ins with zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        expect(find.text('Warm-up & stretches'), findsOneWidget);
        expect(find.text('Target muscles'), findsOneWidget);
        expect(find.text('Dynamic warm-up protocol'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Ramp-up set calculator'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Ramp-up set calculator'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('88% × 1'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('50% × 8'), findsOneWidget);
        expect(find.text('75% × 3'), findsOneWidget);
        expect(find.text('88% × 1'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('No joint check-ins yet'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('No joint check-ins yet'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await unmount(tester);
      },
    );

    testWidgets(
      'completing a drill persists completion and awards deduplicated mobilitySession XP',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        await tester.scrollUntilVisible(
          find.text('Mark done').first,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Mark done').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark done').first);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Done today'), findsOneWidget);

        final completions = await tester.runAsync(
          () => bundle.mobilityRepository.watchDrillCompletions().first,
        );
        expect(completions, isNotNull);
        expect(completions!, hasLength(1));

        final xpEvents = await tester.runAsync(
          () => bundle.gamificationRepository.getXpEvents(),
        );
        final mobilityXp = xpEvents!
            .where((e) => e.type == XpEventType.mobilitySession)
            .toList();
        expect(mobilityXp, hasLength(1));
        expect(mobilityXp.first.amount, MobilityEngine.mobilityDrillXp);

        // Calling completeDrill again for the same drill on the same day must
        // NOT duplicate XP.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(MobilityScreen)),
        );
        final drill = MobilityEngine.defaultDrills
            .firstWhere((d) => d.id == completions.first.drillId);
        final secondAward = await tester.runAsync(
          () => container.read(mobilityActionsProvider).completeDrill(drill),
        );
        expect(secondAward, 0);

        final xpAfterRepeat = await tester.runAsync(
          () => bundle.gamificationRepository.getXpEvents(),
        );
        expect(
          xpAfterRepeat!.where((e) => e.type == XpEventType.mobilitySession),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);

        await unmount(tester);
      },
    );

    testWidgets(
      'logging severity-4 shoulder check-in surfaces safety advisory banner with zero overflow',
      (tester) async {
        configurePhoneViewport(tester);
        await pumpReady(tester);

        await tester.tap(find.byKey(const Key('hero_log_checkin_cta')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('joint_chip_shoulder')));
        await tester.tap(find.byKey(const Key('severity_option_4')));
        await tester.enterText(
          find.byKey(const Key('joint_checkin_notes_field')),
          'Pinch on heavy incline press',
        );
        await tester.pumpAndSettle();

        final saveBtn = find.byKey(const Key('save_joint_checkin_button'));
        await tester.ensureVisible(saveBtn);
        await tester.pumpAndSettle();
        await tester.tap(saveBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        final checkIns = await tester.runAsync(
          () => bundle.mobilityRepository.watchJointCheckIns().first,
        );
        expect(checkIns, isNotNull);
        expect(checkIns!, hasLength(1));
        expect(checkIns.first.joint, JointArea.shoulder);
        expect(checkIns.first.severity, 4);

        expect(find.byKey(const Key('mobility_safety_banner')), findsOneWidget);
        expect(find.text('Load reduction advisory'), findsOneWidget);
        expect(find.textContaining('15–25%'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await unmount(tester);
      },
    );

    testWidgets('formats ramp-up set loads in lb when user prefers pounds',
        (tester) async {
      configurePhoneViewport(tester);
      await tester.runAsync(
        () => bundle.preferencesRepository.updatePreferences(
          UserPreferences.defaults.copyWith(weightUnit: WeightUnit.lb),
        ),
      );
      await pumpReady(tester);

      await tester.scrollUntilVisible(
        find.text('88% × 1'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('lb'), findsOneWidget);
      expect(find.textContaining(' lb'), findsAtLeastNWidgets(2));
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });
  });
}
