import 'dart:convert';

import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';
import '../entities/anatomy_entities.dart';
import '../entities/body_metrics_entities.dart';
import '../entities/cardio_entities.dart';
import '../entities/mastery_entities.dart';
import '../entities/nutrition_entities.dart';
import '../entities/preferences_entities.dart';
import '../entities/share_export_entities.dart';
import '../entities/workout_entities.dart';
import 'unit_converter.dart';

/// Pure Dart engine for RFC-4180 CSV exports, portable read-only coach share
/// codes (`strive://share/v1/...`), and unit-aware Markdown summaries.
class ExportAndShareEngine {
  const ExportAndShareEngine();

  /// Canonical URI prefix for version 1 read-only coach share codes.
  static const String shareCodePrefix = 'strive://share/v1/';

  /// Neutralizes spreadsheet formula prefixes (`=`, `+`, `-`, `@`, `\t`, `\r`)
  /// on free-text CSV cells to prevent CSV formula injection (CWE-1236).
  static String _sanitizeFormulaCell(String value) {
    if (value.isEmpty) return value;
    final first = value.codeUnitAt(0);
    if (first == 0x3D || // '='
        first == 0x2B || // '+'
        first == 0x2D || // '-'
        first == 0x40 || // '@'
        first == 0x09 || // '\t'
        first == 0x0D) {
      return "'$value";
    }
    return value;
  }

