import 'package:flutter/material.dart';

import 'spacing.dart';

/// Ready-made [EdgeInsets] using [AppSpacing].
class AppPaddings {
  AppPaddings._();

  static EdgeInsets get allXs => EdgeInsets.all(AppSpacing.xs);
  static EdgeInsets get allSm => EdgeInsets.all(AppSpacing.sm);
  static EdgeInsets get allMd => EdgeInsets.all(AppSpacing.md);
  static EdgeInsets get allLg => EdgeInsets.all(AppSpacing.lg);
  static EdgeInsets get allXl => EdgeInsets.all(AppSpacing.xl);
  static EdgeInsets get allXxl => EdgeInsets.all(AppSpacing.xxl);
  static EdgeInsets get allXxxl => EdgeInsets.all(AppSpacing.xxxl);

  static EdgeInsets get horizontalXs =>
      EdgeInsets.symmetric(horizontal: AppSpacing.xs);
  static EdgeInsets get horizontalSm =>
      EdgeInsets.symmetric(horizontal: AppSpacing.sm);
  static EdgeInsets get horizontalMd =>
      EdgeInsets.symmetric(horizontal: AppSpacing.md);
  static EdgeInsets get horizontalLg =>
      EdgeInsets.symmetric(horizontal: AppSpacing.lg);
  static EdgeInsets get horizontalXl =>
      EdgeInsets.symmetric(horizontal: AppSpacing.xl);
  static EdgeInsets get horizontalXxl =>
      EdgeInsets.symmetric(horizontal: AppSpacing.xxl);

  static EdgeInsets get verticalXs =>
      EdgeInsets.symmetric(vertical: AppSpacing.xs);
  static EdgeInsets get verticalSm =>
      EdgeInsets.symmetric(vertical: AppSpacing.sm);
  static EdgeInsets get verticalMd =>
      EdgeInsets.symmetric(vertical: AppSpacing.md);
  static EdgeInsets get verticalLg =>
      EdgeInsets.symmetric(vertical: AppSpacing.lg);
  static EdgeInsets get verticalXl =>
      EdgeInsets.symmetric(vertical: AppSpacing.xl);
  static EdgeInsets get verticalXxl =>
      EdgeInsets.symmetric(vertical: AppSpacing.xxl);

  static EdgeInsets all(double value) => EdgeInsets.all(value);

  static EdgeInsets symmetric({double? h, double? v}) =>
      EdgeInsets.symmetric(horizontal: h ?? 0, vertical: v ?? 0);

  static EdgeInsets only({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);

  static EdgeInsets get hMdVSm =>
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm);
  static EdgeInsets get hMdVMd =>
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md);
  static EdgeInsets get hMdVLg =>
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg);
  static EdgeInsets get hLgVMd =>
      EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md);
  static EdgeInsets get hLgVLg =>
      EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg);
  static EdgeInsets get hXlVLg =>
      EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg);

  static EdgeInsets get topXs => EdgeInsets.only(top: AppSpacing.xs);
  static EdgeInsets get topSm => EdgeInsets.only(top: AppSpacing.sm);
  static EdgeInsets get topMd => EdgeInsets.only(top: AppSpacing.md);
  static EdgeInsets get topLg => EdgeInsets.only(top: AppSpacing.lg);
  static EdgeInsets get bottomXs => EdgeInsets.only(bottom: AppSpacing.xs);
  static EdgeInsets get bottomSm => EdgeInsets.only(bottom: AppSpacing.sm);
  static EdgeInsets get bottomMd => EdgeInsets.only(bottom: AppSpacing.md);
  static EdgeInsets get bottomLg => EdgeInsets.only(bottom: AppSpacing.lg);
  static EdgeInsetsDirectional get startXs =>
      EdgeInsetsDirectional.only(start: AppSpacing.xs);
  static EdgeInsetsDirectional get startSm =>
      EdgeInsetsDirectional.only(start: AppSpacing.sm);
  static EdgeInsetsDirectional get startMd =>
      EdgeInsetsDirectional.only(start: AppSpacing.md);
  static EdgeInsetsDirectional get endXs =>
      EdgeInsetsDirectional.only(end: AppSpacing.xs);
  static EdgeInsetsDirectional get endSm =>
      EdgeInsetsDirectional.only(end: AppSpacing.sm);
  static EdgeInsetsDirectional get endMd =>
      EdgeInsetsDirectional.only(end: AppSpacing.md);

  /// Directional padding (RTL-aware). Prefer over raw [EdgeInsetsDirectional.only].
  static EdgeInsetsDirectional directional({
    double start = 0,
    double top = 0,
    double end = 0,
    double bottom = 0,
  }) => EdgeInsetsDirectional.only(
    start: start,
    top: top,
    end: end,
    bottom: bottom,
  );

  static EdgeInsetsDirectional symmetricDirectional({double? h, double? v}) =>
      EdgeInsetsDirectional.symmetric(horizontal: h ?? 0, vertical: v ?? 0);

  static const EdgeInsets zero = EdgeInsets.zero;
}
