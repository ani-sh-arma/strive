import 'package:flutter_test/flutter_test.dart';
import 'package:myoforge/core/domain/anatomy_ids.dart';
import 'package:myoforge/core/domain/engines/mobility_engine.dart';
import 'package:myoforge/core/domain/entities/analytics_entities.dart';
import 'package:myoforge/core/domain/entities/mobility_entities.dart';

void main() {
  const engine = MobilityEngine();
  final fixedNow = DateTime.utc(2026, 6, 15, 12, 0);

  group('MobilityEngine.defaultDrills coverage', () {
    test('has at least 16 unique drills with valid durations and cues', () {
      expect(MobilityEngine.defaultDrills.length, greaterThanOrEqualTo(16));
      final ids = <String>{};
      for (final drill in MobilityEngine.defaultDrills) {
        expect(ids.add(drill.id), isTrue, reason: 'Duplicate ID: ${drill.id}');
        expect(drill.durationSeconds, greaterThan(0));
        expect(drill.cues.trim(), isNotEmpty);
        expect(drill.targetMuscleGroupIds, isNotEmpty);
        expect(drill.targetJoints, isNotEmpty);
      }
    });

    test('covers all 6 canonical ImbalanceAnalyzer alert IDs', () {
      const imbalanceIds = [
        'quad_to_hamstring',
        'push_to_pull',
        'delt_front_to_rear',
        'chest_lower_to_upper',
        'pull_vertical_to_horizontal',
        'calf_gastroc_to_soleus',
      ];
      for (final id in imbalanceIds) {
        expect(
          MobilityEngine.drillsForImbalance(id),
          isNotEmpty,
          reason: 'No curated drill addresses imbalance ID "$id"',
        );
      }
    });

    test('covers all 7 JointArea values', () {
      for (final joint in JointArea.values) {
        expect(
          MobilityEngine.drillsForJoint(joint),
          isNotEmpty,
          reason: 'No curated drill targets joint "${joint.name}"',
        );
      }
    });

    test('covers all 11 canonical AnatomyIds.allGroups', () {
      final coveredGroups = {
        for (final drill in MobilityEngine.defaultDrills)
          ...drill.targetMuscleGroupIds,
      };
      for (final group in AnatomyIds.allGroups) {
        expect(
          coveredGroups,
          contains(group),
          reason: 'No curated drill targets muscle group "$group"',
        );
      }
    });
  });

  group('MobilityEngine.computeRampUpSets', () {
    test('returns empty list for zero or negative working weight', () {
      expect(engine.computeRampUpSets(workingWeightKg: 0), isEmpty);
      expect(engine.computeRampUpSets(workingWeightKg: -20), isEmpty);
      expect(engine.computeRampUpSets(workingWeightKg: double.nan), isEmpty);
    });

    test('rounds light weight (30 kg) to nearest 1 kg with 2 steps', () {
      final sets = engine.computeRampUpSets(workingWeightKg: 30);
      expect(sets, hasLength(2));
      expect(sets[0].stepNumber, 1);
      expect(sets[0].percentOfWorkingWeight, 0.50);
      expect(sets[0].weightKg, 15.0);
      expect(sets[0].reps, 8);
      expect(sets[0].restSeconds, 60);

      expect(sets[1].stepNumber, 2);
      expect(sets[1].percentOfWorkingWeight, 0.75);
      expect(sets[1].weightKg, 23.0);
      expect(sets[1].reps, 3);
      expect(sets[1].restSeconds, 90);
    });

    test('enforces 20 kg minimum and 2.5 kg increments at 40 kg+', () {
      final sets = engine.computeRampUpSets(workingWeightKg: 42);
      expect(sets, hasLength(2));
      expect(sets[0].weightKg, 20.0);
      expect(sets[1].weightKg, 32.5);
    });

    test('includes heavy potentiation single at 100 kg compound', () {
      final sets = engine.computeRampUpSets(
        workingWeightKg: 100,
        isHeavyCompound: true,
      );
      expect(sets, hasLength(3));
      expect(sets[0].weightKg, 50.0);
      expect(sets[0].reps, 8);
      expect(sets[1].weightKg, 75.0);
      expect(sets[1].reps, 3);
      expect(sets[2].stepNumber, 3);
      expect(sets[2].percentOfWorkingWeight, 0.88);
      expect(sets[2].weightKg, 87.5);
      expect(sets[2].reps, 1);
      expect(sets[2].restSeconds, 120);
    });

    test('omits heavy potentiation single when isHeavyCompound is false', () {
      final sets = engine.computeRampUpSets(
        workingWeightKg: 100,
        isHeavyCompound: false,
      );
      expect(sets, hasLength(2));
    });
  });

  group('MobilityEngine.generateWarmupProtocol', () {
    test('prioritizes corrective drills for active imbalances', () {
      const alert = ImbalanceAlert(
        id: 'quad_to_hamstring',
        title: 'Quad-dominant lower body',
        description: 'Quads outpace hamstrings',
        recommendation: 'Add leg curls and RDLs',
        severity: ImbalanceSeverity.high,
        dominantLabel: 'Quads',
        laggingLabel: 'Hamstrings',
        dominantSets: 12,
        laggingSets: 2,
        ratio: 6.0,
        laggingSubMuscleIds: [AnatomyIds.hamstringsOuter],
      );

      final protocol = engine.generateWarmupProtocol(
        targetMuscleGroupIds: const {AnatomyIds.shoulders},
        imbalanceAlerts: const [alert],
        primaryWorkingWeightKg: 100,
        now: fixedNow,
      );

      expect(protocol.drills.length, inInclusiveRange(4, 6));
      expect(
        protocol.drills.first.addressesImbalanceIds,
        contains('quad_to_hamstring'),
      );
      expect(protocol.rampSets, hasLength(3));
      expect(protocol.safetyNotes, isEmpty);
    });

    test('prioritizes joint-prep drills for recent check-ins and ignores stale',
        () {
      final recentWrist = JointPainCheckIn(
        id: 'c1',
        loggedAt: fixedNow.subtract(const Duration(days: 2)),
        joint: JointArea.wrist,
        severity: 3,
      );
      final staleAnkle = JointPainCheckIn(
        id: 'c2',
        loggedAt: fixedNow.subtract(const Duration(days: 10)),
        joint: JointArea.ankle,
        severity: 5,
      );

      final protocol = engine.generateWarmupProtocol(
        targetMuscleGroupIds: const {AnatomyIds.chest},
        recentJointCheckIns: [recentWrist, staleAnkle],
        now: fixedNow,
      );

      expect(
        protocol.drills.any((d) => d.targetJoints.contains(JointArea.wrist)),
        isTrue,
      );
      expect(
        protocol.safetyNotes.any((n) => n.contains('Wrist')),
        isTrue,
      );
      expect(
        protocol.safetyNotes.any((n) => n.contains('Ankle')),
        isFalse,
      );
    });

    test('deduplicates drills cleanly and emits load advisory for severity >= 4',
        () {
      final severity3 = JointPainCheckIn(
        id: 'j3',
        loggedAt: fixedNow.subtract(const Duration(days: 1)),
        joint: JointArea.knee,
        severity: 3,
      );
      final severity4 = JointPainCheckIn(
        id: 'j4',
        loggedAt: fixedNow.subtract(const Duration(hours: 6)),
        joint: JointArea.shoulder,
        severity: 4,
      );

      final protocol = engine.generateWarmupProtocol(
        targetMuscleGroupIds: const {
          AnatomyIds.shoulders,
          AnatomyIds.quads,
          AnatomyIds.back,
        },
        recentJointCheckIns: [severity3, severity4],
        now: fixedNow,
      );

      final drillIds = protocol.drills.map((d) => d.id).toSet();
      expect(drillIds.length, protocol.drills.length);
      expect(protocol.drills.length, inInclusiveRange(4, 6));
      expect(protocol.safetyNotes, hasLength(2));
      expect(
        protocol.safetyNotes.first,
        allOf(contains('Shoulder'), contains('4/5'), contains('15–25%')),
      );
      expect(
        protocol.safetyNotes.last,
        allOf(contains('Knee'), contains('3/5'), contains('pain-free')),
      );
    });

    test('returns no safety notes when check-ins are severity 1 or 2', () {
      final mild = JointPainCheckIn(
        id: 'm1',
        loggedAt: fixedNow,
        joint: JointArea.hip,
        severity: 2,
      );

      final protocol = engine.generateWarmupProtocol(
        targetMuscleGroupIds: const {AnatomyIds.glutes},
        recentJointCheckIns: [mild],
        now: fixedNow,
      );

      expect(protocol.safetyNotes, isEmpty);
    });
  });
}
