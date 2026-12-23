/// Category of a weekly gamification quest.
enum WeeklyQuestCategory {
  coverage('Coverage'),
  strength('Strength'),
  conditioning('Conditioning'),
  nutrition('Nutrition'),
  mobility('Mobility');

  const WeeklyQuestCategory(this.displayName);
  final String displayName;
}

/// Time-boxed weekly objective awarding bonus XP on completion.
class WeeklyQuest {
  const WeeklyQuest({
    required this.id,
    required this.weekKey,
    required this.title,
    required this.description,
    required this.category,
    required this.currentValue,
    required this.targetValue,
    required this.unitLabel,
    required this.xpReward,
    required this.isClaimed,
  });

  final String id;

  /// ISO week key, e.g. `'2026-W52'`.
  final String weekKey;
  final String title;
  final String description;
  final WeeklyQuestCategory category;
  final double currentValue;
  final double targetValue;
  final String unitLabel;
  final int xpReward;
  final bool isClaimed;

  /// Normalized completion fraction `0.0..1.0`.
  double get progress {
    if (targetValue <= 0) return 1.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  /// True once the quest target has been met or exceeded.
  bool get isCompleted => currentValue >= targetValue;

  /// Deterministic deduplication ID for XP ledger claims.
  String get claimEventId => 'quest_${weekKey}_$id';

  WeeklyQuest copyWith({
    String? id,
    String? weekKey,
    String? title,
    String? description,
    WeeklyQuestCategory? category,
    double? currentValue,
    double? targetValue,
    String? unitLabel,
    int? xpReward,
    bool? isClaimed,
  }) {
    return WeeklyQuest(
      id: id ?? this.id,
      weekKey: weekKey ?? this.weekKey,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      currentValue: currentValue ?? this.currentValue,
      targetValue: targetValue ?? this.targetValue,
      unitLabel: unitLabel ?? this.unitLabel,
      xpReward: xpReward ?? this.xpReward,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyQuest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          weekKey == other.weekKey &&
          title == other.title &&
          description == other.description &&
          category == other.category &&
          currentValue == other.currentValue &&
          targetValue == other.targetValue &&
          unitLabel == other.unitLabel &&
          xpReward == other.xpReward &&
          isClaimed == other.isClaimed;

  @override
  int get hashCode => Object.hash(
        id,
        weekKey,
        title,
        description,
        category,
        currentValue,
        targetValue,
        unitLabel,
        xpReward,
        isClaimed,
      );
}
