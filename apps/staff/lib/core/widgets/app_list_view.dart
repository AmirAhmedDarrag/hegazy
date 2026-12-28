import 'package:flutter/material.dart';

/// After this window elapses from when [animationKey] was first seen,
/// new items appear instantly (no stagger / fade).
const Duration _kAnimationWindow = Duration(milliseconds: 600);

/// Only the first N items in a session get a stagger delay;
/// the rest fade in immediately (no white-gap flash).
const int _kMaxStaggeredItems = 6;

/// Per-item stagger step (total max = 6 × 25 = 150 ms).
const int _kPerItemDelayMs = 25;

class _AnimationSession {
  _AnimationSession() : startedAt = DateTime.now();
  final DateTime startedAt;
  int _counter = 0;

  /// Returns a monotonically increasing creation order for this session.
  int nextOrder() => _counter++;
}

final Expando<_AnimationSession> _sessionsByKey = Expando<_AnimationSession>();

class AppListView extends ListView {
  AppListView.builder({
    super.key,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    super.padding,
    super.controller,
    ScrollPhysics? physics,
    super.scrollDirection,
    super.shrinkWrap = false,
    bool animated = true,
    Object? animationKey,
  }) : super.builder(
         physics: physics ?? const AlwaysScrollableScrollPhysics(),
         itemCount: itemCount,
         itemBuilder: (context, index) => _AnimatedItem(
           index: index,
           enabled: animated,
           animationKey: animationKey,
           child: itemBuilder(context, index),
         ),
       );

  AppListView.separated({
    super.key,
    required super.itemCount,
    required IndexedWidgetBuilder itemBuilder,
    required super.separatorBuilder,
    super.padding,
    super.controller,
    ScrollPhysics? physics,
    super.scrollDirection,
    super.shrinkWrap = false,
    bool animated = true,
    Object? animationKey,
  }) : super.separated(
         physics: physics ?? const AlwaysScrollableScrollPhysics(),
         itemBuilder: (context, index) => _AnimatedItem(
           index: index,
           enabled: animated,
           animationKey: animationKey,
           child: itemBuilder(context, index),
         ),
       );
}

class _AnimatedItem extends StatefulWidget {
  const _AnimatedItem({
    required this.index,
    required this.enabled,
    required this.animationKey,
    required this.child,
  });

  final int index;
  final bool enabled;
  final Object? animationKey;
  final Widget child;

  @override
  State<_AnimatedItem> createState() => _AnimatedItemState();
}

class _AnimatedItemState extends State<_AnimatedItem> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (!widget.enabled) {
      _visible = true;
      return;
    }

    final key = widget.animationKey;
    if (key == null) {
      _scheduleReveal(widget.index);
      return;
    }

    final session = _sessionsByKey[key] ??= _AnimationSession();

    // After the animation window, items appear instantly (scroll-into-view).
    if (DateTime.now().difference(session.startedAt) >= _kAnimationWindow) {
      _visible = true;
      return;
    }

    final order = session.nextOrder();

    // Beyond the cap, show immediately — avoids invisible items reserving
    // space and creating white gaps.
    if (order >= _kMaxStaggeredItems) {
      _scheduleReveal(0);
      return;
    }

    _scheduleReveal(order);
  }

  void _scheduleReveal(int order) {
    final delayMs = _kPerItemDelayMs * order;
    if (delayMs <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _visible = true);
      });
      return;
    }
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedSlide(
      offset: _visible ? Offset.zero : const Offset(0, 0.06),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
