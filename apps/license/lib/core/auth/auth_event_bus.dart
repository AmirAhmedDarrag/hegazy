import 'dart:async';
import 'package:injectable/injectable.dart';

/// Injectable event bus for auth-related events (e.g. logout).
///
/// Replaces static [StreamController] so lifecycle is under DI and testable.
@lazySingleton
class AuthEventBus {
  AuthEventBus();

  final _logoutController = StreamController<void>.broadcast();

  Stream<void> get onLogoutRequired => _logoutController.stream;

  void logout() => _logoutController.add(null);
}
