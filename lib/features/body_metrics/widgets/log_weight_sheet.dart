import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/providers/phase3_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/body_metrics_entities.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';

const _uuid = Uuid();

/// Opens the modal bottom sheet for logging a body weigh-in.
Future<void> showLogWeightSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: AppColors.borderSubtle, width: 1),
    ),
    builder: (_) => const LogWeightSheet(),
  );
}

/// Modal bottom sheet that captures a weigh-in in the user's active
/// [WeightUnit] and persists canonical SI kilograms (`kg`).
class LogWeightSheet extends ConsumerStatefulWidget {
  const LogWeightSheet({super.key});

  @override
  ConsumerState<LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends ConsumerState<LogWeightSheet> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _bodyFatController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _weightController.dispose();
    _bodyFatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
        now.second,
      );
    });
  }

  Future<void> _save(WeightUnit unit) async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final rawWeight = double.parse(_weightController.text.trim());
    final canonicalKg = UnitConverter.toCanonicalKg(rawWeight, unit);

    final rawBf = _bodyFatController.text.trim();
    final bodyFatPercent = rawBf.isEmpty ? null : double.parse(rawBf);
    final notesText = _notesController.text.trim();

    setState(() => _isSaving = true);
    try {
      await ref.read(bodyMetricsRepositoryProvider).upsertWeightLog(
            BodyWeightLog(
              id: _uuid.v4(),
              loggedAt: _selectedDate.toUtc(),
              weightKg: canonicalKg,
              bodyFatPercent: bodyFatPercent,
              notes: notesText.isEmpty ? null : notesText,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final unit = prefs.weightUnit;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Log weigh-in', style: AppTypography.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Track your weight with a smoothed 7-day trend.',
                  style: AppTypography.bodySmall,
                ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('weight_input'),
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                style: AppTypography.tabular(AppTypography.titleMedium),
                decoration: InputDecoration(
                  labelText: 'Weight (${unit.symbol})',
                  hintText: unit == WeightUnit.lb ? '176.4' : '80.0',
                  suffixText: unit.symbol,
                ),
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('body_fat_input'),
                      controller: _bodyFatController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,1}'),
                        ),
                      ],
                      style: AppTypography.tabular(AppTypography.bodyLarge),
                      decoration: const InputDecoration(
                        labelText: 'Body fat % (optional)',
                        hintText: '14.5',
                        suffixText: '%',
                      ),
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) return null;
                        final parsed = double.tryParse(trimmed);
                        if (parsed == null || parsed < 1 || parsed > 70) {
                          return 'Enter 1–70%';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: AppColors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 15,
                                color: AppColors.accentCyan,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat('MMM d').format(_selectedDate),
                                style: AppTypography.metricSmall(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('weight_notes_input'),
                controller: _notesController,
                maxLines: 2,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Fasted morning check-in',
                ),
              ),
              const SizedBox(height: 20),
              GradientAccentButton(
                key: const Key('save_weight_button'),
                label: 'Save weigh-in',
                icon: Icons.check_rounded,
                isLoading: _isSaving,
                onPressed: () => _save(unit),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
