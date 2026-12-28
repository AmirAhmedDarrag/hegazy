import 'dart:async';

import 'package:fonkhana_license/core/utils/haptic_feedback_utils.dart';
import 'package:fonkhana_license/core/utils/screen_extensions.dart';
import 'package:fonkhana_license/core/utils/sound_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../assets/sounds/sounds.dart';
import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';
import '../../theme/tokens/app_color_filter.dart';
import '../../theme/tokens/semantic_colors.dart';
import '../loaders/app_loader.dart';

/// Icon-only filled button (circular).
class AppIconButton extends StatelessWidget {
  const AppIconButton.material({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.isLoading = false,
    this.isDisabled = false,
    this.size,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = true,
    this.clickSoundVolume = 0.02,
  }) : _svgAssetPath = null,
       _pngAssetPath = null;

  const AppIconButton.svg({
    super.key,
    required String svgAssetPath,
    this.onPressed,
    this.tooltip,
    this.isLoading = false,
    this.isDisabled = false,
    this.size,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : icon = null,
       _svgAssetPath = svgAssetPath,
       _pngAssetPath = null;

  const AppIconButton.png({
    super.key,
    required String pngAssetPath,
    this.onPressed,
    this.tooltip,
    this.isLoading = false,
    this.isDisabled = false,
    this.size,
    this.backgroundColor,
    this.foregroundColor,
    this.loaderColor,
    this.enableHapticFeedback = true,
    this.enableOnTapSound = false,
    this.clickSoundVolume = 0.02,
  }) : icon = null,
       _svgAssetPath = null,
       _pngAssetPath = pngAssetPath;

  final IconData? icon;
  final String? _svgAssetPath;
  final String? _pngAssetPath;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isLoading;
  final bool isDisabled;
  final double? size;

  final Color? backgroundColor;
  final Color? foregroundColor;

  /// [AppLoader] color; default [SemanticColors.onDisabled].
  final Color? loaderColor;

  final bool enableHapticFeedback;

  final bool enableOnTapSound;

  final double clickSoundVolume;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final interactive = !isLoading && !isDisabled && onPressed != null;

    final fillBase = backgroundColor ?? scheme.primary;
    final fgBase = foregroundColor ?? scheme.onPrimary;
    final plain = fillBase == Colors.transparent;

    final dim = size ?? 48.width;

    final iconVisual = (dim * 0.45).clamp(18.0, 28.0);

    return SizedBox(
      width: dim,
      height: dim,
      child: IconButton(
        tooltip: tooltip,
        onPressed: _wrapTap(
          onPressed: onPressed,
          interactive: interactive,
          enableHapticFeedback: enableHapticFeedback,
          enableClickSound: enableOnTapSound,
          clickSoundVolume: clickSoundVolume,
        ),
        style: IconButton.styleFrom(
          backgroundColor: fillBase,
          foregroundColor: fgBase,
          disabledBackgroundColor: scheme.buttonDisabledBackground,
          disabledForegroundColor: scheme.onSurfaceVariant,
          enableFeedback: !enableHapticFeedback,
          overlayColor: plain ? fgBase.withValues(alpha: 0.12) : null,
          padding: AppPaddings.zero,
          minimumSize: Size(dim, dim),
          fixedSize: Size(dim, dim),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const CircleBorder(),
        ),
        icon: isLoading
            ? AppLoader(color: loaderColor ?? SemanticColors.onDisabled)
            : _iconButtonLeading(
                    context,
                    icon: icon,
                    svgAssetPath: _svgAssetPath,
                    pngAssetPath: _pngAssetPath,
                    color: fgBase,
                    size: iconVisual,
                  ) ??
                  const SizedBox.shrink(),
      ),
    );
  }

  /// Helpers ###############################################################
  ///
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

  Widget? _iconButtonLeading(
    BuildContext context, {
    IconData? icon,
    String? svgAssetPath,
    String? pngAssetPath,
    required Color color,
    required double size,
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
}
