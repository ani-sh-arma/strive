import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/phase3_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../../core/domain/entities/health_sync_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../cardio_providers.dart';

/// Result returned when [ReadinessCheckinSheet] saves a manual check-in.
class ReadinessCheckinResult {
  const ReadinessCheckinResult({
    required this.savedSnapshot,
    required this.stepGoalXpAwarded,
  });

  final HealthReadinessSnapshot savedSnapshot;
  final bool stepGoalXpAwarded;
}

/// Modal bottom sheet supporting both platform health sync (`Apple Health` /
/// `Health Connect`) and fast manual check-in for sleep, HRV, resting HR,
/// and today's steps.
class ReadinessCheckinSheet extends ConsumerStatefulWidget {
  const ReadinessCheckinSheet({super.key});

  static Future<ReadinessCheckinResult?> show(BuildContext context) {
    return showModalBottomSheet<ReadinessCheckinResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ReadinessCheckinSheet(),
    );
  }

  @override
  ConsumerState<ReadinessCheckinSheet> createState() =>
      _ReadinessCheckinSheetState();
}

class _ReadinessCheckinSheetState extends ConsumerState<ReadinessCheckinSheet> {
  late final TextEditingController _sleepController;
  late final TextEditingController _hrvController;
  late final TextEditingController _rhrController;
  late final TextEditingController _stepsController;
  late final TextEditingController _stepGoalController;

  bool _isSyncing = false;
  bool _isSaving = false;
  String? _syncFeedback;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final snapshot = ref.read(latestHealthSnapshotProvider);
    final summary = ref.read(weeklyCardioSummaryProvider);

