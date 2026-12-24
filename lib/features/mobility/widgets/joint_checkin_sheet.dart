import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/domain/engines/mobility_engine.dart';
import '../../../core/domain/entities/mobility_entities.dart';
import '../../../core/widgets/athletic_widgets.dart';
import '../mobility_providers.dart';

/// Modal bottom sheet allowing the user to log joint pain or stiffness (`1–5`).
class JointCheckinSheet extends ConsumerStatefulWidget {
  const JointCheckinSheet({
    super.key,
    this.initialJoint = JointArea.shoulder,
  });

  final JointArea initialJoint;

  static Future<JointPainCheckIn?> show(
    BuildContext context, {
    JointArea initialJoint = JointArea.shoulder,
  }) {
    return showModalBottomSheet<JointPainCheckIn>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (_) => JointCheckinSheet(initialJoint: initialJoint),
    );
  }

  @override
  ConsumerState<JointCheckinSheet> createState() => _JointCheckinSheetState();
}

class _JointCheckinSheetState extends ConsumerState<JointCheckinSheet> {
  late JointArea _selectedJoint;
  int _severity = 2;
  final TextEditingController _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedJoint = widget.initialJoint;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Color _severityColor(int level) {
    if (level >= 4) return AppColors.accentCoral;
    if (level == 3) return AppColors.accentAmber;
    if (level == 2) return AppColors.accentCyan;
    return AppColors.accentEmerald;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(mobilityActionsProvider).logJointCheckIn(
            joint: _selectedJoint,
            severity: _severity,
            notes: _notesController.text,
          );
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final activeColor = _severityColor(_severity);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Log joint check-in', style: AppTypography.headlineLarge),
            const SizedBox(height: 4),
            const Text(
              'Flag stiffness or discomfort so warm-ups adapt automatically.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 18),
            const Text('Joint area', style: AppTypography.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final joint in JointArea.values)
                  ChoiceChip(
                    key: Key('joint_chip_${joint.name}'),
                    label: Text(joint.displayName),
                    selected: _selectedJoint == joint,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedJoint = joint),
                    selectedColor:
                        AppColors.accentEmerald.withValues(alpha: 0.16),
                    side: BorderSide(
                      color: _selectedJoint == joint
                          ? AppColors.accentEmerald
                          : AppColors.borderSubtle,
                    ),
                    labelStyle: AppTypography.labelMedium.copyWith(
                      color: _selectedJoint == joint
                          ? AppColors.accentEmerald
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Severity', style: AppTypography.titleSmall),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: activeColor.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    '$_severity - ${MobilityEngine.severityLabel(_severity)}',
                    style: AppTypography.metricSmall(color: activeColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var level = 1; level <= 5; level++) ...[
                  Expanded(
                    child: _SeverityOption(
                      key: Key('severity_option_$level'),
                      level: level,
                      selected: _severity == level,
                      color: _severityColor(level),
                      onTap: () => setState(() => _severity = level),
                    ),
                  ),
                  if (level < 5) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('1 Mild', style: AppTypography.bodySmall),
                Text('5 Sharp', style: AppTypography.bodySmall),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Notes (optional)', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            TextField(
              key: const Key('joint_checkin_notes_field'),
              controller: _notesController,
              minLines: 2,
              maxLines: 3,
              style: AppTypography.bodyLarge,
              decoration: const InputDecoration(
                hintText: 'e.g. Tight on overhead press bottom position',
              ),
            ),
            const SizedBox(height: 20),
            GradientAccentButton(
              key: const Key('save_joint_checkin_button'),
              label: 'Save check-in',
              icon: Icons.check_rounded,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _SeverityOption extends StatelessWidget {
  const _SeverityOption({
    super.key,
    required this.level,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final int level;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : AppColors.borderSubtle,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$level',
                  style: AppTypography.metricMedium(
                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  MobilityEngine.severityLabel(level),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0,
                    color: selected ? color : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
