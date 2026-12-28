import 'package:flutter/material.dart';

import '../foundations/font_size.dart';
import '../tokens/typography_tokens.dart';

const _fallback = TextStyle();

TextStyle _withColor(TextStyle? base, Color color) =>
    (base ?? _fallback).copyWith(color: color);

/// Composed text styles: Material role + color suffix (e.g. [displayLargePrimary]).
///
/// Prefer [TextTheme] via `context.textTheme`; use these only for shared
/// role+color combos. Per-widget tweaks use `.copyWith()`.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.displayLargePrimary,
    required this.headlineMediumOnPrimary,
    required this.titleMediumOnPrimary,
    required this.bodyMediumOnPrimary,
    required this.labelLargeOnPrimary,
    required this.bodySmallError,
  });

  final TextStyle displayLargePrimary;
  final TextStyle headlineMediumOnPrimary;
  final TextStyle titleMediumOnPrimary;
  final TextStyle bodyMediumOnPrimary;
  final TextStyle labelLargeOnPrimary;
  final TextStyle bodySmallError;

  factory AppTextStyles.fromTheme(TextTheme base, ColorScheme colorScheme) {
    return AppTextStyles(
      displayLargePrimary: _withColor(base.displayLarge, colorScheme.primary),
      headlineMediumOnPrimary: _withColor(
        base.headlineMedium,
        colorScheme.onPrimary,
      ),
      titleMediumOnPrimary: (base.titleMedium ?? _fallback).copyWith(
        fontSize: FontSize.xl,
        fontWeight: TypographyTokens.fontWeightSemiBold,
        color: colorScheme.onPrimary,
      ),
      bodyMediumOnPrimary: (base.bodyMedium ?? _fallback).copyWith(
        fontSize: FontSize.md,
        fontWeight: TypographyTokens.fontWeightRegular,
        color: colorScheme.onPrimary,
      ),
      labelLargeOnPrimary: (base.labelLarge ?? _fallback).copyWith(
        fontWeight: TypographyTokens.fontWeightBold,
        fontSize: FontSize.md,
        color: colorScheme.onPrimary,
      ),
      bodySmallError: (base.bodySmall ?? _fallback).copyWith(
        fontSize: FontSize.sm,
        color: colorScheme.error,
      ),
    );
  }

  @override
  AppTextStyles copyWith({
    TextStyle? displayLargePrimary,
    TextStyle? headlineMediumOnPrimary,
    TextStyle? titleMediumOnPrimary,
    TextStyle? bodyMediumOnPrimary,
    TextStyle? labelLargeOnPrimary,
    TextStyle? bodySmallError,
  }) {
    return AppTextStyles(
      displayLargePrimary: displayLargePrimary ?? this.displayLargePrimary,
      headlineMediumOnPrimary:
          headlineMediumOnPrimary ?? this.headlineMediumOnPrimary,
      titleMediumOnPrimary: titleMediumOnPrimary ?? this.titleMediumOnPrimary,
      bodyMediumOnPrimary: bodyMediumOnPrimary ?? this.bodyMediumOnPrimary,
      labelLargeOnPrimary: labelLargeOnPrimary ?? this.labelLargeOnPrimary,
      bodySmallError: bodySmallError ?? this.bodySmallError,
    );
  }

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) return this;
    return AppTextStyles(
      displayLargePrimary:
          TextStyle.lerp(displayLargePrimary, other.displayLargePrimary, t) ??
          displayLargePrimary,
      headlineMediumOnPrimary:
          TextStyle.lerp(
            headlineMediumOnPrimary,
            other.headlineMediumOnPrimary,
            t,
          ) ??
          headlineMediumOnPrimary,
      titleMediumOnPrimary:
          TextStyle.lerp(titleMediumOnPrimary, other.titleMediumOnPrimary, t) ??
          titleMediumOnPrimary,
      bodyMediumOnPrimary:
          TextStyle.lerp(bodyMediumOnPrimary, other.bodyMediumOnPrimary, t) ??
          bodyMediumOnPrimary,
      labelLargeOnPrimary:
          TextStyle.lerp(labelLargeOnPrimary, other.labelLargeOnPrimary, t) ??
          labelLargeOnPrimary,
      bodySmallError:
          TextStyle.lerp(bodySmallError, other.bodySmallError, t) ??
          bodySmallError,
    );
  }
}
