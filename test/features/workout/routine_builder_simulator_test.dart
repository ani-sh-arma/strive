import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/program_templates_catalog.dart';
import 'package:myoforge/features/workout/program_library_sheet.dart';
import 'package:myoforge/features/workout/routine_builder_screen.dart';
import 'package:myoforge/features/workout/train_screen.dart';
import 'package:myoforge/features/workout/widgets/routine_balance_simulator_card.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('RoutineBuilderScreen simulator & ProgramLibrarySheet widgets', () {
    late DataLayerBundle bundle;

    setUp(() async {
      bundle = await DataLayerBundle.openInMemory();
    });

    tearDown(() async {
      await bundle.dispose();
    });

    Widget wrapWithProviders(Widget child) {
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
          home: child,
        ),
      );
    }

    Future<void> setPhoneViewport(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> settleStreams(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 60));
    }

    testWidgets(
      'RoutineBuilderScreen renders live simulator and 1-tap Auto-Fix closes all blind spots at 390x844',
      (tester) async {
        await setPhoneViewport(tester);
        await tester.pumpWidget(wrapWithProviders(const RoutineBuilderScreen()));
        await settleStreams(tester);

        expect(find.byType(RoutineBalanceSimulatorCard), findsOneWidget);
        expect(find.text('Balance simulator'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('28 zero-set blind spots'), findsOneWidget);

        // Scroll to Auto-Fix Gaps button and tap it.
        final autoFixBtn = find.byKey(const Key('auto_fix_gaps_button'));
        await tester.scrollUntilVisible(
          autoFixBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(autoFixBtn);
        await tester.pumpAndSettle();
        await tester.tap(autoFixBtn);
        await tester.pumpAndSettle();

        // Scroll back to top of simulator card to inspect updated coverage.
        await tester.drag(find.byType(ListView).first, const Offset(0, 800));
        await tester.pumpAndSettle();

        expect(
          find.text('Zero blind spots — all 28 sub-muscles covered.'),
          findsOneWidget,
        );
        expect(find.text('0%'), findsNothing);
        expect(find.byKey(const Key('auto_fix_gaps_button')), findsNothing);

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );

    testWidgets(
      'TrainScreen opens ProgramLibrarySheet and imports 4-Day Upper / Lower with fresh IDs',
      (tester) async {
        await setPhoneViewport(tester);
        await tester.pumpWidget(wrapWithProviders(const TrainScreen()));
        await settleStreams(tester);

        final initialRoutines = await tester.runAsync(
          () => bundle.workoutRepository.watchRoutines().first,
        );
        expect(initialRoutines!.length, 3);

        // Tap Browse programs card.
        final browseCard = find.byKey(const Key('browse_programs_card'));
        expect(browseCard, findsOneWidget);
        await tester.tap(browseCard);
        await tester.pumpAndSettle();

        // Verify sheet and program cards rendered cleanly.
        expect(find.byType(ProgramLibrarySheet), findsOneWidget);
        expect(find.text('Program library'), findsOneWidget);
        expect(find.text('4-Day Upper / Lower'), findsOneWidget);
        expect(find.text('6-Day Push / Pull / Legs'), findsOneWidget);

        // Import 4-Day Upper / Lower.
        final importBtn = find.byKey(const Key('import_program_upper_lower_4d'));
        await tester.ensureVisible(importBtn);
        await tester.tap(importBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 120)),
        );
        await tester.pumpAndSettle();

        // Sheet dismissed and 4 new routines cloned into repository.
        expect(find.byType(ProgramLibrarySheet), findsNothing);

        final afterRoutines = await tester.runAsync(
          () => bundle.workoutRepository.watchRoutines().first,
        );
        expect(afterRoutines!.length, 3 + 4);

        final templateIds = ProgramTemplatesCatalog.templates
            .expand((t) => t.days.map((d) => d.id))
            .toSet();
        final imported = afterRoutines
            .where((r) => !initialRoutines.any((orig) => orig.id == r.id))
            .toList();
        expect(imported.length, 4);
        expect(
          imported.map((r) => r.name).toSet(),
          {'Upper A', 'Lower A', 'Upper B', 'Lower B'},
        );
        for (final routine in imported) {
          expect(templateIds.contains(routine.id), isFalse);
        }

        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );
  });
}
