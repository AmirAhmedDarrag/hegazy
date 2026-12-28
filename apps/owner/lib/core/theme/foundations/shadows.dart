import 'package:flutter/material.dart';

import '../tokens/elevation_tokens.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get sm => ElevationTokens.sm;
  static List<BoxShadow> get md => ElevationTokens.md;
  static List<BoxShadow> get lg => ElevationTokens.lg;
}
