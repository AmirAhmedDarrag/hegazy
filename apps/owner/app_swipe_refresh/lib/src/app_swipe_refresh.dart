import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'swipe_refresh_sounds.dart';
import 'swipe_refresh_loader.dart';
import 'swipe_refresh_haptics.dart';
import 'swipe_refresh_sound_manager.dart';

typedef AppSwipeRefreshHeaderBuilder =
    Widget Function(
      BuildContext context,
      RefreshStatus? mode,
      double pullOffset,
    );

typedef AppSwipeLoadMoreFooterBuilder =
    Widget Function(BuildContext context, LoadStatus? mode);

/// Subtle sweep highlight across a monochrome icon (refreshing + custom idle icon).
class _ShimmerIconRefreshLoader extends StatefulWidget {
  const _ShimmerIconRefreshLoader({
    required this.icon,
    required this.size,
    required this.baseColor,
  });

  final IconData icon;
  final double size;
  final Color baseColor;

  @override
  State<_ShimmerIconRefreshLoader> createState() =>
      _ShimmerIconRefreshLoaderState();
}

class _ShimmerIconRefreshLoaderState extends State<_ShimmerIconRefreshLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return ShaderMask(
          blendMode: .srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.6 + t * 3.2, 0),
              end: Alignment(-0.2 + t * 3.2, 0),
              colors: [
                widget.baseColor,
                widget.baseColor,
                Colors.white,
                widget.baseColor,
                widget.baseColor,
              ],
              stops: const [0.0, 0.38, 0.5, 0.62, 1.0],
            ).createShader(bounds);
          },
          child: Icon(widget.icon, size: widget.size, color: Colors.white),
        );
      },
    );
  }
}

Color _defaultHeaderBackgroundColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  if (Theme.of(context).brightness == .light) {
    return const Color(0xFFF5F5F5);
  }
  return Color.lerp(scheme.surface, scheme.onSurface, 0.07) ?? scheme.surface;
}

Color _shimmerIdleIconBaseColor(BuildContext context) {
  if (Theme.of(context).brightness == .light) {
    return const Color(0xFF8A8A8A);
  }
  return const Color(0xFF6B6B6B);
}

class _AppSwipeHeader extends StatelessWidget {
  const _AppSwipeHeader({
    required this.mode,
    required this.pullOffset,
    required this.maxPullExtent,
    required this.height,
    this.headerIdleIcon,
    this.headerIdleIconColor,
    this.headerLoader,
    this.headerBackgroundColor,
  });

  final RefreshStatus? mode;
  final double pullOffset;
  final double maxPullExtent;
  final double height;

  /// When `null`, uses the default bolt + pull animation.
  final IconData? headerIdleIcon;

  /// Bolt / idle icon tint. When set, lerps from 45% opacity to full color on pull.
  final Color? headerIdleIconColor;

  /// When non-null, shown while refreshing. When `null`, uses [SwipeRefreshLoader],
  /// or if [headerIdleIcon] is set, a gray icon with an animated white sweep.
  final Widget? headerLoader;

  /// Pull-down header surface. When `null`, light: `#F5F5F5`, dark: slightly lifted [surface].
  final Color? headerBackgroundColor;

  Color _headerIconColor(ColorScheme scheme, double progress) {
    final accent = headerIdleIconColor ?? scheme.primary;
    final t = Curves.easeOut.transform(progress);
    if (headerIdleIconColor != null) {
      return Color.lerp(accent.withValues(alpha: 0.45), accent, t)!;
    }
    return Color.lerp(scheme.onSurfaceVariant, accent, t)!;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (pullOffset / maxPullExtent).clamp(0.0, 1.0);
    final isBusy = mode == .refreshing;
    final bg = headerBackgroundColor ?? _defaultHeaderBackgroundColor(context);

    final idleChild = Transform.rotate(
      angle: headerIdleIcon != null ? 0 : progress * math.pi * 0.35,
      child: Transform.scale(
        scale: 0.65 + 0.55 * progress,
        child: Icon(
          headerIdleIcon ?? Icons.bolt_rounded,
          color: _headerIconColor(scheme, progress),
          size: headerIdleIcon != null ? 24 : 32,
        ),
      ),
    );

    Widget busyChild;
    if (headerLoader != null) {
      busyChild = headerLoader!;
    } else if (headerIdleIcon != null) {
      busyChild = _ShimmerIconRefreshLoader(
        icon: headerIdleIcon!,
        size: 32,
        baseColor: _shimmerIdleIconBaseColor(context),
      );
    } else {
      busyChild = SwipeRefreshLoader(color: scheme.primary, size: 28);
    }

    return ColoredBox(
      color: bg,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Center(child: isBusy ? busyChild : idleChild),
      ),
    );
  }
}