    _sleepController = TextEditingController(
      text: snapshot?.sleep != null
          ? _trimNumber(snapshot!.sleep!.totalHours)
          : '',
    );
    _hrvController = TextEditingController(
      text: snapshot?.hrv != null
          ? snapshot!.hrv!.rmssdMs.round().toString()
          : '',
    );
    _rhrController = TextEditingController(
      text: snapshot?.restingHeartRateBpm?.toString() ?? '',
    );
    _stepsController = TextEditingController(
      text: summary.todaySteps > 0 ? summary.todaySteps.toString() : '',
    );
    _stepGoalController = TextEditingController(
      text: summary.todayStepGoal.toString(),
    );
  }

  String _trimNumber(double v) {
    final fixed = v.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  @override
  void dispose() {
    _sleepController.dispose();
    _hrvController.dispose();
    _rhrController.dispose();
    _stepsController.dispose();
    _stepGoalController.dispose();
    super.dispose();
  }

  Future<void> _syncPlatform() async {
    setState(() {
      _isSyncing = true;
      _syncFeedback = null;
      _errorText = null;
    });

    try {
      final result =
          await ref.read(cardioActionsProvider).syncPlatformMetrics();
      if (!mounted) return;
      final snap = result.snapshot;
      if (snap != null) {
        if (snap.sleep != null) {
          _sleepController.text = _trimNumber(snap.sleep!.totalHours);
        }
        if (snap.hrv != null) {
          _hrvController.text = snap.hrv!.rmssdMs.round().toString();
        }
        if (snap.restingHeartRateBpm != null) {
          _rhrController.text = snap.restingHeartRateBpm.toString();
        }
        if (snap.steps != null) {
          _stepsController.text = snap.steps.toString();
        }
      }

      final message = result.granted
          ? 'Synced latest health metrics.'
          : (result.status.lastError ??
              'Platform sync unavailable — enter metrics manually below.');
      setState(() {
        _isSyncing = false;
        _syncFeedback = message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSyncing = false;
        _syncFeedback =
            'Could not reach platform health service. Manual check-in is ready.';
      });
    }
  }

  Future<void> _saveCheckIn() async {
    final sleepRaw = _sleepController.text.trim();
    final hrvRaw = _hrvController.text.trim();
    final rhrRaw = _rhrController.text.trim();
    final stepsRaw = _stepsController.text.trim();
    final goalRaw = _stepGoalController.text.trim();

    final sleepHours = sleepRaw.isEmpty ? null : double.tryParse(sleepRaw);
    final hrvMs = hrvRaw.isEmpty ? null : double.tryParse(hrvRaw);
    final rhr = rhrRaw.isEmpty ? null : int.tryParse(rhrRaw);
    final steps = stepsRaw.isEmpty ? null : int.tryParse(stepsRaw);
    final stepGoal = goalRaw.isEmpty
        ? ReadinessAndCardioEngine.defaultStepGoal
        : int.tryParse(goalRaw);

    if (sleepHours == null && hrvMs == null && rhr == null && steps == null) {
      setState(() => _errorText = 'Enter at least one readiness metric or step count.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final result = await ref.read(cardioActionsProvider).saveManualCheckIn(
            sleepHours: sleepHours,
            hrvRmssdMs: hrvMs,
            restingHeartRateBpm: rhr,
            steps: steps,
            stepGoal: stepGoal,
          );
      if (!mounted) return;
      Navigator.of(context).pop(
        ReadinessCheckinResult(
          savedSnapshot: result.snapshot,
          stepGoalXpAwarded: result.stepGoalXpAwarded,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Could not save readiness check-in. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(healthSyncStatusProvider);
    final status = statusAsync.valueOrNull;
    final platformName = status == null
        ? 'Offline manual'
        : (status.platform == HealthPlatform.manualOnly
            ? 'Offline manual'
            : status.platform.displayName);

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            const Text(
              'Readiness check-in',
              style: AppTypography.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Sync wearable data or enter today’s sleep, HRV, resting HR, and steps.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.health_and_safety_outlined,
                        size: 18,
                        color: AppColors.accentCyan,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          platformName,
                          style: AppTypography.titleSmall,
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const Key('sync_platform_button'),
                        onPressed: _isSyncing ? null : _syncPlatform,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        icon: _isSyncing
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 16),
                        label: const Text('Sync platform'),
                      ),
                    ],
                  ),
                  if (_syncFeedback != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _syncFeedback!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Manual metrics', style: AppTypography.titleSmall),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('checkin_sleep_field'),
                    controller: _sleepController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    style: AppTypography.tabular(AppTypography.bodyLarge),
                    decoration: const InputDecoration(
                      labelText: 'Sleep (hours)',
                      hintText: '8.0',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('checkin_hrv_field'),
                    controller: _hrvController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    style: AppTypography.tabular(AppTypography.bodyLarge),
                    decoration: const InputDecoration(
                      labelText: 'HRV (ms)',
                      hintText: '75',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('checkin_rhr_field'),
                    controller: _rhrController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTypography.tabular(AppTypography.bodyLarge),
                    decoration: const InputDecoration(
                      labelText: 'Resting HR (bpm)',
                      hintText: '54',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('checkin_steps_field'),
                    controller: _stepsController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTypography.tabular(AppTypography.bodyLarge),
                    decoration: const InputDecoration(
                      labelText: "Today's steps",
                      hintText: '10000',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('checkin_step_goal_field'),
              controller: _stepGoalController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.tabular(AppTypography.bodyLarge),
              decoration: const InputDecoration(
                labelText: 'Daily step goal',
                hintText: '10000',
                helperText:
                    'Hitting your daily goal awards +${ReadinessAndCardioEngine.dailyStepGoalXp} XP once per day.',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.accentCoral,
                ),
              ),
            ],
            const SizedBox(height: 18),
            GradientAccentButton(
              key: const Key('save_checkin_button'),
              label: 'Save check-in',
              icon: Icons.check_rounded,
              isLoading: _isSaving,
              onPressed: _saveCheckIn,
            ),
          ],
        ),
      ),
      ),
    );
  }
}
