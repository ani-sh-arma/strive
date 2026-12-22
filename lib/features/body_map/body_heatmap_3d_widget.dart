import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import 'body_heatmap_2d_widget.dart';
import 'body_map_colors.dart';

/// Camera preset angles supported by the offline Three.js anatomy viewer.
enum BodyCameraPreset {
  front('front', 'Front'),
  back('back', 'Back'),
  left('left', 'L'),
  right('right', 'R'),
  reset('reset', 'Reset');

  const BodyCameraPreset(this.jsName, this.label);
  final String jsName;
  final String label;
}

/// Interactive 3D sculpted anatomical heatmap powered by an offline bundled
/// Three.js WebGL scene (`assets/body3d/body_viewer.html`).
///
/// Automatically falls back to [BodyHeatmap2DWidget] on desktop/test runtimes
/// or if WebGL fails to initialize.
class BodyHeatmap3DWidget extends StatefulWidget {
  const BodyHeatmap3DWidget({
    super.key,
    required this.subMuscleStats,
    required this.displayMode,
    required this.selectedSubMuscleId,
    required this.highlightGaps,
    required this.onSelectSubMuscle,
    this.physiquePreset = PhysiquePreset.male,
    this.isolatedGroupId,
    this.showBlindSpotMarkers = true,
    this.cameraPreset,
    this.cameraPresetVersion = 0,
    this.onCameraPresetHandled,
    this.onWebGlFallback,
    this.useNative2DFallback = false,
  });

  final Map<String, SubMuscleStats> subMuscleStats;
  final HeatmapDisplayMode displayMode;
  final String? selectedSubMuscleId;
  final bool highlightGaps;
  final ValueChanged<String?> onSelectSubMuscle;
  final PhysiquePreset physiquePreset;
  final String? isolatedGroupId;
  final bool showBlindSpotMarkers;
  final BodyCameraPreset? cameraPreset;

  /// Increment to re-trigger the same preset (e.g., tapping Front twice).
  final int cameraPresetVersion;
  final VoidCallback? onCameraPresetHandled;
  final VoidCallback? onWebGlFallback;

  /// Forces the native 2D canvas renderer (used in widget tests or fallback).
  final bool useNative2DFallback;

  static const String assetPath = 'assets/body3d/body_viewer.html';

  /// True only on Android/iOS where `webview_flutter` WebGL is supported.
  static bool get isPlatformWebViewSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  @override
  State<BodyHeatmap3DWidget> createState() => _BodyHeatmap3DWidgetState();
}

class _BodyHeatmap3DWidgetState extends State<BodyHeatmap3DWidget> {
  WebViewController? _controller;
  bool _isSceneReady = false;
  bool _didFail = false;
  int _lastPresetVersion = 0;

  bool get _shouldUseFallback =>
      widget.useNative2DFallback ||
      _didFail ||
      !BodyHeatmap3DWidget.isPlatformWebViewSupported;

  @override
  void initState() {
    super.initState();
    _lastPresetVersion = widget.cameraPresetVersion;
    if (!_shouldUseFallback) {
      _initWebView();
    }
  }

  @override
  void didUpdateWidget(covariant BodyHeatmap3DWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.useNative2DFallback &&
        !widget.useNative2DFallback &&
        !_didFail &&
        _controller == null &&
        BodyHeatmap3DWidget.isPlatformWebViewSupported) {
      _initWebView();
      return;
    }

    if (!_isSceneReady || _controller == null) return;

    final dataChanged =
        oldWidget.subMuscleStats != widget.subMuscleStats ||
            oldWidget.displayMode != widget.displayMode ||
            oldWidget.highlightGaps != widget.highlightGaps;
    final selectionChanged =
        oldWidget.selectedSubMuscleId != widget.selectedSubMuscleId;
    final presetChanged = oldWidget.physiquePreset != widget.physiquePreset;
    final isolationChanged = oldWidget.isolatedGroupId != widget.isolatedGroupId;
    final markersChanged =
        oldWidget.showBlindSpotMarkers != widget.showBlindSpotMarkers;

    if (oldWidget.displayMode != widget.displayMode) {
      _runJs('window.setViewMode?.(${jsonEncode(widget.displayMode.name)});');
    }
    if (presetChanged) {
      _runJs(
        'window.setPhysiquePreset?.(${jsonEncode(widget.physiquePreset.name)});',
      );
    }
    if (isolationChanged) {
      _runJs(
        'window.setIsolatedGroup?.(${jsonEncode(widget.isolatedGroupId)});',
      );
    }
    if (markersChanged) {
      _runJs(
        'window.setShowBlindSpotMarkers?.(${widget.showBlindSpotMarkers});',
      );
    }

    if (dataChanged) {
      _pushHeatmap();
    } else if (selectionChanged) {
      _runJs(
        'window.selectMuscle?.(${jsonEncode(widget.selectedSubMuscleId)}, true);',
      );
    }

