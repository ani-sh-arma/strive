import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import 'body_map_colors.dart';

enum _BodySideView { front, back }

/// Defines a single symmetrical anatomical muscle polygon in normalized
/// figure coordinates: `x ∈ [0, 1]` (left/viewer's right side only, mirrored
/// automatically around `x = 0.5`), `y ∈ [0, 1]` (head=0, feet=1).
class _MuscleRegionSpec {
  const _MuscleRegionSpec({
    required this.subMuscleId,
    required this.view,
    required this.points,
  });

  final String subMuscleId;
  final _BodySideView view;
  final List<Offset> points;
}

/// Crisp custom-painted Front + Back athletic anatomical silhouette displaying
/// all 28 canonical sub-muscle regions with full tap hit-testing and matching
/// OLED obsidian + emerald/amber/coral/cyan heatmap palette.
class BodyHeatmap2DWidget extends StatelessWidget {
  const BodyHeatmap2DWidget({
    super.key,
    required this.subMuscleStats,
    required this.displayMode,
    required this.selectedSubMuscleId,
    required this.highlightGaps,
    required this.onSelectSubMuscle,
    this.physiquePreset = PhysiquePreset.male,
    this.isolatedGroupId,
    this.showBlindSpotMarkers = true,
  });

  final Map<String, SubMuscleStats> subMuscleStats;
  final HeatmapDisplayMode displayMode;
  final String? selectedSubMuscleId;
  final bool highlightGaps;
  final ValueChanged<String?> onSelectSubMuscle;
  final PhysiquePreset physiquePreset;
  final String? isolatedGroupId;
  final bool showBlindSpotMarkers;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => _handleTap(details.localPosition, constraints.biggest),
          child: CustomPaint(
            size: constraints.biggest,
            painter: _AnatomicalBody2DPainter(
              subMuscleStats: subMuscleStats,
              displayMode: displayMode,
              selectedSubMuscleId: selectedSubMuscleId,
              highlightGaps: highlightGaps,
              physiquePreset: physiquePreset,
              isolatedGroupId: isolatedGroupId,
              showBlindSpotMarkers: showBlindSpotMarkers,
            ),
          ),
        );
      },
    );
  }

  void _handleTap(Offset position, Size size) {
    final layout = _TwoBodyLayout.compute(size);
    final frontHit = _hitTestFigure(_BodySideView.front, position, layout.frontRect);
    if (frontHit != null) {
      onSelectSubMuscle(frontHit);
      return;
    }
    final backHit = _hitTestFigure(_BodySideView.back, position, layout.backRect);
    onSelectSubMuscle(backHit);
  }

  String? _hitTestFigure(_BodySideView view, Offset position, Rect rect) {
    if (!rect.contains(position)) return null;
    // Reverse order so smaller foreground detail muscles win overlaps.
    for (final spec in _kMuscleRegions.reversed) {
      if (spec.view != view) continue;
      final rightPath = _buildPath(
        spec.points,
        rect,
        mirror: false,
        physiquePreset: physiquePreset,
      );
      if (rightPath.contains(position)) return spec.subMuscleId;
      final leftPath = _buildPath(
        spec.points,
        rect,
        mirror: true,
        physiquePreset: physiquePreset,
      );
      if (leftPath.contains(position)) return spec.subMuscleId;
    }
    return null;
  }
}

class _TwoBodyLayout {
  const _TwoBodyLayout({
    required this.frontRect,
    required this.backRect,
  });

  final Rect frontRect;
  final Rect backRect;

  static _TwoBodyLayout compute(Size size) {
    const aspect = 0.44; // width / height per athletic silhouette
    final availH = (size.height - 34).clamp(120.0, double.infinity);
    final availW = (size.width - 24).clamp(120.0, double.infinity);
    const gap = 16.0;

    final maxFigW = (availW - gap) / 2;
    double figH = availH;
    double figW = figH * aspect;
    if (figW > maxFigW) {
      figW = maxFigW;
      figH = figW / aspect;
    }

    final totalW = figW * 2 + gap;
    final leftX = (size.width - totalW) / 2;
    final topY = (size.height - figH - 22) / 2;

    return _TwoBodyLayout(
      frontRect: Rect.fromLTWH(leftX, topY, figW, figH),
      backRect: Rect.fromLTWH(leftX + figW + gap, topY, figW, figH),
    );
  }
}

