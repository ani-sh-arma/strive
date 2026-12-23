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

/// Opens the modal bottom sheet for saving a local progress photo metadata entry.
Future<void> showProgressPhotoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: AppColors.borderSubtle, width: 1),
    ),
    builder: (_) => const ProgressPhotoSheet(),
  );
}

/// Modal bottom sheet to record private, on-device progress photo metadata
/// (`PhotoPose`, local file path or tag, optional weight snapshot, and notes).
class ProgressPhotoSheet extends ConsumerStatefulWidget {
  const ProgressPhotoSheet({super.key});

  @override
  ConsumerState<ProgressPhotoSheet> createState() => _ProgressPhotoSheetState();
}

class _ProgressPhotoSheetState extends ConsumerState<ProgressPhotoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _pathController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  PhotoPose _selectedPose = PhotoPose.front;
  bool _isSaving = false;

  @override
  void dispose() {
    _pathController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save(WeightUnit unit) async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final rawWeight = _weightController.text.trim();
    final weightKgSnapshot = rawWeight.isEmpty
        ? null
        : UnitConverter.toCanonicalKg(double.parse(rawWeight), unit);
    final notesText = _notesController.text.trim();

    setState(() => _isSaving = true);
    try {
      await ref.read(bodyMetricsRepositoryProvider).savePhotoMeta(
            ProgressPhotoMeta(
              id: _uuid.v4(),
              capturedAt: DateTime.now().toUtc(),
              pose: _selectedPose,
              localPath: _pathController.text.trim(),
              weightKgSnapshot: weightKgSnapshot,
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
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              Text('Add photo entry', style: AppTypography.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Private metadata stays on-device and never leaves your vault.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 16),
              Text('Pose', style: AppTypography.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pose in PhotoPose.values)
                    ChoiceChip(
                      label: Text(pose.displayName),
                      selected: _selectedPose == pose,
                      onSelected: (_) => setState(() => _selectedPose = pose),
                      selectedColor:
                          AppColors.accentEmerald.withValues(alpha: 0.18),
                      backgroundColor: AppColors.surfaceBase,
                      side: BorderSide(
                        color: _selectedPose == pose
                            ? AppColors.accentEmerald
                            : AppColors.borderSubtle,
                      ),
                      labelStyle: AppTypography.labelMedium.copyWith(
                        color: _selectedPose == pose
                            ? AppColors.accentEmerald
                            : AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('photo_path_input'),
                controller: _pathController,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Local file path or tag',
                  hintText: 'vault/front_week_4.jpg',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a local path or tag';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('photo_weight_input'),
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                style: AppTypography.tabular(AppTypography.bodyLarge),
                decoration: InputDecoration(
                  labelText: 'Weight snapshot (${unit.symbol}, optional)',
                  suffixText: unit.symbol,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('photo_notes_input'),
                controller: _notesController,
                maxLines: 2,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Natural lighting, post-wake',
                ),
              ),
              const SizedBox(height: 20),
              GradientAccentButton(
                key: const Key('save_photo_button'),
                label: 'Save photo entry',
                icon: Icons.lock_outline_rounded,
                isLoading: _isSaving,
                onPressed: () => _save(unit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
