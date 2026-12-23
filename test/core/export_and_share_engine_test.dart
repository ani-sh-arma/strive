import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/export_and_share_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/body_metrics_entities.dart';
import 'package:myoforge/core/domain/entities/cardio_entities.dart';
import 'package:myoforge/core/domain/entities/mastery_entities.dart';
import 'package:myoforge/core/domain/entities/nutrition_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  const engine = ExportAndShareEngine();

  group('ExportAndShareEngine.escapeCsvCell', () {
    test('leaves plain cells untouched and quotes special RFC-4180 chars', () {
      expect(ExportAndShareEngine.escapeCsvCell('Bench Press'), 'Bench Press');
      expect(ExportAndShareEngine.escapeCsvCell('Push, Pull'), '"Push, Pull"');
      expect(
        ExportAndShareEngine.escapeCsvCell('Press "Strict"'),
        '"Press ""Strict"""',
      );
      expect(ExportAndShareEngine.escapeCsvCell('Line 1\nLine 2'), '"Line 1\nLine 2"');
      expect(ExportAndShareEngine.escapeCsvCell('Line 1\rLine 2'), '"Line 1\rLine 2"');
    });
  });

  group('CSV exporters', () {
    test('exportWorkoutsCsv sorts chronologically and formats kg/lb cleanly', () {
      final exercises = [
        const Exercise(
          id: 'bench',
          name: 'Barbell "Flat", Bench',
          movementPattern: MovementPattern.horizontalPush,
          equipment: EquipmentType.barbell,
          muscleWeights: [
            ExerciseMuscleWeight(
              subMuscleId: AnatomyIds.midChest,
              weightFactor: 1.0,
              role: MuscleRole.primary,
            ),
          ],
        ),
        const Exercise(
          id: 'curl',
          name: 'Incline DB Curl',
          movementPattern: MovementPattern.isolation,
          equipment: EquipmentType.dumbbell,
          isUnilateral: true,
          muscleWeights: [
            ExerciseMuscleWeight(
              subMuscleId: AnatomyIds.bicepsLong,
              weightFactor: 1.0,
              role: MuscleRole.primary,
            ),
          ],
        ),
      ];

      final sessions = [
        WorkoutSession(
          id: 's2',
          name: 'Pull\nEvening',
          startedAt: DateTime.utc(2026, 3, 2, 18),
          sets: [
            const LoggedSet(
              id: 'set_b',
              sessionId: 's2',
              exerciseId: 'curl',
              orderIndex: 0,
              setType: SetType.working,
              weightKg: 20.0,
              reps: 10,
              isPerArm: true,
              supersetGroupId: 'ss_1',
              isCompleted: true,
            ),
          ],
        ),
        WorkoutSession(
          id: 's1',
          name: 'Push, Day',
          startedAt: DateTime.utc(2026, 3, 1, 9),
          sets: [
            const LoggedSet(
              id: 'set_a2',
              sessionId: 's1',
              exerciseId: 'bench',
              orderIndex: 1,
              setType: SetType.working,
              weightKg: 100.0,
              reps: 8,
              rpe: 8.5,
              isCompleted: true,
            ),
            const LoggedSet(
              id: 'set_a1',
              sessionId: 's1',
              exerciseId: 'bench',
              orderIndex: 0,
              setType: SetType.warmup,
              weightKg: 60.0,
              reps: 10,
              isCompleted: true,
            ),
          ],
        ),
      ];

      final kgCsv = engine.exportWorkoutsCsv(
        sessions: sessions,
        exercises: exercises,
        weightUnit: WeightUnit.kg,
      );
      final kgLines = kgCsv.split('\n');
      expect(
        kgLines.first,
        'session_id,session_name,started_at,exercise_name,set_type,weight_kg,'
        'display_weight,display_unit,reps,rpe,is_per_arm,superset_group,'
        'is_completed',
      );
      expect(
        kgLines[1],
        's1,"Push, Day",2026-03-01T09:00:00.000Z,"Barbell ""Flat"", Bench",'
        'warmup,60,60,kg,10,,false,,true',
      );
      expect(
        kgLines[2],
        's1,"Push, Day",2026-03-01T09:00:00.000Z,"Barbell ""Flat"", Bench",'
        'working,100,100,kg,8,8.5,false,,true',
      );
      expect(
        kgCsv,
        contains('"Pull\nEvening",2026-03-02T18:00:00.000Z,Incline DB Curl,'
            'working,20,20,kg,10,,true,ss_1,true'),
      );

      final lbCsv = engine.exportWorkoutsCsv(
        sessions: sessions,
        exercises: exercises,
        weightUnit: WeightUnit.lb,
      );
      expect(lbCsv, contains(',100,220.46,lb,8,8.5,'));
      expect(lbCsv, contains(',20,44.09,lb,10,,true,ss_1,true'));
    });

    test('exportNutritionCsv formats kcal and kJ and escapes notes', () {
      final entries = [
        NutritionEntry(
          id: 'n2',
          loggedAt: DateTime.utc(2026, 3, 2, 12),
          mealType: MealType.lunch,
          name: 'Chicken, Rice & Greens',
          caloriesKcal: 650,
          proteinG: 55,
          carbsG: 70,
          fatG: 14,
          fiberG: 6.5,
          notes: 'Extra "chili"',
        ),
        NutritionEntry(
          id: 'n1',
          loggedAt: DateTime.utc(2026, 3, 1, 8),
          mealType: MealType.breakfast,
          name: 'Oats',
          caloriesKcal: 400,
          proteinG: 30,
          carbsG: 55,
          fatG: 7,
        ),
      ];

      final kcalCsv = engine.exportNutritionCsv(
        entries: entries,
        energyUnit: EnergyUnit.kcal,
      );
      final kcalLines = kcalCsv.split('\n');
      expect(kcalLines.length, 3);
      expect(kcalLines[1], startsWith('n1,2026-03-01T08:00:00.000Z,breakfast,Oats,400,400,kcal,'));
      expect(
        kcalLines[2],
        'n2,2026-03-02T12:00:00.000Z,lunch,"Chicken, Rice & Greens",650,650,'
        'kcal,55,70,14,6.5,"Extra ""chili"""',
      );

      final kjCsv = engine.exportNutritionCsv(
        entries: entries,
        energyUnit: EnergyUnit.kj,
      );
      expect(kjCsv, contains(',400,1674,kJ,'));
      expect(kjCsv, contains(',650,2720,kJ,'));
    });

    test('exportBodyWeightCsv formats kg and lb chronologically', () {
      final logs = [
        BodyWeightLog(
          id: 'w2',
          loggedAt: DateTime.utc(2026, 3, 5, 7),
          weightKg: 80.5,
          bodyFatPercent: 14.2,
          notes: 'Post travel, high sodium',
        ),
        BodyWeightLog(
          id: 'w1',
          loggedAt: DateTime.utc(2026, 3, 1, 7),
          weightKg: 80.0,
        ),
      ];

      final kgCsv = engine.exportBodyWeightCsv(
        logs: logs,
        weightUnit: WeightUnit.kg,
      );
      final kgLines = kgCsv.split('\n');
      expect(kgLines.length, 3);
      expect(kgLines[1], 'w1,2026-03-01T07:00:00.000Z,80,80,kg,,');
      expect(
        kgLines[2],
        'w2,2026-03-05T07:00:00.000Z,80.5,80.5,kg,14.2,"Post travel, high sodium"',
      );

      final lbCsv = engine.exportBodyWeightCsv(
        logs: logs,
        weightUnit: WeightUnit.lb,
      );
      expect(lbCsv, contains(',80,176.4,lb,,'));
      expect(lbCsv, contains(',80.5,177.5,lb,14.2,'));
    });

    test('exportCardioCsv formats km/mi and kcal/kJ with nullable values', () {
      final sessions = [
        CardioSession(
          id: 'c2',
          startedAt: DateTime.utc(2026, 3, 4, 17),
          durationSeconds: 1800,
          modality: CardioModality.hiit,
          zone: CardioZone.zone5Hiit,
        ),
        CardioSession(
          id: 'c1',
          startedAt: DateTime.utc(2026, 3, 2, 7),
          durationSeconds: 2400,
          modality: CardioModality.run,
          zone: CardioZone.zone2Aerobic,
          distanceKm: 5.0,
          caloriesKcal: 350.0,
          avgHeartRateBpm: 142,
          notes: 'Easy loop, windy',
        ),
      ];

      final metricCsv = engine.exportCardioCsv(
        sessions: sessions,
        distanceUnit: DistanceUnit.km,
        energyUnit: EnergyUnit.kcal,
      );
      final metricLines = metricCsv.split('\n');
      expect(metricLines.length, 3);
      expect(
        metricLines[1],
        'c1,2026-03-02T07:00:00.000Z,run,zone2Aerobic,2400,5,5,km,350,350,kcal,142,"Easy loop, windy"',
      );
      expect(
        metricLines[2],
        'c2,2026-03-04T17:00:00.000Z,hiit,zone5Hiit,1800,,,km,,,kcal,,',
      );

      final imperialCsv = engine.exportCardioCsv(
        sessions: sessions,
        distanceUnit: DistanceUnit.mi,
        energyUnit: EnergyUnit.kj,
      );
      expect(imperialCsv, contains(',5,3.11,mi,350,1464,kJ,142,'));
    });
  });

  group('CoachShareSummary & share codes', () {
    test('buildCoachShareSummary aggregates rolling 7d stats, gaps, and top 4 mastery', () {
      final now = DateTime.utc(2026, 3, 10, 12);
      final sessions = [
        WorkoutSession(
          id: 'recent',
          name: 'Upper',
          startedAt: now.subtract(const Duration(days: 2)),
          sets: [
            const LoggedSet(
              id: 'r1',
              sessionId: 'recent',
              exerciseId: 'bench',
              orderIndex: 0,
              setType: SetType.working,
              weightKg: 100,
              reps: 5,
              isCompleted: true,
            ),
            const LoggedSet(
              id: 'r2',
              sessionId: 'recent',
              exerciseId: 'bench',
              orderIndex: 1,
              setType: SetType.warmup,
              weightKg: 60,
              reps: 10,
              isCompleted: true,
            ),
            const LoggedSet(
              id: 'r3',
              sessionId: 'recent',
              exerciseId: 'curl',
              orderIndex: 2,
              setType: SetType.working,
              weightKg: 15,
              reps: 10,
              isPerArm: true,
              isCompleted: true,
            ),
          ],
        ),
        WorkoutSession(
          id: 'old',
          name: 'Old Session',
          startedAt: now.subtract(const Duration(days: 10)),
          sets: [
            const LoggedSet(
              id: 'o1',
              sessionId: 'old',
              exerciseId: 'squat',
              orderIndex: 0,
              setType: SetType.working,
              weightKg: 140,
              reps: 5,
              isCompleted: true,
            ),
          ],
        ),
      ];

      final subStats = <String, SubMuscleStats>{
        for (final id in AnatomyIds.allSubMuscles)
          id: SubMuscleStats(
            subMuscleId: id,
            muscleGroupId: AnatomyIds.subMuscleToGroup[id]!,
            effectiveWeeklySets: id == AnatomyIds.rearDelt || id == AnatomyIds.soleus ? 0 : 8,
            directSets: id == AnatomyIds.rearDelt || id == AnatomyIds.soleus ? 0 : 8,
            synergistSets: 0,
            recoveryPercent: 90,
            status: id == AnatomyIds.rearDelt || id == AnatomyIds.soleus
                ? VolumeStatus.zero
                : VolumeStatus.optimal,
            targetWeeklySets: 10,
          ),
      };

      final mastery = <String, MuscleMasteryStats>{
        AnatomyIds.chest: const MuscleMasteryStats(
          muscleId: AnatomyIds.chest,
          level: 8,
          currentXp: 50,
          xpForNextLevel: 200,
          totalXp: 1400,
          progress: 0.25,
          lifetimeEffectiveSets: 140,
        ),
        AnatomyIds.back: const MuscleMasteryStats(
          muscleId: AnatomyIds.back,
          level: 10,
          currentXp: 10,
          xpForNextLevel: 200,
          totalXp: 2100,
          progress: 0.05,
          lifetimeEffectiveSets: 210,
        ),
        AnatomyIds.quads: const MuscleMasteryStats(
          muscleId: AnatomyIds.quads,
          level: 7,
          currentXp: 10,
          xpForNextLevel: 200,
          totalXp: 1100,
          progress: 0.05,
          lifetimeEffectiveSets: 110,
        ),
        AnatomyIds.shoulders: const MuscleMasteryStats(
          muscleId: AnatomyIds.shoulders,
          level: 6,
          currentXp: 10,
          xpForNextLevel: 200,
          totalXp: 900,
          progress: 0.05,
          lifetimeEffectiveSets: 90,
        ),
        AnatomyIds.calves: const MuscleMasteryStats(
          muscleId: AnatomyIds.calves,
          level: 2,
          currentXp: 10,
          xpForNextLevel: 100,
          totalXp: 120,
          progress: 0.1,
          lifetimeEffectiveSets: 12,
        ),
      };

      final summary = engine.buildCoachShareSummary(
        rankProgress: const RankProgress(
          tier: RankTier.gold,
          level: 12,
          currentXp: 200,
          xpForNextLevel: 500,
          totalXp: 5200,
          streakWeeks: 4,
          xpBoostPercent: 10,
        ),
        coverageScore: 86,
        liveBalanceScore: 78,
        sessions: sessions,
        subMuscleStats: subStats,
        imbalanceAlerts: const [
          ImbalanceAlert(
            id: 'push_pull',
            title: 'Push dominates Pull',
            description: 'Desc',
            recommendation: 'Add rows',
            severity: ImbalanceSeverity.moderate,
            dominantLabel: 'Push',
            laggingLabel: 'Pull',
            dominantSets: 18,
            laggingSets: 10,
            ratio: 1.8,
            laggingSubMuscleIds: [AnatomyIds.midBack],
          ),
        ],
        muscleGroupMastery: mastery,
        dailyReadinessScore: 84,
        proteinStreakDays: 6,
        latestWeightKg: 78.4,
        now: now,
      );

      expect(summary.weeklyWorkingSets, 2);
      expect(summary.weeklyVolumeKg, 800.0); // 100*5 + 15*10*2
      expect(summary.zeroSetSubMuscles, ['Rear Delt', 'Soleus']);
      expect(summary.imbalanceHeadlines, ['Push dominates Pull']);
      expect(
        summary.topMasteryGroups.keys.toList(),
        ['Back', 'Chest', 'Quads', 'Shoulders'],
      );
      expect(summary.topMasteryGroups['Back'], 10);
      expect(summary.dailyReadinessScore, 84);
      expect(summary.proteinStreakDays, 6);
      expect(summary.latestWeightKg, 78.4);

      final code = engine.encodeShareCode(summary);
      expect(code, startsWith('strive://share/v1/'));
      final decoded = engine.decodeShareCode(code);
      expect(decoded, summary);

      final reportKg = engine.formatCoachMarkdownReport(
        summary: summary,
        preferences: UserPreferences.defaults,
      );
      expect(reportKg, contains('# STRIVE Coach Report (2026-03-10)'));
      expect(reportKg, contains('800 kg'));
      expect(reportKg, contains('78.4 kg'));
      expect(reportKg, contains('Rear Delt, Soleus'));
      expect(reportKg, contains('Push dominates Pull'));

      final reportLb = engine.formatCoachMarkdownReport(
        summary: summary,
        preferences: UserPreferences.defaults.copyWith(weightUnit: WeightUnit.lb),
      );
      expect(reportLb, contains('1,764 lb'));
      expect(reportLb, contains('172.8 lb'));
    });

    test('decodeShareCode rejects invalid prefixes, base64, and JSON payloads', () {
      expect(
        () => engine.decodeShareCode('https://example.com/share'),
        throwsFormatException,
      );
      expect(
        () => engine.decodeShareCode('strive://share/v1/'),
        throwsFormatException,
      );
      expect(
        () => engine.decodeShareCode('strive://share/v1/!!!not-base64!!!'),
        throwsFormatException,
      );

      final badJsonCode =
          'strive://share/v1/${base64UrlEncode(utf8.encode('{bad json'))}';
      expect(() => engine.decodeShareCode(badJsonCode), throwsFormatException);

      final arrayJsonCode =
          'strive://share/v1/${base64UrlEncode(utf8.encode('[1,2,3]'))}';
      expect(() => engine.decodeShareCode(arrayJsonCode), throwsFormatException);

      final emptyObjCode =
          'strive://share/v1/${base64UrlEncode(utf8.encode('{}'))}';
      expect(() => engine.decodeShareCode(emptyObjCode), throwsFormatException);

      // Wrong runtime field types must throw FormatException (never TypeError).
      final badTypesCode =
          'strive://share/v1/${base64UrlEncode(utf8.encode('{"rankTierName":123,"level":"abc","generatedAt":999}'))}';
      expect(() => engine.decodeShareCode(badTypesCode), throwsFormatException);

      final badDateCode =
          'strive://share/v1/${base64UrlEncode(utf8.encode('{"rankTierName":"Gold","level":5,"generatedAt":"not-a-date"}'))}';
      expect(() => engine.decodeShareCode(badDateCode), throwsFormatException);

      // CSV formula prefixes are neutralized on free-text cells (CWE-1236).
      expect(
        ExportAndShareEngine.escapeCsvCell('=SUM(A1:A2)', sanitizeFormula: true),
        "'=SUM(A1:A2)",
      );
      expect(
        ExportAndShareEngine.escapeCsvCell('@CMD,test', sanitizeFormula: true),
        '"\'@CMD,test"',
      );
    });
  });
}
