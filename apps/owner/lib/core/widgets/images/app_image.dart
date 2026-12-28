import 'dart:io' show File;

import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';
import 'package:app_loaders/app_loaders.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../utils/image_util.dart';

/// Unified image widget supporting asset / SVG / network / avatar use-cases.
class AppImage extends StatelessWidget {
  const AppImage._({
    super.key,
    required this.builderFactory,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.isCircle = false,
    this.borderRadius = 12,
    this.placeholder,
    this.placeholderColor,
    this.showLoader = false,
    this.loaderWidget,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth,
    this.onTap,
    this.viewerInput,
    this.viewerSourceType = AppImageSourceType.auto,
  });

  final Widget Function(BuildContext context, Widget placeholder)
  builderFactory;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final bool isCircle;
  final double borderRadius;
  final Widget? placeholder;
  final Color? placeholderColor;
  final bool showLoader;
  final Widget? loaderWidget;
  final bool showBorder;
  final Color? borderColor;
  final double? borderWidth;
  final VoidCallback? onTap;
  final Object? viewerInput;
  final AppImageSourceType viewerSourceType;

  // ─────────────────────────────────────────
  // Factories
  // ─────────────────────────────────────────

  factory AppImage.asset(
    String assetPath, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    bool isCircle = false,
    double borderRadius = 12,
    Widget? placeholder,
    Color? placeholderColor,
    bool showLoader = false,
    Widget? loaderWidget,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    VoidCallback? onTap,
  }) {
    return AppImage._(
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      isCircle: isCircle,
      borderRadius: borderRadius,
      placeholder: placeholder,
      placeholderColor: placeholderColor,
      showLoader: showLoader,
      loaderWidget: loaderWidget,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      builderFactory: (context, fallback) => Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }

  factory AppImage.svgAsset(
    String assetPath, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    bool isCircle = false,
    double borderRadius = 12,
    Widget? placeholder,
    Color? placeholderColor,
    bool showLoader = false,
    Widget? loaderWidget,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    VoidCallback? onTap,
  }) {
    return AppImage._(
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      isCircle: isCircle,
      borderRadius: borderRadius,
      placeholder: placeholder,
      placeholderColor: placeholderColor,
      showLoader: showLoader,
      loaderWidget: loaderWidget,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      builderFactory: (context, fallback) => SvgPicture.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        placeholderBuilder: (_) => fallback,
      ),
    );
  }

  factory AppImage.file(
    String? filePath, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    bool isCircle = false,
    double borderRadius = 12,
    Widget? placeholder,
    Color? placeholderColor,
    bool showLoader = false,
    Widget? loaderWidget,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    VoidCallback? onTap,
  }) {
    final path = filePath?.trim();
    final hasPath = path != null && path.isNotEmpty;

    return AppImage._(
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      isCircle: isCircle,
      borderRadius: borderRadius,
      placeholder: placeholder,
      placeholderColor: placeholderColor,
      showLoader: showLoader,
      loaderWidget: loaderWidget,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      viewerSourceType: AppImageSourceType.auto,
      builderFactory: (context, fallback) {
        if (!hasPath) return fallback;
        return Image.file(
          File(path),
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          errorBuilder: (context, error, stackTrace) => fallback,
        );
      },
    );
  }

  factory AppImage.network(
    String? imageUrl, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    bool isCircle = false,
    double borderRadius = 12,
    Widget? placeholder,
    Color? placeholderColor,
    bool showLoader = true,
    Widget? loaderWidget,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    VoidCallback? onTap,
    Object? viewerInput,
    AppImageSourceType viewerSourceType = AppImageSourceType.network,
  }) {
    final url = imageUrl?.trim();
    final hasSource = url?.isNotEmpty ?? false;

    return AppImage._(
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      isCircle: isCircle,
      borderRadius: borderRadius,
      placeholder: placeholder,
      placeholderColor: placeholderColor,
      showLoader: showLoader && hasSource,
      loaderWidget: loaderWidget,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      viewerInput: viewerInput ?? imageUrl,
      viewerSourceType: viewerSourceType,
      builderFactory: (context, fallback) {
        if (!hasSource || url == null) return fallback;

        return CachedNetworkImage(
          imageUrl: url,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          fadeInDuration: const Duration(milliseconds: 260),
          fadeOutDuration: const Duration(milliseconds: 180),
          progressIndicatorBuilder: (context, url, progress) => fallback,
          errorWidget: (context, url, error) => _NetworkErrorFallback(
            width: width,
            height: height,
            placeholder: placeholder,
            placeholderColor: placeholderColor,
          ),
        );
      },
    );
  }

  factory AppImage.avatar({
    Key? key,
    required String? imageUrl,
    String? assetPath,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Color? placeholderColor,
    bool showLoader = false,
    Widget? loaderWidget,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    VoidCallback? onTap,
  }) {
    const defaultPlaceholder = Icon(
      Icons.person_rounded,
      color: Color(0xFF8D8D8D),
    );
    final effectivePlaceholder = placeholder ?? defaultPlaceholder;

    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      return AppImage.network(
        imageUrl,
        key: key,
        width: width,
        height: height,
        fit: fit,
        isCircle: true,
        placeholder: effectivePlaceholder,
        placeholderColor: placeholderColor,
        showLoader: showLoader,
        loaderWidget: loaderWidget,
        showBorder: showBorder,
        borderColor: borderColor,
        borderWidth: borderWidth,
        onTap: onTap,
      );
    }

    if (assetPath != null && assetPath.trim().isNotEmpty) {
      return AppImage.asset(
        assetPath,
        key: key,
        width: width,
        height: height,
        fit: fit,
        isCircle: true,
        placeholder: effectivePlaceholder,
        placeholderColor: placeholderColor,
        showLoader: showLoader,
        loaderWidget: loaderWidget,
        showBorder: showBorder,
        borderColor: borderColor,
        borderWidth: borderWidth,
        onTap: onTap,
      );
    }

    // No source — show placeholder only.
    return AppImage._(
      key: key,
      width: width,
      height: height,
      fit: fit,
      isCircle: true,
      borderRadius: 999,
      placeholder: effectivePlaceholder,
      placeholderColor: placeholderColor,
      showLoader: showLoader,
      loaderWidget: loaderWidget,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      viewerSourceType: AppImageSourceType.auto,
      builderFactory: (context, fallback) => fallback,
    );
  }

  // ─────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final fallback = _buildFallback(context);
    final image = builderFactory(context, fallback);
    final content = _wrapWithBorder(_wrapWithClip(image), context);
    final contentWithHero = _wrapWithHero(content);

    return GestureDetector(onTap: _handleTap, child: contentWithHero);
  }

  // ─────────────────────────────────────────
  // Private helpers
  // ─────────────────────────────────────────

  Widget _buildFallback(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = context.theme.brightness == Brightness.dark;

    final bgColor =
        placeholderColor ??
        (isDark
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: 0.08),
                scheme.surfaceContainerHighest,
              )
            : const Color(0xFFEDEDED));

    return _DefaultPlaceholder(
      width: width,
      height: height,
      backgroundColor: bgColor,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (placeholder != null) ...[placeholder!],
          if (showLoader)
            Center(child: loaderWidget ?? _PulseLoader(color: scheme.outline)),
        ],
      ),
    );
  }

  Widget _wrapWithClip(Widget child) {
    final clipped = isCircle
        ? ClipOval(child: child)
        : ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            clipBehavior: Clip.antiAlias,
            child: child,
          );
    return SizedBox(width: width, height: height, child: clipped);
  }

  Widget _wrapWithBorder(Widget clipped, BuildContext context) {
    final shouldShowBorder =
        showBorder || (borderWidth != null && borderWidth! > 0);
    final effectiveBorderWidth = shouldShowBorder ? (borderWidth ?? 1.5) : 0.0;

    if (effectiveBorderWidth <= 0) {
      return SizedBox(width: width, height: height, child: clipped);
    }

    final isDark = context.theme.brightness == Brightness.dark;
    final effectiveBorderColor =
        borderColor ??
        (isDark ? context.colorScheme.outline : const Color(0xFFBDBDBD));

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          border: Border.all(
            color: effectiveBorderColor,
            width: effectiveBorderWidth,
          ),
          borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        ),
        child: clipped,
      ),
    );
  }

  Widget _wrapWithHero(Widget child) {
    final heroTag = _singleImageHeroTag(viewerInput);
    return heroTag == null ? child : Hero(tag: heroTag, child: child);
  }

  void _handleTap() {
    if (onTap != null) {
      onTap!();
      return;
    }
    if (_hasViewerInput(viewerInput)) {
      ImageUtil.open(
        viewerInput,
        sourceType: viewerSourceType,
        heroTag: _singleImageHeroTag(viewerInput),
      );
    }
  }

  bool _hasViewerInput(Object? input) {
    if (input == null) return false;
    if (input is String) return input.trim().isNotEmpty;
    if (input is List<String>) return input.any((e) => e.trim().isNotEmpty);
    return false;
  }

  String? _singleImageHeroTag(Object? input) {
    if (input is! String) return null;
    final text = input.trim();
    return text.isEmpty ? null : 'app_image_hero_$text';
  }
}

// ─────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────

class _DefaultPlaceholder extends StatelessWidget {
  const _DefaultPlaceholder({
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.child,
  });

  final double? width;
  final double? height;
  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _NetworkErrorFallback extends StatelessWidget {
  const _NetworkErrorFallback({
    this.width,
    this.height,
    this.placeholder,
    this.placeholderColor,
  });

  final double? width;
  final double? height;
  final Widget? placeholder;
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = context.theme.brightness == Brightness.dark;
    final bgColor =
        placeholderColor ??
        (isDark
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: 0.08),
                scheme.surfaceContainerHighest,
              )
            : const Color(0xFFEDEDED));

    return Container(
      width: width,
      height: height,
      color: bgColor,
      alignment: Alignment.center,
      child: placeholder ?? const SizedBox.shrink(),
    );
  }
}

class _PulseLoader extends StatelessWidget {
  const _PulseLoader({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(child: AppLoaders.threeArchedCircle(color: color, size: 42));
  }
}
