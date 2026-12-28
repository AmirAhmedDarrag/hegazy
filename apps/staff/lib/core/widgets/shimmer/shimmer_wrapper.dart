import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../theme/extensions/context_extensions.dart';

/// Shimmer sweep + **pulse**: [FadeTransition] wraps the whole [Shimmer] so
/// opacity breathing is visible (not hidden under the shader).
///
/// Defaults use [ColorScheme.surface] (not [ColorScheme.primary]); light theme uses stronger contrast.
class ShimmerWrapper extends StatefulWidget {
  const ShimmerWrapper({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.period = const Duration(milliseconds: 1600),
    this.direction = ShimmerDirection.ltr,
    this.enabled = true,
    this.pulseEnabled = true,

    /// How dark the pulse gets at the low point (`0.2` → opacity animates toward ~0.8).
    this.pulseStrength = 0.2,
    this.pulseDuration = const Duration(milliseconds: 1100),
  });

  final Widget child;

  final Color? baseColor;

  final Color? highlightColor;

  final Duration period;
  final ShimmerDirection direction;
  final bool enabled;

  final bool pulseEnabled;

  final double pulseStrength;
  final Duration pulseDuration;

  @override
  State<ShimmerWrapper> createState() => _ShimmerWrapperState();
}

class _ShimmerWrapperState extends State<ShimmerWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _pulseOpacity;

  void _syncPulseAnimation() {
    final strength = widget.pulseStrength.clamp(0.05, 0.55);
    final floor = (1.0 - strength).clamp(0.5, 0.95);
    _pulseOpacity = Tween<double>(
      begin: floor,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: widget.pulseDuration);
    _syncPulseAnimation();
    if (widget.enabled && widget.pulseEnabled && widget.pulseStrength > 0) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ShimmerWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulseDuration != widget.pulseDuration) {
      _pulse.duration = widget.pulseDuration;
    }
    if (oldWidget.pulseStrength != widget.pulseStrength) {
      _syncPulseAnimation();
    }

    final run =
        widget.enabled && widget.pulseEnabled && widget.pulseStrength > 0;
    if (run && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!run && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = context.theme.brightness;
    final base = widget.baseColor ?? _defaultBase(scheme, brightness);
    final highlight =
        widget.highlightColor ?? _defaultHighlight(scheme, brightness, base);

    final pulseOn =
        widget.enabled && widget.pulseEnabled && widget.pulseStrength > 0;

    final shimmer = Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      period: widget.period,
      direction: widget.direction,
      enabled: widget.enabled,
      child: widget.child,
    );

    if (pulseOn) {
      return FadeTransition(opacity: _pulseOpacity, child: shimmer);
    }
    return shimmer;
  }

  static Color _defaultBase(ColorScheme scheme, Brightness brightness) {
    if (brightness == .light) {
      return Color.alphaBlend(
        scheme.onSurface.withValues(alpha: 0.11),
        scheme.surfaceContainerHighest,
      );
    }
    return Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.06),
      scheme.surface,
    );
  }

  static Color _defaultHighlight(
    ColorScheme scheme,
    Brightness brightness,
    Color base,
  ) {
    if (brightness == .light) {
      return Color.alphaBlend(
        scheme.onSurface.withValues(alpha: 0.22),
        scheme.surfaceContainerHigh,
      );
    }
    return Color.alphaBlend(scheme.onSurface.withValues(alpha: 0.14), base);
  }
}
