import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/deload_detector_engine.dart';
import 'package:myoforge/core/domain/engines/strength_analytics_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/strength_analytics_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

LoggedSet _set({
  required String id,
  required String sessionId,
  String exerciseId = 'barbell_bench_press',
  int orderIndex = 0,
  SetType setType = SetType.working,
  double weightKg = 100.0,
  int reps = 5,
  double? rpe = 8.0,
  bool isPerArm = false,
  bool isCompleted = true,
  DateTime? completedAt,
}) {
  return LoggedSet(
    id: id,
    sessionId: sessionId,
    exerciseId: exerciseId,
    orderIndex: orderIndex,
    setType: setType,
    weightKg: weightKg,
    reps: reps,
    rpe: rpe,
    isPerArm: isPerArm,
    isCompleted: isCompleted,
    completedAt: completedAt,
  );
}

WorkoutSession _session({
  required String id,
  required DateTime startedAt,
  DateTime? endedAt,
  String name = 'Strength Session',
  List<LoggedSet> sets = const [],
}) {
  return WorkoutSession(
    id: id,
    name: name,
    startedAt: startedAt,
    endedAt: endedAt ?? startedAt.add(const Duration(minutes: 55)),
    sets: sets,
  );
}

Map<String, SubMuscleStats> _subMuscleStats({
  double chestRecovery = 85.0,
  double backRecovery = 85.0,
  double quadsRecovery = 85.0,
  double hamstringsRecovery = 85.0,
}) {
  SubMuscleStats stat(String id, String groupId, double recovery) =>
      SubMuscleStats(
        subMuscleId: id,
        muscleGroupId: groupId,
        effectiveWeeklySets: 10.0,
        directSets: 8.0,
        synergistSets: 2.0,
        recoveryPercent: recovery,
        status: VolumeStatus.optimal,
        targetWeeklySets: 10,
      );

  return {
    AnatomyIds.midChest: stat(AnatomyIds.midChest, AnatomyIds.chest, chestRecovery),
    AnatomyIds.upperChest: stat(AnatomyIds.upperChest, AnatomyIds.chest, chestRecovery),
    AnatomyIds.lats: stat(AnatomyIds.lats, AnatomyIds.back, backRecovery),
    AnatomyIds.midBack: stat(AnatomyIds.midBack, AnatomyIds.back, backRecovery),
    AnatomyIds.rectusFemoris:
        stat(AnatomyIds.rectusFemoris, AnatomyIds.quads, quadsRecovery),
    AnatomyIds.vastusLateralis:
        stat(AnatomyIds.vastusLateralis, AnatomyIds.quads, quadsRecovery),
    AnatomyIds.hamstringsOuter:
        stat(AnatomyIds.hamstringsOuter, AnatomyIds.hamstrings, hamstringsRecovery),
  };
}

