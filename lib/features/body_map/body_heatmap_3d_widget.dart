import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import 'body_heatmap_2d_widget.dart';
import 'body_map_colors.dart';

/// Camera preset angles supported by the native 3D anatomy viewer.
enum BodyCameraPreset {
  front('front', 'Front', 0.0, 0.06),
  back('back', 'Back', math.pi, 0.06),
  left('left', 'L', -math.pi / 2, 0.06),
  right('right', 'R', math.pi / 2, 0.06),
  reset('reset', 'Reset', 0.0, 0.06);

  const BodyCameraPreset(
    this.jsName,
    this.label,
    this.azimuth,
    this.pitch,
  );

  /// Stable identifier retained for compatibility with existing callers/state.
  final String jsName;
  final String label;

  /// Horizontal orbit angle in radians (`0` faces `+Z`, the model's front).
  final double azimuth;

  /// Vertical orbit pitch angle in radians.
  final double pitch;
}

/// Interactive native 3D sculpted anatomical heatmap rendered with Flutter GPU
/// (`flutter_scene`) using BodyParts3D-derived male & female GLB models.
///
/// Renders on demand (`SceneRenderMode.onDemand`) for zero idle GPU/battery
/// usage. Automatically falls back to [BodyHeatmap2DWidget] in widget tests,
/// unsupported runtimes, or if Flutter GPU / GLB initialization fails.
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
    this.allowOrbit = true,
    this.allowZoom = false,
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

  /// Enables touch drag orbiting around the humanoid.
  ///
  /// When `false`, drag gestures are NOT claimed so parent vertical scroll
  /// views scroll natively while single taps still raycast muscles.
  final bool allowOrbit;

  /// Enables two-finger pinch-to-zoom on the 3D camera.
  final bool allowZoom;

  static const String maleAssetPath = 'assets/body3d/human_male.glb';
  static const String femaleAssetPath = 'assets/body3d/human_female.glb';

  /// Default model path (male physique GLB).
  static const String assetPath = maleAssetPath;

  static String assetPathForPreset(PhysiquePreset preset) => switch (preset) {
        PhysiquePreset.male => maleAssetPath,
        PhysiquePreset.female => femaleAssetPath,
      };

  /// True when running under `flutter test`, where Flutter GPU is unavailable.
  static bool get isRunningInTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// True on platforms where the native 3D renderer is enabled (Android/iOS).
  static bool get isPlatform3DSupported {
    if (kIsWeb || isRunningInTest) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Retained alias for source compatibility with `BodyMapView`.
  static bool get isPlatformWebViewSupported => isPlatform3DSupported;

  @override
  State<BodyHeatmap3DWidget> createState() => _BodyHeatmap3DWidgetState();
}

