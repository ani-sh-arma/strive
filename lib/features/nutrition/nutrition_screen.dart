import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/nutrition_engine.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/nutrition_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'nutrition_providers.dart';
import 'widgets/macro_targets_sheet.dart';
import 'widgets/quick_add_meal_sheet.dart';

/// Main Nutrition, Macros, Hydration & Protein Streak screen.
class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  String _formatDayLabel(DateTime selectedDay, DateTime todayUtc) {
    if (selectedDay == todayUtc) return 'Today';
    final yesterday =
        DateTime.utc(todayUtc.year, todayUtc.month, todayUtc.day - 1);
    if (selectedDay == yesterday) return 'Yesterday';
    return DateFormat('EEE, MMM d').format(selectedDay);
  }

  Future<void> _openQuickAdd(
    BuildContext context,
    WidgetRef ref, {
    MealType initialMealType = MealType.lunch,
  }) async {
    final result = await showQuickAddMealSheet(
      context,
      initialMealType: initialMealType,
      targetDay: ref.read(selectedNutritionDayProvider),
    );
    if (result == null || !context.mounted) return;

    final message = result.awardedProteinXp
        ? 'Logged ${result.entry.name}, Protein goal hit (+${result.xpAwarded} XP)'
        : 'Logged ${result.entry.name}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final energyUnit = prefs.energyUnit;
    final selectedDay = ref.watch(selectedNutritionDayProvider);
    final todayUtc = NutritionEngine.localDayAsUtcMidnight(DateTime.now());
    final isToday = selectedDay == todayUtc;

    final summary = ref.watch(dailyNutritionSummaryProvider);
    final streakDays = ref.watch(proteinStreakDaysProvider);
    final weeklyAdherence = ref.watch(weeklyProteinAdherenceProvider);
    final actions = ref.read(nutritionActionsProvider);

    final groupedEntries = <MealType, List<NutritionEntry>>{
      for (final type in MealType.values) type: <NutritionEntry>[],
    };
    for (final entry in summary.entries) {
      groupedEntries[entry.mealType]!.add(entry);
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Nutrition & macros'),
        actions: [
          IconButton(
            tooltip: 'Macro targets',
            onPressed: () => showMacroTargetsSheet(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _DaySwitcherBar(
            label: _formatDayLabel(selectedDay, todayUtc),
            canStepForward: !isToday,
            onPrevious: () => actions.shiftDay(-1),
            onNext: () => actions.shiftDay(1),
            onTapLabel: isToday ? null : actions.selectToday,
          ),
          const SizedBox(height: 14),
          _MacroHeroCard(
            summary: summary,
            energyUnit: energyUnit,
            streakDays: streakDays,
            weeklyAdherence: weeklyAdherence,
          ),
          const SizedBox(height: 14),
          _HydrationCard(
            waterMl: summary.waterMl,
            targetWaterMl: summary.targets.waterMl,
            onAdjust: (delta) => actions.addWater(delta),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Meal log',
            subtitle: 'Grouped by meal slot',
          ),
          const SizedBox(height: 10),
          if (summary.entries.isEmpty) ...[
            _EmptyMealsCard(
              onLogMeal: () => _openQuickAdd(context, ref),
            ),
            const SizedBox(height: 14),
          ],
          for (final mealType in MealType.values) ...[
            _MealSection(
              mealType: mealType,
              entries: groupedEntries[mealType]!,
              energyUnit: energyUnit,
              onAdd: () => _openQuickAdd(
                context,
                ref,
                initialMealType: mealType,
              ),
              onDelete: (id) => actions.deleteMeal(id),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: GradientAccentButton(
            label: 'Log meal',
            icon: Icons.add_rounded,
            onPressed: () => _openQuickAdd(context, ref),
          ),
        ),
      ),
    );
  }
}

class _DaySwitcherBar extends StatelessWidget {
  const _DaySwitcherBar({
    required this.label,
    required this.canStepForward,
    required this.onPrevious,
    required this.onNext,
    this.onTapLabel,
  });

  final String label;
  final bool canStepForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onTapLabel;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      borderRadius: 14,
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: 'Previous day',
            icon: const Icon(Icons.chevron_left_rounded),
            color: AppColors.textPrimary,
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: InkWell(
              onTap: onTapLabel,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: canStepForward ? onNext : null,
            tooltip: 'Next day',
            icon: const Icon(Icons.chevron_right_rounded),
            color: AppColors.textPrimary,
            disabledColor: AppColors.textMuted.withValues(alpha: 0.45),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _MacroHeroCard extends StatelessWidget {
  const _MacroHeroCard({
    required this.summary,
    required this.energyUnit,
    required this.streakDays,
    required this.weeklyAdherence,
  });

  final DailyNutritionSummary summary;
  final EnergyUnit energyUnit;
  final int streakDays;
  final double weeklyAdherence;

  @override
  Widget build(BuildContext context) {
    final targetKcal = summary.targets.caloriesKcal;
    final consumedKcal = summary.totalCaloriesKcal;
    final remainingKcal = summary.remainingCaloriesKcal;
    final isOver = remainingKcal < 0;

    final calorieProgress = summary.caloriesProgress.clamp(0.0, 1.0);
    final calorieColor = summary.caloriesProgress > 1.1
        ? AppColors.accentCoral
        : AppColors.accentEmerald;

    return ObsidianCard(
      useHeroGradient: false,
      borderColor: AppColors.borderSubtle,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily intake',
                  style: AppTypography.labelMedium,
                ),
              ),
              _ProteinStreakPill(streakDays: streakDays),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  UnitConverter.formatEnergy(consumedKcal, energyUnit),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metricLarge(),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '/ ${UnitConverter.formatEnergy(targetKcal, energyUnit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular(AppTypography.bodyMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isOver
                ? '${UnitConverter.formatEnergy(remainingKcal.abs(), energyUnit)} over target'
                : '${UnitConverter.formatEnergy(remainingKcal, energyUnit)} remaining',
            style: AppTypography.metricSmall(
              color: isOver ? AppColors.accentCoral : AppColors.accentEmerald,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: calorieProgress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceHighest,
              valueColor: AlwaysStoppedAnimation<Color>(calorieColor),
            ),
          ),
          const SizedBox(height: 18),
          _MacroProgressRow(
            label: 'Protein',
            currentG: summary.totalProteinG,
            targetG: summary.targets.proteinG,
            color: summary.hitProteinTarget
                ? AppColors.accentEmerald
                : AppColors.accentCyan,
            hitBadge: summary.hitProteinTarget,
          ),
          const SizedBox(height: 10),
          _MacroProgressRow(
            label: 'Carbs',
            currentG: summary.totalCarbsG,
            targetG: summary.targets.carbsG,
            color: AppColors.accentViolet,
          ),
          const SizedBox(height: 10),
          _MacroProgressRow(
            label: 'Fat',
            currentG: summary.totalFatG,
            targetG: summary.targets.fatG,
            color: AppColors.accentAmber,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '7-day protein adherence: ${(weeklyAdherence * 100).round()}%',
                  style: AppTypography.tabular(AppTypography.bodySmall),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProteinStreakPill extends StatelessWidget {
  const _ProteinStreakPill({required this.streakDays});

  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final active = streakDays > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? AppColors.accentAmber.withValues(alpha: 0.14)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active
              ? AppColors.accentAmber.withValues(alpha: 0.4)
              : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: active ? AppColors.accentAmber : AppColors.textMuted,
          ),
          const SizedBox(width: 4),
          Text(
            '$streakDays d protein streak',
            style: AppTypography.metricSmall(
              color: active ? AppColors.accentAmber : AppColors.textSecondary,
            ).copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _MacroProgressRow extends StatelessWidget {
  const _MacroProgressRow({
    required this.label,
    required this.currentG,
    required this.targetG,
    required this.color,
    this.hitBadge = false,
  });

  final String label;
  final double currentG;
  final double targetG;
  final Color color;
  final bool hitBadge;

  @override
  Widget build(BuildContext context) {
    final ratio = targetG <= 0 ? 0.0 : (currentG / targetG).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppTypography.labelMedium),
            if (hitBadge) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: AppColors.accentEmerald,
              ),
            ],
            const Spacer(),
            Text(
              '${currentG.round()} / ${targetG.round()} g',
              style: AppTypography.metricSmall(color: AppColors.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: AppColors.surfaceHighest,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _HydrationCard extends StatelessWidget {
  const _HydrationCard({
    required this.waterMl,
    required this.targetWaterMl,
    required this.onAdjust,
  });

  final int waterMl;
  final int targetWaterMl;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) {
    final progress =
        targetWaterMl <= 0 ? 0.0 : (waterMl / targetWaterMl).clamp(0.0, 1.0);
    final liters = (waterMl / 1000.0).toStringAsFixed(2);
    final targetLiters = (targetWaterMl / 1000.0).toStringAsFixed(1);

    return ObsidianCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.water_drop_rounded,
                size: 18,
                color: AppColors.accentCyan,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Hydration', style: AppTypography.titleMedium),
              ),
              Text(
                '$waterMl ml',
                style: AppTypography.metricMedium(color: AppColors.accentCyan),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$liters L / $targetLiters L ($targetWaterMl ml target)',
            style: AppTypography.tabular(AppTypography.bodySmall),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.surfaceHighest,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.accentCyan),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WaterAdjustPill(
                  label: '+250 ml',
                  accent: AppColors.accentCyan,
                  onTap: () => onAdjust(250),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WaterAdjustPill(
                  label: '+500 ml',
                  accent: AppColors.accentCyan,
                  onTap: () => onAdjust(500),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WaterAdjustPill(
                  label: '-250 ml',
                  accent: AppColors.textSecondary,
                  onTap: waterMl > 0 ? () => onAdjust(-250) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterAdjustPill extends StatelessWidget {
  const _WaterAdjustPill({
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: AppColors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled
                ? accent.withValues(alpha: 0.35)
                : AppColors.borderSubtle,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Center(
              child: Text(
                label,
                style: AppTypography.metricSmall(
                  color: enabled ? accent : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyMealsCard extends StatelessWidget {
  const _EmptyMealsCard({required this.onLogMeal});

  final VoidCallback onLogMeal;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No meals logged yet',
                  style: AppTypography.titleSmall,
                ),
                SizedBox(height: 2),
                Text(
                  'Use a 1-tap preset or enter custom macros to start tracking.',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onLogMeal,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(44, 40),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection({
    required this.mealType,
    required this.entries,
    required this.energyUnit,
    required this.onAdd,
    required this.onDelete,
  });

  final MealType mealType;
  final List<NutritionEntry> entries;
  final EnergyUnit energyUnit;
  final VoidCallback onAdd;
  final ValueChanged<String> onDelete;

  IconData get _icon => switch (mealType) {
        MealType.breakfast => Icons.wb_twilight_rounded,
        MealType.lunch => Icons.wb_sunny_rounded,
        MealType.dinner => Icons.nightlight_round,
        MealType.snack => Icons.bolt_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final totalKcal =
        entries.fold<double>(0, (sum, entry) => sum + entry.caloriesKcal);

    return ObsidianCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_icon, size: 17, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mealType.displayName,
                  style: AppTypography.titleSmall,
                ),
              ),
              if (entries.isNotEmpty) ...[
                Text(
                  UnitConverter.formatEnergy(totalKcal, energyUnit),
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              IconButton(
                onPressed: onAdd,
                tooltip: 'Add ${mealType.displayName.toLowerCase()}',
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                color: AppColors.accentEmerald,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _MealEntryTile(
                entry: entries[i],
                energyUnit: energyUnit,
                onDelete: () => onDelete(entries[i].id),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MealEntryTile extends StatelessWidget {
  const _MealEntryTile({
    required this.entry,
    required this.energyUnit,
    required this.onDelete,
  });

  final NutritionEntry entry;
  final EnergyUnit energyUnit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLarge.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.proteinG.round()}g P, ${entry.carbsG.round()}g C, ${entry.fatG.round()}g F',
                  style: AppTypography.metricSmall(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            UnitConverter.formatEnergy(entry.caloriesKcal, energyUnit),
            style: AppTypography.metricSmall(color: AppColors.textPrimary),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete ${entry.name}',
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: AppColors.textMuted,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
