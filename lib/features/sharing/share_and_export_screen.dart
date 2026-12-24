import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/engines/unit_converter.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/share_export_entities.dart';
import '../../core/widgets/athletic_widgets.dart';
import 'physique_share_card.dart';
import 'share_providers.dart';

/// Screen for exporting physique summary cards, read-only coach share codes,
/// RFC-4180 CSV datasets, and full offline JSON backups.
class ShareAndExportScreen extends ConsumerStatefulWidget {
  const ShareAndExportScreen({super.key});

  @override
  ConsumerState<ShareAndExportScreen> createState() =>
      _ShareAndExportScreenState();
}

class _ShareAndExportScreenState extends ConsumerState<ShareAndExportScreen> {
  final GlobalKey _shareCardKey = GlobalKey();
  bool _capturingPng = false;
  bool _exportingJson = false;

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(coachShareSummaryProvider);
    final shareCode = ref.watch(coachShareCodeProvider);
    final markdownReport = ref.watch(coachMarkdownReportProvider);
    final subMuscleStats = ref.watch(subMuscleStatsProvider);
    final prefs = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final workoutsCsv = ref.watch(workoutsCsvProvider);
    final nutritionCsv = ref.watch(nutritionCsvProvider);
    final bodyWeightCsv = ref.watch(bodyWeightCsvProvider);
    final cardioCsv = ref.watch(cardioCsvProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        title: const Text('Share & export'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          RepaintBoundary(
            key: _shareCardKey,
            child: PhysiqueShareCard(
              summary: summary,
              subMuscleStats: subMuscleStats,
              preferences: prefs,
            ),
          ),
          const SizedBox(height: 10),
          GradientAccentButton(
            key: const Key('copy_coach_report_cta'),
            label: 'Copy coach report',
            icon: Icons.description_outlined,
            height: 46,
            onPressed: () => _copyText(
              markdownReport,
              'Coach report copied to clipboard.',
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              key: const Key('capture_card_png_cta'),
              onPressed: _capturingPng ? null : _handleCapturePng,
              icon: _capturingPng
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Capture card PNG'),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Coach read-only share link',
            subtitle: 'Share a compact offline snapshot with zero login.',
          ),
          const SizedBox(height: 8),
          _buildShareCodeCard(shareCode, prefs),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'CSV & JSON data export',
            subtitle: 'Portable RFC-4180 spreadsheets and full offline backup.',
          ),
          const SizedBox(height: 10),
          _ExportDatasetRow(
            key: const Key('export_workouts_csv_row'),
            title: 'Workouts CSV',
            subtitle: _csvRowSummary(workoutsCsv, prefs.weightUnit.symbol),
            icon: Icons.fitness_center_rounded,
            onCopy: () => _copyText(workoutsCsv, 'Workouts CSV copied.'),
            onPreview: () => _showDataPreviewDialog(
              title: 'Workouts CSV',
              payload: workoutsCsv,
              summaryLine: _csvRowLabel(workoutsCsv),
            ),
          ),
          const SizedBox(height: 8),
          _ExportDatasetRow(
            key: const Key('export_nutrition_csv_row'),
            title: 'Nutrition CSV',
            subtitle: _csvRowSummary(nutritionCsv, prefs.energyUnit.symbol),
            icon: Icons.restaurant_rounded,
            onCopy: () => _copyText(nutritionCsv, 'Nutrition CSV copied.'),
            onPreview: () => _showDataPreviewDialog(
              title: 'Nutrition CSV',
              payload: nutritionCsv,
              summaryLine: _csvRowLabel(nutritionCsv),
            ),
          ),
          const SizedBox(height: 8),
          _ExportDatasetRow(
            key: const Key('export_body_weight_csv_row'),
            title: 'Body weight CSV',
            subtitle: _csvRowSummary(bodyWeightCsv, prefs.weightUnit.symbol),
            icon: Icons.monitor_weight_outlined,
            onCopy: () => _copyText(bodyWeightCsv, 'Body weight CSV copied.'),
            onPreview: () => _showDataPreviewDialog(
              title: 'Body weight CSV',
              payload: bodyWeightCsv,
              summaryLine: _csvRowLabel(bodyWeightCsv),
            ),
          ),
          const SizedBox(height: 8),
          _ExportDatasetRow(
            key: const Key('export_cardio_csv_row'),
            title: 'Cardio CSV',
            subtitle: _csvRowSummary(
              cardioCsv,
              '${prefs.distanceUnit.symbol} / ${prefs.energyUnit.symbol}',
            ),
            icon: Icons.directions_run_rounded,
            onCopy: () => _copyText(cardioCsv, 'Cardio CSV copied.'),
            onPreview: () => _showDataPreviewDialog(
              title: 'Cardio CSV',
              payload: cardioCsv,
              summaryLine: _csvRowLabel(cardioCsv),
            ),
          ),
          const SizedBox(height: 8),
          _ExportDatasetRow(
            key: const Key('export_json_backup_row'),
            title: 'Full JSON backup (v4)',
            subtitle: 'Complete offline archive of all local tables.',
            icon: Icons.data_object_rounded,
            isBusy: _exportingJson,
            onCopy: _handleCopyJsonBackup,
            onPreview: _handlePreviewJsonBackup,
          ),
        ],
      ),
    );
  }

  Widget _buildShareCodeCard(String shareCode, UserPreferences prefs) {
    final truncated = shareCode.length > 52
        ? '${shareCode.substring(0, 38)}...${shareCode.substring(shareCode.length - 10)}'
        : shareCode;

    return ObsidianCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              truncated,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                fontFamily: 'monospace',
                color: AppColors.accentCyan,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('copy_share_code_cta'),
                  onPressed: () => _copyText(
                    shareCode,
                    'Share code copied to clipboard.',
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text(
                    'Copy share code',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('preview_coach_code_cta'),
                  onPressed: () => _showCoachCodePreviewDialog(
                    initialCode: shareCode,
                    preferences: prefs,
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text(
                    'Preview coach code',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleCapturePng() async {
    setState(() => _capturingPng = true);
    try {
      final bytes = await captureShareCardPng(_shareCardKey);
      if (!mounted) return;
      if (bytes != null && bytes.isNotEmpty) {
        final kb = (bytes.lengthInBytes / 1024).toStringAsFixed(1);
        _showSnack('Share card PNG ready ($kb KB, ${bytes.lengthInBytes} bytes).');
      } else {
        _showSnack('Card snapshot preview is ready (PNG buffer unavailable here).');
      }
    } finally {
      if (mounted) setState(() => _capturingPng = false);
    }
  }

  Future<void> _handleCopyJsonBackup() async {
    setState(() => _exportingJson = true);
    try {
      final payload = await ref.read(backupRepositoryProvider).exportAllToJson();
      if (!mounted) return;
      await _copyText(payload, 'Full JSON backup copied.');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Could not export JSON backup: $e');
    } finally {
      if (mounted) setState(() => _exportingJson = false);
    }
  }

  Future<void> _handlePreviewJsonBackup() async {
    setState(() => _exportingJson = true);
    try {
      final payload = await ref.read(backupRepositoryProvider).exportAllToJson();
      if (!mounted) return;
      final kb = (utf8.encode(payload).length / 1024).toStringAsFixed(1);
      await _showDataPreviewDialog(
        title: 'Full JSON backup (v4)',
        payload: payload,
        summaryLine: '$kb KB offline backup snapshot',
      );
    } catch (e) {
      if (!mounted) return;
      _showSnack('Could not preview JSON backup: $e');
    } finally {
      if (mounted) setState(() => _exportingJson = false);
    }
  }

  Future<void> _copyText(String text, String message) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      // Clipboard may be unavailable in restricted headless environments.
    }
    if (!mounted) return;
    _showSnack(message);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showDataPreviewDialog({
    required String title,
    required String payload,
    required String summaryLine,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceBase,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.borderSubtle),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.headlineMedium),
              const SizedBox(height: 2),
              Text(
                summaryLine,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.accentEmerald,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.5,
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      payload,
                      style: AppTypography.bodySmall.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _copyText(payload, '$title copied.');
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Copy'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCoachCodePreviewDialog({
    required String initialCode,
    required UserPreferences preferences,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _CoachCodePreviewDialog(
          initialCode: initialCode,
          preferences: preferences,
          decode: ref.read(exportAndShareEngineProvider).decodeShareCode,
        );
      },
    );
  }

  /// Counts RFC-4180 data rows accurately even when quoted fields contain
  /// embedded newlines (`\n` or `\r\n`).
  static int _csvDataRowCount(String csv) {
    if (csv.isEmpty) return 0;
    var inQuotes = false;
    var totalRecords = 0;
    var hasCharInRecord = false;
    for (var i = 0; i < csv.length; i++) {
      final code = csv.codeUnitAt(i);
      if (code == 0x22) {
        // '"'
        hasCharInRecord = true;
        if (inQuotes && i + 1 < csv.length && csv.codeUnitAt(i + 1) == 0x22) {
          i++; // skip escaped double-quote
        } else {
          inQuotes = !inQuotes;
        }
      } else if (!inQuotes && (code == 0x0A || code == 0x0D)) {
        if (code == 0x0D && i + 1 < csv.length && csv.codeUnitAt(i + 1) == 0x0A) {
          i++; // CRLF
        }
        if (hasCharInRecord) {
          totalRecords++;
          hasCharInRecord = false;
        }
      } else {
        hasCharInRecord = true;
      }
    }
    if (hasCharInRecord) {
      totalRecords++;
    }
    return totalRecords > 1 ? totalRecords - 1 : 0;
  }

  static String _csvRowLabel(String csv) {
    final rows = _csvDataRowCount(csv);
    return '$rows data ${rows == 1 ? 'row' : 'rows'}';
  }

  static String _csvRowSummary(String csv, String unitLabel) {
    final rows = _csvDataRowCount(csv);
    return '$rows ${rows == 1 ? 'row' : 'rows'}, Units: $unitLabel';
  }
}

class _ExportDatasetRow extends StatelessWidget {
  const _ExportDatasetRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onCopy,
    required this.onPreview,
    this.isBusy = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onCopy;
  final VoidCallback onPreview;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return ObsidianCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Icon(icon, size: 18, color: AppColors.accentEmerald),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular(AppTypography.bodySmall),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isBusy)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else ...[
            TextButton(
              onPressed: onPreview,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Preview'),
            ),
            TextButton(
              onPressed: onCopy,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Copy'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CoachCodePreviewDialog extends StatefulWidget {
  const _CoachCodePreviewDialog({
    required this.initialCode,
    required this.preferences,
    required this.decode,
  });

  final String initialCode;
  final UserPreferences preferences;
  final CoachShareSummary Function(String raw) decode;

  @override
  State<_CoachCodePreviewDialog> createState() =>
      _CoachCodePreviewDialogState();
}

class _CoachCodePreviewDialogState extends State<_CoachCodePreviewDialog> {
  late final TextEditingController _controller;
  CoachShareSummary? _decoded;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode);
    _decodeValue(widget.initialCode);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _decodeValue(String value) {
    try {
      _decoded = widget.decode(value);
      _errorMessage = null;
    } on FormatException catch (e) {
      _decoded = null;
      _errorMessage = e.message;
    }
  }

  void _attemptDecode(String value) {
    setState(() => _decodeValue(value));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      title: const Text('Preview coach code'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('coach_code_input'),
                controller: _controller,
                minLines: 2,
                maxLines: 3,
                style: AppTypography.bodySmall.copyWith(
                  fontFamily: 'monospace',
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Share code',
                  hintText: 'strive://share/v1/...',
                  errorText: _errorMessage,
                  filled: true,
                  fillColor: AppColors.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.borderSubtle,
                    ),
                  ),
                ),
                onChanged: _attemptDecode,
              ),
              const SizedBox(height: 12),
              if (_decoded != null)
                _DecodedCoachSummaryCard(
                  summary: _decoded!,
                  preferences: widget.preferences,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _attemptDecode(_controller.text),
          child: const Text('Decode'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _DecodedCoachSummaryCard extends StatelessWidget {
  const _DecodedCoachSummaryCard({
    required this.summary,
    required this.preferences,
  });

  final CoachShareSummary summary;
  final UserPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final tonnage = UnitConverter.formatVolume(
      summary.weeklyVolumeKg,
      preferences.weightUnit,
      compact: true,
    );

    return Container(
      key: const Key('decoded_coach_summary_card'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${summary.appName} · ${summary.rankTierName} Lvl ${summary.level}',
                  style: AppTypography.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${summary.totalXp} XP',
                style: AppTypography.metricSmall(
                  color: AppColors.accentEmerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              MetricPill(
                label: 'cov',
                value: '${summary.weeklyCoverageScore}%',
                accentColor: AppColors.accentEmerald,
                backgroundColor: AppColors.surfaceBase,
              ),
              MetricPill(
                label: 'bal',
                value: '${summary.liveBalanceScore}%',
                accentColor: AppColors.accentCyan,
                backgroundColor: AppColors.surfaceBase,
              ),
              MetricPill(
                label: 'sets',
                value: '${summary.weeklyWorkingSets}',
                backgroundColor: AppColors.surfaceBase,
              ),
              MetricPill(
                label: 'vol',
                value: tonnage,
                backgroundColor: AppColors.surfaceBase,
              ),
              MetricPill(
                label: 'ready',
                value: '${summary.dailyReadinessScore}',
                accentColor: AppColors.accentAmber,
                backgroundColor: AppColors.surfaceBase,
              ),
            ],
          ),
          if (summary.latestWeightKg != null) ...[
            const SizedBox(height: 8),
            Text(
              'Bodyweight: ${UnitConverter.formatWeight(summary.latestWeightKg!, preferences.weightUnit, decimals: 1)}, Protein streak: ${summary.proteinStreakDays}d',
              style: AppTypography.tabular(AppTypography.bodySmall),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Protein streak: ${summary.proteinStreakDays} days, Training streak: ${summary.streakWeeks}w',
              style: AppTypography.tabular(AppTypography.bodySmall),
            ),
          ],
          if (summary.topMasteryGroups.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Top mastery: ${summary.topMasteryGroups.entries.map((e) => '${e.key} Lvl ${e.value}').join(', ')}',
              style: AppTypography.tabular(AppTypography.bodySmall),
            ),
          ],
          if (summary.zeroSetSubMuscles.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Blind spots: ${summary.zeroSetSubMuscles.take(5).join(', ')}${summary.zeroSetSubMuscles.length > 5 ? ' (+${summary.zeroSetSubMuscles.length - 5})' : ''}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.accentAmber,
              ),
            ),
          ],
          if (summary.imbalanceHeadlines.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Alerts: ${summary.imbalanceHeadlines.join(', ')}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.accentCoral,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
