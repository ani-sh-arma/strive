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
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import '../cardio/cardio_providers.dart';
import '../sync/cloud_sync_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs =
        ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
    final repo = ref.read(preferencesRepositoryProvider);

    Future<void> update(UserPreferences next) => repo.updatePreferences(next);

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          const SectionHeader(
            title: 'Measurement units',
            subtitle: 'Stored canonically in metric; converted strictly at display.',
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _SegmentedPreferenceRow<WeightUnit>(
                  label: 'Weight',
                  subtitle: 'Barbell loads & volume tonnage',
                  values: WeightUnit.values,
                  selected: prefs.weightUnit,
                  labelBuilder: (v) => v == WeightUnit.kg ? 'kg' : 'lb',
                  onChanged: (v) => update(prefs.copyWith(weightUnit: v)),
                ),
                const Divider(height: 22),
                _SegmentedPreferenceRow<DistanceUnit>(
                  label: 'Distance',
                  subtitle: 'Cardio & route distances',
                  values: DistanceUnit.values,
                  selected: prefs.distanceUnit,
                  labelBuilder: (v) => v == DistanceUnit.km ? 'km' : 'mi',
                  onChanged: (v) => update(prefs.copyWith(distanceUnit: v)),
                ),
                const Divider(height: 22),
                _SegmentedPreferenceRow<BodyLengthUnit>(
                  label: 'Body measurements',
                  subtitle: 'Circumferences & limb lengths',
                  values: BodyLengthUnit.values,
                  selected: prefs.bodyLengthUnit,
                  labelBuilder: (v) => v == BodyLengthUnit.cm ? 'cm' : 'in',
                  onChanged: (v) => update(prefs.copyWith(bodyLengthUnit: v)),
                ),
                const Divider(height: 22),
                _SegmentedPreferenceRow<HeightUnit>(
                  label: 'Height',
                  subtitle: 'Stature display format',
                  values: HeightUnit.values,
                  selected: prefs.heightUnit,
                  labelBuilder: (v) => v == HeightUnit.cm ? 'cm' : 'ft / in',
                  onChanged: (v) => update(prefs.copyWith(heightUnit: v)),
                ),
                const Divider(height: 22),
                _SegmentedPreferenceRow<EnergyUnit>(
                  label: 'Energy',
                  subtitle: 'Calories & workout expenditure',
                  values: EnergyUnit.values,
                  selected: prefs.energyUnit,
                  labelBuilder: (v) => v == EnergyUnit.kcal ? 'kcal' : 'kJ',
                  onChanged: (v) => update(prefs.copyWith(energyUnit: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Volume & training logic',
            subtitle: 'Controls heatmap thresholds and rest timer defaults.',
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Muscle set counting mode', style: AppTypography.titleSmall),
                const SizedBox(height: 4),
                Text(
                  prefs.volumeCountingMode == VolumeCountingMode.fractional
                      ? 'Fractional: 1.0× primary + 0.5× secondary synergist credit.'
                      : 'Direct only: counts only 1.0× primary target muscles.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<VolumeCountingMode>(
                    segments: const [
                      ButtonSegment(
                        value: VolumeCountingMode.fractional,
                        label: Text('Fractional (1.0 / 0.5)'),
                      ),
                      ButtonSegment(
                        value: VolumeCountingMode.directOnly,
                        label: Text('Direct only (1.0)'),
                      ),
                    ],
                    selected: {prefs.volumeCountingMode},
                    onSelectionChanged: (set) => update(
                      prefs.copyWith(volumeCountingMode: set.first),
                    ),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Weekly optimal target (MAV)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${prefs.defaultWeeklySetTarget} sets',
                      style: AppTypography.metricSmall(
                        color: AppColors.accentEmerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Minimum effective volume (MEV) auto-scales to ${(prefs.defaultWeeklySetTarget * 0.6).round()} sets.',
                  style: AppTypography.bodySmall,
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
                const Divider(height: 20),
                Text('Default rest timer', style: AppTypography.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [60, 90, 120, 180].map((sec) {
                    final selected = prefs.defaultRestSeconds == sec;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: sec == 180 ? 0 : 8),
                        child: ChoiceChip(
                          label: Center(child: Text('${sec}s')),
                          selected: selected,
                          onSelected: (_) =>
                              update(prefs.copyWith(defaultRestSeconds: sec)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 24),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Prefer 2D body heatmap',
                    style: AppTypography.titleSmall,
                  ),
                  subtitle: Text(
                    'Saves battery or skips WebGL 3D rendering on older devices.',
                    style: AppTypography.bodySmall,
                  ),
                  value: prefs.prefer2dHeatmap,
                  onChanged: (v) => update(prefs.copyWith(prefer2dHeatmap: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _HealthPlatformSyncSection(),
          const SizedBox(height: 22),
          const _CloudSyncAndExportSection(),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Offline data portability',
            subtitle:
                'Export or restore 100% of your ${AppBrand.name} workouts, routines, and XP as JSON.',
          ),
          const SizedBox(height: 10),
          ObsidianCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.file_upload_outlined,
                    color: AppColors.accentEmerald,
                  ),
                  title: Text(
                    'Export backup JSON',
                    style: AppTypography.titleSmall,
                  ),
                  subtitle: Text(
                    'Generate and copy a portable snapshot of all user data.',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => _exportBackup(context, ref),
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.file_download_outlined,
                    color: AppColors.accentCyan,
                  ),
                  title: Text(
                    'Import backup JSON',
                    style: AppTypography.titleSmall,
                  ),
                  subtitle: Text(
                    'Restore workouts, routines, XP, and preferences from JSON.',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => _importBackup(context, ref),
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
                    color: AppColors.oledBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      json,
                      style: AppTypography.bodySmall.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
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
                await Clipboard.setData(ClipboardData(text: json));
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Backup JSON copied to clipboard.'),
                    ),
                  );
                }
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
    final controller = TextEditingController();
    final payload = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import backup JSON'),
        content: TextField(
          controller: controller,
          maxLines: 7,
          style: AppTypography.bodySmall.copyWith(
            fontFamily: 'monospace',
            color: AppColors.textPrimary,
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
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (payload == null || payload.isEmpty) return;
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
              'Platform sync unavailable — use manual check-ins in Health OS.');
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
      return ('Manual', AppColors.textSecondary);
    }
    return switch (status.permissionState) {
      HealthPermissionState.granted => ('Granted', AppColors.accentEmerald),
      HealthPermissionState.denied => ('Denied', AppColors.accentCoral),
      HealthPermissionState.notRequested =>
        ('Not requested', AppColors.accentAmber),
      HealthPermissionState.unavailable =>
        ('Unavailable', AppColors.textMuted),
    };
  }

  String _statusSubtitle(HealthSyncStatus? status) {
    if (status == null) {
      return 'Manual check-ins only — wearable sync unavailable on this device.';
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
      return 'Manual check-ins only — wearable sync unavailable on this device.';
    }
    return 'Not synced yet. Tap Sync now to request permissions and pull data.';
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(healthSyncStatusProvider).valueOrNull;
    final platformName = _platformLabel(status);
    final (badgeLabel, badgeColor) = _permissionBadge(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Health platform sync',
          subtitle: 'Connect Apple Health or Health Connect for readiness data.',
        ),
        const SizedBox(height: 10),
        ObsidianCard(
          key: const Key('settings_health_sync_card'),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    size: 20,
                    color: AppColors.accentCyan,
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
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _statusSubtitle(status),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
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
                      label: const Text('Open Health OS'),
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
        SyncState.offlineOnly => AppColors.textSecondary,
        SyncState.idle => AppColors.accentCyan,
        SyncState.syncing => AppColors.accentCyan,
        SyncState.synced => AppColors.accentEmerald,
        SyncState.conflict => AppColors.accentAmber,
        SyncState.error => AppColors.accentCoral,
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
        const SectionHeader(
          title: 'Cloud sync & data export',
          subtitle: 'Optional Supabase backup, physique cards, and CSV export.',
        ),
        const SizedBox(height: 10),
        ObsidianCard(
          key: const Key('settings_cloud_sync_card'),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.cloud_outlined,
                    size: 20,
                    color: AppColors.accentEmerald,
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
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (cursor != null)
                Text(
                  'Cursor: ${cursor.cursorToken}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular(
                    AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                Text(
                  'All data stays local until you configure optional cloud sync.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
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
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTypography.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SegmentedButton<T>(
          showSelectedIcon: false,
          segments: values
              .map(
                (v) => ButtonSegment<T>(
                  value: v,
                  label: Text(
                    labelBuilder(v),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              )
              .toList(),
          selected: {selected},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ],
    );
  }
}
