import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Opens the modal bottom sheet for logging body circumference measurements.
Future<void> showLogMeasurementSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: AppColors.borderSubtle, width: 1),
    ),
    builder: (_) => const LogMeasurementSheet(),
  );
}

/// Modal bottom sheet capturing optional circumferences in the user's active
/// [BodyLengthUnit] (`cm`/`in`) and saving canonical SI centimeters (`cm`).
class LogMeasurementSheet extends ConsumerStatefulWidget {
  const LogMeasurementSheet({super.key});

  @override
  ConsumerState<LogMeasurementSheet> createState() =>
      _LogMeasurementSheetState();
}

class _LogMeasurementSheetState extends ConsumerState<LogMeasurementSheet> {
  final _waistCtrl = TextEditingController();
  final _chestCtrl = TextEditingController();
  final _shouldersCtrl = TextEditingController();
  final _leftArmCtrl = TextEditingController();
  final _rightArmCtrl = TextEditingController();
  final _leftThighCtrl = TextEditingController();
  final _rightThighCtrl = TextEditingController();
  final _hipsCtrl = TextEditingController();
  final _neckCtrl = TextEditingController();
  final _calvesCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _errorMessage;
  bool _isSaving = false;

  @override
  void dispose() {
    _waistCtrl.dispose();
    _chestCtrl.dispose();
    _shouldersCtrl.dispose();
    _leftArmCtrl.dispose();
    _rightArmCtrl.dispose();
    _leftThighCtrl.dispose();
    _rightThighCtrl.dispose();
    _hipsCtrl.dispose();
    _neckCtrl.dispose();
    _calvesCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double? _parseToCm(TextEditingController ctrl, BodyLengthUnit unit) {
    final text = ctrl.text.trim();
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      throw const FormatException('Enter positive numbers only.');
    }
    return UnitConverter.toCanonicalCm(parsed, unit);
  }

  Future<void> _save(BodyLengthUnit unit) async {
    if (_isSaving) return;

    double? waistCm;
    double? chestCm;
    double? shouldersCm;
    double? leftArmCm;
    double? rightArmCm;
    double? leftThighCm;
    double? rightThighCm;
    double? hipsCm;
    double? neckCm;
    double? calvesCm;

    try {
      waistCm = _parseToCm(_waistCtrl, unit);
      chestCm = _parseToCm(_chestCtrl, unit);
      shouldersCm = _parseToCm(_shouldersCtrl, unit);
      leftArmCm = _parseToCm(_leftArmCtrl, unit);
      rightArmCm = _parseToCm(_rightArmCtrl, unit);
      leftThighCm = _parseToCm(_leftThighCtrl, unit);
      rightThighCm = _parseToCm(_rightThighCtrl, unit);
      hipsCm = _parseToCm(_hipsCtrl, unit);
      neckCm = _parseToCm(_neckCtrl, unit);
      calvesCm = _parseToCm(_calvesCtrl, unit);
    } on FormatException catch (e) {
      setState(() => _errorMessage = e.message);
      return;
    }

    final hasAny = [
      waistCm,
      chestCm,
      shouldersCm,
      leftArmCm,
      rightArmCm,
      leftThighCm,
      rightThighCm,
      hipsCm,
      neckCm,
      calvesCm,
    ].any((value) => value != null);

    if (!hasAny) {
      setState(() => _errorMessage = 'Enter at least one measurement.');
      return;
    }

    final notesText = _notesCtrl.text.trim();
    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    try {
      await ref.read(bodyMetricsRepositoryProvider).upsertMeasurement(
            BodyMeasurementLog(
              id: _uuid.v4(),
              loggedAt: DateTime.now().toUtc(),
              waistCm: waistCm,
              chestCm: chestCm,
              shouldersCm: shouldersCm,
              leftArmCm: leftArmCm,
              rightArmCm: rightArmCm,
              leftThighCm: leftThighCm,
              rightThighCm: rightThighCm,
              hipsCm: hipsCm,
              neckCm: neckCm,
              calvesCm: calvesCm,
              notes: notesText.isEmpty ? null : notesText,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    BodyLengthUnit unit, {
    required String keyName,
  }) {
    return TextField(
      key: Key(keyName),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: AppTypography.tabular(AppTypography.bodyLarge),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit.symbol,
        isDense: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final unit = prefs.bodyLengthUnit;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Log measurements', style: AppTypography.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Enter any sites in ${unit.symbol}. Stored canonically in cm.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _field('Waist', _waistCtrl, unit, keyName: 'm_waist'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field('Chest', _chestCtrl, unit, keyName: 'm_chest'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    'Shoulders',
                    _shouldersCtrl,
                    unit,
                    keyName: 'm_shoulders',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field('Hips', _hipsCtrl, unit, keyName: 'm_hips'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    'Left Arm',
                    _leftArmCtrl,
                    unit,
                    keyName: 'm_left_arm',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field(
                    'Right Arm',
                    _rightArmCtrl,
                    unit,
                    keyName: 'm_right_arm',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    'Left Thigh',
                    _leftThighCtrl,
                    unit,
                    keyName: 'm_left_thigh',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field(
                    'Right Thigh',
                    _rightThighCtrl,
                    unit,
                    keyName: 'm_right_thigh',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field('Neck', _neckCtrl, unit, keyName: 'm_neck'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child:
                      _field('Calves', _calvesCtrl, unit, keyName: 'm_calves'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('m_notes'),
              controller: _notesCtrl,
              maxLines: 2,
              style: AppTypography.bodyLarge,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Morning cold, relaxed',
                isDense: true,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.accentCoral,
                ),
              ),
            ],
            const SizedBox(height: 18),
            GradientAccentButton(
              key: const Key('save_measurement_button'),
              label: 'Save measurements',
              icon: Icons.straighten_rounded,
              isLoading: _isSaving,
              onPressed: () => _save(unit),
            ),
          ],
        ),
      ),
    );
  }
}
