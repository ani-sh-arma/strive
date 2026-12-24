import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/anatomy_ids.dart';
import '../../../core/domain/engines/routine_simulator_engine.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/analytics_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';

/// Live preview card inside `RoutineBuilderScreen` showing projected weekly
/// coverage %, 11-group status bars, missed muscles, balance notes, an
/// optional sibling-routine toggle, and a 1-tap action to fill missed muscles.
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
        ? AppColors.sageMint
        : result.coverageScore >= 55
            ? AppColors.focusBlue
            : AppColors.ochre;

    final zeroIds = result.zeroSetSubMuscleIds;
    final visibleZeroIds = zeroIds.take(6).toList(growable: false);
    final hiddenZeroCount = zeroIds.length - visibleZeroIds.length;

    return ObsidianCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Muscle balance preview',
                      style: AppTypography.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${result.coveredSubMuscleCount} of ${AnatomyIds.allSubMuscles.length} muscles covered, ${UnitConverter.formatSetCount(result.totalWeeklySets)} weekly sets',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: scoreColor.withValues(alpha: 0.35),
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
                      'Covered',
                      style: AppTypography.labelSmall.copyWith(
                        color: scoreColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (siblingRoutineCount > 0 && onIncludeSiblingsChanged != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_view_week_outlined,
                    size: 16,
                    color: AppColors.inkSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Include $siblingRoutineCount other saved ${siblingRoutineCount == 1 ? 'routine' : 'routines'}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 26,
                    child: Switch.adaptive(
                      value: includeSiblings,
                      activeThumbColor: AppColors.sageMint,
                      activeTrackColor:
                          AppColors.sageMint.withValues(alpha: 0.35),
                      onChanged: onIncludeSiblingsChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          Column(
            children: result.muscleGroupStats.map((group) {
              return _GroupStatusBar(group: group);
            }).toList(growable: false),
          ),

          if (zeroIds.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.visibility_off_outlined,
                  size: 14,
                  color: AppColors.ochre,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${zeroIds.length} missed ${zeroIds.length == 1 ? 'muscle' : 'muscles'}',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.ochre,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final id in visibleZeroIds)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.ochre.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Text(
                      AnatomyIds.subMuscleDisplayNames[id] ?? id,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.inkSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                if (hiddenZeroCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceControl,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      '+$hiddenZeroCount more',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.inkMuted,
                        fontSize: 10.5,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.sageMint.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.sageMint.withValues(alpha: 0.32),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.sageMint,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All 28 muscles covered.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.sageMint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (result.imbalanceAlerts.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Balance notes (${result.imbalanceAlerts.length})',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.inkSecondary,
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

          if (zeroIds.isNotEmpty && hasSuggestedFixes && onAutoFixGaps != null)
            ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('auto_fix_gaps_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryCta,
                  foregroundColor: AppColors.textOnAccent,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onAutoFixGaps,
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: Text(
                  suggestedFixCount > 0
                      ? 'Fill missed muscles (+$suggestedFixCount)'
                      : 'Fill missed muscles',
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
        VolumeStatus.low => AppColors.ochre,
        VolumeStatus.optimal => AppColors.sageMint,
        VolumeStatus.high => AppColors.mutedCoral,
      };

  String get _statusLabel => switch (group.status) {
        VolumeStatus.zero => 'None',
        VolumeStatus.low => 'Light',
        VolumeStatus.optimal => 'On target',
        VolumeStatus.high => 'High',
      };

  @override
  Widget build(BuildContext context) {
    final targetSum = group.subMuscles.fold<double>(
      0.0,
      (sum, s) => sum + s.targetWeeklySets,
    );
    final denominator = targetSum <= 0 ? 10.0 : targetSum;
    final fillFraction =
        (group.effectiveWeeklySets / denominator).clamp(0.0, 1.0);
    final label =
        AnatomyIds.groupDisplayNames[group.muscleGroupId] ?? group.muscleGroupId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: group.status == VolumeStatus.zero
                    ? AppColors.inkMuted
                    : AppColors.inkSecondary,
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
                color: AppColors.surfaceRaised,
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
            width: 34,
            child: Text(
              UnitConverter.formatSetCount(group.effectiveWeeklySets),
              textAlign: TextAlign.right,
              style: AppTypography.metricSmall(
                color: group.status == VolumeStatus.zero
                    ? AppColors.inkMuted
                    : AppColors.ink,
              ).copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 56,
            child: Text(
              _statusLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTypography.labelSmall.copyWith(
                color: group.status == VolumeStatus.zero
                    ? AppColors.inkMuted
                    : _statusColor,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImbalanceRow extends StatelessWidget {
  const _ImbalanceRow({required this.alert});

  final ImbalanceAlert alert;

  Color get _severityColor => switch (alert.severity) {
        ImbalanceSeverity.high => AppColors.mutedCoral,
        ImbalanceSeverity.moderate => AppColors.ochre,
        ImbalanceSeverity.mild => AppColors.focusBlue,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _severityColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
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
                    color: AppColors.inkSecondary,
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