double _gauss(double x, double center, double width) {
  final d = (x - center) / width;
  return math.exp(-(d * d));
}

/// Applies smooth athletic silhouette proportion warps so `female` displays
/// narrower shoulders, a cinched waist, and wider hips/glutes while keeping
/// all 28 canonical muscle regions tightly aligned with hit-testing.
Offset _warpNormalizedPoint(Offset p, PhysiquePreset preset) {
  if (preset == PhysiquePreset.male) return p;
  final y = p.dy;
  final dx = p.dx - 0.5;

  final shoulderEnv = _gauss(y, 0.22, 0.085);
  final waistEnv = _gauss(y, 0.43, 0.075);
  final hipEnv = _gauss(y, 0.53, 0.075);
  final thighEnv = _gauss(y, 0.62, 0.085);

  // Arms sit far outside torso (dx > 0.26); keep gentle clearance past hips.
  final isOuterLimb = (dx.abs() - 0.23).clamp(0.0, 0.14) / 0.14;
  var scaleX = 1.0 -
      shoulderEnv * (0.11 - isOuterLimb * 0.03) -
      waistEnv * (0.14 - isOuterLimb * 0.10) +
      hipEnv * (0.13 - isOuterLimb * 0.08) +
      thighEnv * 0.06;
  scaleX = scaleX.clamp(0.80, 1.22);

  return Offset(0.5 + dx * scaleX, y);
}

Path _buildPath(
  List<Offset> normalized,
  Rect rect, {
  required bool mirror,
  PhysiquePreset physiquePreset = PhysiquePreset.male,
}) {
  final path = Path();
  if (normalized.isEmpty) return path;
  Offset mapPoint(Offset raw) {
    final p = _warpNormalizedPoint(raw, physiquePreset);
    final nx = mirror ? (1.0 - p.dx) : p.dx;
    return Offset(rect.left + nx * rect.width, rect.top + p.dy * rect.height);
  }

  final first = mapPoint(normalized.first);
  path.moveTo(first.dx, first.dy);
  for (int i = 1; i < normalized.length; i++) {
    final p = mapPoint(normalized[i]);
    path.lineTo(p.dx, p.dy);
  }
  path.close();
  return path;
}

class _AnatomicalBody2DPainter extends CustomPainter {
  _AnatomicalBody2DPainter({
    required this.subMuscleStats,
    required this.displayMode,
    required this.selectedSubMuscleId,
    required this.highlightGaps,
    required this.physiquePreset,
    required this.isolatedGroupId,
    required this.showBlindSpotMarkers,
  });

  final Map<String, SubMuscleStats> subMuscleStats;
  final HeatmapDisplayMode displayMode;
  final String? selectedSubMuscleId;
  final bool highlightGaps;
  final PhysiquePreset physiquePreset;
  final String? isolatedGroupId;
  final bool showBlindSpotMarkers;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _TwoBodyLayout.compute(size);

