import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';

/// The only code anywhere that can make a license. It must never move into a
/// package that the shop's program uses.

class WrongPasswordException implements Exception {
  const WrongPasswordException();
}

List<int> _random(int length) {
  final random = Random.secure();
  return List.generate(length, (_) => random.nextInt(256));
}

Future<SecretKey> _derive(String password, List<int> salt) => Isolate.run(
  () => Argon2id(
    memory: 19456,
    iterations: 3,
    parallelism: 1,
    hashLength: 32,
  ).deriveKeyFromPassword(password: password, nonce: salt),
);

/// AES-256-GCM under a key derived from [password].
Future<Map<String, Object?>> seal(List<int> clear, String password) async {
  final salt = _random(16);
  final box = await AesGcm.with256bits().encrypt(
    clear,
    secretKey: await _derive(password, salt),
  );
  return {
    'salt': base64.encode(salt),
    'box': base64.encode(box.concatenation()),
  };
}

Future<List<int>> unseal(Map<String, Object?> sealed, String password) async {
  try {
    return await AesGcm.with256bits().decrypt(
      SecretBox.fromConcatenation(
        base64.decode(sealed['box']! as String),
        nonceLength: 12,
        macLength: 16,
      ),
      secretKey: await _derive(
        password,
        base64.decode(sealed['salt']! as String),
      ),
    );
  } on SecretBoxAuthenticationError {
    throw const WrongPasswordException();
  }
}

class SigningKey {
  const SigningKey(this.id, this.publicKey, this._pair);

  final String id;
  final List<int> publicKey;
  final SimpleKeyPair _pair;

  static Future<SigningKey> fromSeed(List<int> seed) async {
    final pair = await Ed25519().newKeyPairFromSeed(seed);
    final publicKey = (await pair.extractPublicKey()).bytes;
    return SigningKey(
      'k${encodePart(publicKey).substring(0, 8)}',
      publicKey,
      pair,
    );
  }

  static Future<SigningKey> create() => fromSeed(_random(32));

  Future<List<int>> get seed => _pair.extractPrivateKeyBytes();

  /// What the shop's program is built with. It cannot sign.
  String get publicText => '$id:${encodePart(publicKey)}';

  Future<String> sign(License license) => _sign(license.unsigned(id));

  Future<String> signReset(List<int> request) =>
      _sign(ResetAnswer.unsigned(request, id));

  Future<String> _sign(String text) async {
    final signature = await Ed25519().sign(utf8.encode(text), keyPair: _pair);
    return '$text.${encodePart(signature.bytes)}';
  }
}
