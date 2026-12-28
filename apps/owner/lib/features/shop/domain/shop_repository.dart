import 'package:dartz/dartz.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../core/domain/failure.dart';

/// The shop, to look at: from its computer when that is reached, and else from
/// the newest copy.
abstract interface class ShopRepository {
  WatchState get state;
  Stream<WatchState> get states;

  Future<void> open();
  Future<void> close();

  /// The app is in front again.
  Future<void> wake();

  /// Looks for a newer copy now.
  Future<void> refresh();

  Future<Either<Failure, Unit>> pair(String code, {required String phoneName});

  /// Leaves the shop, and removes what the phone kept of it.
  Future<Either<Failure, Unit>> forget();

  /// Asks one thing.
  Future<Either<Failure, T>> run<T>(Future<T> Function(RemoteShop shop) what);

  /// Follows something, again after every change and from wherever it comes.
  Stream<Either<Failure, T>> watch<T>(Stream<T> Function(RemoteShop shop) what);
}
