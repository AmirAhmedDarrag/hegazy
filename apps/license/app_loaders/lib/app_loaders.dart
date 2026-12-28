/// Local loading widgets shared by the app and path packages.
library;

import 'package:flutter/widgets.dart';

import 'src/three_arched_circle_loader.dart';

/// App-wide loader entry points. Default indicator matches the former
/// [LoadingAnimationWidget.threeArchedCircle] behavior.
abstract final class AppLoaders {
  AppLoaders._();

  static Widget threeArchedCircle({
    required Color color,
    required double size,
    Key? key,
  }) => ThreeArchedCircleLoader(key: key, color: color, size: size);
}
