import 'package:dartz/dartz.dart';

import '../../../core/domain/failure.dart';
import 'customer.dart';

abstract class LicenseRepository {
  /// Whether the signing key is already on this phone.
  Future<Either<Failure, bool>> hasKey();

  /// Reads a key file (or a backup) and seals it again with [newPassword].
  Future<Either<Failure, Unit>> importKey({
    required String file,
    required String filePassword,
    required String newPassword,
  });

  Future<Either<Failure, Unit>> unlock(String password);

  bool get isUnlocked;

  void lock();

  Future<Either<Failure, List<Customer>>> customers();

  Future<Either<Failure, Customer>> issue(LicenseRequest request);

  /// The key and the customers in one text, sealed with the app password.
  Future<Either<Failure, String>> backup();
}
