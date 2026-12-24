import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/app/providers/app_providers.dart';
import 'package:myoforge/app/theme/app_theme.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/strength_analytics_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';
import 'package:myoforge/features/exercises/exercise_detail_screen.dart';
import 'package:myoforge/features/gamification/widgets/consistency_heatmap_card.dart';
import 'package:myoforge/features/gamification/widgets/weekly_volume_trend_chart.dart';

void main() {
  const benchPress = Exercise(
    id: 'barbell_bench_press',
    name: 'Barbell Bench Press',
    movementPattern: MovementPattern.horizontalPush,
    equipment: EquipmentType.barbell,
    instructions: 'Retract shoulder blades and control the eccentric to mid-chest.',
    muscleWeights: [
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.midChest,
        weightFactor: 1.0,
        role: MuscleRole.primary,
      ),
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.frontDelt,
        weightFactor: 0.5,
        role: MuscleRole.secondary,
      ),
      ExerciseMuscleWeight(
        subMuscleId: AnatomyIds.tricepsLatMed,
        weightFactor: 0.5,
        role: MuscleRole.secondary,
      ),
    ],
  );

  void configurePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrapExerciseDetail({
    required List<WorkoutSession> sessions,
    UserPreferences preferences = UserPreferences.defaults,
  }) {
    return ProviderScope(
      overrides: [
        exercisesProvider.overrideWith((ref) => Stream.value([benchPress])),
        sessionsProvider.overrideWith((ref) => Stream.value(sessions)),
        userPreferencesProvider.overrideWith((ref) => Stream.value(preferences)),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: const ExerciseDetailScreen(exerciseId: 'barbell_bench_press'),
      ),
    );
  }

  group('ExerciseDetailScreen at 390x844', () {
    testWidgets('renders empty state gracefully with zero overflow', (tester) async {
      configurePhoneViewport(tester);

      await tester.pumpWidget(wrapExerciseDetail(sessions: const []));
      await tester.pumpAndSettle();

      expect(find.text('Barbell Bench Press'), findsOneWidget);
      expect(find.text('Est. 1-rep max trend'), findsOneWidget);
      expect(
        find.text('Log a set with weight to see your progress chart.'),
        findsOneWidget,
      );
      expect(find.text('Muscles worked'), findsOneWidget);
      expect(find.text('Mid Chest'), findsOneWidget);
      expect(find.text('Start with this exercise'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders populated e1RM chart and top-set history in lb with zero overflow',
        (tester) async {
      configurePhoneViewport(tester);

      final sessions = [
        WorkoutSession(
          id: 's1',
          name: 'Push Day A',
          startedAt: DateTime.utc(2026, 3, 2, 10),
          endedAt: DateTime.utc(2026, 3, 2, 11),
          sets: const [
            LoggedSet(
              id: 'set1',
              sessionId: 's1',
              exerciseId: 'barbell_bench_press',
              orderIndex: 0,
              setType: SetType.working,
              weightKg: 80,
              reps: 8,
              rpe: 8.5,
              isCompleted: true,
            ),
          ],
        ),
        WorkoutSession(
          id: 's2',
          name: 'Push Day B',
          startedAt: DateTime.utc(2026, 3, 9, 10),
          endedAt: DateTime.utc(2026, 3, 9, 11),
          sets: const [
            LoggedSet(
              id: 'set2',
              sessionId: 's2',
              exerciseId: 'barbell_bench_press',
              orderIndex: 0,
              setType: SetType.working,
              weightKg: 90,
              reps: 5,
              rpe: 9.0,
              isCompleted: true,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        wrapExerciseDetail(
          sessions: sessions,
          preferences: UserPreferences.defaults.copyWith(
            weightUnit: WeightUnit.lb,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Estimated max lift in lb from your logged sets'),
        findsOneWidget,
      );
      expect(find.text('2'), findsOneWidget); // Sessions count KPI

      await tester.scrollUntilVisible(
        find.text('Push Day B'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Push Day B'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Push Day A'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Push Day A'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ConsistencyHeatmapCard at 390x844', () {
    testWidgets('renders empty state cleanly with zero overflow', (tester) async {
      configurePhoneViewport(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ConsistencyHeatmapCard(
                heatmap: const {},
                now: DateTime.utc(2026, 3, 18),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0'), findsNWidgets(2)); // Active days & Working sets
      expect(find.text('0 sets'), findsOneWidget);
      expect(
        find.text('No working sets logged in the last 12 weeks.'),
        findsOneWidget,
      );
      expect(find.text('Less'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders populated heatmap metrics accurately with zero overflow',
        (tester) async {
      configurePhoneViewport(tester);

      final heatmap = <DateTime, int>{
        DateTime.utc(2026, 3, 16): 12,
        DateTime.utc(2026, 3, 18): 8,
        DateTime.utc(2026, 3, 10): 5,
      };

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ConsistencyHeatmapCard(
                heatmap: heatmap,
                now: DateTime.utc(2026, 3, 18),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget); // Active days
      expect(find.text('25'), findsOneWidget); // Working sets total
      expect(find.text('20 sets'), findsOneWidget); // Best week (12 + 8)
      expect(find.text('Trailing 12-week training calendar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('WeeklyVolumeTrendChart at 390x844', () {
    testWidgets('renders empty state and switches 4w/8w/12w selector', (tester) async {
      configurePhoneViewport(tester);
      int? lastSelected;

      final emptyBuckets = List.generate(
        8,
        (i) => WeeklyVolumeBucket(
          weekStartUtc: DateTime.utc(2026, 1, 26 + i * 7),
          weekEndUtc: DateTime.utc(2026, 2, 1 + i * 7),
          workingSets: 0,
          tonnageKg: 0,
          sessionCount: 0,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: WeeklyVolumeTrendChart(
                buckets: emptyBuckets,
                selectedWeeks: 8,
                onWeeksChanged: (w) => lastSelected = w,
                weightUnit: WeightUnit.kg,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Log workouts to chart your weekly sets and tonnage trend.'),
        findsOneWidget,
      );
      await tester.tap(find.text('12w'));
      await tester.pump();
      expect(lastSelected, 12);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders populated chart and toggles between sets and tonnage',
        (tester) async {
      configurePhoneViewport(tester);

      final buckets = [
        WeeklyVolumeBucket(
          weekStartUtc: DateTime.utc(2026, 2, 23),
          weekEndUtc: DateTime.utc(2026, 3, 1),
          workingSets: 18,
          tonnageKg: 5400,
          sessionCount: 2,
        ),
        WeeklyVolumeBucket(
          weekStartUtc: DateTime.utc(2026, 3, 2),
          weekEndUtc: DateTime.utc(2026, 3, 8),
          workingSets: 24,
          tonnageKg: 7200,
          sessionCount: 3,
        ),
        WeeklyVolumeBucket(
          weekStartUtc: DateTime.utc(2026, 3, 9),
          weekEndUtc: DateTime.utc(2026, 3, 15),
          workingSets: 20,
          tonnageKg: 6000,
          sessionCount: 2,
        ),
        WeeklyVolumeBucket(
          weekStartUtc: DateTime.utc(2026, 3, 16),
          weekEndUtc: DateTime.utc(2026, 3, 22),
          workingSets: 26,
          tonnageKg: 8100,
          sessionCount: 3,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: WeeklyVolumeTrendChart(
                buckets: buckets,
                selectedWeeks: 4,
                onWeeksChanged: (_) {},
                weightUnit: WeightUnit.kg,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('88 sets'), findsOneWidget);
      await tester.tap(find.text('Tonnage (kg)'));
      await tester.pumpAndSettle();
      expect(find.text('26.7k kg'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
