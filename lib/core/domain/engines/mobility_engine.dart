import 'dart:math' as math;

import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/mobility_entities.dart';

/// Deterministic pure Dart engine providing curated warm-up/prehab drills,
/// imbalance-aware 5-minute protocol generation, progressive ramp-up sets,
/// and joint-discomfort safety advisories.
class MobilityEngine {
  const MobilityEngine();

  /// Base XP awarded once per day per completed mobility drill.
  static const int mobilityDrillXp = 15;

  /// Canonical window during which a joint check-in influences warm-up
  /// prioritization and safety advisories.
  static const Duration recentCheckInWindow = Duration(days: 7);

  /// Minimum and maximum number of drills in a generated protocol.
  static const int minProtocolDrills = 4;
  static const int maxProtocolDrills = 6;

  /// Curated library covering all 6 [ImbalanceAnalyzer] alert IDs, all 11
  /// canonical [AnatomyIds.allGroups], and all 7 [JointArea] values.
  static const List<MobilityDrill> defaultDrills = [
    // --- Shoulders & upper-body corrective / joint prep ---
    MobilityDrill(
      id: 'band_pull_apart_ext_rot',
      name: 'Band pull-apart with external rotation',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.shoulders, AnatomyIds.back],
      targetJoints: [JointArea.shoulder],
      addressesImbalanceIds: ['push_to_pull', 'delt_front_to_rear'],
      repsHint: '15 controlled reps',
      cues:
          'Keep ribs stacked, thumbs pointed back, and squeeze shoulder blades together without shrugging.',
    ),
    MobilityDrill(
      id: 'prone_ytw_raises',
      name: 'Prone Y-T-W scapular raises',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 50,
      targetMuscleGroupIds: [AnatomyIds.shoulders, AnatomyIds.back],
      targetJoints: [JointArea.shoulder],
      addressesImbalanceIds: [
        'delt_front_to_rear',
        'pull_vertical_to_horizontal',
      ],
      repsHint: '6 reps per letter',
      cues:
          'Lift thumbs toward the ceiling with a 1-second pause at peak squeeze and keep the neck neutral.',
    ),
    MobilityDrill(
      id: 'scapular_wall_slides',
      name: 'Scapular wall slides',
      category: DrillCategory.jointPrep,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.shoulders, AnatomyIds.back],
      targetJoints: [JointArea.shoulder],
      addressesImbalanceIds: ['push_to_pull'],
      repsHint: '10 slow reps',
      cues:
          'Keep lower back and wrists flush against the wall as you glide overhead inside a pain-free range.',
    ),
    MobilityDrill(
      id: 'incline_serratus_reach',
      name: 'Doorway pec opener & serratus reach',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.chest, AnatomyIds.shoulders],
      targetJoints: [JointArea.shoulder],
      addressesImbalanceIds: ['chest_lower_to_upper'],
      repsHint: '8 reps per side',
      cues:
          'Gently open the upper chest at a 30° diagonal angle, then protract and reach smoothly upward.',
    ),
    MobilityDrill(
      id: 'incline_band_y_raise',
      name: 'Incline banded Y-raise',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.chest, AnatomyIds.shoulders],
      targetJoints: [JointArea.shoulder],
      addressesImbalanceIds: ['chest_lower_to_upper'],
      repsHint: '12 reps',
      cues:
          'Sweep arms upward along a 30° clavicular line to wake up upper chest and lower trap fibers.',
    ),
    // --- Back & spine ---
    MobilityDrill(
      id: 'quadruped_thoracic_open_book',
      name: 'Quadruped thoracic open-books',
      category: DrillCategory.jointPrep,
      durationSeconds: 60,
      targetMuscleGroupIds: [AnatomyIds.back, AnatomyIds.abs],
      targetJoints: [JointArea.lowerBack, JointArea.shoulder],
      addressesImbalanceIds: ['pull_vertical_to_horizontal'],
      repsHint: '8 rotations per side',
      cues:
          'Lock hips over knees, follow your elbow with your eyes, and exhale into the top rotation.',
    ),
    MobilityDrill(
      id: 'cat_cow_bracing_flow',
      name: 'Cat-cow to dead-bug bracing flow',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 60,
      targetMuscleGroupIds: [AnatomyIds.back, AnatomyIds.abs],
      targetJoints: [JointArea.lowerBack],
      addressesImbalanceIds: [],
      repsHint: '6 slow cycles',
      cues:
          'Articulate one spinal segment at a time, then finish each exhale with gentle core tension.',
    ),
    // --- Arms: elbow & wrist ---
    MobilityDrill(
      id: 'wrist_quadruped_rocks',
      name: 'Quadruped wrist circles & rocks',
      category: DrillCategory.jointPrep,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.forearms],
      targetJoints: [JointArea.wrist],
      addressesImbalanceIds: [],
      repsHint: '10 rocks per angle',
      cues:
          'Spread fingers wide, shift shoulders forward gently over palms, then rotate wrists in both directions.',
    ),
    MobilityDrill(
      id: 'eccentric_forearm_pronation',
      name: 'Controlled elbow cars & pronation',
      category: DrillCategory.jointPrep,
      durationSeconds: 45,
      targetMuscleGroupIds: [
        AnatomyIds.biceps,
        AnatomyIds.triceps,
        AnatomyIds.forearms,
      ],
      targetJoints: [JointArea.elbow, JointArea.wrist],
      addressesImbalanceIds: [],
      repsHint: '10 reps per arm',
      cues:
          'Keep upper arms pinned to your ribs and rotate palms slowly through full supination and pronation.',
    ),
    MobilityDrill(
      id: 'overhead_triceps_band_pulse',
      name: 'Overhead triceps & lat opener',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.triceps, AnatomyIds.back],
      targetJoints: [JointArea.elbow, JointArea.shoulder],
      addressesImbalanceIds: [],
      repsHint: '10 pulses per side',
      cues:
          'Brace ribs down and bend smoothly behind the head to warm up the elbow extensor tendon.',
    ),
    // --- Core / Abs ---
    MobilityDrill(
      id: 'dead_bug_cross_reach',
      name: 'Dead-bug cross-body reach',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 50,
      targetMuscleGroupIds: [AnatomyIds.abs],
      targetJoints: [JointArea.lowerBack, JointArea.hip],
      addressesImbalanceIds: [],
      repsHint: '8 alternating reps',
      cues:
          'Press lower back lightly into the floor as opposite arm and leg extend with a slow exhale.',
    ),
    // --- Hips, glutes & quads ---
    MobilityDrill(
      id: 'hip_90_90_switches',
      name: '90/90 hip switches',
      category: DrillCategory.jointPrep,
      durationSeconds: 60,
      targetMuscleGroupIds: [AnatomyIds.glutes, AnatomyIds.quads],
      targetJoints: [JointArea.hip],
      addressesImbalanceIds: [],
      repsHint: '8 switches per side',
      cues:
          'Stay tall through the torso and drive both knees gently into the floor as you pivot sides.',
    ),
    MobilityDrill(
      id: 'worlds_greatest_stretch',
      name: "World's greatest stretch",
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 60,
      targetMuscleGroupIds: [
        AnatomyIds.glutes,
        AnatomyIds.hamstrings,
        AnatomyIds.quads,
        AnatomyIds.back,
      ],
      targetJoints: [JointArea.hip, JointArea.lowerBack, JointArea.ankle],
      addressesImbalanceIds: ['quad_to_hamstring'],
      repsHint: '5 reps per side',
      cues:
          'Step into a long lunge, drop the inside elbow near your instep, then rotate chest toward the ceiling.',
    ),
    MobilityDrill(
      id: 'lateral_band_monster_walk',
      name: 'Lateral band walk',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.glutes, AnatomyIds.quads],
      targetJoints: [JointArea.hip, JointArea.knee],
      addressesImbalanceIds: [],
      repsHint: '10 steps each way',
      cues:
          'Keep toes straight ahead, knees tracking over mid-foot, and stay low with steady hip tension.',
    ),
    // --- Knees & hamstrings ---
    MobilityDrill(
      id: 'terminal_knee_extension',
      name: 'Banded terminal knee extensions',
      category: DrillCategory.jointPrep,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.quads],
      targetJoints: [JointArea.knee],
      addressesImbalanceIds: [],
      repsHint: '12 reps per leg',
      cues:
          'Drive the heel flat and squeeze the quad firmly at full knee extension without snapping the joint.',
    ),
    MobilityDrill(
      id: 'active_hamstring_sweep',
      name: 'Active hamstring sweep & hinge',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 50,
      targetMuscleGroupIds: [AnatomyIds.hamstrings, AnatomyIds.glutes],
      targetJoints: [JointArea.knee, JointArea.hip, JointArea.lowerBack],
      addressesImbalanceIds: ['quad_to_hamstring'],
      repsHint: '8 sweeps per leg',
      cues:
          'Extend one heel forward with toes pulled up, hinge with a flat spine, and sweep cleanly through.',
    ),
    MobilityDrill(
      id: 'glute_bridge_hamstring_march',
      name: 'Long-lever glute bridge march',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.hamstrings, AnatomyIds.glutes],
      targetJoints: [JointArea.knee, JointArea.hip],
      addressesImbalanceIds: ['quad_to_hamstring'],
      repsHint: '8 marches per side',
      cues:
          'Walk heels slightly farther out, keep hips level, and pause for 1 second as each foot lifts.',
    ),
    // --- Ankles & calves ---
    MobilityDrill(
      id: 'bent_knee_soleus_rocks',
      name: 'Bent-knee soleus ankle rocks',
      category: DrillCategory.correctivePrehab,
      durationSeconds: 50,
      targetMuscleGroupIds: [AnatomyIds.calves],
      targetJoints: [JointArea.ankle, JointArea.knee],
      addressesImbalanceIds: ['calf_gastroc_to_soleus'],
      repsHint: '12 pulses per side',
      cues:
          'Keep the heel glued down and drive the knee smoothly past the toes while keeping the arch active.',
    ),
    MobilityDrill(
      id: 'wall_dorsiflexion_march',
      name: 'Straight-to-bent calf pump',
      category: DrillCategory.dynamicWarmup,
      durationSeconds: 45,
      targetMuscleGroupIds: [AnatomyIds.calves],
      targetJoints: [JointArea.ankle],
      addressesImbalanceIds: ['calf_gastroc_to_soleus'],
      repsHint: '12 alternating reps',
      cues:
          'Alternate straight-knee gastroc presses with bent-knee soleus lowers to lubricate the ankle joint.',
    ),
  ];

  /// Returns curated drills matching [joint].
  static List<MobilityDrill> drillsForJoint(JointArea joint) => defaultDrills
      .where((d) => d.targetJoints.contains(joint))
      .toList(growable: false);

  /// Returns curated drills addressing [imbalanceId].
  static List<MobilityDrill> drillsForImbalance(String imbalanceId) =>
      defaultDrills
          .where((d) => d.addressesImbalanceIds.contains(imbalanceId))
          .toList(growable: false);

  /// Human-readable severity label for check-in ratings `1..5`.
  static String severityLabel(int severity) => switch (severity) {
        1 => 'Mild',
        2 => 'Noticeable',
        3 => 'Moderate',
        4 => 'High',
        5 => 'Sharp',
        _ => 'Mild',
      };

  /// UTC calendar midnight helper for deterministic day keys.
  static DateTime utcDay(DateTime dateTime) {
    final utc = dateTime.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  /// Formatted `YYYY-MM-DD` UTC day key.
  static String utcDayKey(DateTime dateTime) {
    final d = utcDay(dateTime);
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  /// Stable deduplication event ID for daily mobility drill XP.
  static String mobilityDrillXpEventId(String drillId, DateTime completedAt) =>
      'mobility_${drillId}_${utcDayKey(completedAt)}';

  /// Computes clean progressive ramp-up sets prior to working sets.
  ///
  /// Uses canonical `kg` rounding:
  /// - Returns an empty list if [workingWeightKg] `<= 0` (or non-finite).
  /// - When [workingWeightKg] `>= 40`, rounds to nearest `2.5 kg` with a
  ///   minimum of `20.0 kg`.
  /// - Otherwise rounds to nearest `1.0 kg`.
  /// - Includes the optional `88% × 1` potentiation single when
  ///   `isHeavyCompound && workingWeightKg >= 60`.
  List<WarmupRampSet> computeRampUpSets({
    required double workingWeightKg,
    bool isHeavyCompound = true,
  }) {
    if (!workingWeightKg.isFinite || workingWeightKg <= 0) {
      return const [];
    }

    final steps = <WarmupRampSet>[
      WarmupRampSet(
        stepNumber: 1,
        percentOfWorkingWeight: 0.50,
        weightKg: _roundRampWeight(
          workingWeightKg * 0.50,
          workingWeightKg: workingWeightKg,
        ),
        reps: 8,
        restSeconds: 60,
        purpose: 'Groove pattern & blood flow',
      ),
      WarmupRampSet(
        stepNumber: 2,
        percentOfWorkingWeight: 0.75,
        weightKg: _roundRampWeight(
          workingWeightKg * 0.75,
          workingWeightKg: workingWeightKg,
        ),
        reps: 3,
        restSeconds: 90,
        purpose: 'Prime nervous system',
      ),
    ];

    if (isHeavyCompound && workingWeightKg >= 60) {
      steps.add(
        WarmupRampSet(
          stepNumber: 3,
          percentOfWorkingWeight: 0.88,
          weightKg: _roundRampWeight(
            workingWeightKg * 0.88,
            workingWeightKg: workingWeightKg,
          ),
          reps: 1,
          restSeconds: 120,
          purpose: 'Heavy potentiation single',
        ),
      );
    }

    return steps;
  }

  /// Generates a crisp 4–6 drill (~5 minute) personalized warm-up protocol
  /// prioritizing active [imbalanceAlerts], recent (`<= 7 days`)
  /// [recentJointCheckIns], and [targetMuscleGroupIds].
  WarmupProtocol generateWarmupProtocol({
    required Set<String> targetMuscleGroupIds,
    List<ImbalanceAlert> imbalanceAlerts = const [],
    List<JointPainCheckIn> recentJointCheckIns = const [],
    double? primaryWorkingWeightKg,
    bool isHeavyCompound = true,
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toUtc();
    final recentCheckIns = recentJointCheckIns.where((checkIn) {
      final age = referenceNow.difference(checkIn.loggedAt.toUtc());
      return age <= recentCheckInWindow && age >= const Duration(days: -1);
    }).toList(growable: false)
      ..sort((a, b) {
        final sevCmp = b.severity.compareTo(a.severity);
        if (sevCmp != 0) return sevCmp;
        return b.loggedAt.toUtc().compareTo(a.loggedAt.toUtc());
      });

    final sortedAlerts = [...imbalanceAlerts]..sort((a, b) {
        final sevCmp = b.severity.index.compareTo(a.severity.index);
        if (sevCmp != 0) return sevCmp;
        return b.ratio.compareTo(a.ratio);
      });

    final selected = <MobilityDrill>[];
    final selectedIds = <String>{};

    void addDrill(MobilityDrill drill) {
      if (selected.length >= maxProtocolDrills) return;
      if (selectedIds.add(drill.id)) {
        selected.add(drill);
      }
    }

    // 1. Prioritize corrective drills matching active imbalance alerts.
    final maxImbalanceDrills = recentCheckIns.isEmpty ? 3 : 2;
    var imbalanceAdded = 0;
    for (final alert in sortedAlerts) {
      if (imbalanceAdded >= maxImbalanceDrills) break;
      final candidates = defaultDrills.where(
        (d) =>
            !selectedIds.contains(d.id) &&
            d.addressesImbalanceIds.contains(alert.id),
      );
      if (candidates.isEmpty) continue;
      final ranked = [...candidates]..sort((a, b) {
          final aTarget =
              a.targetMuscleGroupIds.any(targetMuscleGroupIds.contains) ? 1 : 0;
          final bTarget =
              b.targetMuscleGroupIds.any(targetMuscleGroupIds.contains) ? 1 : 0;
          if (bTarget != aTarget) return bTarget.compareTo(aTarget);
          final aCorrective =
              a.category == DrillCategory.correctivePrehab ? 1 : 0;
          final bCorrective =
              b.category == DrillCategory.correctivePrehab ? 1 : 0;
          return bCorrective.compareTo(aCorrective);
        });
      addDrill(ranked.first);
      imbalanceAdded++;
    }

    // 2. Prioritize joint-prep drills matching recent joint pain check-ins.
    final seenJoints = <JointArea>{};
    var jointAdded = 0;
    for (final checkIn in recentCheckIns) {
      if (jointAdded >= 2) break;
      if (!seenJoints.add(checkIn.joint)) continue;
      final candidates = defaultDrills.where(
        (d) =>
            !selectedIds.contains(d.id) &&
            d.targetJoints.contains(checkIn.joint),
      );
      if (candidates.isEmpty) continue;
      final ranked = [...candidates]..sort((a, b) {
          final aPrep = a.category == DrillCategory.jointPrep ? 1 : 0;
          final bPrep = b.category == DrillCategory.jointPrep ? 1 : 0;
          if (bPrep != aPrep) return bPrep.compareTo(aPrep);
          final aTarget =
              a.targetMuscleGroupIds.any(targetMuscleGroupIds.contains) ? 1 : 0;
          final bTarget =
              b.targetMuscleGroupIds.any(targetMuscleGroupIds.contains) ? 1 : 0;
          return bTarget.compareTo(aTarget);
        });
      addDrill(ranked.first);
      jointAdded++;
    }

    // 3. Fill with dynamic warm-up & joint-prep drills targeting selected groups.
    if (targetMuscleGroupIds.isNotEmpty) {
      final targetCandidates = defaultDrills
          .where(
            (d) =>
                !selectedIds.contains(d.id) &&
                d.targetMuscleGroupIds.any(targetMuscleGroupIds.contains),
          )
          .toList(growable: false)
        ..sort((a, b) {
          final aHits = a.targetMuscleGroupIds
              .where(targetMuscleGroupIds.contains)
              .length;
          final bHits = b.targetMuscleGroupIds
              .where(targetMuscleGroupIds.contains)
              .length;
          if (bHits != aHits) return bHits.compareTo(aHits);
          final aDynamic = a.category == DrillCategory.dynamicWarmup ? 1 : 0;
          final bDynamic = b.category == DrillCategory.dynamicWarmup ? 1 : 0;
          return bDynamic.compareTo(aDynamic);
        });

      for (final drill in targetCandidates) {
        if (selected.length >= 5 && selected.length >= minProtocolDrills) {
          break;
        }
        addDrill(drill);
      }
    }

    // 4. Guarantee at least minProtocolDrills using foundational full-body prep.
    if (selected.length < minProtocolDrills) {
      const fallbacks = [
        'worlds_greatest_stretch',
        'band_pull_apart_ext_rot',
        'cat_cow_bracing_flow',
        'hip_90_90_switches',
        'scapular_wall_slides',
      ];
      for (final id in fallbacks) {
        if (selected.length >= minProtocolDrills) break;
        final drill = defaultDrills.firstWhere((d) => d.id == id);
        addDrill(drill);
      }
      for (final drill in defaultDrills) {
        if (selected.length >= minProtocolDrills) break;
        addDrill(drill);
      }
    }

    final totalSeconds =
        selected.fold<int>(0, (sum, d) => sum + d.durationSeconds);
    final estimatedMinutes = math.max(1, (totalSeconds / 60.0).ceil());

    final rampSets =
        (primaryWorkingWeightKg != null && primaryWorkingWeightKg > 0)
            ? computeRampUpSets(
                workingWeightKg: primaryWorkingWeightKg,
                isHeavyCompound: isHeavyCompound,
              )
            : const <WarmupRampSet>[];

    final safetyNotes = _buildSafetyNotes(recentCheckIns);

    return WarmupProtocol(
      title: _buildProtocolTitle(targetMuscleGroupIds),
      estimatedMinutes: estimatedMinutes,
      drills: selected,
      rampSets: rampSets,
      safetyNotes: safetyNotes,
    );
  }

  /// Extracts actionable safety notes for any recent (`<= 7 days`) check-ins
  /// with `severity >= 3`, deduplicated to the highest severity per joint.
  List<String> buildSafetyNotes(
    List<JointPainCheckIn> recentJointCheckIns, {
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toUtc();
    final recent = recentJointCheckIns.where((checkIn) {
      final age = referenceNow.difference(checkIn.loggedAt.toUtc());
      return age <= recentCheckInWindow && age >= const Duration(days: -1);
    }).toList(growable: false);
    return _buildSafetyNotes(recent);
  }

  List<String> _buildSafetyNotes(List<JointPainCheckIn> recentCheckIns) {
    final highestByJoint = <JointArea, JointPainCheckIn>{};
    for (final checkIn in recentCheckIns) {
      if (checkIn.severity < 3) continue;
      final existing = highestByJoint[checkIn.joint];
      if (existing == null ||
          checkIn.severity > existing.severity ||
          (checkIn.severity == existing.severity &&
              checkIn.loggedAt.isAfter(existing.loggedAt))) {
        highestByJoint[checkIn.joint] = checkIn;
      }
    }

    final ordered = highestByJoint.values.toList(growable: false)
      ..sort((a, b) {
        final sevCmp = b.severity.compareTo(a.severity);
        if (sevCmp != 0) return sevCmp;
        return a.joint.index.compareTo(b.joint.index);
      });

    return ordered.map((checkIn) {
      final name = checkIn.joint.displayName;
      if (checkIn.severity >= 4) {
        return '$name discomfort (${checkIn.severity}/5): reduce working load 15–25%, restrict to pain-free range of motion, and swap painful exercises.';
      }
      return '$name sensitivity (3/5): keep every rep in a pain-free range of motion and add extra ramp-up reps before heavy sets.';
    }).toList(growable: false);
  }

  String _buildProtocolTitle(Set<String> targetMuscleGroupIds) {
    if (targetMuscleGroupIds.isEmpty) {
      return '5-minute general mobility';
    }
    final labels = targetMuscleGroupIds
        .map((id) => AnatomyIds.groupDisplayNames[id] ?? id)
        .toList(growable: false);
    if (labels.length == 1) {
      return '${labels.first} warm-up & prep';
    }
    if (labels.length == 2) {
      return '${labels[0]} & ${labels[1].toLowerCase()} warm-up';
    }
    return '5-minute targeted warm-up';
  }

  double _roundRampWeight(
    double rawKg, {
    required double workingWeightKg,
  }) {
    if (workingWeightKg >= 40) {
      final rounded = (rawKg / 2.5).round() * 2.5;
      return math.max(20.0, rounded);
    }
    final rounded = rawKg.roundToDouble();
    return math.max(1.0, rounded);
  }
}
