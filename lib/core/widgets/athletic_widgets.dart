import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../domain/entities/analytics_entities.dart';

/// Calm matte graphite container with a whisper-subtle 1px hairline border.
///
/// Use [useHeroGradient] sparingly—only for focal hero surfaces such as a rank
/// summary or featured routine highlight.
class ObsidianCard extends StatelessWidget {
  const ObsidianCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.color = AppColors.surface,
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
          splashColor: AppColors.ink.withValues(alpha: 0.06),
          highlightColor: AppColors.surfaceControl.withValues(alpha: 0.35),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}

/// Primary focal action button.
///
/// Defaults to a crisp, flat chalk-white ([AppColors.primaryCta]) surface with
/// dark matte ink ([AppColors.textOnAccent]) and zero drop-shadow glow. Pass
/// an explicit [gradient] only when a screen intentionally needs a custom fill.
class GradientAccentButton extends StatelessWidget {
  const GradientAccentButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient,
    this.foregroundColor = AppColors.textOnAccent,
    this.height = 52,
    this.borderRadius = 14,
    this.expanded = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient? gradient;
  final Color foregroundColor;
  final double height;
  final double borderRadius;
  final bool expanded;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(borderRadius);
    final useCustomGradient = enabled && gradient != null;

    return SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            gradient: useCustomGradient ? gradient : null,
            color: useCustomGradient
                ? null
                : (enabled ? AppColors.primaryCta : AppColors.surfaceControl),
            borderRadius: radius,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            splashColor: foregroundColor.withValues(alpha: 0.1),
            highlightColor: foregroundColor.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                widthFactor: expanded ? null : 1,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.ink,
                          ),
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
                                  : AppColors.inkMuted,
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
                                    : AppColors.inkMuted,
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
    this.backgroundColor = AppColors.surfaceRaised,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor ?? AppColors.ink;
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
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metricSmall(color: effectiveAccent),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.inkSecondary,
                letterSpacing: 0.0,
              ),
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
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.padded,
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
    if (rpe >= 9.5) return AppColors.mutedCoral;
    if (rpe >= 8.0) return AppColors.ochre;
    return AppColors.focusBlue;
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
        border: Border.all(color: _color.withValues(alpha: 0.36)),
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
        VolumeStatus.zero => AppColors.inkMuted,
        VolumeStatus.low => AppColors.lowAmber,
        VolumeStatus.optimal => AppColors.optimalEmerald,
        VolumeStatus.high => AppColors.highCoral,
      };

  Color get _bgColor => switch (status) {
        VolumeStatus.zero => AppColors.zeroSets.withValues(alpha: 0.45),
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
        border: Border.all(color: _color.withValues(alpha: 0.38)),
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
                  ? AppColors.inkSecondary
                  : _color,
              letterSpacing: 0.0,
            ),
          ),
        ],
      ),
    );
  }
}

/// Data model for a single column inside [StatStrip].
class StatStripItem {
  const StatStripItem({
    required this.value,
    required this.label,
    this.valueColor,
  });

  final String value;
  final String label;
  final Color? valueColor;
}

/// Borderless horizontal row of 2–4 metrics separated by crisp 1px vertical
/// hairline dividers. Keeps summary screens calm without boxing every KPI.
class StatStrip extends StatelessWidget {
  const StatStrip({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
    this.dividerHeight = 28,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final List<StatStripItem> items;
  final EdgeInsetsGeometry padding;
  final double dividerHeight;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      children.add(
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: crossAxisAlignment,
              children: [
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metricMedium(
                    color: item.valueColor ?? AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (i < items.length - 1) {
        children.add(
          Container(
            width: 1,
            height: dividerHeight,
            color: AppColors.borderSubtle,
          ),
        );
      }
    }

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

/// Clean, spacious tappable row designed for lists and settings without
/// wrapping every item in a separate card box.
class FlatActionRow extends StatelessWidget {
  const FlatActionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leadingColor,
    this.trailingText,
    this.trailing,
    this.showChevron = true,
    this.showDivider = false,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Color? leadingColor;
  final String? trailingText;
  final Widget? trailing;
  final bool showChevron;
  final bool showDivider;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rowContent = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 20,
                color: leadingColor ?? AppColors.inkSecondary,
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ] else if (trailingText != null) ...[
              const SizedBox(width: 12),
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    trailingText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.tabular(
                      AppTypography.bodyMedium.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (showChevron) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.inkMuted,
              ),
            ],
          ],
        ),
      ),
    );

    final wrapped = showDivider
        ? DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
              ),
            ),
            child: rowContent,
          )
        : rowContent;

    if (onTap == null) {
      return wrapped;
    }

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.ink.withValues(alpha: 0.06),
        highlightColor: AppColors.surfaceControl.withValues(alpha: 0.25),
        child: wrapped,
      ),
    );
  }
}

/// Option descriptor for [SegmentPillBar].
class SegmentPillItem<T> {
  const SegmentPillItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Crisp, full-width matte segmented pill control with smooth animated selection.
class SegmentPillBar<T> extends StatelessWidget {
  const SegmentPillBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.height = 48,
  });

  final List<SegmentPillItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final innerMinHeight = (height - 8).clamp(36.0, double.infinity);

    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentPillButton<T>(
                item: item,
                isSelected: item.value == selected,
                minHeight: innerMinHeight,
                onTap: () {
                  if (item.value != selected) {
                    onChanged(item.value);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentPillButton<T> extends StatelessWidget {
  const _SegmentPillButton({
    required this.item,
    required this.isSelected,
    required this.minHeight,
    required this.onTap,
  });

  final SegmentPillItem<T> item;
  final bool isSelected;
  final double minHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(9);
    return Semantics(
      selected: isSelected,
      button: true,
      label: item.label,
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          splashColor: AppColors.ink.withValues(alpha: 0.08),
          highlightColor: AppColors.surfaceControl.withValues(alpha: 0.3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(minHeight: minHeight),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.surfaceControl
                  : AppColors.transparent,
              borderRadius: radius,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.icon != null) ...[
                  Icon(
                    item.icon,
                    size: 14,
                    color: isSelected ? AppColors.ink : AppColors.inkSecondary,
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: isSelected ? AppColors.ink : AppColors.inkSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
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

/// Clean sentence-case section heading with zero eyebrow or middot clutter.
class PlainSectionHeader extends StatelessWidget {
  const PlainSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.ink,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.inkSecondary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: Text(
                actionLabel!,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
