import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../theme/theme_context.dart';
import '../theme/tokens/semantic_colors.dart';
import '../utils/app_context.dart';
import '../widgets/overlays/toast/toast_overlay.dart';

/// Manages toast overlay layer. Uses [AppContext] overlay — not BuildContext.
@lazySingleton
class ToastManager {
  OverlayEntry? _currentEntry;
  final List<_ToastRequest> _queue = [];

  void show(String message, {bool autoDismiss = true}) => _enqueue(
    message,
    color: ThemeContext.colorScheme.secondary,
    icon: Icons.info_outline,
    autoDismiss: autoDismiss,
  );

  void showSuccess(String message, {bool autoDismiss = true}) => _enqueue(
    message,
    color: SemanticColors.success,
    icon: Icons.check_circle_outline,
    autoDismiss: autoDismiss,
  );

  void showError(String message, {bool autoDismiss = true}) => _enqueue(
    message,
    color: ThemeContext.colorScheme.error,
    icon: Icons.error_outline,
    autoDismiss: autoDismiss,
  );

  void _enqueue(
    String message, {
    required Color color,
    required IconData icon,
    bool autoDismiss = true,
  }) {
    _queue.add(
      _ToastRequest(
        message: message,
        color: color,
        icon: icon,
        autoDismiss: autoDismiss,
      ),
    );
    _processQueue();
  }

  void _processQueue() {
    if (_queue.isEmpty || _currentEntry != null) return;

    final overlay = AppContext.navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    final req = _queue.removeAt(0);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => ToastOverlay(
        message: req.message,
        color: req.color,
        icon: req.icon,
        autoDismiss: req.autoDismiss,
        onDismiss: () {
          _removeEntry(entry);
          _currentEntry = null;
          _processQueue();
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
  }

  void _removeEntry(OverlayEntry entry) {
    try {
      entry.remove();
    } catch (_) {}
  }
}

class _ToastRequest {
  _ToastRequest({
    required this.message,
    required this.color,
    required this.icon,
    this.autoDismiss = true,
  });
  final String message;
  final Color color;
  final IconData icon;
  final bool autoDismiss;
}