    // Subtle radial spotlight backdrop behind each figure
    for (final rect in [layout.frontRect, layout.backRect]) {
      final spotlight = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.surfaceHighest.withValues(alpha: 0.42),
            AppColors.oledBackground.withValues(alpha: 0.0),
          ],
        ).createShader(rect.inflate(rect.width * 0.28));
      canvas.drawOval(rect.inflate(rect.width * 0.24), spotlight);

      // Faint pedestal ellipse underneath feet
      final base = Rect.fromCenter(
        center: Offset(rect.center.dx, rect.bottom - 3),
        width: rect.width * 0.72,
        height: 11,
      );
      canvas.drawOval(
        base,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = (displayMode == HeatmapDisplayMode.recovery
                  ? AppColors.accentCyan
                  : AppColors.accentEmerald)
              .withValues(alpha: 0.25),
      );
    }

    _drawFigure(canvas, layout.frontRect, _BodySideView.front);
    _drawFigure(canvas, layout.backRect, _BodySideView.back);

    _drawLabel(canvas, 'Front', Offset(layout.frontRect.center.dx, layout.frontRect.bottom + 8));
    _drawLabel(canvas, 'Back', Offset(layout.backRect.center.dx, layout.backRect.bottom + 8));
  }

  void _drawFigure(Canvas canvas, Rect rect, _BodySideView view) {
    final chassisFill = Paint()
      ..color = const Color(0xFF131924)
      ..style = PaintingStyle.fill;
    final chassisStroke = Paint()
      ..color = AppColors.borderStrong.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round;

    // Head + jaw silhouette
    final headScaleW = physiquePreset == PhysiquePreset.female ? 0.92 : 1.0;
    final headRect = Rect.fromCenter(
      center: Offset(rect.left + rect.width * 0.5, rect.top + rect.height * 0.072),
      width: rect.width * 0.25 * headScaleW,
      height: rect.height * 0.115,
    );
    canvas.drawOval(headRect, chassisFill);
    canvas.drawOval(headRect, chassisStroke);

    // Base athletic torso + limbs chassis
    final silhouette = _buildBodyChassisPath(rect);
    canvas.drawPath(silhouette, chassisFill);
    canvas.drawPath(silhouette, chassisStroke);

    final hasIsolation = isolatedGroupId != null && isolatedGroupId!.isNotEmpty;

    // Sculpted sub-muscle regions
    for (final spec in _kMuscleRegions) {
      if (spec.view != view) continue;
      final stats = subMuscleStats[spec.subMuscleId];
      final isSelected = spec.subMuscleId == selectedSubMuscleId;
      final isZero = (stats?.status ?? VolumeStatus.zero) == VolumeStatus.zero;
      final groupId = AnatomyIds.subMuscleToGroup[spec.subMuscleId];
      final isDimmedByIsolation = hasIsolation && groupId != isolatedGroupId;

      final baseColor = isDimmedByIsolation
          ? const Color(0xFF151B27)
          : BodyMapColors.heatColorFor(
              stats: stats,
              mode: displayMode,
            );

      final fillAlpha = isDimmedByIsolation
          ? 0.24
          : isSelected
              ? 0.96
              : isZero && displayMode == HeatmapDisplayMode.volume
                  ? (highlightGaps ? 0.58 : 0.72)
                  : 0.86;

      final fillPaint = Paint()
        ..color = baseColor.withValues(alpha: fillAlpha)
        ..style = PaintingStyle.fill;

      final strokeColor = isDimmedByIsolation
          ? AppColors.borderSubtle.withValues(alpha: 0.22)
          : isSelected
              ? AppColors.textPrimary
              : (highlightGaps && isZero && displayMode == HeatmapDisplayMode.volume)
                  ? AppColors.accentAmber.withValues(alpha: 0.85)
                  : AppColors.oledBackground.withValues(alpha: 0.85);

      final strokePaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isDimmedByIsolation
            ? 0.7
            : (isSelected ? 1.85 : (highlightGaps && isZero ? 1.25 : 0.95))
        ..strokeJoin = StrokeJoin.round;

      for (final mirror in const [false, true]) {
        final path = _buildPath(
          spec.points,
          rect,
          mirror: mirror,
          physiquePreset: physiquePreset,
        );
        if (isSelected && !isDimmedByIsolation) {
          canvas.drawPath(
            path,
            Paint()
              ..color = baseColor.withValues(alpha: 0.48)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4.2
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          );
        } else if (hasIsolation && !isDimmedByIsolation) {
          canvas.drawPath(
            path,
            Paint()
              ..color = baseColor.withValues(alpha: 0.28)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
          );
        }
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);

        // Optional blind-spot marker beacon over zero-set muscles
        if (showBlindSpotMarkers &&
            !isDimmedByIsolation &&
            isZero &&
            displayMode == HeatmapDisplayMode.volume) {
          final bounds = path.getBounds();
          final center = bounds.center;
          canvas.drawCircle(
            center,
            5.2,
            Paint()
              ..color = AppColors.accentAmber.withValues(alpha: 0.28)
              ..style = PaintingStyle.fill,
          );
          canvas.drawCircle(
            center,
            4.8,
            Paint()
              ..color = AppColors.accentAmber.withValues(alpha: 0.72)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
          canvas.drawCircle(
            center,
            2.1,
            Paint()
              ..color = AppColors.accentAmber
              ..style = PaintingStyle.fill,
          );
        }
      }
    }
  }

  Path _buildBodyChassisPath(Rect r) {
    Offset pt(double x, double y) {
      final warped = _warpNormalizedPoint(Offset(x, y), physiquePreset);
      return Offset(r.left + warped.dx * r.width, r.top + warped.dy * r.height);
    }

    final rightHalf = <Offset>[
      pt(0.50, 0.125),
      pt(0.57, 0.125),
      pt(0.60, 0.165),
      pt(0.75, 0.195), // acromion
      pt(0.84, 0.235), // delt outer
      pt(0.88, 0.345), // upper arm outer
      pt(0.92, 0.445), // forearm outer
      pt(0.96, 0.545), // wrist outer
      pt(0.985, 0.595), // hand outer
      pt(0.935, 0.618), // fingers tip
      pt(0.895, 0.565), // hand inner
      pt(0.875, 0.515), // wrist inner
      pt(0.82, 0.405), // elbow inner
      pt(0.76, 0.305), // armpit
      pt(0.73, 0.385), // ribcage
      pt(0.69, 0.458), // waist taper
      pt(0.725, 0.535), // hip
      pt(0.73, 0.645), // outer thigh
      pt(0.69, 0.742), // knee outer
      pt(0.70, 0.845), // calf outer
      pt(0.665, 0.945), // ankle outer
      pt(0.705, 0.985), // foot outer
      pt(0.615, 0.992), // foot inner
      pt(0.595, 0.945), // ankle inner
      pt(0.57, 0.845), // calf inner
      pt(0.56, 0.742), // knee inner
      pt(0.528, 0.605), // inner thigh
      pt(0.50, 0.565), // crotch
    ];

    final path = Path()..moveTo(rightHalf.first.dx, rightHalf.first.dy);
    for (int i = 1; i < rightHalf.length; i++) {
      path.lineTo(rightHalf[i].dx, rightHalf[i].dy);
    }
    // Mirror left half back up to center neck
    for (int i = rightHalf.length - 2; i >= 0; i--) {
      final mirroredX = r.left + r.right - rightHalf[i].dx;
      path.lineTo(mirroredX, rightHalf[i].dy);
    }
    path.close();
    return path;
  }

  void _drawLabel(Canvas canvas, String text, Offset centerTop) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 0.45,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(centerTop.dx - painter.width / 2, centerTop.dy),
    );
  }

  @override
  bool shouldRepaint(covariant _AnatomicalBody2DPainter oldDelegate) {
    return oldDelegate.subMuscleStats != subMuscleStats ||
        oldDelegate.displayMode != displayMode ||
        oldDelegate.selectedSubMuscleId != selectedSubMuscleId ||
        oldDelegate.highlightGaps != highlightGaps ||
        oldDelegate.physiquePreset != physiquePreset ||
        oldDelegate.isolatedGroupId != isolatedGroupId ||
        oldDelegate.showBlindSpotMarkers != showBlindSpotMarkers;
  }
}

