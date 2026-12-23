import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/engines/readiness_and_cardio_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/health_sync_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';

void main() {
  const engine = ReadinessAndCardioEngine();
  final fixedNow = DateTime.utc(2026, 6, 15, 10, 0);

  SubMuscleStats stat(String id, double recovery) => SubMuscleStats(
        subMuscleId: id,
        muscleGroupId: 'back',
        effectiveWeeklySets: 10,
        directSets: 8,
        synergistSets: 2,
        recoveryPercent: recovery,
        status: VolumeStatus.optimal,
        targetWeeklySets: 10,
      );

  group('computeDailyReadiness', () {
    test('uses average muscle recovery when no health snapshots exist', () {
      final result = engine.computeDailyReadiness(
        subMuscleStats: {
          'lats': stat('lats', 90),
          'mid_back': stat('mid_back', 70),
        },
        snapshots: const [],
        cardioSessions: const [],
        now: fixedNow,
      );

      expect(result.hasHealthData, isFalse);
      expect(result.sleepComponent, isNull);
      expect(result.hrvComponent, isNull);
      expect(result.muscleRecoveryComponent, closeTo(80.0, 0.01));
      expect(result.score, 80);
      expect(result.band, ReadinessBand.ready);
      expect(result.cardioLoadPenalty, 0);
    });

    test('blends muscle recovery, sleep, and HRV against default 60ms baseline',
        () {
      final result = engine.computeDailyReadiness(
        subMuscleStats: {
          'lats': stat('lats', 88),
          'quads': stat('quads', 92),
        },
        snapshots: [
          HealthReadinessSnapshot(
            id: 'snap_today',
            date: DateTime.utc(2026, 6, 15),
            sleep: const SleepSummary(totalHours: 8.0),
            hrv: HrvReading(
              rmssdMs: 75.0,
              recordedAt: DateTime.utc(2026, 6, 15, 6, 30),
            ),
            source: HealthPlatform.manualOnly,
            syncedAt: fixedNow,
          ),
        ],
        cardioSessions: const [],
        now: fixedNow,
      );

      expect(result.hasHealthData, isTrue);
      expect(result.muscleRecoveryComponent, closeTo(90.0, 0.01));
      expect(result.sleepComponent, 100.0);
      expect(result.hrvComponent, 100.0);
      // 0.45 * 90 + 0.30 * 100 + 0.25 * 100 = 95.5 -> 96
      expect(result.score, 96);
      expect(result.band, ReadinessBand.peak);
    });

    test('uses personal 14-day HRV baseline when at least 3 prior readings exist',
        () {
      final snapshots = <HealthReadinessSnapshot>[
        for (var i = 1; i <= 4; i++)
          HealthReadinessSnapshot(
            id: 'hist_$i',
            date: fixedNow.subtract(Duration(days: i)),
            hrv: HrvReading(
              rmssdMs: 90.0,
              recordedAt: fixedNow.subtract(Duration(days: i)),
            ),
            source: HealthPlatform.appleHealth,
            syncedAt: fixedNow.subtract(Duration(days: i)),
          ),
        HealthReadinessSnapshot(
          id: 'today',
          date: fixedNow,
          hrv: HrvReading(rmssdMs: 90.0, recordedAt: fixedNow),
          source: HealthPlatform.appleHealth,
          syncedAt: fixedNow,
        ),
      ];

      final result = engine.computeDailyReadiness(
        subMuscleStats: {'lats': stat('lats', 80)},
        snapshots: snapshots,
        cardioSessions: const [],
        now: fixedNow,
      );

      // Ratio = 90 / 90 = 1.0 -> HRV component = 85
      expect(result.hrvComponent, closeTo(85.0, 0.01));
      // Re-normalized weights: 0.45 muscle + 0.25 hrv
      final expected = ((80.0 * 0.45 + 85.0 * 0.25) / 0.70).round();
      expect(result.score, expected);
    });

    test('drops band to recover on poor sleep and suppressed HRV', () {
      final result = engine.computeDailyReadiness(
        subMuscleStats: {
          'lats': stat('lats', 60),
          'quads': stat('quads', 56),
        },
        snapshots: [
          HealthReadinessSnapshot(
            id: 'bad_night',
            date: fixedNow,
            sleep: const SleepSummary(totalHours: 4.0),
            hrv: HrvReading(rmssdMs: 32.0, recordedAt: fixedNow),
            source: HealthPlatform.manualOnly,
            syncedAt: fixedNow,
          ),
        ],
        cardioSessions: const [],
        now: fixedNow,
      );

      expect(result.score, lessThan(50));
      expect(result.band, ReadinessBand.recover);
      expect(result.sleepComponent!, lessThan(35));
      expect(result.hrvComponent!, lessThan(30));
    });

    test('applies modest penalty for heavy Zone 4/5 cardio in last 24h only',
        () {
      final base = engine.computeDailyReadiness(
        subMuscleStats: {'lats': stat('lats', 90)},
        snapshots: const [],
        cardioSessions: [
          CardioSession(
            id: 'z2_recent',
            startedAt: fixedNow.subtract(const Duration(hours: 6)),
            durationSeconds: 3600,
            modality: CardioModality.cycle,
            zone: CardioZone.zone2Aerobic,
          ),
          CardioSession(
            id: 'old_hiit',
            startedAt: fixedNow.subtract(const Duration(hours: 30)),
            durationSeconds: 2400,
            modality: CardioModality.hiit,
            zone: CardioZone.zone5Hiit,
          ),
        ],
        now: fixedNow,
      );

      expect(base.cardioLoadPenalty, 0);
      expect(base.score, 90);

      final penalized = engine.computeDailyReadiness(
        subMuscleStats: {'lats': stat('lats', 90)},
        snapshots: const [],
        cardioSessions: [
          CardioSession(
            id: 'recent_hiit',
            startedAt: fixedNow.subtract(const Duration(hours: 10)),
            durationSeconds: 1800, // 30 min Z5 -> 10.5 penalty
            modality: CardioModality.hiit,
            zone: CardioZone.zone5Hiit,
          ),
        ],
        now: fixedNow,
      );

      expect(penalized.cardioLoadPenalty, closeTo(10.5, 0.01));
      expect(penalized.score, 80);

      final capped = engine.computeDailyReadiness(
        subMuscleStats: {'lats': stat('lats', 90)},
        snapshots: const [],
        cardioSessions: [
          CardioSession(
            id: 'extreme_hiit',
            startedAt: fixedNow.subtract(const Duration(hours: 3)),
            durationSeconds: 5400, // 90 min Z5 -> capped at 12
            modality: CardioModality.run,
            zone: CardioZone.zone5Hiit,
          ),
        ],
        now: fixedNow,
      );

      expect(capped.cardioLoadPenalty, 12.0);
      expect(capped.score, 78);
    });
  });

  group('computeWeeklyCardioSummary', () {
    test('splits Zone 2 vs HIIT (Z4-5) and filters strictly to rolling 7 days',
        () {
      final sessions = [
        CardioSession(
          id: 'z2_run',
          startedAt: fixedNow.subtract(const Duration(days: 1)),
          durationSeconds: 2400, // 40 min
          modality: CardioModality.run,
          zone: CardioZone.zone2Aerobic,
          distanceKm: 6.5,
          caloriesKcal: 420,
        ),
        CardioSession(
          id: 'z4_row',
          startedAt: fixedNow.subtract(const Duration(days: 3)),
          durationSeconds: 1200, // 20 min
          modality: CardioModality.row,
          zone: CardioZone.zone4Threshold,
          distanceKm: 4.0,
          caloriesKcal: 260,
        ),
        CardioSession(
          id: 'z5_hiit',
          startedAt: fixedNow.subtract(const Duration(days: 5)),
          durationSeconds: 900, // 15 min
          modality: CardioModality.hiit,
          zone: CardioZone.zone5Hiit,
          caloriesKcal: 210,
        ),
        CardioSession(
          id: 'outside_window',
          startedAt: fixedNow.subtract(const Duration(days: 8)),
          durationSeconds: 3600,
          modality: CardioModality.cycle,
          zone: CardioZone.zone2Aerobic,
          distanceKm: 25.0,
          caloriesKcal: 700,
        ),
      ];

      final activities = [
        DailyActivitySummary(
          dayKey: '2026-06-15',
          date: DateTime.utc(2026, 6, 15),
          steps: 10500,
          activeCaloriesKcal: 510,
          stepGoal: 10000,
        ),
        DailyActivitySummary(
          dayKey: '2026-06-12',
          date: DateTime.utc(2026, 6, 12),
          steps: 8000,
          activeCaloriesKcal: 390,
          stepGoal: 10000,
        ),
        DailyActivitySummary(
          dayKey: '2026-06-05',
          date: DateTime.utc(2026, 6, 5), // outside 7d calendar window
          steps: 12000,
          activeCaloriesKcal: 600,
          stepGoal: 10000,
        ),
      ];

      final summary = engine.computeWeeklyCardioSummary(
        sessions: sessions,
        activities: activities,
        now: fixedNow,
      );

      expect(summary.totalSessions, 3);
      expect(summary.totalDurationMinutes, 75);
      expect(summary.zone2Minutes, 40);
      expect(summary.hiitMinutes, 35);
      expect(summary.totalDistanceKm, closeTo(10.5, 0.001));
      expect(summary.totalCaloriesKcal, closeTo(890.0, 0.001));
      expect(summary.weeklySteps, 18500);
      expect(summary.todaySteps, 10500);
      expect(summary.todayStepGoal, 10000);
      expect(summary.isStepGoalMet, isTrue);
      expect(summary.stepProgress, 1.0);
    });
  });

  group('calculateCardioXp', () {
    test('returns 0 for very short sessions and scales with duration & zone',
        () {
      final tiny = CardioSession(
        id: 'tiny',
        startedAt: fixedNow,
        durationSeconds: 180,
        modality: CardioModality.walk,
        zone: CardioZone.zone1Recovery,
      );
      final z2 = CardioSession(
        id: 'z2',
        startedAt: fixedNow,
        durationSeconds: 1800, // 30m
        modality: CardioModality.run,
        zone: CardioZone.zone2Aerobic,
      );
      final z5 = CardioSession(
        id: 'z5',
        startedAt: fixedNow,
        durationSeconds: 1800, // 30m
        modality: CardioModality.hiit,
        zone: CardioZone.zone5Hiit,
      );

      expect(engine.calculateCardioXp(tiny), 0);
      final z2Xp = engine.calculateCardioXp(z2);
      final z5Xp = engine.calculateCardioXp(z5);
      expect(z2Xp, inInclusiveRange(15, 60));
      expect(z5Xp, greaterThan(z2Xp));
    });

    test('applies streak multiplier boost and caps XP against spam', () {
      final ultra = CardioSession(
        id: 'ultra',
        startedAt: fixedNow,
        durationSeconds: 18000, // 300m
        modality: CardioModality.cycle,
        zone: CardioZone.zone5Hiit,
      );
      final moderate = CardioSession(
        id: 'mod',
        startedAt: fixedNow,
        durationSeconds: 1800,
        modality: CardioModality.run,
        zone: CardioZone.zone2Aerobic,
      );

      expect(engine.calculateCardioXp(moderate, streakWeeks: 4),
          greaterThan(engine.calculateCardioXp(moderate, streakWeeks: 0)));
      expect(engine.calculateCardioXp(ultra, streakWeeks: 0), 60);
      expect(engine.calculateCardioXp(ultra, streakWeeks: 10), 75);
    });
  });

  group('formatPace', () {
    test('formats pace accurately in km and mi', () {
      expect(
        ReadinessAndCardioEngine.formatPace(
          distanceKm: 5.0,
          durationSeconds: 1560, // 26:00
          unit: DistanceUnit.km,
        ),
        '5:12 /km',
      );
      expect(
        ReadinessAndCardioEngine.formatPace(
          distanceKm: 5.0,
          durationSeconds: 1560,
          unit: DistanceUnit.mi,
        ),
        '8:22 /mi',
      );
    });

    test('returns placeholder when distance or duration is non-positive', () {
      expect(
        ReadinessAndCardioEngine.formatPace(
          distanceKm: 0,
          durationSeconds: 1200,
          unit: DistanceUnit.km,
        ),
        '--',
      );
      expect(
        ReadinessAndCardioEngine.formatPace(
          distanceKm: 5.0,
          durationSeconds: 0,
          unit: DistanceUnit.mi,
        ),
        '--',
      );
    });
  });
}
