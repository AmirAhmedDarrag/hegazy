import 'package:dartz/dartz.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../core/domain/failure.dart';

/// The shop, as its computer has it. Nothing of it is kept on the phone.
abstract interface class ShopRepository {
  LinkState get state;
  Stream<LinkState> get states;

  /// What became of operations whose answer was lost.
  Stream<Settled> get settled;

  /// Says it to whoever is there, for a screen that was left meanwhile.
  void tell(Settled settled);

  Future<void> open();
  Future<void> close();
  Future<void> wake();
  Future<Either<Failure, Unit>> pair(String code, {required String phoneName});
  Future<Either<Failure, Unit>> forget();
  Future<Either<Failure, Unit>> signIn(String username, String password);
  Future<Either<Failure, Unit>> signOut();

  /// Asks or records one thing.
  Future<Either<Failure, T>> run<T>(Future<T> Function(RemoteShop shop) what);

  /// Follows something, again after every change on the computer.
  Stream<Either<Failure, T>> watch<T>(Stream<T> Function(RemoteShop shop) what);
}
