import 'package:flutter/foundation.dart';

import 'chucker_http_log.dart';

/// In-memory session log (newest first).
class ChuckerStore extends ChangeNotifier {
  ChuckerStore({this.maxLogs = 400});

  final int maxLogs;
  final List<ChuckerHttpLog> _logs = [];

  List<ChuckerHttpLog> get logs => List.unmodifiable(_logs);

  int get count => _logs.length;

  ChuckerHttpLog? byId(int id) {
    for (final e in _logs) {
      if (e.id == id) return e;
    }
    return null;
  }

  void add(ChuckerHttpLog log) {
    _logs.insert(0, log);
    while (_logs.length > maxLogs) {
      _logs.removeLast();
    }
    notifyListeners();
  }

  void touch(int id) {
    if (_logs.any((e) => e.id == id)) {
      notifyListeners();
    }
  }

  void clear() {
    _logs.clear();
    notifyListeners();
  }
}
