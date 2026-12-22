import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../domain/entities/analytics_entities.dart';

/// Standard solid OLED obsidian card with a crisp 1px hairline border.
///
/// Use [useHeroGradient] sparingly—only for focal hero banners (e.g., Rank
/// summary or featured routine highlight).
class ObsidianCard extends StatelessWidget {
  const ObsidianCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 18,
    this.color = AppColors.surfaceBase,
    this.borderColor = AppColors.borderSubtle,
    this.onTap,
    this.useHeroGradient = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;
  final bool useHeroGradient;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: useHeroGradient ? null : color,
      gradient: useHeroGradient ? AppGradients.obsidianHero : null,
      borderRadius: radius,
      border: Border.all(color: borderColor, width: 1),
    );

    final content = Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: content);
    }

    return Material(
      color: AppColors.transparent,
      borderRadius: radius,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: radius,
          splashColor: AppColors.accentEmerald.withValues(alpha: 0.1),
          highlightColor: AppColors.surfaceHighest.withValues(alpha: 0.35),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}

/// Primary focal action button using a selective gradient.
///
/// Reserve for key conversion or active workout actions (e.g. "Start workout",
/// "Finish session"). For secondary actions prefer [OutlinedButton].
class GradientAccentButton extends StatelessWidget {
  const GradientAccentButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = AppGradients.kineticEmerald,
    this.foregroundColor = AppColors.textOnAccent,
    this.height = 50,
    this.borderRadius = 14,
    this.expanded = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient gradient;
  final Color foregroundColor;
  final double height;
  final double borderRadius;
  final bool expanded;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(borderRadius);

    final child = SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            gradient: enabled ? gradient : null,
            color: enabled ? null : AppColors.surfaceHighest,
            borderRadius: radius,
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.accentEmerald.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                widthFactor: expanded ? null : 1,
                child: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(foregroundColor),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            Icon(
                              icon,
                              size: 19,
                              color: enabled
                                  ? foregroundColor
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelLarge.copyWith(
                                color: enabled
                                    ? foregroundColor
                                    : AppColors.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );

    return child;
  }
}

/// Compact pill displaying a tabular numeric metric paired with a subtle label.
class MetricPill extends StatelessWidget {
  const MetricPill({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accentColor,
    this.backgroundColor = AppColors.surfaceElevated,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor ?? AppColors.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor != null
              ? accentColor!.withValues(alpha: 0.35)
              : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: effectiveAccent),
            const SizedBox(width: 5),
          ],
          Text(
            value,
            style: AppTypography.metricSmall(color: effectiveAccent),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent section header in sentence case with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTypography.bodySmall),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Compact RPE badge color-coded by proximity to failure.
class RpeBadge extends StatelessWidget {
  const RpeBadge({
    super.key,
    required this.rpe,
    this.compact = false,
  });

  final double rpe;
  final bool compact;

  Color get _color {
    if (rpe >= 9.5) return AppColors.accentCoral;
    if (rpe >= 8.0) return AppColors.accentAmber;
    return AppColors.accentCyan;
  }

  @override
  Widget build(BuildContext context) {
    final display = rpe % 1 == 0 ? rpe.toInt().toString() : rpe.toStringAsFixed(1);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Text(
        'RPE $display',
        style: AppTypography.metricSmall(color: _color).copyWith(
          fontSize: compact ? 10.5 : 11.5,
        ),
      ),
    );
  }
}

/// Semantic pill indicating a sub-muscle's weekly [VolumeStatus].
class HeatStatusPill extends StatelessWidget {
  const HeatStatusPill({
    super.key,
    required this.status,
    this.labelOverride,
  });

  final VolumeStatus status;
  final String? labelOverride;

  Color get _color => switch (status) {
        VolumeStatus.zero => AppColors.textMuted,
        VolumeStatus.low => AppColors.lowAmber,
        VolumeStatus.optimal => AppColors.optimalEmerald,
        VolumeStatus.high => AppColors.highCoral,
      };

  Color get _bgColor => switch (status) {
        VolumeStatus.zero => AppColors.zeroSets.withValues(alpha: 0.65),
        VolumeStatus.low => AppColors.lowAmber.withValues(alpha: 0.14),
        VolumeStatus.optimal =>
          AppColors.optimalEmerald.withValues(alpha: 0.14),
        VolumeStatus.high => AppColors.highCoral.withValues(alpha: 0.14),
      };

  String get _defaultLabel => switch (status) {
        VolumeStatus.zero => '0 sets',
        VolumeStatus.low => 'Low',
        VolumeStatus.optimal => 'Optimal',
        VolumeStatus.high => 'High',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            labelOverride ?? _defaultLabel,
            style: AppTypography.labelSmall.copyWith(
              color: status == VolumeStatus.zero
                  ? AppColors.textSecondary
                  : _color,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
