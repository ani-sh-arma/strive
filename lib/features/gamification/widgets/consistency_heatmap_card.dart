import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/strength_analytics_engine.dart';
import '../../../core/widgets/athletic_widgets.dart';

/// GitHub-style 12-week training consistency calendar grid using the STRIVE
/// OLED emerald ramp, legend, and tabular summary metrics.
class ConsistencyHeatmapCard extends StatelessWidget {
  const ConsistencyHeatmapCard({
    super.key,
    required this.heatmap,
    this.weeks = StrengthAnalyticsEngine.defaultConsistencyWeeks,
    this.now,
  });

  /// Map of normalized UTC calendar day keys to completed working sets logged.
  final Map<DateTime, int> heatmap;

  /// Number of Monday-anchored calendar weeks to display (columns).
  final int weeks;

  /// Optional reference timestamp for deterministic widget tests.
  final DateTime? now;

  static int _levelForSets(int sets) {
    if (sets <= 0) return 0;
    if (sets <= 5) return 1;
    if (sets <= 11) return 2;
    if (sets <= 19) return 3;
    return 4;
  }

  static Color _colorForLevel(int level) => switch (level) {
        0 => AppColors.surfaceRaised,
        1 => AppColors.sageMint.withValues(alpha: 0.28),
        2 => AppColors.sageMint.withValues(alpha: 0.52),
        3 => AppColors.sageMint.withValues(alpha: 0.78),
        _ => AppColors.sageMint,
      };

  static Color _borderForLevel(int level) =>
      level == 0 ? AppColors.borderSubtle : AppColors.transparent;

  @override
  Widget build(BuildContext context) {
    final referenceNow = now ?? DateTime.now();
    final todayUtc = StrengthAnalyticsEngine.utcDayKey(referenceNow);
    final currentMonday = StrengthAnalyticsEngine.mondayOfWeekUtc(referenceNow);
    final rangeStart = currentMonday.subtract(Duration(days: (weeks - 1) * 7));

    // Normalize caller keys defensively so local/time-bearing keys still match.
    final normalized = <DateTime, int>{};
    heatmap.forEach((key, value) {
      if (value <= 0) return;
      final day = DateTime.utc(key.year, key.month, key.day);
      normalized[day] = (normalized[day] ?? 0) + value;
    });

    var activeDays = 0;
    var totalSets = 0;
    var bestWeekSets = 0;
    final weekColumns = <List<DateTime>>[];
    final monthHeaders = List<String?>.filled(weeks, null);
    int? lastLabeledMonth;

    for (var w = 0; w < weeks; w++) {
      final weekStart = rangeStart.add(Duration(days: w * 7));
      final days = <DateTime>[];
      var weekTotal = 0;

      for (var d = 0; d < 7; d++) {
        final day = DateTime.utc(
          weekStart.year,
          weekStart.month,
          weekStart.day + d,
        );
        days.add(day);
        if (!day.isAfter(todayUtc)) {
          final sets = normalized[day] ?? 0;
          if (sets > 0) {
            activeDays += 1;
            totalSets += sets;
            weekTotal += sets;
          }
        }
      }

      if (weekTotal > bestWeekSets) {
        bestWeekSets = weekTotal;
      }

      final displayMonth = weekStart.month;
      if (lastLabeledMonth != displayMonth) {
        monthHeaders[w] = DateFormat('MMM').format(weekStart);
        lastLabeledMonth = displayMonth;
      }

      weekColumns.add(days);
    }

    return ObsidianCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Active days',
                  value: '$activeDays',
                  accentColor: activeDays > 0
                      ? AppColors.sageMint
                      : AppColors.ink,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryMetric(
                  label: 'Working sets',
                  value: '$totalSets',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryMetric(
                  label: 'Best week',
                  value: '$bestWeekSets sets',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              const dayLabelWidth = 24.0;
              const gap = 3.0;
              final availableGridWidth =
                  (constraints.maxWidth - dayLabelWidth - 6).clamp(120.0, 600.0);
              final cellSize =
                  ((availableGridWidth - (gap * (weeks - 1))) / weeks)
                      .clamp(10.0, 22.0);
              final gridWidth = (cellSize * weeks) + (gap * (weeks - 1));

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month label strip
                    Padding(
                      padding: const EdgeInsets.only(left: dayLabelWidth + 6),
                      child: SizedBox(
                        width: gridWidth,
                        height: 18,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (var w = 0; w < weeks; w++)
                              if (monthHeaders[w] != null &&
                                  (w == 0 ||
                                      w <= weeks - 2 ||
                                      monthHeaders[w - 1] == null))
                                Positioned(
                                  left: w * (cellSize + gap),
                                  top: 0,
                                  child: Text(
                                    monthHeaders[w]!,
                                    style: AppTypography.labelSmall.copyWith(
                                      fontSize: 11,
                                      letterSpacing: 0.1,
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Weekday gutter (Mon / Wed / Fri)
                        SizedBox(
                          width: dayLabelWidth,
                          child: Column(
                            children: List.generate(7, (row) {
                              final label = switch (row) {
                                0 => 'M',
                                2 => 'W',
                                4 => 'F',
                                _ => '',
                              };
                              return Container(
                                height: cellSize,
                                margin: EdgeInsets.only(
                                  bottom: row == 6 ? 0 : gap,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  label,
                                  style: AppTypography.labelSmall.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 0,
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // 12 x 7 calendar cells
                        Row(
                          children: List.generate(weeks, (col) {
                            final days = weekColumns[col];
                            return Padding(
                              padding: EdgeInsets.only(
                                right: col == weeks - 1 ? 0 : gap,
                              ),
                              child: Column(
                                children: List.generate(7, (row) {
                                  final day = days[row];
                                  final isFuture = day.isAfter(todayUtc);
                                  final sets =
                                      isFuture ? 0 : (normalized[day] ?? 0);
                                  final level = _levelForSets(sets);
                                  final isToday = day == todayUtc;
                                  final tooltipLabel = isFuture
                                      ? DateFormat('MMM d').format(day)
                                      : '${DateFormat('MMM d').format(day)}: '
                                          '$sets working ${sets == 1 ? 'set' : 'sets'}';

                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: row == 6 ? 0 : gap,
                                    ),
                                    child: Tooltip(
                                      message: tooltipLabel,
                                      child: Container(
                                        width: cellSize,
                                        height: cellSize,
                                        decoration: BoxDecoration(
                                          color: isFuture
                                              ? AppColors.surface
                                              : _colorForLevel(level),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                            color: isToday
                                                ? AppColors.ink
                                                    .withValues(alpha: 0.7)
                                                : isFuture
                                                    ? AppColors.borderSubtle
                                                        .withValues(alpha: 0.4)
                                                    : _borderForLevel(level),
                                            width: isToday ? 1.2 : 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  totalSets == 0
                      ? 'No working sets logged in the last $weeks weeks.'
                      : 'Trailing $weeks-week training calendar',
                  style: AppTypography.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Less',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(width: 5),
                  for (var lvl = 0; lvl <= 4; lvl++)
                    Padding(
                      padding: EdgeInsets.only(right: lvl == 4 ? 0 : 3),
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _colorForLevel(lvl),
                          borderRadius: BorderRadius.circular(2.5),
                          border: Border.all(
                            color: _borderForLevel(lvl),
                            width: 0.7,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 5),
                  Text(
                    'More',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.accentColor = AppColors.ink,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.metricMedium(color: accentColor)
                  .copyWith(fontSize: 15),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.labelSmall.copyWith(
                fontSize: 11,
                letterSpacing: 0.1,
                color: AppColors.inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
