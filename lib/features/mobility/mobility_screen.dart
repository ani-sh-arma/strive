import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase4_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/mobility_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/mobility_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'mobility_providers.dart';
import 'widgets/joint_checkin_sheet.dart';

/// Full OLED dark screen for personalized warm-up protocols, guided drill
/// countdown timers, progressive ramp-up sets, and joint pain check-ins.
class MobilityScreen extends ConsumerWidget {
  const MobilityScreen({super.key});

  Future<void> _openCheckinSheet(BuildContext context) async {
    final saved = await JointCheckinSheet.show(context);
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${saved.joint.displayName} check-in logged (${saved.severity}/5).',
        ),
      ),
    );
  }

  Future<void> _completeDrill(
    BuildContext context,
    WidgetRef ref,
    MobilityDrill drill,
  ) async {
    final awardedXp =
        await ref.read(mobilityActionsProvider).completeDrill(drill);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          awardedXp > 0
              ? 'Drill completed, +$awardedXp XP'
              : 'Drill logged again today.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final protocol = ref.watch(personalizedWarmupProtocolProvider);
    final selectedGroups = ref.watch(selectedWarmupGroupsProvider);
    final completedToday = ref.watch(completedDrillsTodayProvider);
    final checkIns =
        ref.watch(jointPainCheckInsProvider).valueOrNull ?? const [];
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final activeAlerts = ref.watch(imbalanceAlertsProvider);
    final doneCount = protocol.drills
        .where((drill) => completedToday.contains(drill.id))
        .length;

    final hasSeverePain = checkIns.any((c) {
      final age = DateTime.now().toUtc().difference(c.loggedAt.toUtc());
      return age <= MobilityEngine.recentCheckInWindow &&
          age >= const Duration(days: -1) &&
          c.severity >= 4;
    });

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Warm-up & stretches'),
        actions: [
          IconButton(
            tooltip: 'Log joint check-in',
            icon: const Icon(Icons.health_and_safety_outlined),
            onPressed: () => _openCheckinSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _ProtocolHeroCard(
            protocol: protocol,
            doneCount: doneCount,
            imbalanceCount: activeAlerts.length,
            onLogCheckIn: () => _openCheckinSheet(context),
          ),
          if (protocol.safetyNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SafetyAdvisoryBanner(
              key: const Key('mobility_safety_banner'),
              notes: protocol.safetyNotes,
              isHighSeverity: hasSeverePain,
            ),
          ],
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Target muscles',
            subtitle: 'Select today\'s focus to refresh drills live',
            actionLabel: selectedGroups.isNotEmpty ? 'Clear' : null,
            onAction: selectedGroups.isNotEmpty
                ? () =>
                    ref.read(selectedWarmupGroupsProvider.notifier).state = {}
                : null,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final groupId in AnatomyIds.allGroups)
                FilterChip(
                  key: Key('warmup_group_chip_$groupId'),
                  label: Text(AnatomyIds.groupDisplayNames[groupId] ?? groupId),
                  selected: selectedGroups.contains(groupId),
                  showCheckmark: false,
                  onSelected: (selected) {
                    final next = {...selectedGroups};
                    if (selected) {
                      next.add(groupId);
                    } else {
                      next.remove(groupId);
                    }
                    ref.read(selectedWarmupGroupsProvider.notifier).state =
                        next;
                  },
                  selectedColor:
                      AppColors.accentEmerald.withValues(alpha: 0.16),
                  side: BorderSide(
                    color: selectedGroups.contains(groupId)
                        ? AppColors.accentEmerald
                        : AppColors.borderSubtle,
                  ),
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: selectedGroups.contains(groupId)
                        ? AppColors.accentEmerald
                        : AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Dynamic warm-up protocol',
            subtitle:
                '${protocol.drills.length} drills, ~${protocol.estimatedMinutes} min, +${MobilityEngine.mobilityDrillXp} XP each',
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < protocol.drills.length; i++) ...[
            _DrillCard(
              key: ValueKey(protocol.drills[i].id),
              drill: protocol.drills[i],
              stepIndex: i + 1,
              isCompletedToday: completedToday.contains(protocol.drills[i].id),
              onMarkDone: () => _completeDrill(context, ref, protocol.drills[i]),
            ),
            if (i < protocol.drills.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Ramp-up set calculator',
            subtitle: 'Plate-rounded warm-up steps before your top set',
          ),
          const SizedBox(height: 10),
          _RampUpCalculatorCard(
            rampSets: protocol.rampSets,
            weightUnit: prefs.weightUnit,
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Joint & tendon check-ins',
            subtitle: 'Recent pain or stiffness flags (last 7 days guide prep)',
            actionLabel: 'Log check-in',
            onAction: () => _openCheckinSheet(context),
          ),
          const SizedBox(height: 10),
          if (checkIns.isEmpty)
            ObsidianCard(
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: const Icon(
                      Icons.verified_outlined,
                      size: 20,
                      color: AppColors.accentCyan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No joint check-ins yet',
                          style: AppTypography.titleSmall,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Log tightness or soreness anytime to tailor joint prep.',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    key: const Key('log_joint_checkin_button'),
                    onPressed: () => _openCheckinSheet(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Log'),
                  ),
                ],
              ),
            )
          else ...[
            for (var i = 0; i < checkIns.length; i++) ...[
              _JointCheckInRow(
                checkIn: checkIns[i],
                onDelete: () => ref
                    .read(mobilityActionsProvider)
                    .deleteJointCheckIn(checkIns[i].id),
              ),
              if (i < checkIns.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('log_joint_checkin_button'),
              onPressed: () => _openCheckinSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Log check-in'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProtocolHeroCard extends StatelessWidget {
  const _ProtocolHeroCard({
    required this.protocol,
    required this.doneCount,
    required this.imbalanceCount,
    required this.onLogCheckIn,
  });

  final WarmupProtocol protocol;
  final int doneCount;
  final int imbalanceCount;
  final VoidCallback onLogCheckIn;

  @override
  Widget build(BuildContext context) {
    final total = protocol.drills.length;
    final progress = total > 0 ? (doneCount / total).clamp(0.0, 1.0) : 0.0;

    return ObsidianCard(
      useHeroGradient: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentEmerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.accentEmerald.withValues(alpha: 0.4),
                  ),
                ),
                child: const Text(
                  'Joint prep & prehab',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentEmerald,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '~${protocol.estimatedMinutes} min',
                style: AppTypography.metricSmall(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            protocol.title,
            style: AppTypography.headlineLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MetricPill(
                icon: Icons.check_circle_outline_rounded,
                label: 'done',
                value: '$doneCount/$total',
                accentColor: doneCount == total && total > 0
                    ? AppColors.accentEmerald
                    : AppColors.accentCyan,
              ),
              MetricPill(
                icon: Icons.balance_rounded,
                label: imbalanceCount == 1 ? 'alert' : 'alerts',
                value: '$imbalanceCount',
                accentColor: imbalanceCount > 0
                    ? AppColors.accentAmber
                    : AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.surfaceHighest),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: const ColoredBox(
                      color: AppColors.accentEmerald,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          GradientAccentButton(
            key: const Key('hero_log_checkin_cta'),
            label: 'Log joint check-in',
            icon: Icons.health_and_safety_outlined,
            height: 44,
            onPressed: onLogCheckIn,
          ),
        ],
      ),
    );
  }
}

class _SafetyAdvisoryBanner extends StatelessWidget {
  const _SafetyAdvisoryBanner({
    super.key,
    required this.notes,
    required this.isHighSeverity,
  });

  final List<String> notes;
  final bool isHighSeverity;

  @override
  Widget build(BuildContext context) {
    final accent =
        isHighSeverity ? AppColors.accentCoral : AppColors.accentAmber;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHighSeverity ? 'Load reduction advisory' : 'Joint care note',
                  style: AppTypography.titleSmall.copyWith(color: accent),
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < notes.length; i++) ...[
                  Text(
                    notes[i],
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (i < notes.length - 1) const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrillCard extends StatefulWidget {
  const _DrillCard({
    super.key,
    required this.drill,
    required this.stepIndex,
    required this.isCompletedToday,
    required this.onMarkDone,
  });

  final MobilityDrill drill;
  final int stepIndex;
  final bool isCompletedToday;
  final Future<void> Function() onMarkDone;

  @override
  State<_DrillCard> createState() => _DrillCardState();
}

class _DrillCardState extends State<_DrillCard> {
  Timer? _timer;
  late int _remainingSeconds;
  bool _isRunning = false;
  bool _isCompleting = false;

  Future<void> _handleMarkDone() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await widget.onMarkDone();
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.drill.durationSeconds;
  }

  @override
  void didUpdateWidget(covariant _DrillCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.drill.id != widget.drill.id ||
        oldWidget.drill.durationSeconds != widget.drill.durationSeconds) {
      _stopTimer();
      _remainingSeconds = widget.drill.durationSeconds;
    }
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  void _toggleTimer() {
    if (_isRunning) {
      setState(_stopTimer);
      return;
    }
    if (_remainingSeconds <= 0) {
      _remainingSeconds = widget.drill.durationSeconds;
    }
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        setState(() {
          _remainingSeconds = 0;
          _stopTimer();
        });
        return;
      }
      setState(() => _remainingSeconds -= 1);
    });
  }

  void _resetTimer() {
    setState(() {
      _stopTimer();
      _remainingSeconds = widget.drill.durationSeconds;
    });
  }

  Color get _categoryColor => switch (widget.drill.category) {
        DrillCategory.correctivePrehab => AppColors.accentAmber,
        DrillCategory.jointPrep => AppColors.accentCyan,
        DrillCategory.dynamicWarmup => AppColors.accentEmerald,
        DrillCategory.cooldown => AppColors.accentViolet,
      };

  @override
  Widget build(BuildContext context) {
    final drill = widget.drill;
    final categoryColor = _categoryColor;
    final formattedTimer =
        UnitConverter.formatDuration(Duration(seconds: _remainingSeconds));

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      borderColor: widget.isCompletedToday
          ? AppColors.accentEmerald.withValues(alpha: 0.45)
          : AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  '${widget.stepIndex}',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: categoryColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    drill.category.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: categoryColor,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${drill.durationSeconds}s',
                style: AppTypography.metricSmall(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(drill.name, style: AppTypography.titleMedium),
          if (drill.repsHint != null) ...[
            const SizedBox(height: 3),
            Text(
              drill.repsHint!,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentCyan,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(drill.cues, style: AppTypography.bodyMedium),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedTimer,
                      key: Key('drill_timer_${drill.id}'),
                      style: AppTypography.metricMedium(
                        color: _isRunning
                            ? AppColors.accentEmerald
                            : (_remainingSeconds == 0
                                ? AppColors.accentCyan
                                : AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      key: Key('drill_timer_toggle_${drill.id}'),
                      tooltip: _isRunning ? 'Pause timer' : 'Start timer',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceHighest,
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                        color: AppColors.accentEmerald,
                      ),
                      onPressed: _toggleTimer,
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: Key('drill_timer_reset_${drill.id}'),
                      tooltip: 'Reset timer',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceHighest,
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: _resetTimer,
                    ),
                  ],
                ),
                widget.isCompletedToday
                    ? Container(
                        key: Key('mark_drill_done_${drill.id}'),
                        constraints: const BoxConstraints(minHeight: 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.accentEmerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                AppColors.accentEmerald.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.accentEmerald,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Done today',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentEmerald,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ElevatedButton.icon(
                        key: Key('mark_drill_done_${drill.id}'),
                        onPressed: _isCompleting ? null : _handleMarkDone,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: const Text(
                          'Mark done',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _RampUpCalculatorCard extends ConsumerStatefulWidget {
  const _RampUpCalculatorCard({
    required this.rampSets,
    required this.weightUnit,
  });

  final List<WarmupRampSet> rampSets;
  final WeightUnit weightUnit;

  @override
  ConsumerState<_RampUpCalculatorCard> createState() =>
      _RampUpCalculatorCardState();
}

class _RampUpCalculatorCardState
    extends ConsumerState<_RampUpCalculatorCard> {
  late final TextEditingController _controller;
  late WeightUnit _lastUnit;

  @override
  void initState() {
    super.initState();
    _lastUnit = widget.weightUnit;
    final kg = ref.read(rampUpWorkingWeightKgProvider);
    _controller = TextEditingController(
      text: kg > 0
          ? UnitConverter.formatWeight(
              kg,
              widget.weightUnit,
              includeUnit: false,
            )
          : '',
    );
  }

  @override
  void didUpdateWidget(covariant _RampUpCalculatorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.weightUnit != _lastUnit) {
      _lastUnit = widget.weightUnit;
      final kg = ref.read(rampUpWorkingWeightKgProvider);
      _controller.text = kg > 0
          ? UnitConverter.formatWeight(
              kg,
              widget.weightUnit,
              includeUnit: false,
            )
          : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onWeightChanged(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null || parsed <= 0) {
      ref.read(rampUpWorkingWeightKgProvider.notifier).state = 0;
      return;
    }
    final canonicalKg = UnitConverter.toCanonicalKg(parsed, widget.weightUnit);
    ref.read(rampUpWorkingWeightKgProvider.notifier).state = canonicalKg;
  }

  @override
  Widget build(BuildContext context) {
    final isHeavyCompound = ref.watch(rampUpHeavyCompoundProvider);
    final unitSymbol = widget.weightUnit.symbol;

    return ObsidianCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Working weight', style: AppTypography.titleSmall),
                    SizedBox(height: 2),
                    Text(
                      'Enter your planned top set load',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: TextField(
                  key: const Key('rampup_weight_field'),
                  controller: _controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  textAlign: TextAlign.end,
                  style: AppTypography.metricMedium(),
                  decoration: InputDecoration(
                    hintText: '0',
                    suffixText: unitSymbol,
                    suffixStyle: AppTypography.labelMedium.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  onChanged: _onWeightChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile.adaptive(
              key: const Key('rampup_heavy_compound_switch'),
              value: isHeavyCompound,
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Heavy primer rep',
                style: AppTypography.titleSmall,
              ),
              subtitle: Text(
                'Add 88% × 1 heavy primer rep at ${UnitConverter.formatWeight(60, widget.weightUnit)}+',
                style: AppTypography.bodySmall,
              ),
              onChanged: (value) =>
                  ref.read(rampUpHeavyCompoundProvider.notifier).state = value,
            ),
          ),
          const Divider(height: 18),
          if (widget.rampSets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Enter a working weight above 0 to calculate ramp-up sets.',
                style: AppTypography.bodyMedium,
              ),
            )
          else
            for (var i = 0; i < widget.rampSets.length; i++) ...[
              _RampSetRow(
                step: widget.rampSets[i],
                weightUnit: widget.weightUnit,
              ),
              if (i < widget.rampSets.length - 1) const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _RampSetRow extends StatelessWidget {
  const _RampSetRow({
    required this.step,
    required this.weightUnit,
  });

  final WarmupRampSet step;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final pct = (step.percentOfWorkingWeight * 100).round();
    final loadStr = UnitConverter.formatWeight(step.weightKg, weightUnit);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accentEmerald.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${step.stepNumber}',
              style: AppTypography.metricSmall(color: AppColors.accentEmerald),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$pct% × ${step.reps}',
                  style: AppTypography.metricSmall(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  step.purpose,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                loadStr,
                style: AppTypography.metricMedium(
                  color: AppColors.accentEmerald,
                ),
              ),
              Text(
                '${step.restSeconds}s rest',
                style: AppTypography.metricSmall(
                  color: AppColors.textMuted,
                ).copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JointCheckInRow extends StatelessWidget {
  const _JointCheckInRow({
    required this.checkIn,
    required this.onDelete,
  });

  final JointPainCheckIn checkIn;
  final VoidCallback onDelete;

  Color get _severityColor {
    if (checkIn.severity >= 4) return AppColors.accentCoral;
    if (checkIn.severity == 3) return AppColors.accentAmber;
    if (checkIn.severity == 2) return AppColors.accentCyan;
    return AppColors.accentEmerald;
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _severityColor;
    return ObsidianCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.42)),
            ),
            child: Text(
              '${checkIn.severity}/5',
              style: AppTypography.metricSmall(color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        checkIn.joint.displayName,
                        style: AppTypography.titleSmall,
                      ),
                    ),
                    Text(
                      _formatDate(checkIn.loggedAt),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  MobilityEngine.severityLabel(checkIn.severity),
                  style: AppTypography.labelSmall.copyWith(color: color),
                ),
                if (checkIn.notes != null && checkIn.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    checkIn.notes!,
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete check-in',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: AppColors.textMuted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
