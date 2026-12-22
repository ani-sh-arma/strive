import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/overload_coach_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/overload_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';

/// Opens the OLED Dark Athletic barbell plate calculator bottom sheet.
///
/// If [onApplyWeightKg] is provided, users can apply the achievable load (in
/// canonical SI kilograms) directly to the active exercise set.
Future<void> showPlateCalculatorSheet(
  BuildContext context, {
  required WeightUnit initialUnit,
  double initialWeightKg = 60.0,
  String? exerciseName,
  ValueChanged<double>? onApplyWeightKg,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceBase,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => PlateCalculatorSheet(
      initialUnit: initialUnit,
      initialWeightKg: initialWeightKg,
      exerciseName: exerciseName,
      onApplyWeightKg: onApplyWeightKg,
    ),
  );
}

class PlateCalculatorSheet extends StatefulWidget {
  const PlateCalculatorSheet({
    super.key,
    required this.initialUnit,
    this.initialWeightKg = 60.0,
    this.exerciseName,
    this.onApplyWeightKg,
  });

  final WeightUnit initialUnit;
  final double initialWeightKg;
  final String? exerciseName;
  final ValueChanged<double>? onApplyWeightKg;

  @override
  State<PlateCalculatorSheet> createState() => _PlateCalculatorSheetState();
}

class _PlateCalculatorSheetState extends State<PlateCalculatorSheet> {
  static const _engine = OverloadCoachEngine();

  late WeightUnit _unit;
  late double _barWeight;
  late double _targetWeight;
  late TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    _unit = widget.initialUnit;
    _barWeight = _defaultBarFor(_unit);
    final raw = widget.initialWeightKg > 0
        ? UnitConverter.fromCanonicalKg(widget.initialWeightKg, _unit)
        : (_unit == WeightUnit.lb ? 135.0 : 60.0);
    _targetWeight = _roundDisplay(raw);
    _targetController = TextEditingController(text: _formatNumber(_targetWeight));
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  double _defaultBarFor(WeightUnit unit) => unit == WeightUnit.lb
      ? OverloadCoachEngine.defaultLbBarWeight
      : OverloadCoachEngine.defaultKgBarWeight;

  List<double> _barOptionsFor(WeightUnit unit) =>
      unit == WeightUnit.lb ? const [45, 35, 25, 0] : const [20, 15, 10, 0];

  List<double> _stepOptionsFor(WeightUnit unit) =>
      unit == WeightUnit.lb ? const [-10, -5, 5, 10] : const [-5, -2.5, 2.5, 5];

  void _switchUnit(WeightUnit nextUnit) {
    if (nextUnit == _unit) return;
    final canonicalKg = UnitConverter.toCanonicalKg(_targetWeight, _unit);
    final converted = UnitConverter.fromCanonicalKg(canonicalKg, nextUnit);
    final rounded = _roundDisplay(converted);
    setState(() {
      _unit = nextUnit;
      _barWeight = _defaultBarFor(nextUnit);
      _targetWeight = rounded;
      _targetController.text = _formatNumber(_targetWeight);
    });
  }

  void _setTarget(double value) {
    final safe = value < 0 ? 0.0 : _roundDisplay(value);
    setState(() {
      _targetWeight = safe;
      _targetController.text = _formatNumber(_targetWeight);
    });
  }

  void _adjustTarget(double delta) {
    _setTarget(_targetWeight + delta);
  }

  double _roundDisplay(double value) => (value * 4).round() / 4.0;

