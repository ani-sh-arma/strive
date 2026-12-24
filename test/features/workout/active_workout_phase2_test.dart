import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/data/data_layer_bundle.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';
import 'package:myoforge/features/workout/active_workout_screen.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('ActiveWorkoutScreen Phase 2 features (390x844)', () {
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

    Widget buildHarness(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ActiveWorkoutScreen(),
        ),
      );
    }

    Future<ProviderContainer> createContainer() async {
      final container = ProviderContainer(
        overrides: [
          anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
          workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
          preferencesRepositoryProvider
              .overrideWithValue(bundle.preferencesRepository),
          gamificationRepositoryProvider
              .overrideWithValue(bundle.gamificationRepository),
          backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
        ],
      );
      addTearDown(container.dispose);
      // Warm up exercise stream from Drift before building screen.
      await container.read(exercisesProvider.future);
      return container;
    }

    testWidgets(
      'displays overload chip, live PR cue + deduplicated XP, and zero overflow',
      (tester) async {
        await configurePhoneViewport(tester);

        // Seed prior completed session > 2 weeks ago (no streak boost) so
        // bench has history + deterministic +25 XP per PR type.
        final past = await bundle.workoutRepository.startSession(
          name: 'Previous Push',
          startedAt: DateTime.utc(2026, 11, 20, 10),
        );
        await bundle.workoutRepository.upsertSet(LoggedSet(
          id: 'prev_bench_1',
          sessionId: past.id,
          exerciseId: 'ex_flat_barbell_bench',
          orderIndex: 0,
          setType: SetType.working,
          weightKg: 80.0,
          reps: 12,
          rpe: 7.5,
          isCompleted: true,
          completedAt: DateTime.utc(2026, 11, 20, 10, 15),
        ));
        await bundle.workoutRepository.finishSession(
          past.id,
          endedAt: DateTime.utc(2026, 11, 20, 11),
        );

        final container = await createContainer();
        final exercises = await container.read(exercisesProvider.future);
        final bench = exercises.firstWhere((e) => e.id == 'ex_flat_barbell_bench');

        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          await ctrl.startEmptyWorkout(name: 'Push Day');
          await ctrl.addExercise(bench, initialSets: 2);
        });

        await tester.pumpWidget(buildHarness(container));
        await tester.pumpAndSettle();

        // Overload recommendation chip shows +2.5 kg target (82.5 kg x 8).
        expect(find.textContaining('82.5 kg'), findsOneWidget);

        // Update set 1 & set 2 to beat prior weight/volume/e1RM (90 kg x 12).
        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          final sets =
              container.read(activeWorkoutControllerProvider).setsForExercise(bench.id);
          await ctrl.updateSet(sets[0].copyWith(weightKg: 90.0, reps: 12));
          await ctrl.toggleSetCompleted(sets[0].copyWith(weightKg: 90.0, reps: 12));
        });
        await tester.pumpAndSettle();

        // Live personal best badge & snackbar appear.
        expect(find.textContaining('Weight best'), findsWidgets);
        expect(find.textContaining('New best'), findsOneWidget);

        // Second heavier set in same session must NOT double-award weight PR XP.
        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          final sets =
              container.read(activeWorkoutControllerProvider).setsForExercise(bench.id);
          await ctrl.updateSet(sets[1].copyWith(weightKg: 95.0, reps: 12));
          await ctrl.toggleSetCompleted(sets[1].copyWith(weightKg: 95.0, reps: 12));
        });
        await tester.pumpAndSettle();

        final prEvents = (await tester.runAsync(
          () => bundle.gamificationRepository.getXpEvents(),
        ))!
            .where((e) => e.type == XpEventType.personalRecord)
            .toList();
        expect(prEvents.length, 1);
        expect(prEvents.first.amount, 75); // 3 PR types (weight, volume, e1rm) * 25 XP

        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );

    testWidgets(
      'opens plate calculator sheet, computes kg/lb stacks, and flags remainder',
      (tester) async {
        await configurePhoneViewport(tester);

        final container = await createContainer();
        final exercises = await container.read(exercisesProvider.future);
        final bench = exercises.firstWhere((e) => e.id == 'ex_flat_barbell_bench');

        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          await ctrl.startEmptyWorkout(name: 'Barbell Day');
          await ctrl.addExercise(bench, initialSets: 1);
        });

        await tester.pumpWidget(buildHarness(container));
        await tester.pumpAndSettle();

        // Tap plate calculator icon button.
        await tester.tap(find.byTooltip('Plates'));
        await tester.pumpAndSettle();

        expect(find.text('Plate calculator'), findsOneWidget);
        expect(find.text('Achievable total'), findsOneWidget);

        // Enter un-loadable weight (101 kg -> achievable 100 kg, remainder 1 kg).
        await tester.enterText(
          find.byKey(const ValueKey('plate_target_input')),
          '101',
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Not exactly loadable'), findsOneWidget);
        expect(find.text('100 kg'), findsOneWidget);

        // Switch to lb mode inside sheet.
        await tester.tap(find.text('lb'));
        await tester.pumpAndSettle();
        expect(find.text('Target weight (lb)'), findsOneWidget);

        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );

    testWidgets(
      'links and unlinks supersets with A1/A2 badges and smart alternating rest',
      (tester) async {
        await configurePhoneViewport(tester);

        final container = await createContainer();
        final exercises = await container.read(exercisesProvider.future);
        final bench = exercises.firstWhere((e) => e.id == 'ex_flat_barbell_bench');
        final row = exercises.firstWhere((e) => e.id == 'ex_barbell_row');

        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          await ctrl.startEmptyWorkout(name: 'Upper Supersets');
          await ctrl.addExercise(bench, initialSets: 1);
          await ctrl.addExercise(row, initialSets: 1);
          await ctrl.linkSuperset(bench.id, row.id);
        });

        await tester.pumpWidget(buildHarness(container));
        await tester.pumpAndSettle();

        expect(find.text('A1'), findsOneWidget);
        expect(find.text('A2'), findsOneWidget);

        // Completing A1 starts short transition rest (20s).
        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          final benchSet = container
              .read(activeWorkoutControllerProvider)
              .setsForExercise(bench.id)
              .first;
          await ctrl.toggleSetCompleted(benchSet);
        });
        await tester.pump();
        expect(
          container.read(activeWorkoutControllerProvider).restDurationSeconds,
          20,
        );

        // Unlinking clears both badges.
        await tester.runAsync(() async {
          final ctrl = container.read(activeWorkoutControllerProvider.notifier);
          await ctrl.unlinkSuperset(bench.id);
        });
        await tester.pumpAndSettle();
        expect(find.text('A1'), findsNothing);
        expect(find.text('A2'), findsNothing);

        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });
}
