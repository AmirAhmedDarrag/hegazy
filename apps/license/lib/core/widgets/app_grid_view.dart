import 'package:flutter/material.dart';

const Duration _kGridAnimationWindow = Duration(milliseconds: 600);
const int _kMaxStaggeredGridItems = 6;
const int _kGridPerItemDelayMs = 25;

class _GridAnimationSession {
  _GridAnimationSession() : startedAt = DateTime.now();
  final DateTime startedAt;
  int _counter = 0;
  int nextOrder() => _counter++;
}

final Expando<_GridAnimationSession> _gridSessionsByKey =
    Expando<_GridAnimationSession>();

class AppGridView extends GridView {
  AppGridView.builder({
    super.key,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    required int crossAxisCount,
    super.padding,
    super.controller,
    ScrollPhysics? physics,
    super.shrinkWrap = false,
    bool animated = true,
    Object? animationKey,
    double mainAxisSpacing = 0,
    double crossAxisSpacing = 0,
    double childAspectRatio = 1,
  }) : super.builder(
         physics: physics ?? const AlwaysScrollableScrollPhysics(),
         itemCount: itemCount,
         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
           crossAxisCount: crossAxisCount,
           mainAxisSpacing: mainAxisSpacing,
           crossAxisSpacing: crossAxisSpacing,
           childAspectRatio: childAspectRatio,
         ),
         itemBuilder: (context, index) => _AnimatedGridItem(
           index: index,
           enabled: animated,
           animationKey: animationKey,
           child: itemBuilder(context, index),
         ),
       );
}

class _AnimatedGridItem extends StatefulWidget {
  const _AnimatedGridItem({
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
  State<_AnimatedGridItem> createState() => _AnimatedGridItemState();
}

class _AnimatedGridItemState extends State<_AnimatedGridItem> {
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

    final session = _gridSessionsByKey[key] ??= _GridAnimationSession();
    if (DateTime.now().difference(session.startedAt) >= _kGridAnimationWindow) {
      _visible = true;
      return;
    }

    final order = session.nextOrder();
    if (order >= _kMaxStaggeredGridItems) {
      _scheduleReveal(0);
      return;
    }
    _scheduleReveal(order);
  }

  void _scheduleReveal(int order) {
    final delayMs = _kGridPerItemDelayMs * order;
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
