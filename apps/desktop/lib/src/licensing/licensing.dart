import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hegazy_license_format/hegazy_license_format.dart';

/// Where the licence is kept.
typedef KeptPlace = ({
  Future<String?> Function() read,
  Future<void> Function(String text) write,
});

enum LicenseState { none, running, ended, clockBack }

class LicenseStatus {
  const LicenseStatus(this.state, {this.license, this.daysLeft});
  final LicenseState state;
  final License? license;

  /// Null for ever.
  final int? daysLeft;

  bool get isOpen => state == LicenseState.running;

  /// Close enough to the end to say so.
  bool get endsSoon =>
      isOpen &&
      daysLeft != null &&
      daysLeft! <= (license!.type == LicenseType.trial ? 3 : 7);
}

/// Whether the program opens on this computer. Its time only goes forward: a
/// clock that is set back shuts the program and adds nothing to a licence.
class Licensing extends ChangeNotifier {
  Licensing({
    required this.places,
    required this.keys,
    required this.fingerprint,
    required this.lastRecorded,
    DateTime Function()? clock,
    Duration Function()? running,
  }) : _clock = clock ?? DateTime.now,
       _running = running ?? (Stopwatch()..start()).elapsed0;

  /// More than setting a clock for summer time by hand.
  static const tolerance = Duration(hours: 2);

  final List<KeptPlace> places;
  final Map<String, List<int>> keys;
  final Future<DeviceFingerprint> Function() fingerprint;

  /// When the shop's last operation was recorded.
  final Future<DateTime?> Function() lastRecorded;
  final DateTime Function() _clock;

  /// How long the program has been open, by a clock nobody can set.
  final Duration Function() _running;

  LicenseStatus _status = const LicenseStatus(LicenseState.none);
  LicenseStatus get status => _status;

  DeviceFingerprint? _computer;
  Future<DeviceFingerprint> _thisComputer() async =>
      _computer ??= await fingerprint();
  Future<String> deviceCode() async => (await _thisComputer()).deviceCode;

  var _countedAt = Duration.zero;
  Future<void> _last = Future.value();

  /// One at a time: each reads what is kept, then writes it.
  Future<T> _alone<T>(Future<T> Function() work) {
    final done = _last.then((_) => work());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// Looks again at the licence and the time.
  Future<void> check() => _alone(_check);

  Future<void> _check() async {
    final LicenseStatus now;
    final kept = await _read();
    if (kept == null) {
      now = const LicenseStatus(LicenseState.none);
    } else {
      final clock = _clock().millisecondsSinceEpoch;
      final open = _running();
      final seen = _latest(
        clock,
        kept.seen + (open - _countedAt).inMilliseconds,
      );
      _countedAt = open;
      await _write(kept.text, seen);
      now = _statusOf(kept.license, seen, clock);
    }
    final changed =
        now.state != _status.state ||
        now.daysLeft != _status.daysLeft ||
        now.license?.id != _status.license?.id;
    _status = now;
    if (changed) notifyListeners();
  }

  static int _latest(int a, int b) => a > b ? a : b;

  static LicenseStatus _statusOf(License license, int seen, int clock) {
    if (seen - clock > tolerance.inMilliseconds) {
      return LicenseStatus(LicenseState.clockBack, license: license);
    }
    final end = license.endsAt?.millisecondsSinceEpoch;
    return LicenseStatus(
      end != null && seen >= end ? LicenseState.ended : LicenseState.running,
      license: license,
      daysLeft: end == null
          ? null
          : ((end - seen) / Duration.millisecondsPerDay).ceil(),
    );
  }

  /// Takes a code from the licence app. Throws [LicenseException] and changes
  /// nothing if it is not for here.
  Future<void> activate(String text) => _alone(() async {
    final clean = text.replaceAll(RegExp(r'\s'), '');
    final license = await License.verify(clean, keys);
    if (license.device != (await _thisComputer()).hex) {
      throw const LicenseException(LicenseProblem.otherComputer);
    }
    final kept = await _read();
    final before = kept?.license.issuedAt;
    if (before != null && license.issuedAt.isBefore(before)) {
      throw const LicenseException(LicenseProblem.older);
    }
    var seen = _latest(
      _clock().millisecondsSinceEpoch,
      license.issuedAt.millisecondsSinceEpoch,
    );
    if (kept == null) {
      // What was kept may have been deleted to start the time again.
      final recorded = await lastRecorded();
      seen = _latest(seen, recorded?.millisecondsSinceEpoch ?? 0);
    } else if (license.issuedAt == before) {
      seen = _latest(seen, kept.seen);
    }
    // A newer licence starts the time again, which repairs a clock that was
    // once set ahead by mistake.
    final end = license.endsAt;
    if (end != null && seen >= end.millisecondsSinceEpoch) {
      throw const LicenseException(LicenseProblem.ended);
    }
    _countedAt = _running();
    await _write(clean, seen);
    await _check();
  });

  Future<String> _seal(String text, int seen) async => Hmac(sha256, [
    ...utf8.encode('hegazy-kept/v1'),
    ...(await _thisComputer()).bytes,
  ]).convert(utf8.encode('$seen $text')).toString();

  Future<void> _write(String text, int seen) async {
    final kept = jsonEncode({
      'license': text,
      'seen': seen,
      'seal': await _seal(text, seen),
    });
    var written = 0;
    for (final place in places) {
      try {
        await place.write(kept);
        written++;
      } catch (error) {
        debugPrint('The licence was not kept: $error');
      }
    }
    if (written == 0) throw StateError('The licence could not be kept');
  }

  /// The newest licence of all the places, and the latest time seen with it.
  Future<({License license, String text, int seen})?> _read() async {
    ({License license, String text, int seen})? newest;
    for (final place in places) {
      try {
        if (jsonDecode(await place.read() ?? '')
            case {
              'license': final String text,
              'seen': final int seen,
              'seal': final String seal,
            }
            when seal == await _seal(text, seen)) {
          final license = await License.verify(text, keys);
          final order = newest == null
              ? 1
              : license.issuedAt.compareTo(newest.license.issuedAt);
          if (order > 0 || (order == 0 && seen > newest!.seen)) {
            newest = (license: license, text: text, seen: seen);
          }
        }
      } catch (_) {
        // Missing, edited or from another computer.
      }
    }
    return newest;
  }
}

extension on Stopwatch {
  Duration elapsed0() => elapsed;
}
