import 'package:flutter/material.dart';

import '../../../theme/extensions/context_extensions.dart';
import '../../../utils/screen_extensions.dart';
import '../../../theme/foundations/foundations.dart';
import '../../../theme/tokens/semantic_colors.dart';

const _animDuration = Duration(milliseconds: 300);
const _displayDuration = Duration(seconds: 3);

/// Toast overlay — SlideFromBottom animation.
///
/// When [autoDismiss] is false, the toast stays until the user taps the close
/// control (e.g. connectivity messages).
class ToastOverlay extends StatefulWidget {
  const ToastOverlay({
    super.key,
    required this.message,
    required this.color,
    required this.icon,
    required this.onDismiss,
    this.autoDismiss = true,
  });

  final String message;
  final Color color;
  final IconData icon;
  final VoidCallback onDismiss;
  final bool autoDismiss;

  @override
  State<ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<ToastOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = AnimationController(vsync: this, duration: _animDuration);
    _slide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    _ctrl.forward();

    if (widget.autoDismiss) {
      Future.delayed(_displayDuration, () {
        if (mounted) {
          _ctrl.reverse().then((_) => widget.onDismiss());
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset =
        media.padding.bottom + media.viewInsets.bottom + AppSpacing.md;
    final messageStyle = context.textTheme.labelMedium?.copyWith(
      color: SemanticColors.onDark,
      fontWeight: FontWeight.w500,
    );
    return Positioned(
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      bottom: 0,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: AppPaddings.only(bottom: bottomInset),
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _opacity,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: AppPaddings.symmetric(
                  h: AppSpacing.lg,
                  v: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(AppRadius.xSm),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.icon,
                      color: SemanticColors.onDark,
                      size: 22.fontSize,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(widget.message, style: messageStyle)),
                    GestureDetector(
                      onTap: () =>
                          _ctrl.reverse().then((_) => widget.onDismiss()),
                      child: Icon(
                        Icons.close,
                        color: SemanticColors.onDark,
                        size: 18.fontSize,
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
