import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../utils/app_context.dart';

import '../localization/app_l10n.dart';
import '../widgets/overlays/dialogs/confirmation_dialog.dart';
import '../widgets/overlays/dialogs/error_dialog.dart';
import '../widgets/overlays/dialogs/success_dialog.dart';
import '../widgets/overlays/sheets/confirmation_sheet.dart';
import '../widgets/overlays/sheets/info_sheet.dart';
import '../widgets/overlays/sheets/success_sheet.dart';

/// Injectable overlay manager — dialogs & sheets from anywhere.
///
/// Uses [AppContext.navigatorKey] (not BuildContext) to avoid context-destroyed
/// issues. Similar to GetX: dialog, bottomSheet with full options.
///
/// Pre-built dialogs/sheets are only available when the brick includes
/// `need_sheets_dialogs`.
@lazySingleton
class OverlayManager {
  /// Uses navigatorKey.currentContext — safer than widget BuildContext.
  BuildContext? get _context => AppContext.navigatorKey.currentContext;

  /// Shows a dialog and returns result when it pops.
  ///
  /// Options (GetX-style): barrierDismissible, barrierColor.
  Future<T?> dialog<T>({
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) async {
    final ctx = _context;
    if (ctx == null) return null;
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      builder: builder,
    );
  }

  /// Shows a modal bottom sheet and returns result when it pops.
  ///
  /// Options (GetX-style): isDismissible, enableDrag, isScrollControlled,
  /// backgroundColor.
  Future<T?> bottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool isDismissible = true,
    bool enableDrag = true,
    bool isScrollControlled = false,
    Color? backgroundColor,
  }) async {
    final ctx = _context;
    if (ctx == null) return null;
    return showModalBottomSheet<T>(
      context: ctx,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      backgroundColor: backgroundColor ?? Colors.transparent,
      builder: builder,
    );
  }

  // ─── Pre-built dialogs ────────────────────────────────────────────────

  Future<void> successDialog({
    String? title,
    String? message,
    String? okText,
  }) => dialog<void>(
    builder: (ctx) => SuccessDialog(
      title: title,
      message: message,
      okText: okText ?? l10n.ok,
    ),
  );

  Future<void> errorDialog({
    String? title,
    required String message,
    String? okText,
  }) => dialog<void>(
    builder: (ctx) =>
        ErrorDialog(title: title, message: message, okText: okText ?? l10n.ok),
  );

  Future<bool?> confirmationDialog({
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    bool barrierDismissible = true,
  }) => dialog<bool>(
    barrierDismissible: barrierDismissible,
    builder: (ctx) => ConfirmationDialog(
      title: title,
      message: message,
      confirmText: confirmText ?? l10n.confirm,
      cancelText: cancelText ?? l10n.cancel,
    ),
  );

  // ─── Pre-built sheets ─────────────────────────────────────────────────

  Future<void> infoSheet({
    String? title,
    String? message,
    String? okText,
    bool isDismissible = true,
    bool isScrollControlled = true,
    bool enableDrag = true,
    Color? backgroundColor,
  }) => bottomSheet<void>(
    isDismissible: isDismissible,
    isScrollControlled: isScrollControlled,
    enableDrag: enableDrag,
    backgroundColor: backgroundColor,
    builder: (ctx) =>
        InfoSheet(title: title, message: message, okText: okText ?? l10n.ok),
  );

  Future<bool?> confirmationSheet({
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
  }) => bottomSheet<bool>(
    isDismissible: isDismissible,
    isScrollControlled: true,
    enableDrag: enableDrag,
    backgroundColor: backgroundColor,
    builder: (ctx) => ConfirmationSheet(
      title: title,
      message: message,
      confirmText: confirmText ?? l10n.confirm,
      cancelText: cancelText ?? l10n.cancel,
    ),
  );

  Future<void> successSheet({
    String? title,
    String? message,
    String? okText,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
  }) => bottomSheet<void>(
    isDismissible: isDismissible,
    isScrollControlled: true,
    enableDrag: enableDrag,
    backgroundColor: backgroundColor,
    builder: (ctx) =>
        SuccessSheet(title: title, message: message, okText: okText ?? l10n.ok),
  );
}
