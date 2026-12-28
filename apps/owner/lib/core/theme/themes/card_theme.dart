import 'package:flutter/material.dart';

import '../foundations/foundations.dart';
import '../tokens/colors.dart';

/// Builds [CardThemeData] for [ThemeData.cardTheme].
class AppThemeCard {
  AppThemeCard._();

  static CardThemeData build(ColorScheme colorScheme, AppColors appColors) {
    return CardThemeData(
      elevation: 0,
      color: Color.alphaBlend(
        appColors.disabled.withValues(alpha: 0.08),
        colorScheme.surface,
      ),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
    );
  }
}