  /// Escapes a single CSV field according to RFC 4180.
  ///
  /// Wraps cells containing commas, double quotes, CR, or LF in double quotes
  /// and doubles any internal quote characters. Set [sanitizeFormula] to `true`
  /// for user-authored free-text cells.
  static String escapeCsvCell(String value, {bool sanitizeFormula = false}) {
    final safe = sanitizeFormula ? _sanitizeFormulaCell(value) : value;
    final needsQuotes = safe.contains(',') ||
        safe.contains('"') ||
        safe.contains('\n') ||
        safe.contains('\r');
    if (!needsQuotes) return safe;
    final escaped = safe.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _stripSingleTrailingNewline(String text) {
    if (text.endsWith('\r\n')) return text.substring(0, text.length - 2);
    if (text.endsWith('\n')) return text.substring(0, text.length - 1);
    return text;
  }

  /// Exports workout sessions and sets chronologically as RFC-4180 CSV.
  String exportWorkoutsCsv({
    required List<WorkoutSession> sessions,
    required List<Exercise> exercises,
    required WeightUnit weightUnit,
  }) {
    final exerciseNames = <String, String>{
      for (final exercise in exercises) exercise.id: exercise.name,
    };

    final sortedSessions = [...sessions]..sort((a, b) {
        final cmp = a.startedAt.toUtc().compareTo(b.startedAt.toUtc());
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final buffer = StringBuffer()
      ..writeln(
        'session_id,session_name,started_at,exercise_name,set_type,weight_kg,'
        'display_weight,display_unit,reps,rpe,is_per_arm,superset_group,'
        'is_completed',
      );

    for (final session in sortedSessions) {
      final sortedSets = [...session.sets]..sort((a, b) {
          final cmp = a.orderIndex.compareTo(b.orderIndex);
          if (cmp != 0) return cmp;
          return a.id.compareTo(b.id);
        });

      final startedIso = session.startedAt.toUtc().toIso8601String();
      for (final set in sortedSets) {
        final exerciseName = exerciseNames[set.exerciseId] ?? set.exerciseId;
        final displayWeight = _formatCsvNumber(
          UnitConverter.fromCanonicalKg(set.weightKg, weightUnit),
          decimals: 2,
        );
        final row = <String>[
          escapeCsvCell(session.id),
          escapeCsvCell(session.name, sanitizeFormula: true),
          escapeCsvCell(startedIso),
          escapeCsvCell(exerciseName, sanitizeFormula: true),
          escapeCsvCell(set.setType.name),
          _formatCsvNumber(set.weightKg, decimals: 2),
          displayWeight,
          weightUnit.symbol,
          set.reps.toString(),
          set.rpe == null ? '' : _formatCsvNumber(set.rpe!, decimals: 1),
          set.isPerArm.toString(),
          escapeCsvCell(set.supersetGroupId ?? '', sanitizeFormula: true),
          set.isCompleted.toString(),
        ];
        buffer.writeln(row.join(','));
      }
    }

    return _stripSingleTrailingNewline(buffer.toString());
  }

  /// Exports nutrition entries chronologically as RFC-4180 CSV.
  String exportNutritionCsv({
    required List<NutritionEntry> entries,
    required EnergyUnit energyUnit,
  }) {
    final sorted = [...entries]..sort((a, b) {
        final cmp = a.loggedAt.toUtc().compareTo(b.loggedAt.toUtc());
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final buffer = StringBuffer()
      ..writeln(
        'entry_id,logged_at,meal_type,name,calories_kcal,display_energy,'
        'display_unit,protein_g,carbs_g,fat_g,fiber_g,notes',
      );

    for (final entry in sorted) {
      final displayEnergy = UnitConverter.fromCanonicalKcal(
        entry.caloriesKcal,
        energyUnit,
      ).round().toString();

      final row = <String>[
        escapeCsvCell(entry.id),
        escapeCsvCell(entry.loggedAt.toUtc().toIso8601String()),
        escapeCsvCell(entry.mealType.name),
        escapeCsvCell(entry.name, sanitizeFormula: true),
        _formatCsvNumber(entry.caloriesKcal, decimals: 1),
        displayEnergy,
        energyUnit.symbol,
        _formatCsvNumber(entry.proteinG, decimals: 1),
        _formatCsvNumber(entry.carbsG, decimals: 1),
        _formatCsvNumber(entry.fatG, decimals: 1),
        entry.fiberG == null ? '' : _formatCsvNumber(entry.fiberG!, decimals: 1),
        escapeCsvCell(entry.notes ?? '', sanitizeFormula: true),
      ];
      buffer.writeln(row.join(','));
    }

    return _stripSingleTrailingNewline(buffer.toString());
  }

  /// Exports body weight logs chronologically as RFC-4180 CSV.
  String exportBodyWeightCsv({
    required List<BodyWeightLog> logs,
    required WeightUnit weightUnit,
  }) {
    final sorted = [...logs]..sort((a, b) {
        final cmp = a.loggedAt.toUtc().compareTo(b.loggedAt.toUtc());
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final buffer = StringBuffer()
      ..writeln(
        'log_id,logged_at,weight_kg,display_weight,display_unit,'
        'body_fat_percent,notes',
      );

    for (final log in sorted) {
      final displayWeight = _formatCsvNumber(
        UnitConverter.fromCanonicalKg(log.weightKg, weightUnit),
        decimals: 1,
      );
      final row = <String>[
        escapeCsvCell(log.id),
        escapeCsvCell(log.loggedAt.toUtc().toIso8601String()),
        _formatCsvNumber(log.weightKg, decimals: 2),
        displayWeight,
        weightUnit.symbol,
        log.bodyFatPercent == null
            ? ''
            : _formatCsvNumber(log.bodyFatPercent!, decimals: 1),
        escapeCsvCell(log.notes ?? '', sanitizeFormula: true),
      ];
      buffer.writeln(row.join(','));
    }

    return _stripSingleTrailingNewline(buffer.toString());
  }

  /// Exports cardio sessions chronologically as RFC-4180 CSV.
  String exportCardioCsv({
    required List<CardioSession> sessions,
    required DistanceUnit distanceUnit,
    required EnergyUnit energyUnit,
  }) {
    final sorted = [...sessions]..sort((a, b) {
        final cmp = a.startedAt.toUtc().compareTo(b.startedAt.toUtc());
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final buffer = StringBuffer()
      ..writeln(
        'session_id,started_at,modality,zone,duration_seconds,distance_km,'
        'display_distance,distance_unit,calories_kcal,display_energy,'
        'energy_unit,avg_heart_rate_bpm,notes',
      );

    for (final session in sorted) {
      final distanceKm = session.distanceKm;
      final caloriesKcal = session.caloriesKcal;

      final row = <String>[
        escapeCsvCell(session.id),
        escapeCsvCell(session.startedAt.toUtc().toIso8601String()),
        escapeCsvCell(session.modality.name),
        escapeCsvCell(session.zone.name),
        session.durationSeconds.toString(),
        distanceKm == null ? '' : _formatCsvNumber(distanceKm, decimals: 2),
        distanceKm == null
            ? ''
            : _formatCsvNumber(
                UnitConverter.fromCanonicalKm(distanceKm, distanceUnit),
                decimals: 2,
              ),
        distanceUnit.symbol,
        caloriesKcal == null ? '' : _formatCsvNumber(caloriesKcal, decimals: 1),
        caloriesKcal == null
            ? ''
            : UnitConverter.fromCanonicalKcal(caloriesKcal, energyUnit)
                .round()
                .toString(),
        energyUnit.symbol,
        session.avgHeartRateBpm?.toString() ?? '',
        escapeCsvCell(session.notes ?? '', sanitizeFormula: true),
      ];
      buffer.writeln(row.join(','));
    }

    return _stripSingleTrailingNewline(buffer.toString());
  }

  /// Builds a deterministic, read-only [CoachShareSummary] snapshot from the
  /// current analytics and holistic health state.
  CoachShareSummary buildCoachShareSummary({
    required RankProgress rankProgress,
    required int coverageScore,
    required int liveBalanceScore,
    required List<WorkoutSession> sessions,
    required Map<String, SubMuscleStats> subMuscleStats,
    required List<ImbalanceAlert> imbalanceAlerts,
    required Map<String, MuscleMasteryStats> muscleGroupMastery,
    required int dailyReadinessScore,
    required int proteinStreakDays,
    double? latestWeightKg,
    String appName = 'STRIVE',
    DateTime? now,
  }) {
    final nowUtc = (now ?? DateTime.now()).toUtc();
    final windowStart = nowUtc.subtract(const Duration(days: 7));

    var weeklySets = 0;
    var weeklyVolumeKg = 0.0;
    for (final session in sessions) {
      for (final set in session.sets) {
        if (!set.countsTowardVolume) continue;
        final timestamp = (set.completedAt ?? session.startedAt).toUtc();
        if (!timestamp.isBefore(windowStart) && !timestamp.isAfter(nowUtc)) {
          weeklySets += 1;
          weeklyVolumeKg += set.volumeLoadKg;
        }
      }
    }

    final zeroSetNames = <String>[];
    if (subMuscleStats.isNotEmpty) {
      for (final id in AnatomyIds.allSubMuscles) {
        final stats = subMuscleStats[id];
        if (stats == null || stats.status == VolumeStatus.zero) {
          zeroSetNames.add(AnatomyIds.subMuscleDisplayNames[id] ?? id);
        }
      }
    }

    final imbalanceHeadlines = imbalanceAlerts
        .map((alert) => alert.title)
        .where((title) => title.trim().isNotEmpty)
        .toList(growable: false);

    final sortedMastery = muscleGroupMastery.entries.toList(growable: false)
      ..sort((a, b) {
        final levelCmp = b.value.level.compareTo(a.value.level);
        if (levelCmp != 0) return levelCmp;
        final xpCmp = b.value.totalXp.compareTo(a.value.totalXp);
        if (xpCmp != 0) return xpCmp;
        return a.key.compareTo(b.key);
      });

    final topMastery = <String, int>{};
    for (final entry in sortedMastery.take(4)) {
      final displayName = AnatomyIds.groupDisplayNames[entry.key] ?? entry.key;
      topMastery[displayName] = entry.value.level;
    }

    return CoachShareSummary(
      appName: appName,
      generatedAt: nowUtc,
      rankTierName: rankProgress.tier.displayName,
      level: rankProgress.level,
      totalXp: rankProgress.totalXp,
      streakWeeks: rankProgress.streakWeeks,
      weeklyCoverageScore: coverageScore.clamp(0, 100),
      liveBalanceScore: liveBalanceScore.clamp(0, 100),
      weeklyWorkingSets: weeklySets,
      weeklyVolumeKg: weeklyVolumeKg,
      zeroSetSubMuscles: List<String>.unmodifiable(zeroSetNames),
      imbalanceHeadlines: List<String>.unmodifiable(imbalanceHeadlines),
      topMasteryGroups: Map<String, int>.unmodifiable(topMastery),
      dailyReadinessScore: dailyReadinessScore.clamp(0, 100),
      proteinStreakDays: proteinStreakDays < 0 ? 0 : proteinStreakDays,
      latestWeightKg: latestWeightKg,
    );
  }

  /// Encodes a [CoachShareSummary] as a compact URL-safe share code.
  String encodeShareCode(CoachShareSummary summary) {
    final jsonText = jsonEncode(summary.toJson());
    final encoded = base64UrlEncode(utf8.encode(jsonText));
    return '$shareCodePrefix$encoded';
  }

  /// Decodes a `strive://share/v1/...` share code into a [CoachShareSummary].
  ///
  /// Throws [FormatException] when the prefix, base64 payload, UTF-8 bytes, or
  /// JSON object is invalid.
  CoachShareSummary decodeShareCode(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith(shareCodePrefix)) {
      throw const FormatException(
        'Invalid share code: expected strive://share/v1/ prefix.',
      );
    }

    final payload = trimmed.substring(shareCodePrefix.length);
    if (payload.isEmpty) {
      throw const FormatException('Invalid share code: empty payload.');
    }

    final List<int> bytes;
    try {
      bytes = base64Url.decode(base64Url.normalize(payload));
    } on FormatException {
      throw const FormatException('Invalid share code: malformed base64.');
    }

    final String jsonText;
    try {
      jsonText = utf8.decode(bytes);
    } on FormatException {
      throw const FormatException('Invalid share code: invalid UTF-8 payload.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(jsonText);
    } on FormatException {
      throw const FormatException('Invalid share code: malformed JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid share code: expected a JSON summary object.',
      );
    }

    final rankTierRaw = decoded['rankTierName'];
    final levelRaw = decoded['level'];
    final generatedAtRaw = decoded['generatedAt'];
    if (rankTierRaw is! String ||
        rankTierRaw.trim().isEmpty ||
        levelRaw is! num ||
        generatedAtRaw is! String ||
        DateTime.tryParse(generatedAtRaw) == null) {
      throw const FormatException(
        'Invalid share code: missing or invalid coach summary fields.',
      );
    }

    try {
      return CoachShareSummary.fromJson(decoded);
    } on TypeError {
      throw const FormatException(
        'Invalid share code: malformed coach summary field types.',
      );
    }
  }

  /// Formats a concise, unit-aware Markdown report suitable for sharing with
  /// a coach or training partner.
  String formatCoachMarkdownReport({
    required CoachShareSummary summary,
    required UserPreferences preferences,
  }) {
    final dateUtc = summary.generatedAt.toUtc();
    final dateLabel = '${dateUtc.year.toString().padLeft(4, '0')}-'
        '${dateUtc.month.toString().padLeft(2, '0')}-'
        '${dateUtc.day.toString().padLeft(2, '0')}';

    final tonnageText = UnitConverter.formatVolume(
      summary.weeklyVolumeKg,
      preferences.weightUnit,
    );

    final buffer = StringBuffer()
      ..writeln('# ${summary.appName} Coach Report ($dateLabel)')
      ..writeln()
      ..writeln(
        '- **Rank:** ${summary.rankTierName} (Lvl ${summary.level} · '
        '${summary.totalXp} XP)',
      )
      ..writeln('- **Training streak:** ${summary.streakWeeks} weeks')
      ..writeln(
        '- **Routine coverage:** ${summary.weeklyCoverageScore}% · '
        '**Live balance:** ${summary.liveBalanceScore}%',
      )
      ..writeln(
        '- **Last 7 days:** ${summary.weeklyWorkingSets} working sets · '
        '$tonnageText',
      )
      ..writeln(
        '- **Readiness:** ${summary.dailyReadinessScore}/100 · '
        '**Protein streak:** ${summary.proteinStreakDays} days',
      );

    if (summary.latestWeightKg != null) {
      final weightText = UnitConverter.formatWeight(
        summary.latestWeightKg!,
        preferences.weightUnit,
        decimals: 1,
      );
      buffer.writeln('- **Latest bodyweight:** $weightText');
    }

    if (summary.topMasteryGroups.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Top muscle mastery');
      for (final entry in summary.topMasteryGroups.entries) {
        buffer.writeln('- ${entry.key}: Lvl ${entry.value}');
      }
    }

    buffer
      ..writeln()
      ..writeln('## Blind spots (0 sets)');
    if (summary.zeroSetSubMuscles.isEmpty) {
      buffer.writeln('- None — all tracked sub-muscles hit.');
    } else {
      buffer.writeln('- ${summary.zeroSetSubMuscles.join(', ')}');
    }

    buffer
      ..writeln()
      ..writeln('## Structural imbalance alerts');
    if (summary.imbalanceHeadlines.isEmpty) {
      buffer.writeln('- No active imbalance alerts.');
    } else {
      for (final headline in summary.imbalanceHeadlines) {
        buffer.writeln('- $headline');
      }
    }

    return buffer.toString().trimRight();
  }

  static String _formatCsvNumber(double value, {required int decimals}) {
    final fixed = value.toStringAsFixed(decimals);
    if (!fixed.contains('.')) return fixed;
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}