class _BodyHeatmap3DWidgetState extends State<BodyHeatmap3DWidget>
    with SingleTickerProviderStateMixin {
  static const double _defaultDistance = 2.55;
  static const double _minDistance = 1.75;
  static const double _maxDistance = 3.85;
  static const double _defaultAzimuth = 0.0;
  static const double _defaultPitch = 0.06;
  static const double _minPitch = -0.45;
  static const double _maxPitch = 0.55;
  static const double _fovRadians = 40.0 * math.pi / 180.0;
  static const double _orbitSensitivity = 0.0085;
  static const double _tapSlopPx = 10.0;
  static const double _selectedEmissiveStrength = 0.35;

  static final vm.Vector3 _orbitTarget = vm.Vector3(0.0, 0.02, 0.0);

  static Future<void>? _staticResourcesFuture;

  final SceneViewController _sceneViewController = SceneViewController();
  late final AnimationController _presetController;

  Scene? _scene;
  Node? _modelRoot;
  final Map<String, List<PhysicallyBasedMaterial>> _muscleMaterials = {};
  final List<PhysicallyBasedMaterial> _baseMaterials = [];

  bool _isSceneReady = false;
  bool _didFail = false;
  bool _disposed = false;
  int _loadGeneration = 0;
  int _lastPresetVersion = 0;

  double _distance = _defaultDistance;
  double _azimuth = _defaultAzimuth;
  double _pitch = _defaultPitch;

  double _animStartDistance = _defaultDistance;
  double _animEndDistance = _defaultDistance;
  double _animStartAzimuth = _defaultAzimuth;
  double _animEndAzimuth = _defaultAzimuth;
  double _animStartPitch = _defaultPitch;
  double _animEndPitch = _defaultPitch;

  int? _activePointerId;
  int _activePointerCount = 0;
  bool _hadMultiTouch = false;
  double _pointerTravel = 0.0;
  Offset? _lastPointerPos;

  double _lastScale = 1.0;
  int _scalePointerCount = 0;

  Size _viewportSize = Size.zero;

  bool get _shouldUseFallback =>
      widget.useNative2DFallback ||
      _didFail ||
      !BodyHeatmap3DWidget.isPlatform3DSupported;

  @override
  void initState() {
    super.initState();
    _lastPresetVersion = widget.cameraPresetVersion;
    _presetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..addListener(_onPresetAnimationTick);

    if (!_shouldUseFallback) {
      if (widget.cameraPreset != null) {
        _azimuth = widget.cameraPreset!.azimuth;
        _pitch = widget.cameraPreset!.pitch;
      }
      _initScene();
    }
  }

  @override
  void didUpdateWidget(covariant BodyHeatmap3DWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.useNative2DFallback &&
        !widget.useNative2DFallback &&
        !_didFail &&
        _scene == null &&
        BodyHeatmap3DWidget.isPlatform3DSupported) {
      _initScene();
      return;
    }

    if (_shouldUseFallback || _scene == null) return;

    if (oldWidget.physiquePreset != widget.physiquePreset) {
      _loadModel(widget.physiquePreset);
    }

    final visualsChanged =
        oldWidget.subMuscleStats != widget.subMuscleStats ||
            oldWidget.displayMode != widget.displayMode ||
            oldWidget.selectedSubMuscleId != widget.selectedSubMuscleId ||
            oldWidget.isolatedGroupId != widget.isolatedGroupId;

    if (visualsChanged && _isSceneReady) {
      _applyHeatmapColors();
    }

    if (widget.cameraPreset != null &&
        widget.cameraPresetVersion != _lastPresetVersion) {
      _lastPresetVersion = widget.cameraPresetVersion;
      _animateToPreset(widget.cameraPreset!);
      widget.onCameraPresetHandled?.call();
    }
  }

  Future<void> _initScene() async {
    final generation = ++_loadGeneration;
    try {
      await (_staticResourcesFuture ??= Scene.initializeStaticResources());
      if (_disposed || !mounted || generation != _loadGeneration) return;

      final scene = _createStudioScene();
      _scene = scene;
      setState(() {});

      await _loadModel(widget.physiquePreset, generationOverride: generation);
    } catch (_) {
      _staticResourcesFuture = null;
      _triggerFallback();
    }
  }

  Scene _createStudioScene() {
    final scene = Scene();
    // Leave skybox null so the scene clears to transparent over our dark stage.
    scene.skybox = null;

    scene.environmentSettings = EnvironmentSettings(
      toneMapping: ToneMappingMode.pbrNeutral,
      exposure: 1.05,
      ambientOcclusionEnabled: true,
      ambientOcclusionIntensity: 0.75,
      ambientOcclusionHalfResolution: true,
    );

    // Key light: warm soft directional light from front-upper-right.
    final keyLight = DirectionalLight(
      direction: vm.Vector3(-0.38, -0.56, -0.73),
      intensity: 2.8,
    )..setColor(const Color(0xFFFFF8EE).toRgba());
    scene.directionalLight = keyLight;

    // Subtle cool rim light from behind-upper-left to separate silhouette.
    final rimLight = DirectionalLight(intensity: 1.15)
      ..setColor(const Color(0xFFCFE0FF).toRgba());
    final rimNode = Node(name: 'studio_rim_light')
      ..addComponent(
        DirectionalLightComponent.aimed(
          rimLight,
          vm.Vector3(0.45, -0.25, 0.85),
        ),
      );
    scene.add(rimNode);

    // Gentle cool fill light so shadow-side muscle contours stay legible.
    final fillLight = DirectionalLight(intensity: 0.65)
      ..setColor(const Color(0xFFDCE7F7).toRgba());
    final fillNode = Node(name: 'studio_fill_light')
      ..addComponent(
        DirectionalLightComponent.aimed(
          fillLight,
          vm.Vector3(0.65, 0.05, -0.75),
        ),
      );
    scene.add(fillNode);

    return scene;
  }

  Future<void> _loadModel(
    PhysiquePreset preset, {
    int? generationOverride,
  }) async {
    final scene = _scene;
    if (scene == null || _disposed) return;

    final generation = generationOverride ?? ++_loadGeneration;
    final assetPath = BodyHeatmap3DWidget.assetPathForPreset(preset);

    try {
      final newRoot = await Node.fromGlbAsset(assetPath);
      if (_disposed || !mounted || generation != _loadGeneration) return;

      final previousRoot = _modelRoot;
      if (previousRoot != null) {
        scene.remove(previousRoot);
      }

      _muscleMaterials.clear();
      _baseMaterials.clear();
      _collectMaterials(newRoot);

      _modelRoot = newRoot;
      scene.add(newRoot);

      _applyHeatmapColors();

      if (!_isSceneReady) {
        setState(() => _isSceneReady = true);
      }
      _sceneViewController.requestFrame(settleFrames: 2);

      if (widget.cameraPreset != null && generationOverride != null) {
        widget.onCameraPresetHandled?.call();
      }
    } catch (_) {
      if (_disposed || generation != _loadGeneration) return;
      _triggerFallback();
    }
  }

  void _collectMaterials(Node node, {String? inheritedMuscleId}) {
    final nodeName = node.name;
    final isSubMuscle = AnatomyIds.subMuscleToGroup.containsKey(nodeName);
    final isBaseAnatomy = nodeName == 'base_anatomy';
    final effectiveMuscleId = isSubMuscle ? nodeName : inheritedMuscleId;

    final mesh = node.mesh;
    if (mesh != null) {
      for (final primitive in mesh.primitives) {
        final material = primitive.material;
        if (material is! PhysicallyBasedMaterial) continue;

        if (isBaseAnatomy) {
          _baseMaterials.add(material);
        } else if (effectiveMuscleId != null) {
          (_muscleMaterials[effectiveMuscleId] ??= []).add(material);
        } else {
          _baseMaterials.add(material);
        }
      }
    }

    for (final child in node.children) {
      _collectMaterials(
        child,
        inheritedMuscleId: isBaseAnatomy ? null : effectiveMuscleId,
      );
    }
  }

  void _applyHeatmapColors() {
    if (_disposed || _scene == null) return;

    final baseRgba = BodyMapColors.baseAnatomyColor.toRgba();
    final blackRgba = Colors.black.toRgba();

    for (final material in _baseMaterials) {
      material
        ..setBaseColor(baseRgba)
        ..setEmissiveColor(blackRgba)
        ..emissiveStrength = 0.0
        ..roughnessFactor = 0.68
        ..metallicFactor = 0.04;
    }

    final isolatedGroup = widget.isolatedGroupId;
    final selectedId = widget.selectedSubMuscleId;

    for (final id in AnatomyIds.allSubMuscles) {
      final materials = _muscleMaterials[id];
      if (materials == null || materials.isEmpty) continue;

      final stat = widget.subMuscleStats[id];
      final parentGroup = AnatomyIds.subMuscleToGroup[id];
      final isDimmed = isolatedGroup != null && parentGroup != isolatedGroup;
      final isSelected = id == selectedId;

      final color = isDimmed
          ? BodyMapColors.dimmedColor
          : BodyMapColors.heatColorFor(
              stats: stat,
              mode: widget.displayMode,
            );
      final colorRgba = color.toRgba();

      for (final material in materials) {
        material
          ..setBaseColor(colorRgba)
          ..roughnessFactor = isSelected ? 0.48 : 0.58
          ..metallicFactor = 0.04;
        if (isSelected) {
          material
            ..setEmissiveColor(colorRgba)
            ..emissiveStrength = _selectedEmissiveStrength;
        } else {
          material
            ..setEmissiveColor(blackRgba)
            ..emissiveStrength = 0.0;
        }
      }
    }

    _sceneViewController.requestFrame(settleFrames: 2);
  }

  PerspectiveCamera _buildCamera() {
    final cosPitch = math.cos(_pitch);
    final position = vm.Vector3(
      _orbitTarget.x + _distance * math.sin(_azimuth) * cosPitch,
      _orbitTarget.y + _distance * math.sin(_pitch),
      _orbitTarget.z + _distance * math.cos(_azimuth) * cosPitch,
    );
    return PerspectiveCamera(
      fovRadiansY: _fovRadians,
      position: position,
      target: _orbitTarget.clone(),
      up: vm.Vector3(0.0, 1.0, 0.0),
      fovNear: 0.1,
      fovFar: 20.0,
    );
  }

  void _animateToPreset(BodyCameraPreset preset) {
    final targetAzimuth = preset.azimuth;
    final targetPitch = preset.pitch.clamp(_minPitch, _maxPitch);

    // Shortest angular path around the Y axis.
    final delta = math.atan2(
      math.sin(targetAzimuth - _azimuth),
      math.cos(targetAzimuth - _azimuth),
    );

    _animStartDistance = _distance;
    _animEndDistance =
        preset == BodyCameraPreset.reset ? _defaultDistance : _distance;
    _animStartAzimuth = _azimuth;
    _animEndAzimuth = _azimuth + delta;
    _animStartPitch = _pitch;
    _animEndPitch = targetPitch;

    _presetController.forward(from: 0.0);
  }

  void _onPresetAnimationTick() {
    if (_disposed) return;
    final t = Curves.easeOutCubic.transform(_presetController.value);
    _distance =
        _animStartDistance + (_animEndDistance - _animStartDistance) * t;
    _azimuth = _animStartAzimuth + (_animEndAzimuth - _animStartAzimuth) * t;
    _pitch = _animStartPitch + (_animEndPitch - _animStartPitch) * t;
    _sceneViewController.requestFrame();
  }

  void _handlePassivePointerDown(PointerDownEvent event) {
    _activePointerCount++;
    if (_activePointerCount > 1) {
      _hadMultiTouch = true;
      return;
    }
    _activePointerId = event.pointer;
    _lastPointerPos = event.localPosition;
    _pointerTravel = 0.0;
    _hadMultiTouch = false;
  }

  void _handlePassivePointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointerId || _lastPointerPos == null) return;
    final delta = event.localPosition - _lastPointerPos!;
    _lastPointerPos = event.localPosition;
    _pointerTravel += delta.distance;
  }

  void _handlePassivePointerUp(PointerUpEvent event) {
    _activePointerCount = math.max(0, _activePointerCount - 1);
    if (event.pointer == _activePointerId) {
      final wasTap = !_hadMultiTouch && _pointerTravel < _tapSlopPx;
      _activePointerId = null;
      _lastPointerPos = null;
      _pointerTravel = 0.0;
      if (wasTap) {
        _handleTapPick(event.localPosition);
      }
    }
    if (_activePointerCount == 0) {
      _hadMultiTouch = false;
    }
  }

  void _handlePassivePointerCancel(PointerCancelEvent event) {
    _activePointerCount = math.max(0, _activePointerCount - 1);
    if (event.pointer == _activePointerId) {
      _activePointerId = null;
      _lastPointerPos = null;
      _pointerTravel = 0.0;
    }
    if (_activePointerCount == 0) {
      _hadMultiTouch = false;
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    if (_presetController.isAnimating) {
      _presetController.stop();
    }
    _lastScale = 1.0;
    _scalePointerCount = details.pointerCount;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    var changed = false;

    if (details.pointerCount != _scalePointerCount) {
      _scalePointerCount = details.pointerCount;
      _lastScale = details.scale;
      return;
    }

    if (details.pointerCount == 1 && widget.allowOrbit) {
      final delta = details.focalPointDelta;
      if (delta != Offset.zero) {
        _azimuth -= delta.dx * _orbitSensitivity;
        _pitch = (_pitch + delta.dy * _orbitSensitivity).clamp(
          _minPitch,
          _maxPitch,
        );
        changed = true;
      }
    } else if (details.pointerCount >= 2) {
      if (widget.allowZoom && _lastScale > 0 && details.scale > 0) {
        final relativeScale = details.scale / _lastScale;
        _lastScale = details.scale;
        if (relativeScale.isFinite && (relativeScale - 1.0).abs() > 0.0005) {
          _distance = (_distance / relativeScale).clamp(
            _minDistance,
            _maxDistance,
          );
          changed = true;
        }
      }
      if (widget.allowOrbit && details.focalPointDelta != Offset.zero) {
        _azimuth -= details.focalPointDelta.dx * _orbitSensitivity * 0.6;
        _pitch = (_pitch + details.focalPointDelta.dy * _orbitSensitivity * 0.6)
            .clamp(_minPitch, _maxPitch);
        changed = true;
      }
    }

    if (changed) {
      _sceneViewController.requestFrame();
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _scalePointerCount = 0;
    _lastScale = 1.0;
  }

  void _handleTapUp(TapUpDetails details) {
    _handleTapPick(details.localPosition);
  }

  void _handleTapPick(Offset localPosition) {
    final scene = _scene;
    if (scene == null || !_isSceneReady) return;
    final size = _viewportSize;
    if (size.width <= 0 || size.height <= 0) return;

    final camera = _buildCamera();
    final ray = camera.screenPointToRay(
      localPosition.toVector2(),
      size.toSize2D(),
    );
    final hit = scene.raycast(ray);
    if (hit == null) {
      widget.onSelectSubMuscle(null);
      return;
    }

    String? matchedSubMuscleId;
    Node? cursor = hit.node;
    while (cursor != null) {
      if (cursor.name == 'base_anatomy') {
        matchedSubMuscleId = null;
        break;
      }
      if (AnatomyIds.subMuscleToGroup.containsKey(cursor.name)) {
        matchedSubMuscleId = cursor.name;
        break;
      }
      cursor = cursor.parent;
    }

    widget.onSelectSubMuscle(matchedSubMuscleId);
  }

  void _triggerFallback() {
    if (_disposed || !mounted || _didFail) return;
    setState(() {
      _didFail = true;
      _isSceneReady = false;
    });
    widget.onWebGlFallback?.call();
  }

  void _scheduleFallback() {
    if (_disposed || _didFail) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerFallback();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _loadGeneration++;
    _presetController.dispose();
    _muscleMaterials.clear();
    _baseMaterials.clear();
    final scene = _scene;
    _scene = null;
    _modelRoot = null;
    scene?.dispose();
    super.dispose();
  }

  Widget _buildFallback2D() {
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

  @override
  Widget build(BuildContext context) {
    if (_shouldUseFallback) {
      return _buildFallback2D();
    }

    final scene = _scene;

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          fit: StackFit.expand,
          children: [
            if (scene != null)
              if (widget.allowOrbit || widget.allowZoom)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: _handleTapUp,
                  onScaleStart: _handleScaleStart,
                  onScaleUpdate: _handleScaleUpdate,
                  onScaleEnd: _handleScaleEnd,
                  child: SceneView(
                    scene,
                    renderMode: SceneRenderMode.onDemand,
                    controller: _sceneViewController,
                    cameraBuilder: (_) => _buildCamera(),
                    errorBuilder: (context, error, retry) {
                      _scheduleFallback();
                      return _buildFallback2D();
                    },
                  ),
                )
              else
                // Listener never enters the gesture arena, so vertical scroll
                // views parented above this widget scroll natively.
                Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _handlePassivePointerDown,
                  onPointerMove: _handlePassivePointerMove,
                  onPointerUp: _handlePassivePointerUp,
                  onPointerCancel: _handlePassivePointerCancel,
                  child: SceneView(
                    scene,
                    renderMode: SceneRenderMode.onDemand,
                    controller: _sceneViewController,
                    cameraBuilder: (_) => _buildCamera(),
                    errorBuilder: (context, error, retry) {
                      _scheduleFallback();
                      return _buildFallback2D();
                    },
                  ),
                ),
            IgnorePointer(
              ignoring: _isSceneReady,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                opacity: _isSceneReady ? 0.0 : 1.0,
                child: ColoredBox(
                  color: AppColors.transparent,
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
                                  ? BodyMapColors.recoveryFreshColor
                                  : BodyMapColors.optimalColor,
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
      },
    );
  }
}
