import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';

/// Raised-style surface behind skeleton content. Does **not** apply shimmer;
/// wrap children with [ShimmerWrapper] for animation.
///
/// Default: theme [ColorScheme.surface] in light mode, subtle fill in dark;
/// **shadow on** ([showShadow]: `true`). Optional [border] and custom [boxShadow].
class ShimmerBg extends StatelessWidget {
  const ShimmerBg({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.showShadow = true,
    this.shadowColor,
    this.boxShadow,
    this.border,
    this.padding,
    this.margin,
  }) : shape = .rectangle,
       diameter = null;

  /// Circular plate (avatar / icon shell). No shimmer on this widget.
  const ShimmerBg.circle({
    super.key,
    required this.child,
    required this.diameter,
    this.backgroundColor,
    this.showShadow = true,
    this.shadowColor,
    this.boxShadow,
    this.border,
    this.padding,
    this.margin,
  }) : width = diameter,
       height = diameter,
       borderRadius = null,
       shape = .circle;

  final Widget child;

  final double? width;
  final double? height;

  final double? borderRadius;

  /// If null, [Theme] defaults ([ColorScheme.surface] in light mode).
  final Color? backgroundColor;

  /// When `false`, no [BoxDecoration.boxShadow] (unless you only use [border]).
  final bool showShadow;

  /// Used for the default single shadow when [boxShadow] is null and [showShadow] is true.
  final Color? shadowColor;

  /// Custom shadows; if non-null and [showShadow] is true, replaces the default shadow.
  final List<BoxShadow>? boxShadow;

  /// Optional outline (e.g. [Border.all]).
  final BoxBorder? border;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  final BoxShape shape;

  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = context.theme.brightness;
    final bg = backgroundColor ?? _defaultBackground(context);

    List<BoxShadow>? shadows;
    if (showShadow) {
      shadows =
          boxShadow ??
          <BoxShadow>[
            BoxShadow(
              color:
                  shadowColor ??
                  scheme.shadow.withValues(
                    alpha: brightness == .light ? 0.26 : 0.12,
                  ),
              blurRadius: brightness == .light ? 16 : 12,
              offset: Offset(0, brightness == .light ? 5 : 3),
              spreadRadius: brightness == .light ? -1 : 0,
            ),
          ];
    }

    final radius = borderRadius ?? AppRadius.md;

    final decoration = BoxDecoration(
      color: bg,
      shape: shape,
      borderRadius: shape == .rectangle ? BorderRadius.circular(radius) : null,
      border: border,
      boxShadow: shadows,
    );

    Widget inner = child;
    if (padding != null) {
      inner = Padding(padding: padding!, child: inner);
    }
    if (shape == .circle) {
      inner = ClipOval(child: inner);
    }
    Widget content = DecoratedBox(decoration: decoration, child: inner);
    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }
    if (width != null || height != null) {
      content = SizedBox(width: width, height: height, child: content);
    }
    return content;
  }

  static Color _defaultBackground(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = context.theme.brightness;
    if (brightness == .light) {
      return scheme.surface;
    }
    return Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.08),
      scheme.surfaceContainerLow,
    );
  }
}
