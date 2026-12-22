/// Athletic silhouette physique preset for the 3D/2D anatomical body map.
enum PhysiquePreset {
  male('Male'),
  female('Female');

  const PhysiquePreset(this.label);
  final String label;
}

/// Immutable RPG-style mastery progression stats for a single muscle group or
/// sub-muscle, derived purely from completed workout history.
class MuscleMasteryStats {
  const MuscleMasteryStats({
    required this.muscleId,
    required this.level,
    required this.currentXp,
    required this.xpForNextLevel,
    required this.totalXp,
    required this.progress,
    required this.lifetimeEffectiveSets,
  });

  /// Canonical muscle group ID or sub-muscle ID from `AnatomyIds`.
  final String muscleId;

  /// Mastery level clamped to `1..50`.
  final int level;

  /// Mastery XP accumulated inside the current [level].
  final int currentXp;

  /// XP span required to advance from [level] to `level + 1` (`0` at max level).
  final int xpForNextLevel;

  /// Lifetime cumulative mastery XP earned for [muscleId].
  final int totalXp;

  /// Normalized progress fraction `0.0..1.0` toward the next level.
  final double progress;

  /// Lifetime effective working sets (respecting `VolumeCountingMode`).
  final double lifetimeEffectiveSets;

  /// True once this muscle has reached the Level 50 mastery cap.
  bool get isMaxLevel => level >= 50;

  /// Baseline Level 1 stats for a muscle with no logged working sets.
  factory MuscleMasteryStats.baseline(String muscleId, {int xpForLevel2 = 100}) {
    return MuscleMasteryStats(
      muscleId: muscleId,
      level: 1,
      currentXp: 0,
      xpForNextLevel: xpForLevel2,
      totalXp: 0,
      progress: 0.0,
      lifetimeEffectiveSets: 0.0,
    );
  }

  MuscleMasteryStats copyWith({
    String? muscleId,
    int? level,
    int? currentXp,
    int? xpForNextLevel,
    int? totalXp,
    double? progress,
    double? lifetimeEffectiveSets,
  }) {
    return MuscleMasteryStats(
      muscleId: muscleId ?? this.muscleId,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      xpForNextLevel: xpForNextLevel ?? this.xpForNextLevel,
      totalXp: totalXp ?? this.totalXp,
      progress: progress ?? this.progress,
      lifetimeEffectiveSets:
          lifetimeEffectiveSets ?? this.lifetimeEffectiveSets,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MuscleMasteryStats &&
          runtimeType == other.runtimeType &&
          muscleId == other.muscleId &&
          level == other.level &&
          currentXp == other.currentXp &&
          xpForNextLevel == other.xpForNextLevel &&
          totalXp == other.totalXp &&
          progress == other.progress &&
          lifetimeEffectiveSets == other.lifetimeEffectiveSets;

  @override
  int get hashCode => Object.hash(
        muscleId,
        level,
        currentXp,
        xpForNextLevel,
        totalXp,
        progress,
        lifetimeEffectiveSets,
      );
}