  String _formatNumber(double value) {
    if ((value - value.round()).abs() < 0.001) {
      return value.round().toString();
    }
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Color _plateColor(double weight) {
    if (_unit == WeightUnit.kg) {
      if (weight >= 25) return AppColors.accentCoral;
      if (weight >= 20) return AppColors.accentCyan;
      if (weight >= 15) return AppColors.accentAmber;
      if (weight >= 10) return AppColors.accentEmerald;
      if (weight >= 5) return AppColors.textSecondary;
      if (weight >= 2.5) return AppColors.accentViolet;
      return AppColors.borderStrong;
    } else {
      if (weight >= 45) return AppColors.accentCyan;
      if (weight >= 35) return AppColors.accentAmber;
      if (weight >= 25) return AppColors.accentEmerald;
      if (weight >= 10) return AppColors.textSecondary;
      if (weight >= 5) return AppColors.accentViolet;
      return AppColors.borderStrong;
    }
  }

  double _plateHeight(double weight) {
    final maxPlate = _unit == WeightUnit.lb ? 45.0 : 25.0;
    final ratio = (weight / maxPlate).clamp(0.28, 1.0);
    return 36.0 + (ratio * 58.0);
  }

  @override
  Widget build(BuildContext context) {
    final breakdown = _engine.computePlateBreakdown(
      targetWeight: _targetWeight,
      unit: _unit,
      barWeight: _barWeight,
    );
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plate calculator',
                        style: AppTypography.headlineLarge,
                      ),
                      if (widget.exerciseName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.exerciseName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final unit in WeightUnit.values)
                        InkWell(
                          onTap: () => _switchUnit(unit),
                          borderRadius: BorderRadius.circular(7),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _unit == unit
                                  ? AppColors.accentEmerald
                                      .withValues(alpha: 0.16)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                              border: _unit == unit
                                  ? Border.all(
                                      color: AppColors.accentEmerald
                                          .withValues(alpha: 0.45),
                                    )
                                  : null,
                            ),
                            child: Text(
                              unit.symbol,
                              style: AppTypography.metricSmall(
                                color: _unit == unit
                                    ? AppColors.accentEmerald
                                    : AppColors.textMuted,
                              ).copyWith(fontSize: 11.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Target weight input + quick steppers
            ObsidianCard(
              color: AppColors.surfaceElevated,
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target weight (${_unit.symbol})',
                    style: AppTypography.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('plate_target_input'),
                          controller: _targetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: AppTypography.metricLarge(),
                          decoration: InputDecoration(
                            suffixText: _unit.symbol,
                            suffixStyle: AppTypography.metricMedium(
                              color: AppColors.textMuted,
                            ),
                            fillColor: AppColors.surfaceBase,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (raw) {
                            final parsed = double.tryParse(raw.trim());
                            if (parsed == null || parsed < 0) return;
                            setState(() {
                              _targetWeight = parsed;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final delta in _stepOptionsFor(_unit))
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: delta == _stepOptionsFor(_unit).last ? 0 : 6,
                            ),
                            child: OutlinedButton(
                              onPressed: () => _adjustTarget(delta),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                side: const BorderSide(
                                  color: AppColors.borderSubtle,
                                ),
                                backgroundColor: AppColors.surfaceBase,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${delta > 0 ? '+' : ''}${_formatNumber(delta)}',
                                  maxLines: 1,
                                  style: AppTypography.metricSmall(
                                    color: delta > 0
                                        ? AppColors.accentEmerald
                                        : AppColors.textSecondary,
                                  ).copyWith(fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Bar weight selector
            Text('Bar weight', style: AppTypography.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: _barOptionsFor(_unit).map((bar) {
                final selected = (_barWeight - bar).abs() < 0.001;
                final label = bar == 0
                    ? 'No bar'
                    : '${_formatNumber(bar)} ${_unit.symbol}';
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: bar == _barOptionsFor(_unit).last ? 0 : 6,
                    ),
                    child: ChoiceChip(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      labelPadding: EdgeInsets.zero,
                      label: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: AppTypography.metricSmall(
                              color: selected
                                  ? AppColors.accentEmerald
                                  : AppColors.textSecondary,
                            ).copyWith(fontSize: 11.5),
                          ),
                        ),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor:
                          AppColors.accentEmerald.withValues(alpha: 0.14),
                      side: BorderSide(
                        color: selected
                            ? AppColors.accentEmerald.withValues(alpha: 0.45)
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) => setState(() => _barWeight = bar),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Per-side visual plate stack
            ObsidianCard(
              color: AppColors.surfaceElevated,
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Per side',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${_formatNumber(breakdown.perSideWeight)} ${_unit.symbol} / side',
                              style: AppTypography.metricSmall(
                                color: AppColors.accentCyan,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 100,
                    child: _BarbellStackVisual(
                      breakdown: breakdown,
                      plateColor: _plateColor,
                      plateHeight: _plateHeight,
                      formatNumber: _formatNumber,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (breakdown.platesPerSide.isEmpty)
                    Text(
                      breakdown.isBelowBar
                          ? 'Target is below the ${_formatNumber(_barWeight)} ${_unit.symbol} bar.'
                          : 'Empty bar — no plates needed.',
                      style: AppTypography.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: breakdown.platesPerSide.map((item) {
                        final color = _plateColor(item.plateWeight);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: color.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            '${item.countPerSide}× ${_formatNumber(item.plateWeight)} ${_unit.symbol}',
                            style: AppTypography.metricSmall(color: color)
                                .copyWith(fontSize: 12),
                          ),
                        );
                      }).toList(),
                    ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Achievable total',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${_formatNumber(breakdown.achievableTotal)} ${_unit.symbol}',
                          style: AppTypography.metricMedium(
                            color: breakdown.isExact
                                ? AppColors.accentEmerald
                                : AppColors.accentAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!breakdown.isExact) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.accentAmber.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: AppColors.accentAmber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        breakdown.isBelowBar
                            ? 'Below bar weight by ${_formatNumber(breakdown.remainder.abs())} ${_unit.symbol}.'
                            : 'Not exactly loadable — remainder ${_formatNumber(breakdown.remainder.abs())} ${_unit.symbol}.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.accentAmber,
                          fontFeatures: AppTypography.tabularFeatures,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (widget.onApplyWeightKg != null &&
                breakdown.achievableTotal > 0) ...[
              const SizedBox(height: 16),
              GradientAccentButton(
                label:
                    'Use ${_formatNumber(breakdown.achievableTotal)} ${_unit.symbol}',
                icon: Icons.check_rounded,
                onPressed: () {
                  final canonicalKg = UnitConverter.toCanonicalKg(
                    breakdown.achievableTotal,
                    _unit,
                  );
                  widget.onApplyWeightKg!(canonicalKg);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarbellStackVisual extends StatelessWidget {
  const _BarbellStackVisual({
    required this.breakdown,
    required this.plateColor,
    required this.plateHeight,
    required this.formatNumber,
  });

  final PlateBreakdown breakdown;
  final Color Function(double) plateColor;
  final double Function(double) plateHeight;
  final String Function(double) formatNumber;

  @override
  Widget build(BuildContext context) {
    final flatPlates = <double>[
      for (final item in breakdown.platesPerSide)
        for (var i = 0; i < item.countPerSide; i++) item.plateWeight,
    ];

    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        // Steel bar shaft & collar sleeve
        Container(
          height: 12,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.borderStrong,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        // Inside collar stop
        Positioned(
          left: 24,
          child: Container(
            width: 8,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.textMuted,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        // Loaded plates stack (scrolls horizontally if very heavy)
        Padding(
          padding: const EdgeInsets.only(left: 36, right: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: flatPlates.map((plateWeight) {
                final color = plateColor(plateWeight);
                final height = plateHeight(plateWeight);
                final label = formatNumber(plateWeight);
                return Container(
                  width: plateWeight >= 20 ? 28 : 22,
                  height: height,
                  margin: const EdgeInsets.only(right: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: color,
                      width: 1.4,
                    ),
                  ),
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      label,
                      style: AppTypography.metricSmall(
                        color: AppColors.textPrimary,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