    if (widget.cameraPreset != null &&
        widget.cameraPresetVersion != _lastPresetVersion) {
      _lastPresetVersion = widget.cameraPresetVersion;
      _runJs(
        'window.setCameraPreset?.(${jsonEncode(widget.cameraPreset!.jsName)});',
      );
      widget.onCameraPresetHandled?.call();
    }
  }

  Future<void> _initWebView() async {
    try {
      final html = await rootBundle.loadString(BodyHeatmap3DWidget.assetPath);
      if (!mounted) return;

      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(AppColors.oledBackground)
        ..addJavaScriptChannel(
          'MuscleChannel',
          onMessageReceived: _handleJsMessage,
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (request) {
              // Strict offline sandbox — allow initial local HTML only.
              if (request.url.startsWith('about:') ||
                  request.url.startsWith('data:')) {
                return NavigationDecision.navigate;
              }
              return NavigationDecision.prevent;
            },
            onWebResourceError: (error) {
              if (error.isForMainFrame ?? false) {
                _triggerFallback();
              }
            },
          ),
        );

      _controller = controller;
      await controller.loadHtmlString(html);
      if (mounted) setState(() {});
    } catch (_) {
      _triggerFallback();
    }
  }

  void _handleJsMessage(JavaScriptMessage message) {
    if (!mounted) return;
    try {
      final decoded = jsonDecode(message.message);
      if (decoded is! Map<String, dynamic>) return;
      final type = decoded['type'] as String?;

      switch (type) {
        case 'ready':
          setState(() => _isSceneReady = true);
          _pushHeatmap();
          if (widget.cameraPreset != null) {
            _runJs(
              'window.setCameraPreset?.(${jsonEncode(widget.cameraPreset!.jsName)});',
            );
            widget.onCameraPresetHandled?.call();
          }
        case 'selectMuscle':
        case 'muscleSelected':
          final id = decoded['subMuscleId'] as String?;
          if (id != null && AnatomyIds.subMuscleToGroup.containsKey(id)) {
            widget.onSelectSubMuscle(id);
          }
        case 'clearSelection':
        case 'muscleCleared':
          widget.onSelectSubMuscle(null);
        case 'error':
          final msg = (decoded['message'] as String?) ?? '';
          if (msg.toLowerCase().contains('webgl')) {
            _triggerFallback();
          }
      }
    } catch (_) {
      // Ignore malformed bridge frames defensively.
    }
  }

  void _triggerFallback() {
    if (!mounted) return;
    setState(() {
      _didFail = true;
      _isSceneReady = false;
    });
    widget.onWebGlFallback?.call();
  }

  void _pushHeatmap() {
    if (!_isSceneReady || _controller == null) return;
    final musclesPayload = <String, Map<String, dynamic>>{};

    for (final id in AnatomyIds.allSubMuscles) {
      final stat = widget.subMuscleStats[id];
      final status = stat?.status ?? VolumeStatus.zero;
      final recovery = stat?.recoveryPercent ?? 100.0;
      final color = BodyMapColors.heatColorFor(
        stats: stat,
        mode: widget.displayMode,
      );
      musclesPayload[id] = {
        'status': status.name,
        'effectiveWeeklySets': stat?.effectiveWeeklySets ?? 0.0,
        'recoveryPercent': recovery,
        'sets': stat?.effectiveWeeklySets ?? 0.0,
        'value': widget.displayMode == HeatmapDisplayMode.recovery
            ? (recovery / 100.0).clamp(0.0, 1.0)
            : (stat?.normalizedVolume ?? 0.0),
        'color': BodyMapColors.colorToHex(color),
      };
    }

    final payload = {
      'mode': widget.displayMode.name,
      'highlightGaps': widget.highlightGaps,
      'selectedId': widget.selectedSubMuscleId,
      'physiquePreset': widget.physiquePreset.name,
      'isolatedGroupId': widget.isolatedGroupId,
      'showBlindSpotMarkers': widget.showBlindSpotMarkers,
      'muscles': musclesPayload,
    };

    final encoded = jsonEncode(jsonEncode(payload));
    _runJs('window.updateHeatmap?.($encoded);');
  }

  void _runJs(String script) {
    final controller = _controller;
    if (controller == null) return;
    controller.runJavaScript(script).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (_shouldUseFallback) {
      return BodyHeatmap2DWidget(
        subMuscleStats: widget.subMuscleStats,
        displayMode: widget.displayMode,
        selectedSubMuscleId: widget.selectedSubMuscleId,
        highlightGaps: widget.highlightGaps,
        physiquePreset: widget.physiquePreset,
        isolatedGroupId: widget.isolatedGroupId,
        showBlindSpotMarkers: widget.showBlindSpotMarkers,
        onSelectSubMuscle: widget.onSelectSubMuscle,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_controller != null)
          WebViewWidget(
            controller: _controller!,
            // Allow smooth 360° orbit dragging inside vertical scroll views.
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{
              Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
            },
          ),
        // Smooth reveal once Three.js signals ready
        IgnorePointer(
          ignoring: _isSceneReady,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            opacity: _isSceneReady ? 0.0 : 1.0,
            child: ColoredBox(
              color: AppColors.oledBackground,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.displayMode == HeatmapDisplayMode.recovery
                              ? AppColors.accentCyan
                              : AppColors.accentEmerald,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Loading 3D anatomy',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