void main() {
  const analytics = StrengthAnalyticsEngine();
  const deload = DeloadDetectorEngine();

  group('StrengthAnalyticsEngine.epleyE1rm', () {
    test('handles edge cases and standard formula accurately', () {
      expect(StrengthAnalyticsEngine.epleyE1rm(0, 5), 0.0);
      expect(StrengthAnalyticsEngine.epleyE1rm(-20, 5), 0.0);
      expect(StrengthAnalyticsEngine.epleyE1rm(100, 0), 0.0);
      expect(StrengthAnalyticsEngine.epleyE1rm(100, -3), 0.0);
      expect(StrengthAnalyticsEngine.epleyE1rm(120, 1), 120.0);
      expect(
        StrengthAnalyticsEngine.epleyE1rm(100, 10),
        closeTo(100 * (1 + 10 / 30.0), 1e-9),
      );
      expect(
        StrengthAnalyticsEngine.epleyE1rm(80, 6),
        closeTo(96.0, 1e-9),
      );
    });
  });

  group('StrengthAnalyticsEngine.computeExerciseProgress', () {
    test('returns chronological points ignoring warmup and incomplete sets', () {
      final s1Date = DateTime.utc(2026, 3, 2, 9);
      final s2Date = DateTime.utc(2026, 3, 9, 9);
      final s3Date = DateTime.utc(2026, 3, 16, 9);

      // Intentionally pass sessions out of chronological order.
      final sessions = [
        _session(
          id: 's3',
          name: 'Bench C',
          startedAt: s3Date,
          sets: [
            _set(id: 'w3', sessionId: 's3', setType: SetType.warmup, weightKg: 140, reps: 10),
            _set(id: 'inc3', sessionId: 's3', isCompleted: false, weightKg: 150, reps: 10),
            _set(id: 'a3', sessionId: 's3', weightKg: 105, reps: 5),
            _set(id: 'b3', sessionId: 's3', weightKg: 100, reps: 6),
          ],
        ),
        _session(
          id: 's1',
          name: 'Bench A',
          startedAt: s1Date,
          sets: [
            _set(id: 'w1', sessionId: 's1', setType: SetType.warmup, weightKg: 60, reps: 10),
            _set(id: 'a1', sessionId: 's1', weightKg: 90, reps: 5, rpe: 8.0),
            _set(id: 'other', sessionId: 's1', exerciseId: 'squat', weightKg: 140, reps: 5),
          ],
        ),
        _session(
          id: 's2',
          name: 'Bench B',
          startedAt: s2Date,
          sets: [
            // Only warmup + incomplete -> session must be excluded completely.
            _set(id: 'w2', sessionId: 's2', setType: SetType.warmup, weightKg: 60, reps: 8),
            _set(id: 'inc2', sessionId: 's2', isCompleted: false, weightKg: 100, reps: 5),
          ],
        ),
      ];

      final points = analytics.computeExerciseProgress(
        exerciseId: 'barbell_bench_press',
        sessions: sessions,
      );

      expect(points.length, 2);
      expect(points[0].sessionId, 's1');
      expect(points[0].topSetWeightKg, 90.0);
      expect(points[0].topSetReps, 5);
      expect(points[0].workingSetCount, 1);
      expect(points[0].totalVolumeKg, 450.0);
      expect(points[0].bestE1rmKg, closeTo(90 * (1 + 5 / 30.0), 1e-9));

      expect(points[1].sessionId, 's3');
      expect(points[1].topSetWeightKg, 105.0);
      expect(points[1].topSetReps, 5);
      expect(points[1].workingSetCount, 2);
      // 105*5 + 100*6 = 525 + 600 = 1125 (warmup 140*10 & incomplete 150*10 ignored)
      expect(points[1].totalVolumeKg, 1125.0);
      expect(
        points[1].bestE1rmKg,
        closeTo(105 * (1 + 5 / 30.0), 1e-9),
      );
    });
  });

  group('StrengthAnalyticsEngine.computeWeeklyVolumeBuckets', () {
    test('anchors buckets strictly to Monday UTC boundaries', () {
      // Wednesday, March 18, 2026 -> current week Monday is March 16, 2026.
      final now = DateTime.utc(2026, 3, 18, 12);

      final sessions = [
        // Sunday March 15, 2026 23:00 -> previous week (Mon Mar 9 – Sun Mar 15)
        _session(
          id: 'prev_sun',
          startedAt: DateTime.utc(2026, 3, 15, 22, 0),
          endedAt: DateTime.utc(2026, 3, 15, 23, 0),
          sets: [
            _set(
              id: 'ps1',
              sessionId: 'prev_sun',
              weightKg: 80,
              reps: 10,
              completedAt: DateTime.utc(2026, 3, 15, 23, 0),
            ),
            _set(
              id: 'ps_warm',
              sessionId: 'prev_sun',
              setType: SetType.warmup,
              weightKg: 40,
              reps: 10,
              completedAt: DateTime.utc(2026, 3, 15, 22, 10),
            ),
          ],
        ),
        // Monday March 16, 2026 00:30 -> current week (Mon Mar 16 – Sun Mar 22)
        _session(
          id: 'curr_mon',
          startedAt: DateTime.utc(2026, 3, 16, 0, 15),
          endedAt: DateTime.utc(2026, 3, 16, 0, 45),
          sets: [
            _set(
              id: 'cm1',
              sessionId: 'curr_mon',
              weightKg: 100,
              reps: 5,
              completedAt: DateTime.utc(2026, 3, 16, 0, 30),
            ),
            _set(
              id: 'cm2',
              sessionId: 'curr_mon',
              weightKg: 100,
              reps: 5,
              completedAt: DateTime.utc(2026, 3, 16, 0, 35),
            ),
          ],
        ),
        // Outside 4-week window (5 weeks earlier)
        _session(
          id: 'too_old',
          startedAt: DateTime.utc(2026, 2, 10, 10),
          sets: [
            _set(id: 'old1', sessionId: 'too_old', weightKg: 100, reps: 10),
          ],
        ),
      ];

      final buckets = analytics.computeWeeklyVolumeBuckets(
        sessions: sessions,
        weekCount: 4,
        now: now,
      );

      expect(buckets.length, 4);
      expect(buckets[0].weekStartUtc, DateTime.utc(2026, 2, 23));
      expect(buckets[1].weekStartUtc, DateTime.utc(2026, 3, 2));
      expect(buckets[2].weekStartUtc, DateTime.utc(2026, 3, 9));
      expect(buckets[3].weekStartUtc, DateTime.utc(2026, 3, 16));

      expect(buckets[0].workingSets, 0);
      expect(buckets[1].workingSets, 0);

      expect(buckets[2].workingSets, 1);
      expect(buckets[2].tonnageKg, 800.0);
      expect(buckets[2].sessionCount, 1);

      expect(buckets[3].workingSets, 2);
      expect(buckets[3].tonnageKg, 1000.0);
      expect(buckets[3].sessionCount, 1);
    });
  });

  group('StrengthAnalyticsEngine.computeConsistencyHeatmap', () {
    test('aggregates UTC day keys and ignores future/warmup/incomplete sets', () {
      final now = DateTime.utc(2026, 3, 18, 18);
      final sessions = [
        _session(
          id: 's1',
          startedAt: DateTime.utc(2026, 3, 18, 7),
          sets: [
            _set(id: '1', sessionId: 's1', completedAt: DateTime.utc(2026, 3, 18, 7, 10)),
            _set(id: '2', sessionId: 's1', completedAt: DateTime.utc(2026, 3, 18, 7, 15)),
            _set(
              id: 'w',
              sessionId: 's1',
              setType: SetType.warmup,
              completedAt: DateTime.utc(2026, 3, 18, 7, 5),
            ),
            _set(
              id: 'i',
              sessionId: 's1',
              isCompleted: false,
              completedAt: DateTime.utc(2026, 3, 18, 7, 20),
            ),
          ],
        ),
        _session(
          id: 'future',
          startedAt: DateTime.utc(2026, 3, 20, 9),
          sets: [
            _set(id: 'f1', sessionId: 'future', completedAt: DateTime.utc(2026, 3, 20, 9)),
          ],
        ),
      ];

      final map = analytics.computeConsistencyHeatmap(
        sessions: sessions,
        weeks: 12,
        now: now,
      );

      expect(map.keys.single, DateTime.utc(2026, 3, 18));
      expect(map[DateTime.utc(2026, 3, 18)], 2);
      expect(map.containsKey(DateTime.utc(2026, 3, 20)), isFalse);
    });
  });

  group('DeloadDetectorEngine', () {
    const benchExercise = Exercise(
      id: 'barbell_bench_press',
      name: 'Barbell Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        ExerciseMuscleWeight(
          subMuscleId: AnatomyIds.midChest,
          weightFactor: 1.0,
          role: MuscleRole.primary,
        ),
      ],
    );

    test('triggers plateau alert on 3-week e1RM stall with >= 2 working sets/week', () {
      final now = DateTime.utc(2026, 4, 1, 12);
      final sessions = [
        _session(
          id: 'p1',
          startedAt: now.subtract(const Duration(days: 24)),
          sets: [
            _set(id: 'p1a', sessionId: 'p1', weightKg: 100, reps: 5, rpe: 8.5),
            _set(id: 'p1b', sessionId: 'p1', weightKg: 100, reps: 5, rpe: 8.5),
            _set(id: 'p1c', sessionId: 'p1', weightKg: 100, reps: 4, rpe: 9.0),
          ],
        ),
        _session(
          id: 'p2',
          startedAt: now.subtract(const Duration(days: 13)),
          sets: [
            _set(id: 'p2a', sessionId: 'p2', weightKg: 100, reps: 5, rpe: 9.0),
            _set(id: 'p2b', sessionId: 'p2', weightKg: 100, reps: 5, rpe: 9.0),
            _set(id: 'p2c', sessionId: 'p2', weightKg: 100, reps: 4, rpe: 9.0),
          ],
        ),
        _session(
          id: 'p3',
          startedAt: now.subtract(const Duration(days: 1)),
          sets: [
            _set(id: 'p3a', sessionId: 'p3', weightKg: 100, reps: 5, rpe: 9.0),
            _set(id: 'p3b', sessionId: 'p3', weightKg: 100, reps: 4, rpe: 9.0),
            _set(id: 'p3c', sessionId: 'p3', weightKg: 100, reps: 4, rpe: 9.0),
          ],
        ),
      ];

      final alerts = deload.detectAlerts(
        sessions: sessions,
        subMuscleStats: _subMuscleStats(),
        exercises: const [benchExercise],
        now: now,
      );

      expect(alerts.length, 1);
      expect(alerts.first.reason, DeloadReason.plateau);
      expect(alerts.first.exerciseId, 'barbell_bench_press');
      expect(alerts.first.title, contains('Barbell Bench Press'));
      expect(alerts.first.stalledDays, greaterThanOrEqualTo(21));
    });

    test('triggers fatigue alert when 14d RPE >= 9.5 (>= 6 sets) and >= 3 groups < 55% recovery', () {
      final now = DateTime.utc(2026, 4, 1, 12);
      final sessions = [
        _session(
          id: 'f1',
          startedAt: now.subtract(const Duration(days: 5)),
          sets: [
            _set(id: 'f1a', sessionId: 'f1', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'f1b', sessionId: 'f1', weightKg: 100, reps: 5, rpe: 10.0),
            _set(id: 'f1c', sessionId: 'f1', weightKg: 100, reps: 5, rpe: 9.5),
          ],
        ),
        _session(
          id: 'f2',
          startedAt: now.subtract(const Duration(days: 2)),
          sets: [
            _set(id: 'f2a', sessionId: 'f2', weightKg: 105, reps: 5, rpe: 9.5),
            _set(id: 'f2b', sessionId: 'f2', weightKg: 105, reps: 5, rpe: 9.5),
            _set(id: 'f2c', sessionId: 'f2', weightKg: 105, reps: 4, rpe: 9.5),
          ],
        ),
      ];

      final alerts = deload.detectAlerts(
        sessions: sessions,
        subMuscleStats: _subMuscleStats(
          chestRecovery: 45.0,
          backRecovery: 50.0,
          quadsRecovery: 40.0,
          hamstringsRecovery: 88.0,
        ),
        exercises: const [benchExercise],
        now: now,
      );

      expect(alerts.length, 1);
      expect(alerts.first.reason, DeloadReason.fatigue);
      expect(alerts.first.averageRpe, greaterThanOrEqualTo(9.5));
      expect(alerts.first.fatiguedMuscleGroupCount, 3);
    });

    test('stays silent on healthy progressive training', () {
      final now = DateTime.utc(2026, 4, 1, 12);
      final sessions = [
        _session(
          id: 'h1',
          startedAt: now.subtract(const Duration(days: 24)),
          sets: [
            _set(id: 'h1a', sessionId: 'h1', weightKg: 95, reps: 5, rpe: 8.0),
            _set(id: 'h1b', sessionId: 'h1', weightKg: 95, reps: 5, rpe: 8.0),
            _set(id: 'h1c', sessionId: 'h1', weightKg: 95, reps: 5, rpe: 8.5),
          ],
        ),
        _session(
          id: 'h2',
          startedAt: now.subtract(const Duration(days: 12)),
          sets: [
            _set(id: 'h2a', sessionId: 'h2', weightKg: 100, reps: 5, rpe: 8.0),
            _set(id: 'h2b', sessionId: 'h2', weightKg: 100, reps: 5, rpe: 8.5),
            _set(id: 'h2c', sessionId: 'h2', weightKg: 100, reps: 5, rpe: 8.5),
          ],
        ),
        _session(
          id: 'h3',
          startedAt: now.subtract(const Duration(days: 1)),
          sets: [
            _set(id: 'h3a', sessionId: 'h3', weightKg: 105, reps: 5, rpe: 8.5),
            _set(id: 'h3b', sessionId: 'h3', weightKg: 105, reps: 5, rpe: 8.5),
            _set(id: 'h3c', sessionId: 'h3', weightKg: 105, reps: 5, rpe: 8.5),
          ],
        ),
      ];

      final alerts = deload.detectAlerts(
        sessions: sessions,
        subMuscleStats: _subMuscleStats(
          chestRecovery: 72.0,
          backRecovery: 88.0,
          quadsRecovery: 90.0,
          hamstringsRecovery: 80.0,
        ),
        exercises: const [benchExercise],
        now: now,
      );

      expect(alerts, isEmpty);
    });

    test('prioritizes fatigue alert ahead of plateau alerts', () {
      final now = DateTime.utc(2026, 4, 1, 12);
      final sessions = [
        _session(
          id: 'c1',
          startedAt: now.subtract(const Duration(days: 24)),
          sets: [
            _set(id: 'c1a', sessionId: 'c1', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c1b', sessionId: 'c1', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c1c', sessionId: 'c1', weightKg: 100, reps: 5, rpe: 9.5),
          ],
        ),
        _session(
          id: 'c2',
          startedAt: now.subtract(const Duration(days: 10)),
          sets: [
            _set(id: 'c2a', sessionId: 'c2', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c2b', sessionId: 'c2', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c2c', sessionId: 'c2', weightKg: 100, reps: 5, rpe: 10.0),
          ],
        ),
        _session(
          id: 'c3',
          startedAt: now.subtract(const Duration(days: 2)),
          sets: [
            _set(id: 'c3a', sessionId: 'c3', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c3b', sessionId: 'c3', weightKg: 100, reps: 5, rpe: 9.5),
            _set(id: 'c3c', sessionId: 'c3', weightKg: 100, reps: 5, rpe: 10.0),
          ],
        ),
      ];

      final alerts = deload.detectAlerts(
        sessions: sessions,
        subMuscleStats: _subMuscleStats(
          chestRecovery: 35.0,
          backRecovery: 40.0,
          quadsRecovery: 48.0,
        ),
        exercises: const [benchExercise],
        now: now,
      );

      expect(alerts.length, 2);
      expect(alerts[0].reason, DeloadReason.fatigue);
      expect(alerts[1].reason, DeloadReason.plateau);
    });
  });
}
