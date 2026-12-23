import 'package:collection/collection.dart';

/// Weekly volume band for a sub-muscle or muscle group.
enum VolumeStatus {
  zero,
  low,
  optimal,
  high,
}

/// Severity of a detected structural muscle imbalance.
enum ImbalanceSeverity {
  mild,
  moderate,
  high,
}

/// Progression tiers from Bronze up through Obsidian and Apex.
enum RankTier {
  bronze('Bronze', 0),
  silver('Silver', 1500),
  gold('Gold', 4500),
  platinum('Platinum', 9500),
  diamond('Diamond', 17500),
  obsidian('Obsidian', 30000),
  apex('Apex', 48000);

  const RankTier(this.displayName, this.minTotalXp);
  final String displayName;
  final int minTotalXp;
}

/// Source category for awarded XP.
enum XpEventType {
  workingSet,
  personalRecord,
  workoutCompleted,
  zeroGapBonus,
  streakBonus,
  auditCompleted,
  cardioSession,
  proteinGoal,
  stepGoal,
  mobilitySession,
  weeklyQuest,
  manual,
}

/// Computed volume & recovery metrics for a single sub-muscle.
class SubMuscleStats {
  const SubMuscleStats({
    required this.subMuscleId,
    required this.muscleGroupId,
    required this.effectiveWeeklySets,
    required this.directSets,
    required this.synergistSets,
    required this.recoveryPercent,
    required this.status,
    required this.targetWeeklySets,
    this.lastTrainedAt,
  });

  final String subMuscleId;
  final String muscleGroupId;
  final double effectiveWeeklySets;
  final double directSets;
  final double synergistSets;

  /// Freshness from `0.0` (completely fatigued) to `100.0` (fully recovered).
  final double recoveryPercent;
  final VolumeStatus status;
  final int targetWeeklySets;
  final DateTime? lastTrainedAt;

  /// Normalized `0.0..1.0` volume ratio against [targetWeeklySets] for heatmaps.
  double get normalizedVolume {
    if (targetWeeklySets <= 0) return 0.0;
    return (effectiveWeeklySets / (targetWeeklySets * 1.4)).clamp(0.0, 1.0);
  }

  SubMuscleStats copyWith({
    String? subMuscleId,
    String? muscleGroupId,
    double? effectiveWeeklySets,
    double? directSets,
    double? synergistSets,
    double? recoveryPercent,
    VolumeStatus? status,
    int? targetWeeklySets,
    DateTime? lastTrainedAt,
    bool clearLastTrainedAt = false,
  }) {
    return SubMuscleStats(
      subMuscleId: subMuscleId ?? this.subMuscleId,
      muscleGroupId: muscleGroupId ?? this.muscleGroupId,
      effectiveWeeklySets: effectiveWeeklySets ?? this.effectiveWeeklySets,
      directSets: directSets ?? this.directSets,
      synergistSets: synergistSets ?? this.synergistSets,
      recoveryPercent: recoveryPercent ?? this.recoveryPercent,
      status: status ?? this.status,
      targetWeeklySets: targetWeeklySets ?? this.targetWeeklySets,
      lastTrainedAt:
          clearLastTrainedAt ? null : (lastTrainedAt ?? this.lastTrainedAt),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubMuscleStats &&
          runtimeType == other.runtimeType &&
          subMuscleId == other.subMuscleId &&
          muscleGroupId == other.muscleGroupId &&
          effectiveWeeklySets == other.effectiveWeeklySets &&
          directSets == other.directSets &&
          synergistSets == other.synergistSets &&
          recoveryPercent == other.recoveryPercent &&
          status == other.status &&
          targetWeeklySets == other.targetWeeklySets &&
          lastTrainedAt == other.lastTrainedAt;

  @override
  int get hashCode => Object.hash(
        subMuscleId,
        muscleGroupId,
        effectiveWeeklySets,
        directSets,
        synergistSets,
        recoveryPercent,
        status,
        targetWeeklySets,
        lastTrainedAt,
      );
}

/// Aggregated metrics across one of the 11 major muscle groups.
class MuscleGroupStats {
  const MuscleGroupStats({
    required this.muscleGroupId,
    required this.effectiveWeeklySets,
    required this.directSets,
    required this.synergistSets,
    required this.averageRecoveryPercent,
    required this.status,
    required this.subMuscles,
    this.lastTrainedAt,
  });

  final String muscleGroupId;
  final double effectiveWeeklySets;
  final double directSets;
  final double synergistSets;
  final double averageRecoveryPercent;
  final VolumeStatus status;
  final List<SubMuscleStats> subMuscles;
  final DateTime? lastTrainedAt;

  int get zeroSetSubMuscleCount =>
      subMuscles.where((s) => s.status == VolumeStatus.zero).length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MuscleGroupStats &&
          runtimeType == other.runtimeType &&
          muscleGroupId == other.muscleGroupId &&
          effectiveWeeklySets == other.effectiveWeeklySets &&
          directSets == other.directSets &&
          synergistSets == other.synergistSets &&
          averageRecoveryPercent == other.averageRecoveryPercent &&
          status == other.status &&
          const ListEquality<SubMuscleStats>()
              .equals(subMuscles, other.subMuscles) &&
          lastTrainedAt == other.lastTrainedAt;

  @override
  int get hashCode => Object.hash(
        muscleGroupId,
        effectiveWeeklySets,
        directSets,
        synergistSets,
        averageRecoveryPercent,
        status,
        const ListEquality<SubMuscleStats>().hash(subMuscles),
        lastTrainedAt,
      );
}

/// Actionable imbalance finding comparing opposing or complementary muscles.
class ImbalanceAlert {
  const ImbalanceAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.recommendation,
    required this.severity,
    required this.dominantLabel,
    required this.laggingLabel,
    required this.dominantSets,
    required this.laggingSets,
    required this.ratio,
    required this.laggingSubMuscleIds,
  });

