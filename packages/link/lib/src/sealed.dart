import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';

/// A copy of the shop that may lie where anyone can take it: without its key
/// it says nothing but when it was made.
///
/// `FNKS1` and a line end, the time in 8 bytes, a nonce of 12, then the
/// squeezed database with its seal of 16.
abstract final class Sealed {
  static final _start = ascii.encode('FNKS1\n');
  static const _nonceAt = 14, _bodyAt = 26, _mac = 16;

  /// How much of it [timeOf] needs.
  static const headLength = _nonceAt;

  static String newKey() => base64Url.encode(_random(32));

  static Uint8List _random(int length) {
    final random = Random.secure();
    return Uint8List.fromList([
      for (var i = 0; i < length; i++) random.nextInt(256),
    ]);
  }

  /// Seals the file at [from] into [to].
  static Future<void> seal(File from, File to, String key, DateTime at) {
    final (source, target) = (from.path, to.path);
    return Isolate.run(() async {
      final head = Uint8List(_nonceAt)..setAll(0, _start);
      head.buffer.asByteData().setInt64(6, at.millisecondsSinceEpoch);
      final nonce = _random(12);
      final box = await Chacha20.poly1305Aead().encrypt(
        gzip.encode(File(source).readAsBytesSync()),
        secretKey: SecretKey(base64Url.decode(key)),
        nonce: nonce,
        aad: head,
      );
      final out = BytesBuilder(copy: false)
        ..add(head)
        ..add(nonce)
        ..add(box.cipherText)
        ..add(box.mac.bytes);
      File(target).writeAsBytesSync(out.takeBytes(), flush: true);
    });
  }

  /// When the copy starting with [bytes] was made; null when it is not one.
  static DateTime? timeOf(List<int> bytes) {
    if (bytes.length < headLength) return null;
    for (var i = 0; i < _start.length; i++) {
      if (bytes[i] != _start[i]) return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(
      ByteData.sublistView(Uint8List.fromList(bytes)).getInt64(6),
    );
  }

  /// Writes the database inside [sealed] to [to]. False when [key] is not its
  /// key or it was damaged; nothing is written then.
  static Future<bool> open(Uint8List sealed, File to, String key) {
    if (timeOf(sealed) == null || sealed.length < _bodyAt + _mac) {
      return Future.value(false);
    }
    final target = to.path;
    return Isolate.run(() async {
      final end = sealed.length - _mac;
      try {
        final squeezed = await Chacha20.poly1305Aead().decrypt(
          SecretBox(
            Uint8List.sublistView(sealed, _bodyAt, end),
            nonce: Uint8List.sublistView(sealed, _nonceAt, _bodyAt),
            mac: Mac(Uint8List.sublistView(sealed, end)),
          ),
          secretKey: SecretKey(base64Url.decode(key)),
          aad: Uint8List.sublistView(sealed, 0, _nonceAt),
        );
        File(target).writeAsBytesSync(gzip.decode(squeezed), flush: true);
        return true;
      } on SecretBoxAuthenticationError {
        return false;
      } on FormatException {
        return false;
      }
    });
  }
}

/// What the admin writes down to open the daily copies on another computer.
/// No I, L, O or U, so it is read back as it was written.
abstract final class RecoveryCode {
  static const _letters = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const _length = 32;

  /// 160 random bits, as `ABCD-EFGH-…`.
  static String make() {
    final random = Random.secure();
    return [
      for (var i = 0; i < _length; i++)
        '${i > 0 && i % 4 == 0 ? '-' : ''}${_letters[random.nextInt(32)]}',
    ].join();
  }

  static String _clean(String typed) => typed
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '')
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1');

  /// As [make] writes it.
  static String tidy(String typed) =>
      _clean(typed)
          .replaceAllMapped(RegExp('.{4}(?=.)'), (four) => '${four[0]}-');

  /// The key it stands for; null when it was not typed whole.
  static String? keyOf(String typed) {
    final clean = _clean(typed);
    if (clean.length != _length ||
        clean.split('').any((c) => !_letters.contains(c))) {
      return null;
    }
    // It is random, not chosen, so it needs no slow hash.
    return base64Url.encode(
      sha256.convert(utf8.encode('fonkhana backup $clean')).bytes,
    );
  }
}
