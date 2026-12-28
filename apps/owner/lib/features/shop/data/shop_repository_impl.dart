import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/base/base_repository.dart';
import '../../../core/domain/failure.dart';
import '../../../core/storage/secure_data_storage.dart';
import '../domain/shop_repository.dart';

/// Keeps the pairing and the copy's key in the phone's secure storage.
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
    : _watch = ShopWatch(
        _Store(storage),
        folder,
        address: address,
        keepToWifi: Platform.isAndroid ? _keepToWifi : null,
      );

  static const _network = MethodChannel('shop/network');

  /// `MainActivity` does it. A failure leaves the network as it was.
  static Future<void> _keepToWifi({required bool keep}) async {
    try {
      await _network.invokeMethod<void>('keepToWifi', keep);
    } on PlatformException {
      return;
    }
  }

  /// Where the copy is downloaded from; Google Drive unless a test says else.
  static Uri Function(String file, String? resource)? address;

  /// Where the copy is kept. A test keeps it elsewhere.
  static Future<Directory> Function() folder = _folder;

  final ShopWatch _watch;
  late final _shop = RemoteShop(_watch);

  /// `AppDelegate` and the Android manifest keep it out of the backups.
  static Future<Directory> _folder() async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'shop'),
  ).create(recursive: true);

  @override
  WatchState get state => _watch.state;

  @override
  Stream<WatchState> get states => _watch.states;

  @override
  Future<void> open() => _watch.open();

  @override
  @disposeMethod
  Future<void> close() => _watch.close();

  @override
  Future<void> wake() => _watch.wake();

  @override
  Future<void> refresh() => _watch.refresh();

  @override
  Future<Either<Failure, Unit>> pair(
    String code, {
    required String phoneName,
  }) => _guard(() async {
    await _watch.pair(PairingCode.decode(code), name: phoneName);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> forget() => _guard(() async {
    await _watch.forget();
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
