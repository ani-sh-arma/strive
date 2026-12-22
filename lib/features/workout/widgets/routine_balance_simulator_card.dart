import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/anatomy_ids.dart';
import '../../../core/domain/engines/routine_simulator_engine.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/analytics_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';

/// Live preview card inside `RoutineBuilderScreen` showing projected weekly
/// coverage %, 11-group status bars, zero-set blind spots, structural
/// imbalance alerts, an optional sibling-routine toggle, and a 1-tap
/// "Auto-Fix Gaps" action.
class RoutineBalanceSimulatorCard extends StatelessWidget {
  const RoutineBalanceSimulatorCard({
    super.key,
    required this.result,
    this.siblingRoutineCount = 0,
    this.includeSiblings = false,
    this.onIncludeSiblingsChanged,
    this.onAutoFixGaps,
    this.hasSuggestedFixes = false,
    this.suggestedFixCount = 0,
  });

  final RoutineSimulationResult result;
  final int siblingRoutineCount;
  final bool includeSiblings;
  final ValueChanged<bool>? onIncludeSiblingsChanged;
  final VoidCallback? onAutoFixGaps;
  final bool hasSuggestedFixes;
  final int suggestedFixCount;

  @override
  Widget build(BuildContext context) {
    final scoreColor = result.coverageScore >= 85
        ? AppColors.accentEmerald
        : result.coverageScore >= 55
            ? AppColors.accentCyan
            : AppColors.accentAmber;

    final zeroIds = result.zeroSetSubMuscleIds;
    final visibleZeroIds = zeroIds.take(6).toList(growable: false);
    final hiddenZeroCount = zeroIds.length - visibleZeroIds.length;

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: title + live coverage score readout
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Balance simulator',
                      style: AppTypography.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${result.coveredSubMuscleCount}/${AnatomyIds.allSubMuscles.length} sub-muscles • ${UnitConverter.formatSetCount(result.totalWeeklySets)} sets',
                      style: AppTypography.bodySmall.copyWith(
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: scoreColor.withValues(alpha: 0.42),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${result.coverageScore}%',
                      style: AppTypography.metricMedium(color: scoreColor),
                    ),
                    Text(
                      'Coverage',
                      style: AppTypography.labelSmall.copyWith(
                        color: scoreColor,
                        fontSize: 9.5,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Optional full-week sibling routine toggle
          if (siblingRoutineCount > 0 && onIncludeSiblingsChanged != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_view_week_rounded,
                    size: 16,
                    color: AppColors.accentCyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Include $siblingRoutineCount other saved ${siblingRoutineCount == 1 ? 'routine' : 'routines'}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 26,
                    child: Switch.adaptive(
                      value: includeSiblings,
                      activeThumbColor: AppColors.accentEmerald,
                      activeTrackColor:
                          AppColors.accentEmerald.withValues(alpha: 0.35),
                      onChanged: onIncludeSiblingsChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 11-group status bars
          Column(
            children: result.muscleGroupStats.map((group) {
              return _GroupStatusBar(group: group);
            }).toList(growable: false),
          ),

          // Zero-set blind spot chips
          if (zeroIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.visibility_off_outlined,
                  size: 14,
                  color: AppColors.accentAmber,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${zeroIds.length} zero-set ${zeroIds.length == 1 ? 'blind spot' : 'blind spots'}',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.accentAmber,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final id in visibleZeroIds)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.accentAmber.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Text(
                      AnatomyIds.subMuscleDisplayNames[id] ?? id,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                if (hiddenZeroCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHighest,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      '+$hiddenZeroCount more',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        letterSpacing: 0,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accentEmerald.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentEmerald.withValues(alpha: 0.38),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.accentEmerald,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Zero blind spots — all 28 sub-muscles covered.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.accentEmerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Projected imbalance alerts
          if (result.imbalanceAlerts.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Projected imbalances (${result.imbalanceAlerts.length})',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
                fontFeatures: AppTypography.tabularFeatures,
              ),
            ),
            const SizedBox(height: 6),
            ...result.imbalanceAlerts.take(3).map(
                  (alert) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _ImbalanceRow(alert: alert),
                  ),
                ),
          ],

          // 1-tap Auto-Fix Gaps action
          if (zeroIds.isNotEmpty && hasSuggestedFixes && onAutoFixGaps != null)
            ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('auto_fix_gaps_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentEmerald,
                  foregroundColor: AppColors.textOnAccent,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onAutoFixGaps,
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: Text(
                  suggestedFixCount > 0
                      ? 'Auto-Fix Gaps (+$suggestedFixCount)'
                      : 'Auto-Fix Gaps',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textOnAccent,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupStatusBar extends StatelessWidget {
  const _GroupStatusBar({required this.group});

  final MuscleGroupStats group;

  Color get _statusColor => switch (group.status) {
        VolumeStatus.zero => AppColors.zeroSets,
        VolumeStatus.low => AppColors.lowAmber,
        VolumeStatus.optimal => AppColors.optimalEmerald,
        VolumeStatus.high => AppColors.highCoral,
      };

  @override
  Widget build(BuildContext context) {
    final targetSum = group.subMuscles.fold<double>(
      0.0,
      (sum, s) => sum + s.targetWeeklySets,
    );
    final denominator = targetSum <= 0 ? 10.0 : targetSum;
    final fillFraction = (group.effectiveWeeklySets / denominator)
        .clamp(0.0, 1.0);
    final label =
        AnatomyIds.groupDisplayNames[group.muscleGroupId] ?? group.muscleGroupId;
    final zeroCount = group.zeroSetSubMuscleCount;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: group.status == VolumeStatus.zero
                    ? AppColors.textMuted
                    : AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 6,
                color: AppColors.surfaceElevated,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: group.effectiveWeeklySets > 0
                      ? fillFraction.clamp(0.06, 1.0)
                      : 0.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _statusColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: Text(
              '${UnitConverter.formatSetCount(group.effectiveWeeklySets)} s',
              textAlign: TextAlign.right,
              style: AppTypography.metricSmall(
                color: group.status == VolumeStatus.zero
                    ? AppColors.textMuted
                    : _statusColor,
              ).copyWith(fontSize: 11),
            ),
          ),
          if (zeroCount > 0) ...[
            const SizedBox(width: 4),
            Tooltip(
              message: '$zeroCount uncovered head${zeroCount == 1 ? '' : 's'}',
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.accentAmber,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ] else
            const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _ImbalanceRow extends StatelessWidget {
  const _ImbalanceRow({required this.alert});

  final ImbalanceAlert alert;

  Color get _severityColor => switch (alert.severity) {
        ImbalanceSeverity.high => AppColors.accentCoral,
        ImbalanceSeverity.moderate => AppColors.accentAmber,
        ImbalanceSeverity.mild => AppColors.accentCyan,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _severityColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: _severityColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: AppTypography.labelMedium.copyWith(
                    color: _severityColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  alert.description,
                  style: AppTypography.bodySmall.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
