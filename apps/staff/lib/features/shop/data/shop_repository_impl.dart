import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../../core/base/base_repository.dart';
import '../../../core/domain/failure.dart';
import '../../../core/storage/secure_data_storage.dart';
import '../domain/shop_repository.dart';

/// Keeps what the connection needs in the phone's secure storage.
class _Store implements LinkStore {
  _Store(this._storage);

  final SecureDataStorage _storage;

  @override
  Future<String?> read(String key) => _storage.getLink(key);

  @override
  Future<void> write(String key, String? value) => _storage.setLink(key, value);
}

@LazySingleton(as: ShopRepository)
class ShopRepositoryImpl extends BaseRepository implements ShopRepository {
  ShopRepositoryImpl(SecureDataStorage storage)
    : _link = ShopLink(_Store(storage)) {
    _link.settled.listen(tell);
  }

  final ShopLink _link;
  late final _shop = RemoteShop(_link);
  final _settled = StreamController<Settled>.broadcast();

  @override
  LinkState get state => _link.state;

  @override
  Stream<LinkState> get states => _link.states;

  @override
  Stream<Settled> get settled => _settled.stream;

  @override
  void tell(Settled settled) => _settled.add(settled);

  @override
  Future<void> open() => _link.open();

  @override
  @disposeMethod
  Future<void> close() => _link.close();

  @override
  Future<void> wake() => _link.wake();

  @override
  Future<Either<Failure, Unit>> pair(
    String code, {
    required String phoneName,
  }) => _guard(() async {
    await _link.pair(PairingCode.decode(code), name: phoneName);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> forget() => _guard(() async {
    await _link.forget();
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> signIn(String username, String password) =>
      _guard(() async {
        await _link.signIn(username, password);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(() async {
    await _link.signOut();
    return unit;
  });

  @override
  Future<Either<Failure, T>> run<T>(Future<T> Function(RemoteShop) what) =>
      _guard(() => what(_shop));

  @override
  Stream<Either<Failure, T>> watch<T>(Stream<T> Function(RemoteShop) what) =>
      what(_shop).transform(
        StreamTransformer.fromHandlers(
          handleData: (now, out) => out.add(Right(now)),
          handleError: (e, _, out) => out.add(Left(ShopFailure(e))),
        ),
      );

  /// The shop's own refusals keep what they say.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } catch (e) {
      return Left(ShopFailure(e));
    }
  }
}