class _AppSwipeFooter extends StatelessWidget {
  const _AppSwipeFooter({required this.mode});

  static const double _idleFooterHeight = 16;

  final LoadStatus? mode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    switch (mode) {
      case .loading:
        return SizedBox(
          height: 60,
          child: Center(
            child: SwipeRefreshLoader(color: scheme.primary, size: 24),
          ),
        );
      case .noMore:
        // Pull-up disabled via [enablePullUp]; never show an "end of list" affordance.
        return const SizedBox(height: _idleFooterHeight);
      case .failed:
        return SizedBox(
          height: 48,
          child: Center(
            child: Icon(Icons.error_outline, color: scheme.error, size: 22),
          ),
        );
      default:
        return const SizedBox(height: _idleFooterHeight);
    }
  }
}

/// [SmartRefresher] wrapper: finishes the header **before** playing sounds so the spinner never hangs.
class AppSwipeRefresh extends StatefulWidget {
  const AppSwipeRefresh({
    super.key,
    this.controller,
    required this.child,
    required this.onRefresh,
    this.onLoadMore,
    this.enablePullDown = true,
    this.enablePullUp = true,
    this.enableHapticFeedback = true,
    this.playSounds = true,
    this.triggerSound = SwipeRefreshSounds.swipeTrigger,
    this.loadedSound = SwipeRefreshSounds.swipeLoaded,
    this.soundVolume = 0.02,
    this.headerBuilder,
    this.footerBuilder,
    this.headerIdleIcon,
    this.headerIdleIconColor,
    this.headerLoader,
    this.headerBackgroundColor,
    this.pullSoundThreshold = 28,
    this.headerHeight = 72,
    this.footerHeight = 60,
    this.loadMoreDebounce = const Duration(milliseconds: 420),
    this.wrapInScrollView = false,
  });

  final RefreshController? controller;
  final Widget child;

  final Future<bool> Function() onRefresh;
  final Future<bool> Function()? onLoadMore;

  final bool enablePullDown;

  /// When `false`, pull-to-load-more is off (e.g. no more pages). No footer "end" UI.
  final bool enablePullUp;

  final bool enableHapticFeedback;
  final bool playSounds;

  final String triggerSound;
  final String loadedSound;

  /// Playback volume for pull / refresh-complete sounds (`0`…`1`). Default `0.02`.
  final double soundVolume;

  final AppSwipeRefreshHeaderBuilder? headerBuilder;
  final AppSwipeLoadMoreFooterBuilder? footerBuilder;

  /// Custom idle icon (pull phase). `null` keeps the default bolt + lerp animation.
  final IconData? headerIdleIcon;

  /// Idle/pull bolt color (e.g. app brand primary). `null` uses [ColorScheme.primary].
  final Color? headerIdleIconColor;

  /// Custom widget while refreshing. `null` → [SwipeRefreshLoader], or if
  /// [headerIdleIcon] is set, a gray icon with animated white sweep.
  final Widget? headerLoader;

  /// Background of the pull header area. `null` → light `#F5F5F5`, dark: slightly above [ColorScheme.surface].
  final Color? headerBackgroundColor;

  final double pullSoundThreshold;
  final double headerHeight;
  final double footerHeight;

  final Duration loadMoreDebounce;
  final bool wrapInScrollView;

  @override
  State<AppSwipeRefresh> createState() => _AppSwipeRefreshState();
}

class _AppSwipeRefreshState extends State<AppSwipeRefresh> {
  RefreshController? _owned;
  SwipeRefreshSoundChannel? _triggerSound;
  SwipeRefreshSoundChannel? _loadedSound;

  late RefreshController _effective;

  double _pullOffset = 0;
  RefreshStatus? _headerMode;
  DateTime? _lastLoadMoreAt;

  bool _pullSoundThisGesture = false;

  @override
  void initState() {
    super.initState();
    _effective = widget.controller ?? RefreshController();
    if (widget.controller == null) {
      _owned = _effective;
    }
    if (widget.playSounds) {
      _triggerSound = SwipeRefreshSoundChannel(widget.soundVolume);
      _loadedSound = SwipeRefreshSoundChannel(widget.soundVolume);
    }
  }

