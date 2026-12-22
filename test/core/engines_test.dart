import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/imbalance_analyzer.dart';
import 'package:myoforge/core/domain/engines/muscle_audit_engine.dart';
import 'package:myoforge/core/domain/engines/muscle_volume_engine.dart';
import 'package:myoforge/core/domain/engines/recovery_engine.dart';
import 'package:myoforge/core/domain/engines/unit_converter.dart';
import 'package:myoforge/core/domain/engines/xp_rank_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/anatomy_entities.dart';
import 'package:myoforge/core/domain/entities/preferences_entities.dart';
import 'package:myoforge/core/domain/entities/workout_entities.dart';

void main() {
  group('UnitConverter', () {
    test('weight conversions and formatting', () {
      expect(UnitConverter.kgToLb(100), closeTo(220.46226, 0.001));
      expect(
        UnitConverter.lbToKg(UnitConverter.kgToLb(82.5)),
        closeTo(82.5, 0.0001),
      );
      expect(UnitConverter.fromCanonicalKg(60, WeightUnit.kg), 60);
      expect(
        UnitConverter.toCanonicalKg(132.277, WeightUnit.lb),
        closeTo(60, 0.01),
      );
      expect(UnitConverter.formatWeight(100, WeightUnit.kg), '100 kg');
      expect(UnitConverter.formatWeight(82.5, WeightUnit.kg), '82.5 kg');
      expect(
        UnitConverter.formatWeight(100, WeightUnit.lb, decimals: 1),
        '220.5 lb',
      );
      expect(
        UnitConverter.formatWeight(60, WeightUnit.kg, includeUnit: false),
        '60',
      );
      expect(UnitConverter.formatVolume(12450, WeightUnit.kg), '12,450 kg');
      expect(
        UnitConverter.formatVolume(12450, WeightUnit.kg, compact: true),
        '12.4k kg',
      );
      expect(
        UnitConverter.formatVolume(12460, WeightUnit.kg, compact: true),
        '12.5k kg',
      );
      expect(
        UnitConverter.formatVolume(12450, WeightUnit.lb, compact: true),
        '27.4k lb',
      );
    });

    test('distance conversions and formatting', () {
      expect(UnitConverter.kmToMi(10), closeTo(6.2137, 0.001));
      expect(
        UnitConverter.miToKm(UnitConverter.kmToMi(5.5)),
        closeTo(5.5, 0.0001),
      );
      expect(
        UnitConverter.fromCanonicalKm(5, DistanceUnit.km),
        5,
      );
      expect(
        UnitConverter.toCanonicalKm(3.10686, DistanceUnit.mi),
        closeTo(5, 0.01),
      );
      expect(UnitConverter.formatDistance(10, DistanceUnit.km), '10 km');
      expect(
        UnitConverter.formatDistance(10, DistanceUnit.mi, decimals: 2),
        '6.21 mi',
      );
    });

    test('body length conversions and formatting', () {
      expect(UnitConverter.cmToIn(100), closeTo(39.3701, 0.001));
      expect(
        UnitConverter.inToCm(UnitConverter.cmToIn(40)),
        closeTo(40, 0.0001),
      );
      expect(
        UnitConverter.fromCanonicalCm(38, BodyLengthUnit.cm),
        38,
      );
      expect(
        UnitConverter.toCanonicalCm(15, BodyLengthUnit.inch),
        closeTo(38.1, 0.01),
      );
      expect(UnitConverter.formatBodyLength(40, BodyLengthUnit.cm), '40 cm');
      expect(
        UnitConverter.formatBodyLength(40, BodyLengthUnit.inch),
        '15.7 in',
      );
    });

    test('height conversions and formatting', () {
      final fi = UnitConverter.cmToFeetInches(180);
      expect(fi.feet, 5);
      expect(fi.inches, 11);
      expect(
        UnitConverter.feetInchesToCm(feet: 5, inches: 11),
        closeTo(180.34, 0.1),
      );
      expect(UnitConverter.formatHeight(180, HeightUnit.cm), '180 cm');
      expect(UnitConverter.formatHeight(180, HeightUnit.ftIn), "5'11\"");
    });

    test('energy conversions and formatting', () {
      expect(UnitConverter.kcalToKj(500), closeTo(2092, 0.1));
      expect(
        UnitConverter.kjToKcal(UnitConverter.kcalToKj(2200)),
        closeTo(2200, 0.001),
      );
      expect(
        UnitConverter.fromCanonicalKcal(2000, EnergyUnit.kcal),
        2000,
      );
      expect(
        UnitConverter.toCanonicalKcal(4184, EnergyUnit.kj),
        closeTo(1000, 0.01),
      );
      expect(UnitConverter.formatEnergy(2400, EnergyUnit.kcal), '2,400 kcal');
      expect(UnitConverter.formatEnergy(1000, EnergyUnit.kj), '4,184 kJ');
    });

    test('duration and set count formatting', () {
      expect(UnitConverter.formatDuration(const Duration(seconds: 95)), '1:35');
      expect(
        UnitConverter.formatDuration(const Duration(hours: 1, minutes: 5)),
        '1h 05m',
      );
      expect(
        UnitConverter.formatDuration(const Duration(seconds: -10)),
        '0:00',
      );
      expect(UnitConverter.formatSetCount(10.0), '10');
      expect(UnitConverter.formatSetCount(10.5), '10.5');
    });
  });

  group('MuscleVolumeEngine', () {
    const engine = MuscleVolumeEngine();
    final now = DateTime.utc(2026, 12, 22, 12);

    const bench = Exercise(
      id: 'bench',
      name: 'Flat Bench',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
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

    const subMuscles = [
      SubMuscle(
        id: AnatomyIds.midChest,
        muscleGroupId: AnatomyIds.chest,
        name: 'Mid Chest',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 60,
        isFrontSide: true,
        isBackSide: false,
      ),
      SubMuscle(
        id: AnatomyIds.frontDelt,
        muscleGroupId: AnatomyIds.shoulders,
        name: 'Front Delt',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 48,
        isFrontSide: true,
        isBackSide: false,
      ),
      SubMuscle(
        id: AnatomyIds.tricepsLatMed,
        muscleGroupId: AnatomyIds.triceps,
        name: 'Triceps (Lat/Med)',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 60,
        isFrontSide: false,
        isBackSide: true,
      ),
    ];

    LoggedSet makeSet({
      required String id,
      required DateTime at,
      SetType type = SetType.working,
      bool completed = true,
      double? rpe = 8.0,
    }) {
      return LoggedSet(
        id: id,
        sessionId: 's1',
        exerciseId: 'bench',
        orderIndex: 0,
        setType: type,
        weightKg: 80,
        reps: 10,
        rpe: rpe,
        isCompleted: completed,
        completedAt: at,
      );
    }

    test('computes fractional vs directOnly and excludes warmups/incomplete', () {
      final session = WorkoutSession(
        id: 's1',
        name: 'Push Day',
        startedAt: now.subtract(const Duration(days: 1)),
        endedAt: now.subtract(const Duration(days: 1)),
        sets: [
          // Should be ignored: warmup
          makeSet(
            id: 'warmup',
            at: now.subtract(const Duration(days: 1)),
            type: SetType.warmup,
          ),
          // Should be ignored: incomplete
          makeSet(
            id: 'incomplete',
            at: now.subtract(const Duration(days: 1)),
            completed: false,
          ),
          // 6 working/failure sets counted
          for (var i = 0; i < 6; i++)
            makeSet(
              id: 'w$i',
              at: now.subtract(const Duration(days: 1)),
              type: i == 5 ? SetType.failure : SetType.working,
            ),
        ],
      );

      final fractional = engine.computeSubMuscleStats(
        sessions: [session],
        exercises: const [bench],
        subMuscles: subMuscles,
        window: HeatmapTimeWindow.thisWeek,
        countingMode: VolumeCountingMode.fractional,
        now: now,
      );

      expect(fractional.length, AnatomyIds.allSubMuscles.length);
      expect(fractional[AnatomyIds.midChest]!.effectiveWeeklySets, 6.0);
      expect(fractional[AnatomyIds.midChest]!.directSets, 6.0);
      expect(fractional[AnatomyIds.midChest]!.synergistSets, 0.0);
      expect(fractional[AnatomyIds.midChest]!.status, VolumeStatus.optimal);

      expect(fractional[AnatomyIds.frontDelt]!.effectiveWeeklySets, 3.0);
      expect(fractional[AnatomyIds.frontDelt]!.directSets, 0.0);
      expect(fractional[AnatomyIds.frontDelt]!.synergistSets, 3.0);
      expect(fractional[AnatomyIds.frontDelt]!.status, VolumeStatus.low);

      expect(fractional[AnatomyIds.rearDelt]!.effectiveWeeklySets, 0.0);
      expect(fractional[AnatomyIds.rearDelt]!.status, VolumeStatus.zero);

      final directOnly = engine.computeSubMuscleStats(
        sessions: [session],
        exercises: const [bench],
        subMuscles: subMuscles,
        window: HeatmapTimeWindow.thisWeek,
        countingMode: VolumeCountingMode.directOnly,
        now: now,
      );

      expect(directOnly[AnatomyIds.midChest]!.effectiveWeeklySets, 6.0);
      expect(directOnly[AnatomyIds.frontDelt]!.effectiveWeeklySets, 0.0);
      expect(directOnly[AnatomyIds.frontDelt]!.status, VolumeStatus.zero);
    });

    test('averages weekly sets over 30-day window and aggregates 11 groups', () {
      final s1 = WorkoutSession(
        id: 's1',
        name: 'Older',
        startedAt: now.subtract(const Duration(days: 20)),
        endedAt: now.subtract(const Duration(days: 20)),
        sets: [
          for (var i = 0; i < 10; i++)
            makeSet(id: 'a$i', at: now.subtract(const Duration(days: 20))),
        ],
      );
      final s2 = WorkoutSession(
        id: 's2',
        name: 'Recent',
        startedAt: now.subtract(const Duration(days: 2)),
        endedAt: now.subtract(const Duration(days: 2)),
        sets: [
          for (var i = 0; i < 5; i++)
            makeSet(id: 'b$i', at: now.subtract(const Duration(days: 2))),
        ],
      );

      final stats30 = engine.computeSubMuscleStats(
        sessions: [s1, s2],
        exercises: const [bench],
        subMuscles: subMuscles,
        window: HeatmapTimeWindow.past30Days,
        now: now,
      );

      // 15 sets / (30 / 7 weeks) = 3.5 weekly sets.
      expect(stats30[AnatomyIds.midChest]!.effectiveWeeklySets, 3.5);
      expect(stats30[AnatomyIds.frontDelt]!.effectiveWeeklySets, 1.8);

      final groupStats = engine.computeMuscleGroupStats(subMuscleStats: stats30);
      expect(groupStats.length, AnatomyIds.allGroups.length);
      final chest =
          groupStats.firstWhere((g) => g.muscleGroupId == AnatomyIds.chest);
      expect(chest.effectiveWeeklySets, 3.5);
      expect(chest.zeroSetSubMuscleCount, 2);
    });

    test('classifies volume bands accurately', () {
      expect(
        MuscleVolumeEngine.classifyVolume(
          effectiveWeeklySets: 0,
          minSets: 6,
          maxSets: 14,
        ),
        VolumeStatus.zero,
      );
      expect(
        MuscleVolumeEngine.classifyVolume(
          effectiveWeeklySets: 5.5,
          minSets: 6,
          maxSets: 14,
        ),
        VolumeStatus.low,
      );
      expect(
        MuscleVolumeEngine.classifyVolume(
          effectiveWeeklySets: 10,
          minSets: 6,
          maxSets: 14,
        ),
        VolumeStatus.optimal,
      );
      expect(
        MuscleVolumeEngine.classifyVolume(
          effectiveWeeklySets: 16,
          minSets: 6,
          maxSets: 14,
        ),
        VolumeStatus.high,
      );
    });
  });

  group('RecoveryEngine', () {
    const engine = RecoveryEngine();
    final now = DateTime.utc(2026, 12, 22, 12);

    const exercise = Exercise(
      id: 'curl',
      name: 'Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        ExerciseMuscleWeight(
          subMuscleId: AnatomyIds.bicepsLong,
          weightFactor: 1.0,
          role: MuscleRole.primary,
        ),
        ExerciseMuscleWeight(
          subMuscleId: AnatomyIds.forearmFlexors,
          weightFactor: 0.5,
          role: MuscleRole.secondary,
        ),
      ],
    );

    const subMuscles = [
      SubMuscle(
        id: AnatomyIds.bicepsLong,
        muscleGroupId: AnatomyIds.biceps,
        name: 'Biceps Long',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 60,
        isFrontSide: true,
        isBackSide: false,
      ),
      SubMuscle(
        id: AnatomyIds.forearmFlexors,
        muscleGroupId: AnatomyIds.forearms,
        name: 'Forearm Flexors',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 48,
        isFrontSide: true,
        isBackSide: false,
      ),
    ];

    test('decays fatigue over time and ignores warmups', () {
      final session = WorkoutSession(
        id: 's1',
        name: 'Arms',
        startedAt: now.subtract(const Duration(hours: 2)),
        endedAt: now.subtract(const Duration(hours: 2)),
        sets: [
          for (var i = 0; i < 4; i++)
            LoggedSet(
              id: 'set_$i',
              sessionId: 's1',
              exerciseId: 'curl',
              orderIndex: i,
              setType: SetType.failure,
              weightKg: 14,
              reps: 10,
              rpe: 9.5,
              isCompleted: true,
              completedAt: now.subtract(const Duration(hours: 2)),
            ),
          LoggedSet(
            id: 'warmup',
            sessionId: 's1',
            exerciseId: 'curl',
            orderIndex: 4,
            setType: SetType.warmup,
            weightKg: 8,
            reps: 12,
            isCompleted: true,
            completedAt: now.subtract(const Duration(hours: 1)),
          ),
        ],
      );

      final rightAfter = engine.computeRecoveryBySubMuscle(
        sessions: [session],
        exercises: const [exercise],
        subMuscles: subMuscles,
        now: now,
      );
      final later = engine.computeRecoveryBySubMuscle(
        sessions: [session],
        exercises: const [exercise],
        subMuscles: subMuscles,
        now: now.add(const Duration(hours: 60)),
      );
      final directOnly = engine.computeRecoveryBySubMuscle(
        sessions: [session],
        exercises: const [exercise],
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.directOnly,
        now: now,
      );

      expect(rightAfter[AnatomyIds.bicepsLong]!, lessThan(40));
      expect(rightAfter[AnatomyIds.quads] ?? 100.0, 100.0);
      expect(rightAfter[AnatomyIds.vastusLateralis]!, 100.0);
      expect(rightAfter[AnatomyIds.forearmFlexors]!, lessThan(100.0));
      expect(directOnly[AnatomyIds.forearmFlexors]!, 100.0);
      expect(later[AnatomyIds.bicepsLong]!, greaterThan(90.0));
    });
  });

  group('ImbalanceAnalyzer', () {
    const analyzer = ImbalanceAnalyzer();

    Map<String, SubMuscleStats> buildMap(Map<String, double> setsBySub) {
      return {
        for (final id in AnatomyIds.allSubMuscles)
          id: SubMuscleStats(
            subMuscleId: id,
            muscleGroupId: AnatomyIds.subMuscleToGroup[id]!,
            effectiveWeeklySets: setsBySub[id] ?? 0.0,
            directSets: setsBySub[id] ?? 0.0,
            synergistSets: 0.0,
            recoveryPercent: 100.0,
            status: (setsBySub[id] ?? 0.0) > 0
                ? VolumeStatus.optimal
                : VolumeStatus.zero,
            targetWeeklySets: 10,
          ),
      };
    }

    test('returns empty list when volume ratios are balanced', () {
      final stats = buildMap({
        AnatomyIds.rectusFemoris: 3,
        AnatomyIds.vastusLateralis: 4,
        AnatomyIds.vastusMedialis: 3,
        AnatomyIds.hamstringsOuter: 5,
        AnatomyIds.hamstringsInner: 4,
        AnatomyIds.upperChest: 4,
        AnatomyIds.midChest: 4,
        AnatomyIds.lowerChest: 3,
        AnatomyIds.frontDelt: 4,
        AnatomyIds.sideDelt: 4,
        AnatomyIds.rearDelt: 4,
        AnatomyIds.lats: 6,
        AnatomyIds.midBack: 6,
        AnatomyIds.upperTraps: 4,
        AnatomyIds.bicepsLong: 4,
        AnatomyIds.bicepsShort: 4,
        AnatomyIds.brachialis: 3,
        AnatomyIds.tricepsLong: 4,
        AnatomyIds.tricepsLatMed: 4,
        AnatomyIds.gastrocnemius: 4,
        AnatomyIds.soleus: 4,
      });

      expect(analyzer.analyze(stats), isEmpty);
    });

    test('detects all 6 structural imbalance ratios and sorts by severity', () {
      final stats = buildMap({
        // 1. Quad : Ham = 12 : 0 -> high (∞)
        AnatomyIds.vastusLateralis: 12,
        // 2. Push : Pull = 21 : 6 -> high
        AnatomyIds.midChest: 10,
        AnatomyIds.frontDelt: 6,
        AnatomyIds.tricepsLatMed: 5,
        // 3. Front+Side : Rear = 10 : 0 -> high
        AnatomyIds.sideDelt: 4,
        // 4. Mid+Lower : Upper chest = 10 : 2 -> high
        AnatomyIds.upperChest: 2,
        // 5. Lats : Mid back = 6 : 2 -> mild/moderate (3.0)
        AnatomyIds.lats: 6,
        AnatomyIds.midBack: 2,
        // 6. Gastroc : Soleus = 6 : 2 -> moderate (3.0)
        AnatomyIds.gastrocnemius: 6,
        AnatomyIds.soleus: 2,
      });

      final alerts = analyzer.analyze(stats);
      final ids = alerts.map((a) => a.id).toSet();
      expect(
        ids,
        containsAll([
          'quad_to_hamstring',
          'push_to_pull',
          'delt_front_to_rear',
          'chest_lower_to_upper',
          'pull_vertical_to_horizontal',
          'calf_gastroc_to_soleus',
        ]),
      );

      final quadAlert =
          alerts.firstWhere((a) => a.id == 'quad_to_hamstring');
      expect(quadAlert.ratio.isInfinite, isTrue);
      expect(quadAlert.severity, ImbalanceSeverity.high);

      // Ensure descending severity sort order.
      for (var i = 1; i < alerts.length; i++) {
        expect(
          alerts[i - 1].severity.index,
          greaterThanOrEqualTo(alerts[i].severity.index),
        );
      }
    });
  });

  group('MuscleAuditEngine', () {
    const auditEngine = MuscleAuditEngine();

    const bench = Exercise(
      id: 'bench',
      name: 'Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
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
      ],
    );

    const subMuscles = [
      SubMuscle(
        id: AnatomyIds.midChest,
        muscleGroupId: AnatomyIds.chest,
        name: 'Mid Chest',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 60,
        isFrontSide: true,
        isBackSide: false,
      ),
      SubMuscle(
        id: AnatomyIds.frontDelt,
        muscleGroupId: AnatomyIds.shoulders,
        name: 'Front Delt',
        functionCue: '',
        defaultWeeklyMinSets: 6,
        defaultWeeklyMaxSets: 12,
        recoveryHoursBase: 48,
        isFrontSide: true,
        isBackSide: false,
      ),
    ];

    test('empty routine flags all 28 sub-muscles as zero and scores 0', () {
      final gaps = auditEngine.auditRoutines(
        routines: const [],
        exercises: const [bench],
        subMuscles: subMuscles,
      );
      expect(gaps.length, AnatomyIds.allSubMuscles.length);
      expect(gaps.every((g) => g.status == VolumeStatus.zero), isTrue);

      final midChestGap =
          gaps.firstWhere((g) => g.subMuscleId == AnatomyIds.midChest);
      expect(midChestGap.recommendedExerciseIds, contains('bench'));

      final score = auditEngine.computeCoverageScore(
        routines: const [],
        exercises: const [bench],
        subMuscles: subMuscles,
      );
      expect(score, 0);
    });

    test('fractional vs directOnly affects gap status and coverage score', () {
      const routine = WorkoutRoutine(
        id: 'r1',
        name: 'Chest Only',
        exercises: [
          RoutineExercise(
            exerciseId: 'bench',
            orderIndex: 0,
            targetSets: 8,
          ),
        ],
      );

      final fractionalGaps = auditEngine.auditRoutines(
        routines: const [routine],
        exercises: const [bench],
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.fractional,
      );
      expect(
        fractionalGaps.any((g) => g.subMuscleId == AnatomyIds.midChest),
        isFalse,
      );
      final deltFractional = fractionalGaps
          .firstWhere((g) => g.subMuscleId == AnatomyIds.frontDelt);
      expect(deltFractional.status, VolumeStatus.low);
      expect(deltFractional.plannedWeeklySets, 4.0);

      final directGaps = auditEngine.auditRoutines(
        routines: const [routine],
        exercises: const [bench],
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.directOnly,
      );
      final deltDirect =
          directGaps.firstWhere((g) => g.subMuscleId == AnatomyIds.frontDelt);
      expect(deltDirect.status, VolumeStatus.zero);
      expect(deltDirect.plannedWeeklySets, 0.0);

      final scoreFrac = auditEngine.computeCoverageScore(
        routines: const [routine],
        exercises: const [bench],
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.fractional,
      );
      final scoreDirect = auditEngine.computeCoverageScore(
        routines: const [routine],
        exercises: const [bench],
        subMuscles: subMuscles,
        countingMode: VolumeCountingMode.directOnly,
      );
      expect(scoreFrac, greaterThan(scoreDirect));
    });
  });

  group('XpRankEngine', () {
    const engine = XpRankEngine();

    test('streak boost scales by +5% per week and caps at +25%', () {
      expect(engine.streakBoostPercent(0), 0);
      expect(engine.streakBoostPercent(1), 5);
      expect(engine.streakBoostPercent(3), 15);
      expect(engine.streakBoostPercent(5), 25);
      expect(engine.streakBoostPercent(12), 25);
    });

    test('calculates set, session, and zero-gap XP with streak multipliers', () {
      const warmup = LoggedSet(
        id: 'w',
        sessionId: 's',
        exerciseId: 'ex',
        orderIndex: 0,
        setType: SetType.warmup,
        weightKg: 40,
        reps: 10,
        isCompleted: true,
      );
      const working = LoggedSet(
        id: 'a',
        sessionId: 's',
        exerciseId: 'ex',
        orderIndex: 1,
        setType: SetType.working,
        weightKg: 80,
        reps: 8,
        rpe: 8.0,
        isCompleted: true,
      );
      const failureHighRpe = LoggedSet(
        id: 'b',
        sessionId: 's',
        exerciseId: 'ex',
        orderIndex: 2,
        setType: SetType.failure,
        weightKg: 80,
        reps: 10,
        rpe: 9.5,
        isCompleted: true,
      );
      const dropset = LoggedSet(
        id: 'c',
        sessionId: 's',
        exerciseId: 'ex',
        orderIndex: 3,
        setType: SetType.dropset,
        weightKg: 60,
        reps: 12,
        rpe: 8.0,
        isCompleted: true,
      );

      expect(engine.calculateSetXp(warmup), 0);
      expect(engine.calculateSetXp(working), 15);
      expect(engine.calculateSetXp(failureHighRpe), 23); // 15 + 5 + 3
      expect(engine.calculateSetXp(dropset), 19); // 15 + 4
      expect(engine.calculateSetXp(working, streakWeeks: 4), 18); // 15 * 1.2

      final session = WorkoutSession(
        id: 's',
        name: 'Upper',
        startedAt: DateTime.utc(2026, 12, 22, 10),
        endedAt: DateTime.utc(2026, 12, 22, 11),
        sets: const [warmup, working, failureHighRpe, dropset],
      );

      expect(
        engine.calculateSessionXp(session, prCount: 1, streakWeeks: 0),
        15 + 23 + 19 + 60 + 100,
      );
      expect(engine.calculateZeroGapBonus(streakWeeks: 5), 313); // 250 * 1.25
    });

    test('computes consecutive weekly streak accurately', () {
      final now = DateTime.utc(2026, 12, 23, 12); // Wednesday
      WorkoutSession makeSession(DateTime date, {bool hasSets = true}) =>
          WorkoutSession(
            id: date.toIso8601String(),
            name: 'S',
            startedAt: date,
            endedAt: date,
            sets: hasSets
                ? const [
                    LoggedSet(
                      id: 'x',
                      sessionId: 's',
                      exerciseId: 'e',
                      orderIndex: 0,
                      setType: SetType.working,
                      weightKg: 50,
                      reps: 10,
                      isCompleted: true,
                    ),
                  ]
                : const [],
          );

      expect(engine.computeStreakWeeks(const [], now: now), 0);

      // Last week + 2 weeks ago + 3 weeks ago (current week still in progress).
      final streak = engine.computeStreakWeeks(
        [
          makeSession(now.subtract(const Duration(days: 7))),
          makeSession(now.subtract(const Duration(days: 14))),
          makeSession(now.subtract(const Duration(days: 21))),
          // Gap at 28 days ago
          makeSession(now.subtract(const Duration(days: 35))),
        ],
        now: now,
      );
      expect(streak, 3);
    });

    test('resolves all rank tiers from Bronze through Apex', () {
      expect(
        engine.computeRankProgress(totalXp: 0, streakWeeks: 0).tier,
        RankTier.bronze,
      );
      expect(
        engine.computeRankProgress(totalXp: 1500, streakWeeks: 1).tier,
        RankTier.silver,
      );
      expect(
        engine.computeRankProgress(totalXp: 4500, streakWeeks: 2).tier,
        RankTier.gold,
      );
      expect(
        engine.computeRankProgress(totalXp: 9500, streakWeeks: 3).tier,
        RankTier.platinum,
      );
      expect(
        engine.computeRankProgress(totalXp: 17500, streakWeeks: 4).tier,
        RankTier.diamond,
      );
      expect(
        engine.computeRankProgress(totalXp: 30000, streakWeeks: 5).tier,
        RankTier.obsidian,
      );
      final apex = engine.computeRankProgress(totalXp: 52000, streakWeeks: 8);
      expect(apex.tier, RankTier.apex);
      expect(apex.nextTier, isNull);
      expect(apex.xpBoostPercent, 25);
      expect(apex.xpMultiplier, closeTo(1.25, 0.0001));
    });
  });
}
