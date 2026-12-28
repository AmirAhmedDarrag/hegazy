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

/// Outlined button (border [ColorScheme.primary] by default).
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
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
    this.borderColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = null;

  const AppOutlinedButton.iconLeading({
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
    this.borderColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : _leadingIcon = icon;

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

  /// Border color when enabled. Default [ColorScheme.primary].
  final Color? borderColor;

  /// Text / icon color when enabled. Default [ColorScheme.primary].
  final Color? foregroundColor;

  /// [AppLoader] tint while [isLoading]. Default [SemanticColors.onDisabled].
  final Color? loaderColor;

  final bool enableHapticFeedback;

  final bool enableOnTapSound;

  final double clickSoundVolume;

  final IconData? _leadingIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final appColors = context.appColors;
    final interactive = !isLoading && !isDisabled && onPressed != null;

    final fgBase = foregroundColor ?? scheme.primary;
    final borderBase = borderColor ?? scheme.primary;
    final effectiveBorderColor = isLoading ? appColors.disabled : borderBase;
    final radius = borderRadius?.radius ?? AppRadius.md;

    return SizedBox(
      width: width,
      height: height ?? 55.height,
      child: OutlinedButton(
        onPressed: _wrapTap(
          onPressed: onPressed,
          interactive: interactive,
          enableHapticFeedback: enableHapticFeedback,
          enableClickSound: enableOnTapSound,
          clickSoundVolume: clickSoundVolume,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: fgBase,
          disabledForegroundColor: SemanticColors.onDisabled,
          enableFeedback: !enableHapticFeedback,
          side: BorderSide(color: effectiveBorderColor),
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
    final leading = _outlinedButtonLeading(
      context,
      icon: _leadingIcon,
      color: fg,
    );
    final textStyle = _outlinedButtonLabelStyle(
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

  Widget? _outlinedButtonLeading(
    BuildContext context, {
    IconData? icon,
    required Color color,
    double size = 20,
  }) {
    if (icon == null) return null;
    return Icon(icon, size: size.fontSize, color: color);
  }

  TextStyle _outlinedButtonLabelStyle(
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
