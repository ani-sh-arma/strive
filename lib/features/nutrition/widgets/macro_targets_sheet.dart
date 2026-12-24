import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/providers/phase3_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/nutrition_engine.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/nutrition_entities.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../nutrition_providers.dart';

/// Opens the modal bottom sheet to edit daily calorie, macro, and water targets.
Future<bool?> showMacroTargetsSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const MacroTargetsSheet(),
  );
}

class MacroTargetsSheet extends ConsumerStatefulWidget {
  const MacroTargetsSheet({super.key});

  @override
  ConsumerState<MacroTargetsSheet> createState() => _MacroTargetsSheetState();
}

class _MacroTargetsSheetState extends ConsumerState<MacroTargetsSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _waterController;

  late EnergyUnit _initialEnergyUnit;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final prefs =
        ref.read(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final targets =
        ref.read(macroTargetsProvider).valueOrNull ?? MacroTargets.defaults;
    _initialEnergyUnit = prefs.energyUnit;

    _caloriesController = TextEditingController(
      text: _formatDisplayEnergy(targets.caloriesKcal, _initialEnergyUnit),
    );
    _proteinController =
        TextEditingController(text: targets.proteinG.round().toString());
    _carbsController =
        TextEditingController(text: targets.carbsG.round().toString());
    _fatController =
        TextEditingController(text: targets.fatG.round().toString());
    _waterController =
        TextEditingController(text: targets.waterMl.toString());

    for (final c in [
      _caloriesController,
      _proteinController,
      _carbsController,
      _fatController,
      _waterController,
    ]) {
      c.addListener(_onFieldChanged);
    }
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    _dirty = true;
    if (mounted) setState(() {});
  }

  void _hydrateFromTargets(MacroTargets targets, EnergyUnit energyUnit) {
    _caloriesController.removeListener(_onFieldChanged);
    _proteinController.removeListener(_onFieldChanged);
    _carbsController.removeListener(_onFieldChanged);
    _fatController.removeListener(_onFieldChanged);
    _waterController.removeListener(_onFieldChanged);

    _initialEnergyUnit = energyUnit;
    _caloriesController.text =
        _formatDisplayEnergy(targets.caloriesKcal, energyUnit);
    _proteinController.text = targets.proteinG.round().toString();
    _carbsController.text = targets.carbsG.round().toString();
    _fatController.text = targets.fatG.round().toString();
    _waterController.text = targets.waterMl.toString();

    for (final c in [
      _caloriesController,
      _proteinController,
      _carbsController,
      _fatController,
      _waterController,
    ]) {
      c.addListener(_onFieldChanged);
    }
  }

  String _formatDisplayEnergy(double kcal, EnergyUnit unit) =>
      UnitConverter.fromCanonicalKcal(kcal, unit).round().toString();

  double get _parsedProtein =>
      double.tryParse(_proteinController.text.trim()) ?? 0;
  double get _parsedCarbs => double.tryParse(_carbsController.text.trim()) ?? 0;
  double get _parsedFat => double.tryParse(_fatController.text.trim()) ?? 0;

  double _parsedCaloriesKcal(EnergyUnit unit) {
    final raw = double.tryParse(_caloriesController.text.trim()) ?? 0;
    return UnitConverter.toCanonicalKcal(raw, unit);
  }

  void _applyDerivedCalories(double derivedKcal, EnergyUnit unit) {
    _caloriesController.text = _formatDisplayEnergy(derivedKcal, unit);
  }

  String? _validatePositive(String? raw) {
    final parsed = double.tryParse(raw?.trim() ?? '');
    if (parsed == null || parsed <= 0) return 'Required';
    return null;
  }

  String? _validateNonNegative(String? raw) {
    final parsed = double.tryParse(raw?.trim() ?? '');
    if (parsed == null || parsed < 0) return 'Invalid';
    return null;
  }

  Future<void> _handleSave(EnergyUnit energyUnit) async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final nextTargets = MacroTargets(
      caloriesKcal: _parsedCaloriesKcal(energyUnit),
      proteinG: _parsedProtein,
      carbsG: _parsedCarbs,
      fatG: _parsedFat,
      waterMl: (int.tryParse(_waterController.text.trim()) ?? 3000)
          .clamp(0, 20000),
    );

    setState(() => _isSaving = true);
    try {
      await ref.read(nutritionActionsProvider).updateMacroTargets(nextTargets);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final energyUnit = prefs.energyUnit;

    ref.listen<AsyncValue<MacroTargets>>(macroTargetsProvider, (_, next) {
      final loaded = next.valueOrNull;
      if (!_dirty && loaded != null) {
        _hydrateFromTargets(loaded, energyUnit);
        setState(() {});
      }
    });

    final derivedKcal = NutritionEngine.macroDerivedCalories(
      proteinG: _parsedProtein,
      carbsG: _parsedCarbs,
      fatG: _parsedFat,
    );
    final enteredKcal = _parsedCaloriesKcal(energyUnit);
    final deltaKcal = derivedKcal - enteredKcal;
    final matchesTarget = deltaKcal.abs() <= 50;
    final statusColor =
        matchesTarget ? AppColors.accentEmerald : AppColors.accentAmber;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily macro targets',
                            style: AppTypography.headlineLarge,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Set daily calorie, macro, and hydration goals',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.textSecondary,
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _caloriesController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.tabular(AppTypography.bodyLarge),
                  decoration: InputDecoration(
                    labelText: 'Daily energy target (${energyUnit.symbol})',
                    suffixText: energyUnit.symbol,
                  ),
                  validator: _validatePositive,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _proteinController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppTypography.tabular(AppTypography.bodyLarge),
                        decoration: const InputDecoration(
                          labelText: 'Protein',
                          suffixText: 'g',
                        ),
                        validator: _validateNonNegative,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _carbsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppTypography.tabular(AppTypography.bodyLarge),
                        decoration: const InputDecoration(
                          labelText: 'Carbs',
                          suffixText: 'g',
                        ),
                        validator: _validateNonNegative,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _fatController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppTypography.tabular(AppTypography.bodyLarge),
                        decoration: const InputDecoration(
                          labelText: 'Fat',
                          suffixText: 'g',
                        ),
                        validator: _validateNonNegative,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _waterController,
                  keyboardType: TextInputType.number,
                  style: AppTypography.tabular(AppTypography.bodyLarge),
                  decoration: const InputDecoration(
                    labelText: 'Hydration target (ml)',
                    suffixText: 'ml',
                  ),
                  validator: (raw) {
                    final parsed = int.tryParse(raw?.trim() ?? '');
                    if (parsed == null || parsed <= 0) return 'Required';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                ObsidianCard(
                  color: AppColors.surfaceElevated,
                  padding: const EdgeInsets.all(14),
                  borderColor: statusColor.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      Icon(
                        matchesTarget
                            ? Icons.check_circle_rounded
                            : Icons.balance_rounded,
                        size: 20,
                        color: statusColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'From macros: ${UnitConverter.formatEnergy(derivedKcal, energyUnit)}',
                              style: AppTypography.metricSmall(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              matchesTarget
                                  ? 'Closely matches your daily target'
                                  : '${deltaKcal > 0 ? '+' : '-'}${UnitConverter.formatEnergy(deltaKcal.abs(), energyUnit)} vs target',
                              style: AppTypography.bodySmall.copyWith(
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!matchesTarget)
                        TextButton(
                          onPressed: () =>
                              _applyDerivedCalories(derivedKcal, energyUnit),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: const Size(44, 40),
                          ),
                          child: const Text('Use'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GradientAccentButton(
                  label: 'Save targets',
                  icon: Icons.check_rounded,
                  isLoading: _isSaving,
                  onPressed: () => _handleSave(energyUnit),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
