import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/cardio_entities.dart';
import '../../core/domain/entities/health_sync_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'cardio_providers.dart';
import 'widgets/log_cardio_sheet.dart';
import 'widgets/readiness_checkin_sheet.dart';

/// Full OLED dark screen for daily readiness scoring, Zone 2 / HIIT conditioning
/// logging, daily steps tracking, and health platform sync status.
class CardioScreen extends ConsumerWidget {
  const CardioScreen({super.key});

  Future<void> _openLogSheet(BuildContext context) async {
    final xp = await LogCardioSheet.show(context);
    if (xp == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          xp > 0
              ? 'Cardio session saved · +$xp XP'
              : 'Cardio session saved.',
        ),
      ),
    );
  }

  Future<void> _openCheckinSheet(BuildContext context) async {
    final result = await ReadinessCheckinSheet.show(context);
    if (result == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.stepGoalXpAwarded
              ? 'Readiness updated · +${ReadinessAndCardioEngine.dailyStepGoalXp} XP step goal!'
              : 'Readiness check-in saved.',
        ),
      ),
    );
  }

  Future<void> _addQuickSteps(BuildContext context, WidgetRef ref) async {
    final awarded = await ref.read(cardioActionsProvider).addQuickSteps(1000);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          awarded
              ? '+1,000 steps · +${ReadinessAndCardioEngine.dailyStepGoalXp} XP step goal!'
              : 'Added 1,000 steps to today.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness = ref.watch(dailyReadinessProvider);
    final summary = ref.watch(weeklyCardioSummaryProvider);
    final latestSnapshot = ref.watch(latestHealthSnapshotProvider);
    final syncStatus = ref.watch(healthSyncStatusProvider).valueOrNull;
    final sessions = ref.watch(cardioSessionsProvider).valueOrNull ?? const [];
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      appBar: AppBar(
        title: const Text('Cardio & readiness'),
        actions: [
          IconButton(
            tooltip: 'Readiness check-in',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _openCheckinSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _DailyReadinessHeroCard(
            readiness: readiness,
            snapshot: latestSnapshot,
            todaySteps: summary.todaySteps,
            onCheckIn: () => _openCheckinSheet(context),
          ),
          const SizedBox(height: 12),
          _HealthPlatformStrip(
            status: syncStatus,
            onTap: () => _openCheckinSheet(context),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Weekly conditioning',
            subtitle: 'Rolling 7-day aerobic & high-intensity totals',
          ),
          const SizedBox(height: 10),
          _WeeklyKpiGrid(
            summary: summary,
            prefs: prefs,
          ),
          const SizedBox(height: 12),
          _TodayStepsCard(
            summary: summary,
            onAddThousand: () => _addQuickSteps(context, ref),
            onEdit: () => _openCheckinSheet(context),
          ),
          const SizedBox(height: 16),
          GradientAccentButton(
            key: const Key('log_cardio_cta'),
            label: 'Log cardio',
            icon: Icons.directions_run_rounded,
            onPressed: () => _openLogSheet(context),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Recent sessions',
            subtitle: sessions.isEmpty
                ? 'Log Zone 2 or HIIT work to track conditioning load'
                : '${sessions.length} ${sessions.length == 1 ? 'session' : 'sessions'} logged',
          ),
          const SizedBox(height: 10),
          if (sessions.isEmpty)
            const _EmptyCardioState()
          else
            ...sessions.map(
              (session) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CardioSessionCard(
                  session: session,
                  prefs: prefs,
                  onDelete: () async {
                    await ref
                        .read(cardioActionsProvider)
                        .deleteCardioSession(session.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cardio session deleted.')),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Color _readinessColor(ReadinessBand band) => switch (band) {
      ReadinessBand.peak => AppColors.accentEmerald,
      ReadinessBand.ready => AppColors.accentCyan,
      ReadinessBand.moderate => AppColors.accentAmber,
      ReadinessBand.recover => AppColors.accentCoral,
    };

class _DailyReadinessHeroCard extends StatelessWidget {
  const _DailyReadinessHeroCard({
    required this.readiness,
    required this.snapshot,
    required this.todaySteps,
    required this.onCheckIn,
  });

  final DailyReadinessScore readiness;
  final HealthReadinessSnapshot? snapshot;
  final int todaySteps;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final accent = _readinessColor(readiness.band);
    final sleepLabel = snapshot?.sleep != null
        ? '${snapshot!.sleep!.totalHours.toStringAsFixed(1)}h'
        : '--';
    final hrvLabel = snapshot?.hrv != null
        ? '${snapshot!.hrv!.rmssdMs.round()} ms'
        : '--';
    final muscleLabel = '${readiness.muscleRecoveryComponent.round()}%';
    final stepsLabel = todaySteps >= 1000
        ? '${(todaySteps / 1000).toStringAsFixed(1)}k'
        : '$todaySteps';

    return ObsidianCard(
      useHeroGradient: true,
      borderColor: accent.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    const Text(
                      'Daily readiness',
                      style: AppTypography.labelLarge,
                    ),
                    Container(
                      key: const Key('readiness_band_pill'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border:
                            Border.all(color: accent.withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        readiness.band.displayName,
                        style: AppTypography.labelSmall.copyWith(
                          color: accent,
                          letterSpacing: 0.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                key: const Key('readiness_checkin_button'),
                onPressed: onCheckIn,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor:
                      AppColors.surfaceHighest.withValues(alpha: 0.65),
                  foregroundColor: AppColors.textPrimary,
                ),
                icon: const Icon(Icons.sync_rounded, size: 15),
                label: Text(readiness.hasHealthData ? 'Check-in' : 'Sync'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${readiness.score}',
                key: const Key('readiness_score_value'),
                style: AppTypography.tabular(
                  AppTypography.displayHero.copyWith(
                    fontSize: 44,
                    color: accent,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 7, left: 4),
                child: Text(
                  '/100',
                  style: AppTypography.metricMedium(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        readiness.headline,
                        style: AppTypography.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        readiness.guidance,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (readiness.cardioLoadPenalty > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Recent conditioning load: −${readiness.cardioLoadPenalty.round()} pts',
              style: AppTypography.tabular(
                AppTypography.labelSmall.copyWith(
                  color: AppColors.accentAmber,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: AppColors.borderSubtle, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniHeroStat(
                  label: 'Sleep',
                  value: sleepLabel,
                  icon: Icons.bedtime_outlined,
                ),
              ),
              Expanded(
                child: _MiniHeroStat(
                  label: 'HRV',
                  value: hrvLabel,
                  icon: Icons.monitor_heart_outlined,
                ),
              ),
              Expanded(
                child: _MiniHeroStat(
                  label: 'Muscles',
                  value: muscleLabel,
                  icon: Icons.bolt_rounded,
                ),
              ),
              Expanded(
                child: _MiniHeroStat(
                  label: 'Steps',
                  value: stepsLabel,
                  icon: Icons.directions_walk_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniHeroStat extends StatelessWidget {
  const _MiniHeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.metricSmall(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _HealthPlatformStrip extends StatelessWidget {
  const _HealthPlatformStrip({
    required this.status,
    required this.onTap,
  });

  final HealthSyncStatus? status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final platform = status?.platform ?? HealthPlatform.manualOnly;
    final platformLabel = platform == HealthPlatform.manualOnly
        ? 'Offline manual'
        : platform.displayName;
    final permState = status?.permissionState ?? HealthPermissionState.unavailable;

    final (stateLabel, stateColor) = switch (permState) {
      HealthPermissionState.granted => ('Connected', AppColors.accentEmerald),
      HealthPermissionState.notRequested => ('Ready', AppColors.accentCyan),
      HealthPermissionState.denied => ('Denied', AppColors.accentAmber),
      HealthPermissionState.unavailable => (
          platform == HealthPlatform.manualOnly ? 'Manual' : 'Unavailable',
          AppColors.textSecondary,
        ),
    };

    final icon = switch (platform) {
      HealthPlatform.appleHealth => Icons.favorite_outline_rounded,
      HealthPlatform.healthConnect => Icons.health_and_safety_outlined,
      HealthPlatform.manualOnly => Icons.edit_note_rounded,
    };

    return ObsidianCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              platformLabel,
              style: AppTypography.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: stateColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: stateColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              stateLabel,
              style: AppTypography.labelSmall.copyWith(
                color: stateColor,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyKpiGrid extends StatelessWidget {
  const _WeeklyKpiGrid({
    required this.summary,
    required this.prefs,
  });

  final WeeklyCardioSummary summary;
  final UserPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final distanceLabel = UnitConverter.formatDistance(
      summary.totalDistanceKm,
      prefs.distanceUnit,
    );
    final energyLabel = UnitConverter.formatEnergy(
      summary.totalCaloriesKcal,
      prefs.energyUnit,
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Zone 2 aerobic',
                value: '${summary.zone2Minutes} min',
                icon: Icons.air_rounded,
                accentColor: AppColors.accentEmerald,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'HIIT (Z4–5)',
                value: '${summary.hiitMinutes} min',
                icon: Icons.local_fire_department_rounded,
                accentColor: AppColors.accentAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Distance (7d)',
                value: distanceLabel,
                icon: Icons.route_rounded,
                accentColor: AppColors.accentCyan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'Energy (7d)',
                value: energyLabel,
                icon: Icons.bolt_rounded,
                accentColor: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricMedium(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _TodayStepsCard extends StatelessWidget {
  const _TodayStepsCard({
    required this.summary,
    required this.onAddThousand,
    required this.onEdit,
  });

  final WeeklyCardioSummary summary;
  final VoidCallback onAddThousand;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0');
    final stepsText = formatter.format(summary.todaySteps);
    final goalText = formatter.format(summary.todayStepGoal);

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.directions_walk_rounded,
                size: 18,
                color: AppColors.accentEmerald,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    const Text(
                      "Today's steps",
                      style: AppTypography.titleSmall,
                    ),
                    if (summary.isStepGoalMet)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.accentEmerald.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Goal met',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.accentEmerald,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$stepsText / $goalText',
                  key: const Key('today_steps_readout'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metricSmall(
                    color: summary.isStepGoalMet
                        ? AppColors.accentEmerald
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: AppColors.surfaceHighest,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: summary.stepProgress,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.kineticEmerald,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '7d total: ${formatter.format(summary.weeklySteps)} steps',
                  style: AppTypography.tabular(AppTypography.bodySmall),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                key: const Key('quick_add_steps_button'),
                onPressed: onAddThousand,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('+1,000 steps'),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text('Edit'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardioSessionCard extends StatelessWidget {
  const _CardioSessionCard({
    required this.session,
    required this.prefs,
    required this.onDelete,
  });

  final CardioSession session;
  final UserPreferences prefs;
  final VoidCallback onDelete;

  IconData _modalityIcon(CardioModality modality) => switch (modality) {
        CardioModality.run => Icons.directions_run_rounded,
        CardioModality.walk => Icons.directions_walk_rounded,
        CardioModality.cycle => Icons.pedal_bike_rounded,
        CardioModality.row => Icons.rowing_rounded,
        CardioModality.swim => Icons.pool_rounded,
        CardioModality.elliptical => Icons.directions_run_outlined,
        CardioModality.stairClimber => Icons.stairs_rounded,
        CardioModality.hiit => Icons.flash_on_rounded,
        CardioModality.other => Icons.favorite_outline_rounded,
      };

  Color _zoneColor(CardioZone zone) => switch (zone) {
        CardioZone.zone1Recovery => AppColors.accentCyan,
        CardioZone.zone2Aerobic => AppColors.accentEmerald,
        CardioZone.zone3Tempo => AppColors.textSecondary,
        CardioZone.zone4Threshold => AppColors.accentAmber,
        CardioZone.zone5Hiit => AppColors.accentCoral,
      };

  @override
  Widget build(BuildContext context) {
    final zoneColor = _zoneColor(session.zone);
    final dateLabel = DateFormat('MMM d · HH:mm').format(session.startedAt.toLocal());
    final durationLabel = UnitConverter.formatDuration(
      Duration(seconds: session.durationSeconds),
    );
    final distanceLabel = (session.distanceKm != null && session.distanceKm! > 0)
        ? UnitConverter.formatDistance(session.distanceKm!, prefs.distanceUnit)
        : null;
    final paceLabel = (session.distanceKm != null && session.distanceKm! > 0)
        ? ReadinessAndCardioEngine.formatPace(
            distanceKm: session.distanceKm!,
            durationSeconds: session.durationSeconds,
            unit: prefs.distanceUnit,
          )
        : null;
    final energyLabel =
        (session.caloriesKcal != null && session.caloriesKcal! > 0)
            ? UnitConverter.formatEnergy(session.caloriesKcal!, prefs.energyUnit)
            : null;
    final hrLabel = (session.avgHeartRateBpm != null && session.avgHeartRateBpm! > 0)
        ? '${session.avgHeartRateBpm} bpm'
        : null;

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: zoneColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: zoneColor.withValues(alpha: 0.32)),
                ),
                child: Icon(
                  _modalityIcon(session.modality),
                  size: 19,
                  color: zoneColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            session.modality.displayName,
                            style: AppTypography.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: zoneColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: zoneColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            session.zone.shortLabel,
                            style: AppTypography.metricSmall(
                              color: zoneColor,
                            ).copyWith(fontSize: 10.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(dateLabel, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete session',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.textMuted,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _SessionMetricChip(value: durationLabel, label: 'time'),
              if (distanceLabel != null)
                _SessionMetricChip(value: distanceLabel, label: 'dist'),
              if (paceLabel != null && paceLabel != '--')
                _SessionMetricChip(
                  value: paceLabel,
                  label: 'pace',
                  color: AppColors.accentCyan,
                ),
              if (hrLabel != null)
                _SessionMetricChip(
                  value: hrLabel,
                  label: 'avg',
                  color: AppColors.accentCoral,
                ),
              if (energyLabel != null)
                _SessionMetricChip(value: energyLabel, label: 'burn'),
            ],
          ),
          if (session.notes != null && session.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              session.notes!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SessionMetricChip extends StatelessWidget {
  const _SessionMetricChip({
    required this.value,
    required this.label,
    this.color = AppColors.textPrimary,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: AppTypography.metricSmall(color: color)),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 10.5,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCardioState extends StatelessWidget {
  const _EmptyCardioState();

  @override
  Widget build(BuildContext context) {
    return const ObsidianCard(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.directions_run_rounded,
            size: 32,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 10),
          Text(
            'No cardio sessions yet',
            style: AppTypography.titleSmall,
          ),
          SizedBox(height: 4),
          Text(
            'Log your first Zone 2 base run, ride, or HIIT session to track weekly conditioning.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}
