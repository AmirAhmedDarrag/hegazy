import 'dart:async';
import 'package:fonkhana_staff/core/utils/haptic_feedback_utils.dart';
import 'package:fonkhana_staff/core/utils/screen_extensions.dart';
import 'package:fonkhana_staff/core/utils/sound_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../assets/sounds/sounds.dart';
import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';
import '../../theme/tokens/app_color_filter.dart';
import '../../theme/tokens/semantic_colors.dart';
import '../loaders/app_loader.dart';

/// Primary filled button (theme [ColorScheme.primary] by default).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.fontFamily,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = null,
       _leadingSvg = null,
       _leadingPng = null;

  const AppButton.iconLeading({
    super.key,
    required this.label,
    required IconData icon,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.fontFamily,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = icon,
       _leadingSvg = null,
       _leadingPng = null;

  const AppButton.svgLeading({
    super.key,
    required this.label,
    required String svgAssetPath,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.fontFamily,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = null,
       _leadingSvg = svgAssetPath,
       _leadingPng = null;

  const AppButton.pngLeading({
    super.key,
    required this.label,
    required String pngAssetPath,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.fontSize,
    this.fontFamily,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = null,
       _leadingSvg = null,
       _leadingPng = pngAssetPath;

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;
  final double? height;
  final double? fontSize;

  /// Overrides [AppTextStyles.labelLargeOnPrimary] font family when set.
  final String? fontFamily;

  /// Corner radius; default [AppRadius.md].
  final double? borderRadius;

  /// Filled background when enabled (not loading). Default [ColorScheme.primary].
  final Color? backgroundColor;

  /// Label / icon color when enabled. Default [ColorScheme.onPrimary].
  final Color? foregroundColor;

  /// [AppLoader] tint while [isLoading]. Default [SemanticColors.onDisabled].
  final Color? loaderColor;

  final bool enableHapticFeedback;

  /// Tap sound path from [AppSounds.tapped] (`assets/sounds/click.wav`).
  final bool enableOnTapSound;

  /// Tap sound volume (`0`…`1`). Default matches [AppSwipeRefresh.soundVolume].
  final double clickSoundVolume;

  final IconData? _leadingIcon;
  final String? _leadingSvg;
  final String? _leadingPng;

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

    final fillBase = backgroundColor ?? scheme.primary;
    final fgBase = foregroundColor ?? scheme.onPrimary;
    final radius = borderRadius?.radius ?? AppRadius.md;

    return SizedBox(
      width: width,
      height: height ?? 55.height,
      child: FilledButton(
        onPressed: _wrapTap(
          onPressed: onPressed,
          interactive: interactive,
          enableHapticFeedback: enableHapticFeedback,
          enableClickSound: enableOnTapSound,
          clickSoundVolume: clickSoundVolume,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: fillBase,
          foregroundColor: fgBase,
          disabledBackgroundColor: context.appColors.disabled,
          disabledForegroundColor: SemanticColors.onDisabled,
          enableFeedback: !enableHapticFeedback,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          padding: AppPaddings.horizontalXl,
        ),
        child: isLoading
            ? AppLoader(
                color: loaderColor ?? SemanticColors.onDisabled,
                size: 32.radius,
              )
            : _child(context, fgBase),
      ),
    );
  }

  Widget _child(BuildContext context, Color fg) {
    final leading = _filledButtonLeading(
      context,
      icon: _leadingIcon,
      svgAssetPath: _leadingSvg,
      pngAssetPath: _leadingPng,
      color: fg,
    );
    final textStyle = _filledOutlinedLabelStyle(
      context,
      color: fg,
      fontSize: fontSize,
      fontFamily: fontFamily,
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

  Widget? _filledButtonLeading(
    BuildContext context, {
    IconData? icon,
    String? svgAssetPath,
    String? pngAssetPath,
    required Color color,
    double size = 20,
  }) {
    final s = size.fontSize;
    if (icon != null) {
      return Icon(icon, size: s, color: color);
    }
    if (svgAssetPath != null) {
      return SvgPicture.asset(
        svgAssetPath,
        width: s,
        height: s,
        colorFilter: AppColorFilter.tint(color),
      );
    }
    if (pngAssetPath != null) {
      return Image.asset(
        pngAssetPath,
        width: s,
        height: s,
        color: color,
        fit: .contain,
      );
    }
    return null;
  }

  TextStyle _filledOutlinedLabelStyle(
    BuildContext context, {
    required Color color,
    double? fontSize,
    String? fontFamily,
  }) {
    final base = context.textStyles.labelLargeOnPrimary;
    return base.copyWith(
      color: color,
      fontSize: fontSize ?? base.fontSize,
      fontFamily: fontFamily ?? base.fontFamily,
    );
  }
}
