import 'package:dartz/dartz.dart';

import '../../../core/domain/failure.dart';
import 'customer.dart';

abstract class LicenseRepository {
  /// Whether the signing key is already on this phone.
  Future<Either<Failure, bool>> hasKey();

  /// Reads a key file (or a backup) and seals it again with [newPassword]. The
  /// key already here may be sealed again this way, and the customers stay.
  Future<Either<Failure, Unit>> importKey({
    required String file,
    required String filePassword,
    required String newPassword,
  });

  Future<Either<Failure, Unit>> unlock(String password);

  bool get isUnlocked;

  void lock();

  Future<Either<Failure, List<Customer>>> customers();

  /// After a license was issued, whichever screen did it.
  Stream<void> get changes;

  Future<Either<Failure, Customer>> issue(LicenseRequest request);

  /// Answers the request of an admin who forgot how to sign in.
  Future<Either<Failure, String>> answerReset(String request);

  /// The key and the customers in one text, sealed with the app password.
  Future<Either<Failure, String>> backup();
}
