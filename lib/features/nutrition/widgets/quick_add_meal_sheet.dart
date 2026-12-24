import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/nutrition_engine.dart';
import '../../../core/domain/engines/unit_converter.dart';
import '../../../core/domain/entities/nutrition_entities.dart';
import '../../../core/domain/entities/preferences_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../nutrition_providers.dart';

/// Opens the modal bottom sheet for 1-tap preset meal logging or custom entry.
Future<MealLogResult?> showQuickAddMealSheet(
  BuildContext context, {
  MealType initialMealType = MealType.lunch,
  DateTime? targetDay,
}) {
  return showModalBottomSheet<MealLogResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => QuickAddMealSheet(
      initialMealType: initialMealType,
      targetDay: targetDay,
    ),
  );
}

class QuickAddMealSheet extends ConsumerStatefulWidget {
  const QuickAddMealSheet({
    super.key,
    this.initialMealType = MealType.lunch,
    this.targetDay,
  });

  final MealType initialMealType;
  final DateTime? targetDay;

  @override
  ConsumerState<QuickAddMealSheet> createState() => _QuickAddMealSheetState();
}

class _QuickAddMealSheetState extends ConsumerState<QuickAddMealSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _energyController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  late MealType _selectedMealType;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _energyController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _handlePresetTap(NutritionPreset preset) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final result = await ref
          .read(nutritionActionsProvider)
          .logPreset(preset, day: widget.targetDay);
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleSaveCustom(EnergyUnit energyUnit) async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final rawEnergy = double.tryParse(_energyController.text.trim()) ?? 0;
    final caloriesKcal = UnitConverter.toCanonicalKcal(rawEnergy, energyUnit);
    final proteinG = double.tryParse(_proteinController.text.trim()) ?? 0;
    final carbsG = double.tryParse(_carbsController.text.trim()) ?? 0;
    final fatG = double.tryParse(_fatController.text.trim()) ?? 0;

    setState(() => _isSaving = true);
    try {
      final result = await ref.read(nutritionActionsProvider).logMeal(
            name: name,
            mealType: _selectedMealType,
            caloriesKcal: caloriesKcal,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            day: widget.targetDay,
          );
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validateNonNegative(String? raw, {bool required = false}) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Required' : null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return 'Invalid';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final energyUnit = prefs.energyUnit;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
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
                        Text('Log meal', style: AppTypography.headlineLarge),
                        SizedBox(height: 2),
                        Text(
                          'Tap a quick preset or enter custom macros',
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
              const Text('Quick add presets', style: AppTypography.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in NutritionEngine.defaultQuickPresets)
                    _PresetChip(
                      preset: preset,
                      energyUnit: energyUnit,
                      onTap: _isSaving ? null : () => _handlePresetTap(preset),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Or enter custom meal',
                      style: AppTypography.labelSmall,
                    ),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Meal name',
                        hintText: 'e.g. Steak & jasmine rice',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a meal name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text('Meal slot', style: AppTypography.labelMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in MealType.values)
                          ChoiceChip(
                            label: Text(type.displayName),
                            selected: _selectedMealType == type,
                            showCheckmark: false,
                            onSelected: (_) {
                              setState(() => _selectedMealType = type);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _energyController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: AppTypography.tabular(AppTypography.bodyLarge),
                      decoration: InputDecoration(
                        labelText: 'Energy (${energyUnit.symbol})',
                        hintText: energyUnit == EnergyUnit.kj ? '2100' : '500',
                        suffixText: energyUnit.symbol,
                      ),
                      validator: (v) => _validateNonNegative(v, required: true),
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
                            style:
                                AppTypography.tabular(AppTypography.bodyLarge),
                            decoration: const InputDecoration(
                              labelText: 'Protein',
                              suffixText: 'g',
                              hintText: '40',
                            ),
                            validator: (v) => _validateNonNegative(v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _carbsController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style:
                                AppTypography.tabular(AppTypography.bodyLarge),
                            decoration: const InputDecoration(
                              labelText: 'Carbs',
                              suffixText: 'g',
                              hintText: '50',
                            ),
                            validator: (v) => _validateNonNegative(v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _fatController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style:
                                AppTypography.tabular(AppTypography.bodyLarge),
                            decoration: const InputDecoration(
                              labelText: 'Fat',
                              suffixText: 'g',
                              hintText: '15',
                            ),
                            validator: (v) => _validateNonNegative(v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    GradientAccentButton(
                      label: 'Save meal',
                      icon: Icons.check_rounded,
                      isLoading: _isSaving,
                      onPressed: () => _handleSaveCustom(energyUnit),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.preset,
    required this.energyUnit,
    required this.onTap,
  });

  final NutritionPreset preset;
  final EnergyUnit energyUnit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final energyText =
        UnitConverter.formatEnergy(preset.caloriesKcal, energyUnit);
    final proteinText = '${preset.proteinG.round()}g P';

    return Material(
      color: AppColors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  preset.name,
                  style: AppTypography.labelLarge.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 2),
                Text(
                  '$energyText, $proteinText',
                  style: AppTypography.metricSmall(
                    color: AppColors.accentEmerald,
                  ).copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
