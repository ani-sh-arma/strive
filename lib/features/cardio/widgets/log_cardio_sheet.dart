import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/cardio_entities.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../cardio_providers.dart';

/// Modal bottom sheet for logging a cardio session using the user's active
/// display units (`km`/`mi`, `kcal`/`kJ`) while persisting canonical SI values.
class LogCardioSheet extends ConsumerStatefulWidget {
  const LogCardioSheet({
    super.key,
    this.initialModality = CardioModality.run,
    this.initialZone = CardioZone.zone2Aerobic,
  });

  final CardioModality initialModality;
  final CardioZone initialZone;

  /// Presents the sheet and returns the XP awarded if a session was saved.
  static Future<int?> show(
    BuildContext context, {
    CardioModality initialModality = CardioModality.run,
    CardioZone initialZone = CardioZone.zone2Aerobic,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LogCardioSheet(
        initialModality: initialModality,
        initialZone: initialZone,
      ),
    );
  }

  @override
  ConsumerState<LogCardioSheet> createState() => _LogCardioSheetState();
}

class _LogCardioSheetState extends ConsumerState<LogCardioSheet> {
  late CardioModality _modality;
  late CardioZone _zone;
  late final TextEditingController _durationController;
  late final TextEditingController _distanceController;
  late final TextEditingController _hrController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _notesController;

  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _modality = widget.initialModality;
    _zone = widget.initialZone;
    _durationController = TextEditingController(text: '30');
    _distanceController = TextEditingController();
    _hrController = TextEditingController();
    _caloriesController = TextEditingController();
    _notesController = TextEditingController();

