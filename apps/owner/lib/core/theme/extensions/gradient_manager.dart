import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/semantic_colors.dart';

/// Gradients composed from [ColorScheme], [AppColors], and [SemanticColors].
class GradientManager {
  const GradientManager({required this.colorScheme, required this.appColors});

  final ColorScheme colorScheme;
  final AppColors appColors;

  LinearGradient get splash => LinearGradient(
    colors: [colorScheme.primary, colorScheme.primaryContainer],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  LinearGradient get primary => LinearGradient(
    colors: [colorScheme.primary, colorScheme.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get success => LinearGradient(
    colors: [SemanticColors.success, colorScheme.primary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
