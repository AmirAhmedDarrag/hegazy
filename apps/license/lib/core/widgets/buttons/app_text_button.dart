import 'dart:async';

import 'package:fonkhana_license/core/assets/sounds/sounds.dart';
import 'package:fonkhana_license/core/utils/haptic_feedback_utils.dart';
import 'package:fonkhana_license/core/utils/screen_extensions.dart';
import 'package:fonkhana_license/core/utils/sound_manager.dart';
import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';
import '../../theme/tokens/semantic_colors.dart';
import '../loaders/app_loader.dart';

/// Text-only button (no fill / outline).
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.borderRadius,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
    this.enableSplash = false,
  }) : _leadingIcon = null;

  const AppTextButton.iconLeading({
    super.key,
    required this.label,
    required IconData icon,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.borderRadius,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
    this.enableSplash = false,
  }) : _leadingIcon = icon;

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;
  final double? height;
  final double? fontSize;

  /// Corner radius; default [AppRadius.md].
  final double? borderRadius;

  /// Text / icon color when enabled. Default [ColorScheme.primary].
  final Color? foregroundColor;

  /// [AppLoader] tint while [isLoading]. Default [SemanticColors.onDisabled].
  final Color? loaderColor;

  /// Subtle tap feedback (vibration / haptic). Default on.
  final bool enableHapticFeedback;

  /// Tap sound uses [SwipeRefreshSounds.swipeTrigger] by default.
  final bool enableOnTapSound;

  final double clickSoundVolume;

  /// Ink splash / ripple on press. Default off ([NoSplash]).
  final bool enableSplash;

  final IconData? _leadingIcon;

  static VoidCallback? _wrapTap({
    required VoidCallback? onPressed,
    required bool interactive,
    required bool enableHapticFeedback,
    required bool enableClickSound,
    required double clickSoundVolume,
  }) {
    if (!interactive || onPressed == null) return null;
    if (!enableHapticFeedback && !enableClickSound) return onPressed;
    return () {
      scheduleMicrotask(() async {
        if (enableHapticFeedback) await HapticFeedbackUtils.mediumImpact();
        if (enableClickSound) {
          await SoundManager.playUiSound(
            AppSounds.tapped,
            volume: clickSoundVolume,
          );
        }
        onPressed();
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final interactive = !isLoading && !isDisabled && onPressed != null;

    final fgBase = foregroundColor ?? scheme.primary;
    final radius = borderRadius ?? AppRadius.md;

    return SizedBox(
      width: width,
      height: height ?? 56.height,
      child: TextButton(
        onPressed: _wrapTap(
          onPressed: onPressed,
          interactive: interactive,
          enableHapticFeedback: enableHapticFeedback,
          enableClickSound: enableOnTapSound,
          clickSoundVolume: clickSoundVolume,
        ),
        style: TextButton.styleFrom(
          foregroundColor: fgBase,
          disabledForegroundColor: scheme.onSurfaceVariant,
          enableFeedback: !enableHapticFeedback,
          splashFactory: enableSplash
              ? context.theme.splashFactory
              : NoSplash.splashFactory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          padding: AppPaddings.hXlVLg,
        ),
        child: isLoading
            ? AppLoader(color: loaderColor ?? SemanticColors.onDisabled)
            : _child(context, fgBase),
      ),
    );
  }

  Widget _child(BuildContext context, Color fg) {
    final leading = _textButtonLeading(context, icon: _leadingIcon, color: fg);
    final base = context.textTheme.labelLarge ?? const TextStyle();
    final textStyle = base.copyWith(
      color: fg,
      fontWeight: .w600,
      fontSize: fontSize ?? base.fontSize,
    );
    if (leading == null) {
      return Text(label, style: textStyle);
    }
    return Row(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      children: [
        leading,
        SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(label, style: textStyle, overflow: .ellipsis),
        ),
      ],
    );
  }

  Widget? _textButtonLeading(
    BuildContext context, {
    IconData? icon,
    required Color color,
    double size = 20,
  }) {
    if (icon == null) return null;
    return Icon(icon, size: size.fontSize, color: color);
  }
}