    _durationController.addListener(_onInputChanged);
    _distanceController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    if (mounted) setState(() => _errorText = null);
  }

  @override
  void dispose() {
    _durationController.removeListener(_onInputChanged);
    _distanceController.removeListener(_onInputChanged);
    _durationController.dispose();
    _distanceController.dispose();
    _hrController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _parsedDurationMinutes =>
      int.tryParse(_durationController.text.trim()) ?? 0;

  double? get _parsedDistanceDisplay {
    final raw = _distanceController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = double.tryParse(raw);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  double? _canonicalDistanceKm(DistanceUnit unit) {
    final display = _parsedDistanceDisplay;
    if (display == null) return null;
    return UnitConverter.toCanonicalKm(display, unit);
  }

  double? _canonicalCaloriesKcal(EnergyUnit unit) {
    final raw = _caloriesController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0) return null;
    return UnitConverter.toCanonicalKcal(parsed, unit);
  }

  int? get _parsedAvgHr {
    final raw = _hrController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = int.tryParse(raw);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  Color _zoneAccent(CardioZone zone) => switch (zone) {
        CardioZone.zone1Recovery => AppColors.accentCyan,
        CardioZone.zone2Aerobic => AppColors.accentEmerald,
        CardioZone.zone3Tempo => AppColors.textPrimary,
        CardioZone.zone4Threshold => AppColors.accentAmber,
        CardioZone.zone5Hiit => AppColors.accentCoral,
      };

  Future<void> _save() async {
    final minutes = _parsedDurationMinutes;
    if (minutes <= 0) {
      setState(() => _errorText = 'Enter a duration of at least 1 minute.');
      return;
    }

    final prefs =
        ref.read(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final distanceKm = _canonicalDistanceKm(prefs.distanceUnit);
    final caloriesKcal = _canonicalCaloriesKcal(prefs.energyUnit);

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final xp = await ref.read(cardioActionsProvider).logCardioSession(
            modality: _modality,
            zone: _zone,
            durationSeconds: minutes * 60,
            distanceKm: distanceKm,
            caloriesKcal: caloriesKcal,
            avgHeartRateBpm: _parsedAvgHr,
            notes: _notesController.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(xp);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Could not save cardio session. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final engine = ref.watch(readinessAndCardioEngineProvider);
    final streakWeeks = ref.watch(streakWeeksProvider);

    final durationMinutes = _parsedDurationMinutes;
    final distanceKm = _canonicalDistanceKm(prefs.distanceUnit) ?? 0.0;
    final paceLabel = ReadinessAndCardioEngine.formatPace(
      distanceKm: distanceKm,
      durationSeconds: durationMinutes * 60,
      unit: prefs.distanceUnit,
    );

    final previewSession = CardioSession(
      id: 'preview',
      startedAt: DateTime.now().toUtc(),
      durationSeconds: durationMinutes > 0 ? durationMinutes * 60 : 0,
      modality: _modality,
      zone: _zone,
    );
    final estimatedXp = engine.calculateCardioXp(
      previewSession,
      streakWeeks: streakWeeks,
    );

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
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Log cardio',
                          style: AppTypography.headlineLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Easy aerobic work or high-intensity intervals.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.accentEmerald.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '+$estimatedXp XP',
                    style: AppTypography.metricSmall(
                      color: AppColors.accentEmerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Modality', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CardioModality.values.map((modality) {
                final selected = _modality == modality;
                return ChoiceChip(
                  label: Text(modality.displayName),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _modality = modality),
                  selectedColor:
                      AppColors.accentEmerald.withValues(alpha: 0.18),
                  side: BorderSide(
                    color: selected
                        ? AppColors.accentEmerald
                        : AppColors.borderSubtle,
                  ),
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: selected
                        ? AppColors.accentEmerald
                        : AppColors.textSecondary,
                  ),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 18),
            const Text('Training zone', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CardioZone.values.map((zone) {
                final selected = _zone == zone;
                final accent = _zoneAccent(zone);
                final isFeatured = zone == CardioZone.zone2Aerobic ||
                    zone == CardioZone.zone5Hiit;
                final label = switch (zone) {
                  CardioZone.zone2Aerobic => 'Z2 Aerobic',
                  CardioZone.zone5Hiit => 'Z5 HIIT',
                  _ => '${zone.shortLabel} ${zone.displayName.split(' ').last}',
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _zone = zone),
                  selectedColor: accent.withValues(alpha: 0.18),
                  backgroundColor: isFeatured
                      ? AppColors.surfaceHighest
                      : AppColors.surfaceElevated,
                  side: BorderSide(
                    color: selected
                        ? accent
                        : (isFeatured
                            ? accent.withValues(alpha: 0.35)
                            : AppColors.borderSubtle),
                  ),
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: selected
                        ? accent
                        : (isFeatured
                            ? AppColors.textPrimary
                            : AppColors.textSecondary),
                  ),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _MetricTextField(
                    key: const Key('cardio_duration_field'),
                    controller: _durationController,
                    label: 'Duration (min)',
                    hint: '30',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTextField(
                    key: const Key('cardio_distance_field'),
                    controller: _distanceController,
                    label: 'Distance (${prefs.distanceUnit.symbol})',
                    hint: prefs.distanceUnit == DistanceUnit.mi ? '3.1' : '5.0',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTextField(
                    key: const Key('cardio_hr_field'),
                    controller: _hrController,
                    label: 'Avg HR (bpm)',
                    hint: '142',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTextField(
                    key: const Key('cardio_calories_field'),
                    controller: _caloriesController,
                    label: 'Calories (${prefs.energyUnit.symbol})',
                    hint: prefs.energyUnit == EnergyUnit.kj ? '1400' : '340',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.speed_rounded,
                    size: 18,
                    color: AppColors.accentCyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pace preview',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    paceLabel,
                    key: const Key('cardio_pace_preview'),
                    style: AppTypography.metricMedium(
                      color: paceLabel == '--'
                          ? AppColors.textMuted
                          : AppColors.accentCyan,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              style: AppTypography.bodyLarge,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'How did breathing and effort feel?',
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
              key: const Key('save_cardio_button'),
              label: 'Save session',
              icon: Icons.check_rounded,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MetricTextField extends StatelessWidget {
  const _MetricTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.keyboardType,
    required this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: AppTypography.tabular(AppTypography.bodyLarge),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}