  final String id;
  final String title;
  final String description;
  final String recommendation;
  final ImbalanceSeverity severity;
  final String dominantLabel;
  final String laggingLabel;
  final double dominantSets;
  final double laggingSets;

  /// Ratio of dominant to lagging (`double.infinity` when lagging is 0).
  final double ratio;
  final List<String> laggingSubMuscleIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImbalanceAlert &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          severity == other.severity &&
          dominantSets == other.dominantSets &&
          laggingSets == other.laggingSets &&
          ratio == other.ratio &&
          const ListEquality<String>()
              .equals(laggingSubMuscleIds, other.laggingSubMuscleIds);

  @override
  int get hashCode => Object.hash(
        id,
        title,
        severity,
        dominantSets,
        laggingSets,
        ratio,
        const ListEquality<String>().hash(laggingSubMuscleIds),
      );
}

/// A single uncovered or under-dosed sub-muscle flagged by the routine audit.
class AuditGapItem {
  const AuditGapItem({
    required this.subMuscleId,
    required this.muscleGroupId,
    required this.plannedWeeklySets,
    required this.targetMinSets,
    required this.status,
    required this.recommendedExerciseIds,
    required this.rationale,
  });

  final String subMuscleId;
  final String muscleGroupId;
  final double plannedWeeklySets;
  final int targetMinSets;
  final VolumeStatus status;
  final List<String> recommendedExerciseIds;
  final String rationale;

  double get deficitSets =>
      (targetMinSets - plannedWeeklySets).clamp(0.0, double.infinity);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditGapItem &&
          runtimeType == other.runtimeType &&
          subMuscleId == other.subMuscleId &&
          muscleGroupId == other.muscleGroupId &&
          plannedWeeklySets == other.plannedWeeklySets &&
          targetMinSets == other.targetMinSets &&
          status == other.status &&
          const ListEquality<String>()
              .equals(recommendedExerciseIds, other.recommendedExerciseIds) &&
          rationale == other.rationale;

  @override
  int get hashCode => Object.hash(
        subMuscleId,
        muscleGroupId,
        plannedWeeklySets,
        targetMinSets,
        status,
        const ListEquality<String>().hash(recommendedExerciseIds),
        rationale,
      );
}

/// Persisted XP ledger entry.
class XpEvent {
  const XpEvent({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
    this.sessionId,
  });

  final String id;
  final XpEventType type;
  final int amount;
  final String description;
  final DateTime createdAt;
  final String? sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is XpEvent &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type &&
          amount == other.amount &&
          description == other.description &&
          createdAt == other.createdAt &&
          sessionId == other.sessionId;

  @override
  int get hashCode =>
      Object.hash(id, type, amount, description, createdAt, sessionId);
}

/// Computed user progression state derived from total XP and active streak.
class RankProgress {
  const RankProgress({
    required this.tier,
    required this.level,
    required this.currentXp,
    required this.xpForNextLevel,
    required this.totalXp,
    required this.streakWeeks,
    required this.xpBoostPercent,
    this.nextTier,
  });

  final RankTier tier;
  final int level;
  final int currentXp;
  final int xpForNextLevel;
  final int totalXp;
  final int streakWeeks;

  /// Active streak multiplier bonus (`0`, `5`, `10`, `15`, `20`, or `25`).
  final int xpBoostPercent;
  final RankTier? nextTier;

  /// Progress fraction `0.0..1.0` toward the next level.
  double get levelProgress {
    if (xpForNextLevel <= 0) return 1.0;
    return (currentXp / xpForNextLevel).clamp(0.0, 1.0);
  }

  /// Multiplier factor (e.g., `1.15` for `+15%`).
  double get xpMultiplier => 1.0 + (xpBoostPercent / 100.0);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankProgress &&
          runtimeType == other.runtimeType &&
          tier == other.tier &&
          level == other.level &&
          currentXp == other.currentXp &&
          xpForNextLevel == other.xpForNextLevel &&
          totalXp == other.totalXp &&
          streakWeeks == other.streakWeeks &&
          xpBoostPercent == other.xpBoostPercent &&
          nextTier == other.nextTier;

  @override
  int get hashCode => Object.hash(
        tier,
        level,
        currentXp,
        xpForNextLevel,
        totalXp,
        streakWeeks,
        xpBoostPercent,
        nextTier,
      );
}