  @override
  void didUpdateWidget(covariant AppSwipeRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _migrateController(oldWidget.controller, widget.controller);
    }
    if (oldWidget.playSounds != widget.playSounds ||
        oldWidget.triggerSound != widget.triggerSound ||
        oldWidget.loadedSound != widget.loadedSound) {
      _reloadAudio();
    } else if (oldWidget.soundVolume != widget.soundVolume) {
      _triggerSound?.defaultVolume = widget.soundVolume;
      _loadedSound?.defaultVolume = widget.soundVolume;
    }
    if (oldWidget.enablePullUp && !widget.enablePullUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _effective.loadComplete();
      });
    }
  }

  void _migrateController(RefreshController? oldC, RefreshController? newC) {
    if (oldC == newC) return;
    _owned?.dispose();
    _owned = null;
    if (newC == null) {
      _owned = RefreshController();
      _effective = _owned!;
    } else {
      _effective = newC;
    }
  }

  void _reloadAudio() {
    unawaited(_disposeSounds());
    _triggerSound = null;
    _loadedSound = null;
    if (widget.playSounds) {
      _triggerSound = SwipeRefreshSoundChannel(widget.soundVolume);
      _loadedSound = SwipeRefreshSoundChannel(widget.soundVolume);
    }
  }

  Future<void> _disposeSounds() async {
    await _triggerSound?.dispose();
    await _loadedSound?.dispose();
  }

  @override
  void dispose() {
    unawaited(_disposeSounds());
    _owned?.dispose();
    super.dispose();
  }

  void _onHeaderOffset(double offset) {
    setState(() => _pullOffset = offset);

    if (!widget.playSounds || _pullSoundThisGesture) return;
    if (offset < widget.pullSoundThreshold) return;
    if (_headerMode != .idle && _headerMode != .canRefresh) {
      return;
    }

    _pullSoundThisGesture = true;
    unawaited(_triggerSound?.play(widget.triggerSound));
  }

  void _onHeaderMode(RefreshStatus? mode) {
    final prev = _headerMode;
    _headerMode = mode;

    if (widget.enableHapticFeedback) {
      if (mode == .canRefresh && prev != .canRefresh) {
        SwipeRefreshHaptics.postFrame(SwipeRefreshHaptics.lightImpact);
      }
      if (mode == .refreshing && prev != .refreshing) {
        SwipeRefreshHaptics.postFrame(SwipeRefreshHaptics.mediumImpact);
      }
    }

    if (widget.playSounds &&
        mode == .refreshing &&
        prev != .refreshing &&
        !_pullSoundThisGesture) {
      unawaited(_triggerSound?.play(widget.triggerSound));
    }

    if (mode == .idle || mode == .completed) {
      _pullSoundThisGesture = false;
    }

    if (mounted) setState(() {});
  }

  Future<void> _handleRefresh() async {
    final ok = await widget.onRefresh();
    if (!mounted) return;

    if (ok) {
      // Must run immediately — never await audio before this or the header hangs forever.
      _effective.refreshCompleted();
      if (widget.enableHapticFeedback) {
        SwipeRefreshHaptics.postFrame(SwipeRefreshHaptics.mediumImpact);
      }
      if (widget.playSounds) {
        unawaited(_loadedSound?.play(widget.loadedSound));
      }
    } else {
      _effective.refreshFailed();
    }
  }

  Future<void> _handleLoadMore() async {
    final load = widget.onLoadMore;
    if (!widget.enablePullUp || load == null) {
      _effective.loadComplete();
      return;
    }
    final now = DateTime.now();
    if (_lastLoadMoreAt != null &&
        now.difference(_lastLoadMoreAt!) < widget.loadMoreDebounce) {
      _effective.loadComplete();
      return;
    }
    _lastLoadMoreAt = now;

    final ok = await load();
    if (!mounted) return;
    if (ok) {
      _effective.loadComplete();
    } else {
      _effective.loadFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pullUp = widget.enablePullUp && widget.onLoadMore != null;
    final effectiveChild = widget.wrapInScrollView
        ? CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverFillRemaining(hasScrollBody: false, child: widget.child),
            ],
          )
        : widget.child;

    return SmartRefresher(
      controller: _effective,
      enablePullDown: widget.enablePullDown,
      enablePullUp: pullUp,
      onRefresh: _handleRefresh,
      onLoading: _handleLoadMore,
      header: CustomHeader(
        height: widget.headerHeight,
        refreshStyle: .Follow,
        onOffsetChange: _onHeaderOffset,
        onModeChange: _onHeaderMode,
        builder: (ctx, mode) =>
            widget.headerBuilder?.call(ctx, mode, _pullOffset) ??
            _AppSwipeHeader(
              mode: mode,
              pullOffset: _pullOffset,
              maxPullExtent: widget.pullSoundThreshold * 2.5,
              height: widget.headerHeight,
              headerIdleIcon: widget.headerIdleIcon,
              headerIdleIconColor: widget.headerIdleIconColor,
              headerLoader: widget.headerLoader,
              headerBackgroundColor: widget.headerBackgroundColor,
            ),
      ),
      footer: CustomFooter(
        height: widget.footerHeight,
        loadStyle: .ShowAlways,
        builder: (ctx, mode) =>
            widget.footerBuilder?.call(ctx, mode) ??
            _AppSwipeFooter(mode: mode),
      ),
      child: effectiveChild,
    );
  }
}

typedef SwipeToRefresh = AppSwipeRefresh;
