import 'package:flutter/material.dart';

/// Subtle fade + slide entrance for screen sections.
class AppFadeSlideIn extends StatefulWidget {
  const AppFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.slideOffset = const Offset(0, 0.04),
  });

  final Widget child;
  final Duration delay;
  final Offset slideOffset;

  @override
  State<AppFadeSlideIn> createState() => _AppFadeSlideInState();
}

class _AppFadeSlideInState extends State<AppFadeSlideIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _visible = true;
      return;
    }
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant AppFadeSlideIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_visible) return;
    if (widget.delay == Duration.zero) {
      setState(() => _visible = true);
      return;
    }
    if (widget.delay != oldWidget.delay) {
      _scheduleReveal();
    }
  }

  void _scheduleReveal() {
    Future<void>.delayed(widget.delay, () {
      if (!mounted || _visible) return;
      setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _visible ? Offset.zero : widget.slideOffset,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Stagger helper for [AppFadeSlideIn] sections.
Duration appStaggerDelay(int index, {int stepMs = 70}) {
  return Duration(milliseconds: stepMs * index);
}
