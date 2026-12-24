import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app_brand.dart';
import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../app/providers/phase4_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/entities/cloud_sync_entities.dart';
import '../../core/domain/entities/health_sync_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../cardio/cardio_providers.dart';
import '../sync/cloud_sync_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final repo = ref.read(preferencesRepositoryProvider);

    Future<void> update(UserPreferences next) => repo.updatePreferences(next);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
        children: [
          const PlainSectionHeader(title: 'Measurement units'),
          const SizedBox(height: 4),
          Text(
            'Choose how weights and distances are shown.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              children: [
                _SegmentedPreferenceRow<WeightUnit>(
                  label: 'Weight',
                  subtitle: 'Weights and totals',
                  values: WeightUnit.values,
                  selected: prefs.weightUnit,
                  labelBuilder: (v) => v == WeightUnit.kg ? 'kg' : 'lb',
                  onChanged: (v) => update(prefs.copyWith(weightUnit: v)),
                ),
                const Divider(color: AppColors.borderSubtle, height: 1),
                _SegmentedPreferenceRow<DistanceUnit>(
                  label: 'Distance',
                  subtitle: 'Cardio and route distances',
                  values: DistanceUnit.values,
                  selected: prefs.distanceUnit,
                  labelBuilder: (v) => v == DistanceUnit.km ? 'km' : 'mi',
                  onChanged: (v) => update(prefs.copyWith(distanceUnit: v)),
                ),
                const Divider(color: AppColors.borderSubtle, height: 1),
                _SegmentedPreferenceRow<BodyLengthUnit>(
                  label: 'Body measurements',
                  subtitle: 'Waist, chest, and limb sizes',
                  values: BodyLengthUnit.values,
                  selected: prefs.bodyLengthUnit,
                  labelBuilder: (v) => v == BodyLengthUnit.cm ? 'cm' : 'in',
                  onChanged: (v) => update(prefs.copyWith(bodyLengthUnit: v)),
                ),
                const Divider(color: AppColors.borderSubtle, height: 1),
                _SegmentedPreferenceRow<HeightUnit>(
                  label: 'Height',
                  subtitle: 'Height',
                  values: HeightUnit.values,
                  selected: prefs.heightUnit,
                  labelBuilder: (v) => v == HeightUnit.cm ? 'cm' : 'ft / in',
                  onChanged: (v) => update(prefs.copyWith(heightUnit: v)),
                ),
                const Divider(color: AppColors.borderSubtle, height: 1),
                _SegmentedPreferenceRow<EnergyUnit>(
                  label: 'Energy',
                  subtitle: 'Calories and workout burn',
                  values: EnergyUnit.values,
                  selected: prefs.energyUnit,
                  labelBuilder: (v) => v == EnergyUnit.kcal ? 'kcal' : 'kJ',
                  onChanged: (v) => update(prefs.copyWith(energyUnit: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const PlainSectionHeader(title: 'Training defaults'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Set counting', style: AppTypography.titleSmall),
                const SizedBox(height: 4),
                Text(
                  prefs.volumeCountingMode == VolumeCountingMode.fractional
                      ? 'Secondary muscles count as half a set.'
                      : 'Only main target muscles count.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _VolumeModePillBar(
                  selected: prefs.volumeCountingMode,
                  onChanged: (mode) =>
                      update(prefs.copyWith(volumeCountingMode: mode)),
                ),
                const Divider(color: AppColors.borderSubtle, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Weekly set goal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${prefs.defaultWeeklySetTarget} sets',
                      style: AppTypography.metricSmall(
                        color: AppColors.sageMint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Minimum weekly sets: ${(prefs.defaultWeeklySetTarget * 0.6).round()} sets',
                  style: AppTypography.tabular(
                    AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
                Slider(
                  value: prefs.defaultWeeklySetTarget.toDouble().clamp(6, 22),
                  min: 6,
                  max: 22,
                  divisions: 16,
                  onChanged: (v) => update(
                    prefs.copyWith(defaultWeeklySetTarget: v.round()),
                  ),
                ),
                const Divider(color: AppColors.borderSubtle, height: 20),
                Text('Rest timer', style: AppTypography.titleSmall),
                const SizedBox(height: 8),
                SegmentPillBar<int>(
                  height: 42,
                  selected: prefs.defaultRestSeconds,
                  onChanged: (sec) =>
                      update(prefs.copyWith(defaultRestSeconds: sec)),
                  items: const [
                    SegmentPillItem(value: 60, label: '60s'),
                    SegmentPillItem(value: 90, label: '90s'),
                    SegmentPillItem(value: 120, label: '120s'),
                    SegmentPillItem(value: 180, label: '180s'),
                  ],
                ),
                const Divider(color: AppColors.borderSubtle, height: 24),
                Text('Body model', style: AppTypography.titleSmall),
                const SizedBox(height: 8),
                SegmentPillBar<PhysiquePreset>(
                  height: 44,
                  selected: prefs.physiquePreset,
                  onChanged: (preset) =>
                      update(prefs.copyWith(physiquePreset: preset)),
                  items: const [
                    SegmentPillItem(
                      value: PhysiquePreset.male,
                      label: 'Male',
                    ),
                    SegmentPillItem(
                      value: PhysiquePreset.female,
                      label: 'Female',
                    ),
                  ],
                ),
                const Divider(color: AppColors.borderSubtle, height: 24),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Use 2D body map',
                      style: AppTypography.titleSmall,
                    ),
                    subtitle: Text(
                      'Saves battery or skips 3D rendering on older phones.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    value: prefs.prefer2dHeatmap,
                    onChanged: (v) =>
                        update(prefs.copyWith(prefer2dHeatmap: v)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _HealthPlatformSyncSection(),
          const SizedBox(height: 24),
          const _CloudSyncAndExportSection(),
          const SizedBox(height: 24),
          const PlainSectionHeader(title: 'Backup & restore'),
          const SizedBox(height: 4),
          FlatActionRow(
            leadingIcon: Icons.file_upload_outlined,
            leadingColor: AppColors.sageMint,
            title: 'Export backup JSON',
            subtitle: 'Copy a full snapshot of your workouts and history.',
            showDivider: true,
            onTap: () => _exportBackup(context, ref),
          ),
          FlatActionRow(
            leadingIcon: Icons.file_download_outlined,
            leadingColor: AppColors.focusBlue,
            title: 'Import backup JSON',
            subtitle: 'Restore workouts, routines, and settings from JSON.',
            onTap: () => _importBackup(context, ref),
          ),
          const SizedBox(height: 24),
          const PlainSectionHeader(title: 'About & credits'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppBrand.name,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '3D anatomy models adapted from human-muscle-rig © 2026 Robin Neubauer and BodyParts3D © The Database Center for Life Science (CC BY 4.0).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    try {
      final json = await ref.read(backupRepositoryProvider).exportAllToJson();
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Backup JSON'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${json.length} bytes exported. Copy and store safely.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 220),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      json,
                      style: AppTypography.bodySmall.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: json));
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Backup JSON copied to clipboard.'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final payload = await showDialog<String>(
      context: context,
      builder: (_) => const _ImportBackupDialog(),
    );
    if (payload == null || payload.isEmpty || !context.mounted) return;
    try {
      await ref.read(backupRepositoryProvider).importFromJson(payload);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }
}

class _ImportBackupDialog extends StatefulWidget {
  const _ImportBackupDialog();

  @override
  State<_ImportBackupDialog> createState() => _ImportBackupDialogState();
}

class _ImportBackupDialogState extends State<_ImportBackupDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import backup JSON'),
      content: TextField(
        controller: _controller,
        maxLines: 7,
        style: AppTypography.bodySmall.copyWith(
          fontFamily: 'monospace',
          color: AppColors.ink,
        ),
        decoration: const InputDecoration(
          hintText: 'Paste JSON exported from ${AppBrand.name}…',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Restore'),
        ),
      ],
    );
  }
}

class _VolumeModePillBar extends StatelessWidget {
  const _VolumeModePillBar({
    required this.selected,
    required this.onChanged,
  });

  final VolumeCountingMode selected;
  final ValueChanged<VolumeCountingMode> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = <(VolumeCountingMode, String)>[
      (VolumeCountingMode.fractional, 'Helpers (½ set)'),
      (VolumeCountingMode.directOnly, 'Main muscles only'),
    ];

    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          for (final (value, label) in items)
            Expanded(
              child: Semantics(
                selected: value == selected,
                button: true,
                label: label,
                child: Material(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () {
                      if (value != selected) {
                        onChanged(value);
                      }
                    },
                    splashColor: AppColors.ink.withValues(alpha: 0.08),
                    highlightColor:
                        AppColors.surfaceControl.withValues(alpha: 0.3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      constraints: const BoxConstraints(minHeight: 38),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: value == selected
                            ? AppColors.surfaceControl
                            : AppColors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppTypography.labelMedium.copyWith(
                            fontSize: 12.5,
                            color: value == selected
                                ? AppColors.ink
                                : AppColors.inkSecondary,
                            fontWeight: value == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HealthPlatformSyncSection extends ConsumerStatefulWidget {
  const _HealthPlatformSyncSection();

  @override
  ConsumerState<_HealthPlatformSyncSection> createState() =>
      _HealthPlatformSyncSectionState();
}

class _HealthPlatformSyncSectionState
    extends ConsumerState<_HealthPlatformSyncSection> {
  bool _isSyncing = false;

  Future<void> _syncNow() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final result =
          await ref.read(cardioActionsProvider).syncPlatformMetrics();
      if (!mounted) return;
      final message = result.granted
          ? 'Synced latest health metrics.'
          : (result.status.lastError ??
              'Health sync unavailable. Use manual check-ins in Body & daily habits.');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Health sync failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  String _platformLabel(HealthSyncStatus? status) {
    if (status == null || status.platform == HealthPlatform.manualOnly) {
      return 'Offline manual';
    }
    return status.platform.displayName;
  }

  (String label, Color color) _permissionBadge(HealthSyncStatus? status) {
    if (status == null || status.platform == HealthPlatform.manualOnly) {
      return ('Manual', AppColors.inkSecondary);
    }
    return switch (status.permissionState) {
      HealthPermissionState.granted => ('Granted', AppColors.sageMint),
      HealthPermissionState.denied => ('Denied', AppColors.mutedCoral),
      HealthPermissionState.notRequested => ('Not requested', AppColors.ochre),
      HealthPermissionState.unavailable => ('Unavailable', AppColors.inkMuted),
    };
  }

  String _statusSubtitle(HealthSyncStatus? status) {
    if (status == null) {
      return 'Manual check-ins only. Wearable sync is unavailable on this device.';
    }
    if (status.lastSyncedAt != null) {
      final formatted =
          DateFormat('MMM d, h:mm a').format(status.lastSyncedAt!.toLocal());
      return 'Last synced $formatted';
    }
    if (status.lastError != null && status.lastError!.trim().isNotEmpty) {
      return status.lastError!;
    }
    if (status.platform == HealthPlatform.manualOnly ||
        status.permissionState == HealthPermissionState.unavailable) {
      return 'Manual check-ins only. Wearable sync is unavailable on this device.';
    }
    return 'Not synced yet. Tap Sync now to pull recent sleep and steps.';
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(healthSyncStatusProvider).valueOrNull;
    final platformName = _platformLabel(status);
    final (badgeLabel, badgeColor) = _permissionBadge(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PlainSectionHeader(title: 'Health sync'),
        const SizedBox(height: 10),
        Container(
          key: const Key('settings_health_sync_card'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    size: 20,
                    color: AppColors.focusBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      platformName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      badgeLabel,
                      style: AppTypography.labelSmall.copyWith(
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _statusSubtitle(status),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('settings_sync_now_button'),
                      onPressed: _isSyncing ? null : _syncNow,
                      icon: _isSyncing
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync_rounded, size: 16),
                      label: Text(_isSyncing ? 'Syncing…' : 'Sync now'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('settings_open_health_os_button'),
                      onPressed: () => context.push('/health'),
                      icon: const Icon(
                        Icons.favorite_border_rounded,
                        size: 16,
                      ),
                      label: const Text(
                        'Daily habits',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CloudSyncAndExportSection extends ConsumerWidget {
  const _CloudSyncAndExportSection();

  Color _stateColor(SyncState state) => switch (state) {
        SyncState.offlineOnly => AppColors.inkSecondary,
        SyncState.idle => AppColors.focusBlue,
        SyncState.syncing => AppColors.focusBlue,
        SyncState.synced => AppColors.sageMint,
        SyncState.conflict => AppColors.ochre,
        SyncState.error => AppColors.mutedCoral,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(cloudSyncStatusProvider).valueOrNull ??
        const SyncStatus(
          state: SyncState.offlineOnly,
          config: CloudSyncConfig.offlineDefault,
        );
    final badgeColor = _stateColor(status.state);
    final cursor = status.cursor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PlainSectionHeader(title: 'Cloud sync & export'),
        const SizedBox(height: 10),
        Container(
          key: const Key('settings_cloud_sync_card'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.cloud_outlined,
                    size: 20,
                    color: AppColors.sageMint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      status.config.backendName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      status.state.displayName,
                      style: AppTypography.labelSmall.copyWith(
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (cursor != null)
                Text(
                  'Last sync point: ${cursor.cursorToken}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular(
                    AppTypography.bodySmall.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                )
              else
                Text(
                  'All data stays on your device until you turn on cloud sync.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('settings_configure_cloud_sync_button'),
                  onPressed: () => CloudSyncSheet.show(context),
                  icon: const Icon(Icons.cloud_sync_outlined, size: 17),
                  label: const Text('Configure cloud sync'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('settings_share_csv_export_button'),
                  onPressed: () => context.push('/share'),
                  icon: const Icon(Icons.share_outlined, size: 17),
                  label: const Text('Share card & CSV export'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentedPreferenceRow<T> extends StatelessWidget {
  const _SegmentedPreferenceRow({
    required this.label,
    required this.subtitle,
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final List<T> values;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final showSubtitle = subtitle != label;
    final textScale = MediaQuery.textScalerOf(context).scale(14);
    final labelBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.titleSmall),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
            ),
          ),
        ],
      ],
    );
    final control = SegmentedButton<T>(
      showSelectedIcon: false,
      segments: values
          .map(
            (v) => ButtonSegment<T>(
              value: v,
              label: Text(
                labelBuilder(v),
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )
          .toList(),
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackVertically = constraints.maxWidth < 360 || textScale > 16;
          if (stackVertically) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                labelBlock,
                const SizedBox(height: 10),
                control,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: labelBlock),
              const SizedBox(width: 10),
              control,
            ],
          );
        },
      ),
    );
  }
}
