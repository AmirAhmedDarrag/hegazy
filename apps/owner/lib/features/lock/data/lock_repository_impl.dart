import 'dart:math';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../core/base/base_repository.dart';
import '../../../core/storage/secure_data_storage.dart';
import '../domain/lock_repository.dart';

@LazySingleton(as: LockRepository)
class LockRepositoryImpl extends BaseRepository implements LockRepository {
  LockRepositoryImpl(this._storage);

  final SecureDataStorage _storage;

  static const _pin = 'lock.pin';
  static const _tries = 'lock.tries';

  /// Four digits are soon guessed however slow this is. What protects them is
  /// the phone's secure storage and the wait after wrong ones, so it is light.
  static const _hasher = PasswordHasher(memoryKiB: 1024, iterations: 1);

  static const _free = 5;
  static const _longest = Duration(hours: 1);

  @override
  Future<bool> isSet() async => await _storage.getLink(_pin) != null;

  @override
  Future<void> choose(String pin) async {
    await _storage.setLink(_pin, await _hasher.hash(pin));
    await _storage.setLink(_tries, null);
  }

  @override
  Future<bool> opens(String pin) async {
    final kept = await _storage.getLink(_pin);
    if (kept == null || await wait() > Duration.zero) return false;
    // Counted before it is looked at: closing the app does not take it back.
    final count = (await _wrong()).count + 1;
    final pause = count < _free
        ? Duration.zero
        : Duration(
            seconds: min(30 << min(count - _free, 10), _longest.inSeconds),
          );
    final until = DateTime.now().add(pause).millisecondsSinceEpoch;
    await _storage.setLink(_tries, '$count $until');
    if (!await PasswordHasher.verify(pin, kept)) return false;
    await _storage.setLink(_tries, null);
    return true;
  }

  @override
  Future<Duration> wait() async {
    final left = (await _wrong()).until.difference(DateTime.now());
    // A clock that was turned back does not lock the owner out for days.
    return left.isNegative
        ? Duration.zero
        : left > _longest
        ? _longest
        : left;
  }

  Future<({int count, DateTime until})> _wrong() async {
    final kept = (await _storage.getLink(_tries))?.split(' ');
    return (
      count: int.tryParse(kept?.first ?? '') ?? 0,
      until: DateTime.fromMillisecondsSinceEpoch(
        int.tryParse(kept?.last ?? '') ?? 0,
      ),
    );
  }

  @override
  Future<void> clear() async {
    await _storage.setLink(_pin, null);
    await _storage.setLink(_tries, null);
  }
}
