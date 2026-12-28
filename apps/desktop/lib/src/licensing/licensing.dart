import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';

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
/// clock that is set back shuts the program until a newer licence, even after
/// the clock is put right.
class Licensing extends ChangeNotifier {
  Licensing({
    required this.places,
    required this.keys,
    required this.fingerprint,
    required this.lastRecorded,
    this.resetPlace,
    DateTime Function()? clock,
    Duration Function()? running,
  }) : _clock = clock ?? DateTime.now,
       _running = running ?? (Stopwatch()..start()).elapsed0;

  /// More than setting a clock for summer time by hand.
  static const tolerance = Duration(hours: 2);

  final List<KeptPlace> places;
  final Map<String, List<int>> keys;

  /// Keeps an asking for a new sign-in until it is answered, though the program
  /// closes in between. Null keeps it only while the program is open.
  final KeptPlace? resetPlace;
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

  String? _once;

  Future<List<int>> _request() async {
    if (_once == null) {
      final kept = (await resetPlace?.read())?.trim() ?? '';
      _once = kept.isEmpty ? await _askAgain() : kept;
    }
    return ResetRequest.of(await _thisComputer(), _once!);
  }

  Future<String> _askAgain() async {
    final random = Random.secure();
    final once = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await resetPlace?.write(once);
    return _once = once;
  }

  /// What the admin sends when they forgot how to sign in.
  Future<String> resetRequest() async => ResetRequest.encode(await _request());

  /// Throws [LicenseException] unless [answer] is for this very request.
  Future<void> checkReset(String answer) async =>
      ResetAnswer.verify(answer, await _request(), keys);

  /// The answer was used, and must not work again.
  Future<void> resetUsed() async => _askAgain();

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
      final locked = kept.locked || _isBehind(clock, seen);
      await _write(kept.text, seen, locked: locked);
      now = _statusOf(kept.license, seen, locked: locked);
    }
    final changed =
        now.state != _status.state ||
        now.daysLeft != _status.daysLeft ||
        now.license?.id != _status.license?.id;
    _status = now;
    if (changed) notifyListeners();
  }

  static int _latest(int a, int b) => a > b ? a : b;

  static bool _isBehind(int clock, int seen) =>
      seen - clock > tolerance.inMilliseconds;

  static LicenseStatus _statusOf(
    License license,
    int seen, {
    required bool locked,
  }) {
    if (locked) {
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
    final again = license.issuedAt == before;
    if (again && kept!.locked) {
      throw const LicenseException(LicenseProblem.locked);
    }
    final clock = _clock().millisecondsSinceEpoch;
    var seen = _latest(clock, license.issuedAt.millisecondsSinceEpoch);
    if (kept == null) {
      // What was kept may have been deleted to start the time again.
      final recorded = await lastRecorded();
      seen = _latest(seen, recorded?.millisecondsSinceEpoch ?? 0);
    } else if (again) {
      seen = _latest(seen, kept.seen);
    }
    // A newer licence starts the time again, which repairs a clock that was
    // once set ahead by mistake.
    final end = license.endsAt;
    if (end != null && seen >= end.millisecondsSinceEpoch) {
      throw const LicenseException(LicenseProblem.ended);
    }
    // Before anything is kept, or a new licence would be locked at once.
    if (_isBehind(clock, seen)) {
      throw const LicenseException(LicenseProblem.clockBehind);
    }
    _countedAt = _running();
    await _write(clean, seen, locked: false);
    await _check();
  });

  Future<String> _seal(String text, int seen, bool locked) async => Hmac(
    sha256,
    [...utf8.encode('hegazy-kept/v1'), ...(await _thisComputer()).bytes],
  ).convert(utf8.encode('$seen $locked $text')).toString();

  Future<void> _write(String text, int seen, {required bool locked}) async {
    final kept = jsonEncode({
      'license': text,
      'seen': seen,
      'locked': locked,
      'seal': await _seal(text, seen, locked),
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

  /// The newest licence of all the places, the latest time seen with it, and
  /// whether any of them locked it.
  Future<({License license, String text, int seen, bool locked})?>
  _read() async {
    ({License license, String text, int seen, bool locked})? newest;
    for (final place in places) {
      try {
        if (jsonDecode(await place.read() ?? '')
            case {
              'license': final String text,
              'seen': final int seen,
              'locked': final bool locked,
              'seal': final String seal,
            }
            when seal == await _seal(text, seen, locked)) {
          final license = await License.verify(text, keys);
          final order = newest == null
              ? 1
              : license.issuedAt.compareTo(newest.license.issuedAt);
          if (order > 0) {
            newest = (license: license, text: text, seen: seen, locked: locked);
          } else if (order == 0) {
            newest = (
              license: license,
              text: text,
              seen: _latest(seen, newest!.seen),
              locked: locked || newest.locked,
            );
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
