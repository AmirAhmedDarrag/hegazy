import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Argon2id password hashes, stored as `argon2id$memory$iterations$salt$hash`,
/// so the cost can be raised later while old passwords keep working.
class PasswordHasher {
  const PasswordHasher({this.memoryKiB = 19456, this.iterations = 2});

  final int memoryKiB, iterations;

  Future<String> hash(String password) async {
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    final digest = await _derive(password, salt, memoryKiB, iterations);
    return [
      'argon2id',
      memoryKiB,
      iterations,
      base64.encode(salt),
      base64.encode(digest),
    ].join(r'$');
  }

  static Future<bool> verify(String password, String stored) async {
    final parts = stored.split(r'$');
    if (parts.length != 5 || parts.first != 'argon2id') return false;
    final expected = base64.decode(parts[4]);
    final actual = await _derive(
      password,
      base64.decode(parts[3]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    if (actual.length != expected.length) return false;
    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ expected[i];
    }
    return difference == 0;
  }

  // On its own isolate: it is slow on purpose, and the screen must not freeze.
  static Future<List<int>> _derive(
    String password,
    List<int> salt,
    int memory,
    int iterations,
  ) => Isolate.run(() async {
    final key = await Argon2id(
      memory: memory,
      iterations: iterations,
      parallelism: 1,
      hashLength: 32,
    ).deriveKeyFromPassword(password: password, nonce: salt);
    return key.extractBytes();
  });
}
