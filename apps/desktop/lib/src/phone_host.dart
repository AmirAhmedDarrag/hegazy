import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/server.dart';

/// Keeps the program reachable by the shop's phones while it is open.
class PhoneHost extends ChangeNotifier {
  PhoneHost(this._kept, {required this.isOpen, this.remote, this.onSend});

  /// The computer's certificate, and where phones last found it.
  final File _kept;
  final bool Function() isOpen;

  /// Where the owner's phone finds the shop from outside.
  final Map<String, Object?>? Function()? remote;

  /// A phone asked that what is new goes to the owner now.
  final void Function()? onSend;

  PhoneServer? _server;
  Future<void> _work = Future.value();

  /// Null while phones cannot connect.
  PhoneServer? get server => _server;

  /// Whether the last try to listen failed.
  bool get failed => _failed;
  var _failed = false;
  var _gone = false;

  /// One at a time, in the order asked: a restore stops it and starts it on
  /// another database.
  Future<void> _then(Future<void> Function() work) =>
      _work = _work.then((_) => work());

  Future<void> start(FonkhanaDatabase db, UserBook users) => _then(() async {
    try {
      final certificate = await ServerCertificate.keptIn(_kept);
      final server = PhoneServer(
        db,
        users: users,
        certificate: certificate,
        isOpen: isOpen,
        remote: remote,
        onSend: onSend,
      );
      await server.start();
      // Another program may hold it today; tomorrow it is asked for again.
      if (certificate.port == null) {
        await certificate.on(server.port).keepIn(_kept);
      }
      _server = server;
      _failed = false;
    } catch (error) {
      debugPrint('Phones cannot connect: $error');
      _failed = true;
    }
    if (!_gone) notifyListeners();
  });

  Future<void> stop() => _then(() async {
    final server = _server;
    _server = null;
    if (!_gone) notifyListeners();
    await server?.stop();
  });

  void remoteChanged() => _server?.remoteChanged();

  void licenseChanged() => _server?.licenseChanged();

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}
