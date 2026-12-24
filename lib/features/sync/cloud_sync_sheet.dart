import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers/phase4_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/entities/cloud_sync_entities.dart';
import '../../core/widgets/athletic_widgets.dart';

/// Bottom sheet for configuring optional Supabase cloud sync, triggering manual
/// sync checkpoints, and resolving snapshot conflicts.
class CloudSyncSheet extends ConsumerStatefulWidget {
  const CloudSyncSheet({super.key});

  /// Presents [CloudSyncSheet] in the standard OLED modal bottom sheet style.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.scrim,
      builder: (_) => const CloudSyncSheet(),
    );
  }

  @override
  ConsumerState<CloudSyncSheet> createState() => _CloudSyncSheetState();
}

class _CloudSyncSheetState extends ConsumerState<CloudSyncSheet> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _hasUserEdited = false;
  bool _enabled = false;
  bool _autoSyncOnFinish = false;
  bool _isSaving = false;
  bool _isSyncing = false;
  String? _urlError;
  final Set<String> _resolvingConflictIds = <String>{};

  @override
  void initState() {
    super.initState();
    final current = ref.read(cloudSyncStatusProvider).valueOrNull;
    if (current != null) {
      _applyConfigToFields(current.config);
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _applyConfigToFields(CloudSyncConfig config) {
    _enabled = config.enabled;
    _autoSyncOnFinish = config.autoSyncOnFinish;
    final nextUrl = config.projectUrl ?? '';
    if (_urlController.text != nextUrl) {
      _urlController.text = nextUrl;
    }
    final nextEmail = config.userEmail ?? '';
    if (_emailController.text != nextEmail) {
      _emailController.text = nextEmail;
    }
  }

  String? _validateUrl({required String rawUrl, required bool enabled}) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return enabled ? 'Enter a valid HTTPS Supabase project URL.' : null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Project URL must use HTTPS (e.g., https://project.supabase.co).';
    }
    return null;
  }

  Future<void> _saveConfiguration() async {
    final rawUrl = _urlController.text.trim();
    final email = _emailController.text.trim();
    final error = _validateUrl(rawUrl: rawUrl, enabled: _enabled);
    if (error != null) {
      setState(() => _urlError = error);
      return;
    }

    setState(() {
      _urlError = null;
      _isSaving = true;
    });

    try {
      final adapter = ref.read(cloudSyncAdapterProvider);
      await adapter.configure(
        CloudSyncConfig(
          enabled: _enabled,
          backendName: _enabled ? 'Supabase' : 'Offline only',
          projectUrl: rawUrl.isEmpty ? null : rawUrl,
          userEmail: email.isEmpty ? null : email,
          autoSyncOnFinish: _autoSyncOnFinish,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cloud sync configuration saved.')),
        );
      }
    } on FormatException catch (e) {
      if (mounted) {
        setState(() => _urlError = e.message);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save configuration: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _runSyncNow() async {
    setState(() => _isSyncing = true);
    try {
      final adapter = ref.read(cloudSyncAdapterProvider);
      final result = await adapter.syncNow();
      if (mounted) {
        final message = result.lastMessage ??
            'Sync status: ${result.state.displayName}.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _disconnect() async {
    setState(() {
      _isSaving = true;
      _urlError = null;
    });
    try {
      final adapter = ref.read(cloudSyncAdapterProvider);
      await adapter.disconnect();
      if (mounted) {
        setState(() {
          _hasUserEdited = false;
          _enabled = false;
          _autoSyncOnFinish = false;
          _urlController.clear();
          _emailController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Disconnected from cloud sync.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to disconnect: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _resolveConflict(
    SyncConflict conflict,
    SyncResolutionStrategy strategy,
  ) async {
    if (!_resolvingConflictIds.add(conflict.id)) return;
    try {
      final adapter = ref.read(cloudSyncAdapterProvider);
      await adapter.resolveConflict(conflict.id, strategy);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Resolved ${_friendlyEntityType(conflict.entityType)} (${strategy.displayName}).',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Conflict resolution failed: $e')),
        );
      }
    } finally {
      _resolvingConflictIds.remove(conflict.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<SyncStatus>>(cloudSyncStatusProvider, (_, next) {
      final config = next.valueOrNull?.config;
      if (config != null && !_hasUserEdited && mounted) {
        setState(() => _applyConfigToFields(config));
      }
    });

    final statusAsync = ref.watch(cloudSyncStatusProvider);
    final conflictsAsync = ref.watch(cloudSyncConflictsProvider);

    final status = statusAsync.valueOrNull ??
        const SyncStatus(
          state: SyncState.offlineOnly,
          config: CloudSyncConfig.offlineDefault,
        );
    final allConflicts = conflictsAsync.valueOrNull ?? const <SyncConflict>[];
    final unresolvedConflicts =
        allConflicts.where((c) => !c.resolved).toList(growable: false);

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canPop = Navigator.of(context).canPop();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.borderStrong, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cloud sync',
                            style: AppTypography.headlineLarge,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Optional Supabase backup & multi-device merge',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (canPop)
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _SyncStatusCard(status: status),
                const SizedBox(height: 14),
                _ConfigurationCard(
                  enabled: _enabled,
                  autoSyncOnFinish: _autoSyncOnFinish,
                  urlController: _urlController,
                  emailController: _emailController,
                  urlError: _urlError,
                  isSaving: _isSaving,
                  isSyncing: _isSyncing || status.state == SyncState.syncing,
                  isConfiguredEnabled: status.config.enabled,
                  onEnabledChanged: (value) {
                    setState(() {
                      _hasUserEdited = true;
                      _enabled = value;
                      if (!value && _urlController.text.trim().isEmpty) {
                        _urlError = null;
                      }
                    });
                  },
                  onAutoSyncChanged: (value) {
                    setState(() {
                      _hasUserEdited = true;
                      _autoSyncOnFinish = value;
                    });
                  },
                  onUrlChanged: (_) {
                    _hasUserEdited = true;
                    if (_urlError != null) {
                      setState(() => _urlError = null);
                    }
                  },
                  onEmailChanged: (_) {
                    _hasUserEdited = true;
                  },
                  onSave: _saveConfiguration,
                  onSyncNow: _runSyncNow,
                  onDisconnect: _disconnect,
                ),
                const SizedBox(height: 18),
                _ConflictsSection(
                  conflicts: unresolvedConflicts,
                  onResolve: _resolveConflict,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncStatusCard extends StatelessWidget {
  const _SyncStatusCard({required this.status});

  final SyncStatus status;

  Color get _stateColor => switch (status.state) {
        SyncState.offlineOnly => AppColors.textSecondary,
        SyncState.idle => AppColors.accentCyan,
        SyncState.syncing => AppColors.accentCyan,
        SyncState.synced => AppColors.accentEmerald,
        SyncState.conflict => AppColors.accentAmber,
        SyncState.error => AppColors.accentCoral,
      };

  @override
  Widget build(BuildContext context) {
    final cursor = status.cursor;
    final cursorLabel = cursor?.cursorToken ?? 'None';
    final lastSyncedLabel =
        cursor != null ? _formatTimestamp(cursor.lastSyncedAt) : 'Never';

    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderRadius: 14,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Status',
                style: AppTypography.titleSmall,
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _stateColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _stateColor.withValues(alpha: 0.42),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _stateColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status.state.displayName,
                      style: AppTypography.labelSmall.copyWith(
                        color: _stateColor,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatusMetric(
                  label: 'Cursor',
                  value: cursorLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatusMetric(
                  label: 'Last synced',
                  value: lastSyncedLabel,
                ),
              ),
            ],
          ),
          if (status.lastMessage != null &&
              status.lastMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              status.lastMessage!,
              style: AppTypography.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusMetric extends StatelessWidget {
  const _StatusMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSmall),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricSmall(),
          ),
        ],
      ),
    );
  }
}

class _ConfigurationCard extends StatelessWidget {
  const _ConfigurationCard({
    required this.enabled,
    required this.autoSyncOnFinish,
    required this.urlController,
    required this.emailController,
    required this.urlError,
    required this.isSaving,
    required this.isSyncing,
    required this.isConfiguredEnabled,
    required this.onEnabledChanged,
    required this.onAutoSyncChanged,
    required this.onUrlChanged,
    required this.onEmailChanged,
    required this.onSave,
    required this.onSyncNow,
    required this.onDisconnect,
  });

  final bool enabled;
  final bool autoSyncOnFinish;
  final TextEditingController urlController;
  final TextEditingController emailController;
  final String? urlError;
  final bool isSaving;
  final bool isSyncing;
  final bool isConfiguredEnabled;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<bool> onAutoSyncChanged;
  final ValueChanged<String> onUrlChanged;
  final ValueChanged<String> onEmailChanged;
  final VoidCallback onSave;
  final VoidCallback onSyncNow;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderRadius: 14,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable Supabase sync',
                      style: AppTypography.titleSmall,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Sync snapshots to your own HTTPS project.',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: urlController,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: onUrlChanged,
            style: AppTypography.bodyLarge.copyWith(fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Project URL',
              hintText: 'https://your-project.supabase.co',
              errorText: urlError,
              errorMaxLines: 2,
              filled: true,
              fillColor: AppColors.surfaceBase,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accentEmerald),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accentCoral),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accentCoral),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            onChanged: onEmailChanged,
            style: AppTypography.bodyLarge.copyWith(fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Account email (optional)',
              hintText: 'athlete@example.com',
              filled: true,
              fillColor: AppColors.surfaceBase,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accentEmerald),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Auto-sync on workout finish',
                  style: AppTypography.bodyMedium,
                ),
              ),
              Switch(
                value: autoSyncOnFinish,
                onChanged: onAutoSyncChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          GradientAccentButton(
            label: 'Save configuration',
            icon: Icons.check_rounded,
            height: 44,
            isLoading: isSaving,
            onPressed: isSaving ? null : onSave,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (!isConfiguredEnabled || isSyncing)
                      ? null
                      : onSyncNow,
                  icon: isSyncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 17),
                  label: const Text('Sync now'),
                ),
              ),
              if (isConfiguredEnabled) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isSaving ? null : onDisconnect,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accentCoral,
                      side: BorderSide(
                        color: AppColors.accentCoral.withValues(alpha: 0.45),
                      ),
                    ),
                    icon: const Icon(Icons.link_off_rounded, size: 17),
                    label: const Text('Disconnect'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ConflictsSection extends StatelessWidget {
  const _ConflictsSection({
    required this.conflicts,
    required this.onResolve,
  });

  final List<SyncConflict> conflicts;
  final void Function(SyncConflict conflict, SyncResolutionStrategy strategy)
      onResolve;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Sync conflicts',
                style: AppTypography.headlineMedium,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: conflicts.isNotEmpty
                    ? AppColors.accentAmber.withValues(alpha: 0.14)
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: conflicts.isNotEmpty
                      ? AppColors.accentAmber.withValues(alpha: 0.45)
                      : AppColors.borderSubtle,
                ),
              ),
              child: Text(
                '${conflicts.length}',
                style: AppTypography.metricSmall(
                  color: conflicts.isNotEmpty
                      ? AppColors.accentAmber
                      : AppColors.textSecondary,
                ).copyWith(fontSize: 11.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (conflicts.isEmpty)
          const ObsidianCard(
            color: AppColors.surfaceElevated,
            borderRadius: 14,
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: AppColors.accentEmerald,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No unresolved sync conflicts.',
                    style: AppTypography.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < conflicts.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _ConflictCard(
              conflict: conflicts[i],
              onResolve: (strategy) => onResolve(conflicts[i], strategy),
            ),
          ],
      ],
    );
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({
    required this.conflict,
    required this.onResolve,
  });

  final SyncConflict conflict;
  final ValueChanged<SyncResolutionStrategy> onResolve;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      color: AppColors.surfaceElevated,
      borderRadius: 14,
      borderColor: AppColors.accentAmber.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 17,
                color: AppColors.accentAmber,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _friendlyEntityType(conflict.entityType),
                  style: AppTypography.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            conflict.entityType,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 10),
          _ConflictSummaryRow(
            label: 'Local',
            summary: conflict.localSummary,
            updatedAt: conflict.localUpdatedAt,
            accent: AppColors.accentCyan,
          ),
          const SizedBox(height: 6),
          _ConflictSummaryRow(
            label: 'Remote',
            summary: conflict.remoteSummary,
            updatedAt: conflict.remoteUpdatedAt,
            accent: AppColors.accentViolet,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ResolutionPill(
                label: 'Keep local',
                accent: AppColors.accentCyan,
                onTap: () => onResolve(SyncResolutionStrategy.keepLocal),
              ),
              _ResolutionPill(
                label: 'Merge newest',
                accent: AppColors.accentEmerald,
                highlighted: true,
                onTap: () => onResolve(SyncResolutionStrategy.mergeNewest),
              ),
              _ResolutionPill(
                label: 'Keep remote',
                accent: AppColors.accentViolet,
                onTap: () => onResolve(SyncResolutionStrategy.keepRemote),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConflictSummaryRow extends StatelessWidget {
  const _ConflictSummaryRow({
    required this.label,
    required this.summary,
    required this.updatedAt,
    required this.accent,
  });

  final String label;
  final String summary;
  final DateTime updatedAt;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(color: accent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              summary,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatTimestamp(updatedAt),
            style: AppTypography.tabular(
              AppTypography.bodySmall.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolutionPill extends StatelessWidget {
  const _ResolutionPill({
    required this.label,
    required this.accent,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final Color accent;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Material(
      color: AppColors.transparent,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          color: highlighted
              ? accent.withValues(alpha: 0.16)
              : AppColors.surfaceBase,
          borderRadius: radius,
          border: Border.all(
            color: highlighted
                ? accent.withValues(alpha: 0.6)
                : AppColors.borderStrong,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: highlighted ? accent : AppColors.textPrimary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _friendlyEntityType(String entityType) => switch (entityType) {
      'workoutSessions' || 'sessions' => 'Workouts',
      'routines' => 'Routines',
      'customExercises' => 'Custom exercises',
      'xpEvents' => 'XP history',
      'nutritionEntries' => 'Meals',
      'waterLogs' => 'Water logs',
      'bodyWeightLogs' => 'Body weight',
      'bodyMeasurements' => 'Body measurements',
      'progressPhotos' => 'Progress photos',
      'cardioSessions' => 'Cardio',
      'dailyActivities' => 'Daily activity',
      'healthSnapshots' => 'Health snapshots',
      'jointPainCheckIns' => 'Pain check-ins',
      'mobilityDrillCompletions' => 'Mobility drills',
      _ => entityType,
    };

String _formatTimestamp(DateTime dateTime) {
  return DateFormat('MMM d, h:mm a').format(dateTime.toLocal());
}
