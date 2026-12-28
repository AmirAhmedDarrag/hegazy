import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';

/// Opaque shape for use **inside** [ShimmerWrapper]. Colors are overridden by
/// the shimmer gradient but must stay opaque for the effect to show.
class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock.rect({
    super.key,
    required this.height,
    this.width,
    this.borderRadius,
    this.color,
  }) : _circle = false;

  const ShimmerBlock.circle({super.key, required double diameter, this.color})
    : height = diameter,
      width = diameter,
      borderRadius = null,
      _circle = true;

  final double height;
  final double? width;

  final double? borderRadius;

  /// Fill shown under shimmer; default is surface-tinted (not primary).
  final Color? color;

  final bool _circle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fill = color ?? _defaultFill(context, scheme);

    if (_circle) {
      final d = width ?? height;
      return Container(
        width: d,
        height: d,
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      );
    }

    final r = borderRadius ?? AppRadius.sm;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  static Color _defaultFill(BuildContext context, ColorScheme scheme) {
    final light = context.theme.brightness == .light;
    if (light) {
      return Color.alphaBlend(
        scheme.onSurface.withValues(alpha: 0.14),
        scheme.surfaceContainerHigh,
      );
    }
    return Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.08),
      scheme.surface,
    );
  }
}