/// Complete map of all 28 canonical sub-muscles placed accurately across the
/// Front and Back athletic silhouettes (right half coordinates; mirrored L/R).
const List<_MuscleRegionSpec> _kMuscleRegions = [
  // ======================= FRONT VIEW =======================
  // Upper Traps (subtle collar peak visible from front)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.upperTraps,
    view: _BodySideView.front,
    points: [
      Offset(0.585, 0.145),
      Offset(0.715, 0.186),
      Offset(0.680, 0.198),
      Offset(0.580, 0.175),
    ],
  ),

  // Upper, Mid, Lower Chest
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.upperChest,
    view: _BodySideView.front,
    points: [
      Offset(0.515, 0.192),
      Offset(0.695, 0.200),
      Offset(0.720, 0.236),
      Offset(0.512, 0.234),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.midChest,
    view: _BodySideView.front,
    points: [
      Offset(0.512, 0.238),
      Offset(0.725, 0.240),
      Offset(0.730, 0.278),
      Offset(0.512, 0.278),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.lowerChest,
    view: _BodySideView.front,
    points: [
      Offset(0.515, 0.282),
      Offset(0.722, 0.282),
      Offset(0.682, 0.312),
      Offset(0.525, 0.306),
    ],
  ),

  // Front & Side Delt
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.frontDelt,
    view: _BodySideView.front,
    points: [
      Offset(0.715, 0.196),
      Offset(0.785, 0.204),
      Offset(0.790, 0.274),
      Offset(0.732, 0.268),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.sideDelt,
    view: _BodySideView.front,
    points: [
      Offset(0.788, 0.206),
      Offset(0.842, 0.236),
      Offset(0.846, 0.292),
      Offset(0.794, 0.278),
    ],
  ),

  // Biceps (Short, Long, Brachialis)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.bicepsShort,
    view: _BodySideView.front,
    points: [
      Offset(0.768, 0.294),
      Offset(0.810, 0.292),
      Offset(0.822, 0.382),
      Offset(0.786, 0.380),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.bicepsLong,
    view: _BodySideView.front,
    points: [
      Offset(0.812, 0.294),
      Offset(0.854, 0.300),
      Offset(0.858, 0.378),
      Offset(0.824, 0.382),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.brachialis,
    view: _BodySideView.front,
    points: [
      Offset(0.842, 0.362),
      Offset(0.878, 0.362),
      Offset(0.888, 0.418),
      Offset(0.846, 0.416),
    ],
  ),

  // Forearm Flexors (front)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.forearmFlexors,
    view: _BodySideView.front,
    points: [
      Offset(0.836, 0.422),
      Offset(0.902, 0.424),
      Offset(0.938, 0.532),
      Offset(0.888, 0.526),
    ],
  ),

  // Rectus Abdominis & Obliques
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.rectusAbdominis,
    view: _BodySideView.front,
    points: [
      Offset(0.512, 0.314),
      Offset(0.608, 0.316),
      Offset(0.600, 0.494),
      Offset(0.514, 0.506),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.obliques,
    view: _BodySideView.front,
    points: [
      Offset(0.616, 0.318),
      Offset(0.716, 0.332),
      Offset(0.692, 0.478),
      Offset(0.608, 0.492),
    ],
  ),

  // Glute Medius (outer hip peek on front view)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.gluteMed,
    view: _BodySideView.front,
    points: [
      Offset(0.688, 0.486),
      Offset(0.725, 0.525),
      Offset(0.722, 0.568),
      Offset(0.678, 0.542),
    ],
  ),

  // Quads (Vastus Lateralis, Rectus Femoris, Vastus Medialis/VMO)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.vastusLateralis,
    view: _BodySideView.front,
    points: [
      Offset(0.645, 0.544),
      Offset(0.726, 0.562),
      Offset(0.722, 0.676),
      Offset(0.672, 0.726),
      Offset(0.640, 0.706),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.rectusFemoris,
    view: _BodySideView.front,
    points: [
      Offset(0.585, 0.528),
      Offset(0.646, 0.546),
      Offset(0.638, 0.710),
      Offset(0.592, 0.714),
      Offset(0.576, 0.620),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.vastusMedialis,
    view: _BodySideView.front,
    points: [
      Offset(0.556, 0.606),
      Offset(0.590, 0.618),
      Offset(0.592, 0.722),
      Offset(0.552, 0.714),
    ],
  ),

  // ======================= BACK VIEW =======================
  // Upper Traps
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.upperTraps,
    view: _BodySideView.back,
    points: [
      Offset(0.506, 0.132),
      Offset(0.578, 0.138),
      Offset(0.716, 0.194),
      Offset(0.612, 0.236),
      Offset(0.508, 0.238),
    ],
  ),

  // Rear Delt & Side Delt
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.rearDelt,
    view: _BodySideView.back,
    points: [
      Offset(0.702, 0.200),
      Offset(0.790, 0.206),
      Offset(0.794, 0.278),
      Offset(0.724, 0.268),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.sideDelt,
    view: _BodySideView.back,
    points: [
      Offset(0.792, 0.206),
      Offset(0.844, 0.236),
      Offset(0.848, 0.292),
      Offset(0.796, 0.278),
    ],
  ),

  // Mid Back (Rhomboids / Mid-Low Traps)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.midBack,
    view: _BodySideView.back,
    points: [
      Offset(0.508, 0.242),
      Offset(0.625, 0.236),
      Offset(0.658, 0.298),
      Offset(0.592, 0.352),
      Offset(0.508, 0.356),
    ],
  ),

  // Lats
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.lats,
    view: _BodySideView.back,
    points: [
      Offset(0.630, 0.244),
      Offset(0.748, 0.292),
      Offset(0.722, 0.388),
      Offset(0.668, 0.432),
      Offset(0.594, 0.356),
    ],
  ),

  // Lower Back (Erectors)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.lowerBack,
    view: _BodySideView.back,
    points: [
      Offset(0.508, 0.360),
      Offset(0.592, 0.358),
      Offset(0.616, 0.456),
      Offset(0.508, 0.464),
    ],
  ),

  // Triceps (Long Head & Lateral/Medial)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.tricepsLong,
    view: _BodySideView.back,
    points: [
      Offset(0.766, 0.292),
      Offset(0.812, 0.294),
      Offset(0.828, 0.392),
      Offset(0.790, 0.394),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.tricepsLatMed,
    view: _BodySideView.back,
    points: [
      Offset(0.814, 0.294),
      Offset(0.862, 0.300),
      Offset(0.870, 0.388),
      Offset(0.830, 0.394),
    ],
  ),

  // Forearm Extensors (back)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.forearmExtensors,
    view: _BodySideView.back,
    points: [
      Offset(0.840, 0.416),
      Offset(0.908, 0.422),
      Offset(0.946, 0.532),
      Offset(0.892, 0.526),
    ],
  ),

  // Glute Medius & Glute Max
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.gluteMed,
    view: _BodySideView.back,
    points: [
      Offset(0.606, 0.452),
      Offset(0.706, 0.462),
      Offset(0.722, 0.514),
      Offset(0.620, 0.492),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.gluteMax,
    view: _BodySideView.back,
    points: [
      Offset(0.508, 0.468),
      Offset(0.626, 0.474),
      Offset(0.718, 0.518),
      Offset(0.706, 0.578),
      Offset(0.528, 0.568),
    ],
  ),

  // Hamstrings (Inner & Outer)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.hamstringsInner,
    view: _BodySideView.back,
    points: [
      Offset(0.536, 0.574),
      Offset(0.618, 0.578),
      Offset(0.616, 0.728),
      Offset(0.556, 0.726),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.hamstringsOuter,
    view: _BodySideView.back,
    points: [
      Offset(0.622, 0.578),
      Offset(0.714, 0.576),
      Offset(0.696, 0.726),
      Offset(0.620, 0.728),
    ],
  ),

  // Calves (Gastrocnemius & Soleus)
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.gastrocnemius,
    view: _BodySideView.back,
    points: [
      Offset(0.574, 0.758),
      Offset(0.688, 0.758),
      Offset(0.698, 0.848),
      Offset(0.628, 0.868),
      Offset(0.572, 0.844),
    ],
  ),
  _MuscleRegionSpec(
    subMuscleId: AnatomyIds.soleus,
    view: _BodySideView.back,
    points: [
      Offset(0.586, 0.858),
      Offset(0.680, 0.858),
      Offset(0.662, 0.938),
      Offset(0.598, 0.938),
    ],
  ),
];
