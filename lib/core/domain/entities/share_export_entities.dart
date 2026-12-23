import 'package:collection/collection.dart';

/// Read-only export summary suitable for coach sharing and physique cards.
class CoachShareSummary {
  const CoachShareSummary({
    required this.appName,
    required this.generatedAt,
    required this.rankTierName,
    required this.level,
    required this.totalXp,
    required this.streakWeeks,
    required this.weeklyCoverageScore,
    required this.liveBalanceScore,
    required this.weeklyWorkingSets,
    required this.weeklyVolumeKg,
    required this.zeroSetSubMuscles,
    required this.imbalanceHeadlines,
    required this.topMasteryGroups,
    required this.dailyReadinessScore,
    required this.proteinStreakDays,
    this.latestWeightKg,
  });

  final String appName;
  final DateTime generatedAt;
  final String rankTierName;
  final int level;
  final int totalXp;
  final int streakWeeks;
  final int weeklyCoverageScore;
  final int liveBalanceScore;
  final int weeklyWorkingSets;
  final double weeklyVolumeKg;
  final List<String> zeroSetSubMuscles;
  final List<String> imbalanceHeadlines;
  final Map<String, int> topMasteryGroups;
  final int dailyReadinessScore;
  final int proteinStreakDays;
  final double? latestWeightKg;

  CoachShareSummary copyWith({
    String? appName,
    DateTime? generatedAt,
    String? rankTierName,
    int? level,
    int? totalXp,
    int? streakWeeks,
    int? weeklyCoverageScore,
    int? liveBalanceScore,
    int? weeklyWorkingSets,
    double? weeklyVolumeKg,
    List<String>? zeroSetSubMuscles,
    List<String>? imbalanceHeadlines,
    Map<String, int>? topMasteryGroups,
    int? dailyReadinessScore,
    int? proteinStreakDays,
    double? latestWeightKg,
    bool clearLatestWeightKg = false,
  }) {
    return CoachShareSummary(
      appName: appName ?? this.appName,
      generatedAt: generatedAt ?? this.generatedAt,
      rankTierName: rankTierName ?? this.rankTierName,
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      streakWeeks: streakWeeks ?? this.streakWeeks,
      weeklyCoverageScore: weeklyCoverageScore ?? this.weeklyCoverageScore,
      liveBalanceScore: liveBalanceScore ?? this.liveBalanceScore,
      weeklyWorkingSets: weeklyWorkingSets ?? this.weeklyWorkingSets,
      weeklyVolumeKg: weeklyVolumeKg ?? this.weeklyVolumeKg,
      zeroSetSubMuscles: zeroSetSubMuscles ?? this.zeroSetSubMuscles,
      imbalanceHeadlines: imbalanceHeadlines ?? this.imbalanceHeadlines,
      topMasteryGroups: topMasteryGroups ?? this.topMasteryGroups,
      dailyReadinessScore: dailyReadinessScore ?? this.dailyReadinessScore,
      proteinStreakDays: proteinStreakDays ?? this.proteinStreakDays,
      latestWeightKg:
          clearLatestWeightKg ? null : (latestWeightKg ?? this.latestWeightKg),
    );
  }

  Map<String, dynamic> toJson() => {
        'appName': appName,
        'generatedAt': generatedAt.toUtc().toIso8601String(),
        'rankTierName': rankTierName,
        'level': level,
        'totalXp': totalXp,
        'streakWeeks': streakWeeks,
        'weeklyCoverageScore': weeklyCoverageScore,
        'liveBalanceScore': liveBalanceScore,
        'weeklyWorkingSets': weeklyWorkingSets,
        'weeklyVolumeKg': weeklyVolumeKg,
        'zeroSetSubMuscles': zeroSetSubMuscles,
        'imbalanceHeadlines': imbalanceHeadlines,
        'topMasteryGroups': topMasteryGroups,
        'dailyReadinessScore': dailyReadinessScore,
        'proteinStreakDays': proteinStreakDays,
        'latestWeightKg': latestWeightKg,
      };

  factory CoachShareSummary.fromJson(Map<String, dynamic> json) {
    final rawZero = json['zeroSetSubMuscles'];
    final rawHeadlines = json['imbalanceHeadlines'];
    final rawMastery = json['topMasteryGroups'];

    final masteryMap = <String, int>{};
    if (rawMastery is Map) {
      for (final entry in rawMastery.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is num) {
          masteryMap[key] = value.toInt();
        }
      }
    }

    return CoachShareSummary(
      appName: json['appName'] as String? ?? 'STRIVE',
      generatedAt:
          DateTime.tryParse(json['generatedAt'] as String? ?? '')?.toUtc() ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      rankTierName: json['rankTierName'] as String? ?? 'Bronze',
      level: (json['level'] as num?)?.toInt() ?? 1,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      streakWeeks: (json['streakWeeks'] as num?)?.toInt() ?? 0,
      weeklyCoverageScore: (json['weeklyCoverageScore'] as num?)?.toInt() ?? 0,
      liveBalanceScore: (json['liveBalanceScore'] as num?)?.toInt() ?? 0,
      weeklyWorkingSets: (json['weeklyWorkingSets'] as num?)?.toInt() ?? 0,
      weeklyVolumeKg: (json['weeklyVolumeKg'] as num?)?.toDouble() ?? 0.0,
      zeroSetSubMuscles: rawZero is List
          ? rawZero.whereType<String>().toList(growable: false)
          : const [],
      imbalanceHeadlines: rawHeadlines is List
          ? rawHeadlines.whereType<String>().toList(growable: false)
          : const [],
      topMasteryGroups: Map<String, int>.unmodifiable(masteryMap),
      dailyReadinessScore: (json['dailyReadinessScore'] as num?)?.toInt() ?? 0,
      proteinStreakDays: (json['proteinStreakDays'] as num?)?.toInt() ?? 0,
      latestWeightKg: (json['latestWeightKg'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoachShareSummary &&
          runtimeType == other.runtimeType &&
          appName == other.appName &&
          generatedAt == other.generatedAt &&
          rankTierName == other.rankTierName &&
          level == other.level &&
          totalXp == other.totalXp &&
          streakWeeks == other.streakWeeks &&
          weeklyCoverageScore == other.weeklyCoverageScore &&
          liveBalanceScore == other.liveBalanceScore &&
          weeklyWorkingSets == other.weeklyWorkingSets &&
          weeklyVolumeKg == other.weeklyVolumeKg &&
          const ListEquality<String>()
              .equals(zeroSetSubMuscles, other.zeroSetSubMuscles) &&
          const ListEquality<String>()
              .equals(imbalanceHeadlines, other.imbalanceHeadlines) &&
          const MapEquality<String, int>()
              .equals(topMasteryGroups, other.topMasteryGroups) &&
          dailyReadinessScore == other.dailyReadinessScore &&
          proteinStreakDays == other.proteinStreakDays &&
          latestWeightKg == other.latestWeightKg;

  @override
  int get hashCode => Object.hash(
        appName,
        generatedAt,
        rankTierName,
        level,
        totalXp,
        streakWeeks,
        weeklyCoverageScore,
        liveBalanceScore,
        weeklyWorkingSets,
        weeklyVolumeKg,
        const ListEquality<String>().hash(zeroSetSubMuscles),
        const ListEquality<String>().hash(imbalanceHeadlines),
        const MapEquality<String, int>().hash(topMasteryGroups),
        dailyReadinessScore,
        proteinStreakDays,
        latestWeightKg,
      );
}
