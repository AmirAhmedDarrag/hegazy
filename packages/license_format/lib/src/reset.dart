import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'device_fingerprint.dart';
import 'license.dart';

/// Begins every answer to a forgotten sign-in: `HGZR1.<payload>.<signature>`.
const resetPrefix = 'HGZR1';

/// What the program shows when its admin forgot how to sign in. It stands for
/// one computer and one asking, so an answer works there and only once.
abstract final class ResetRequest {
  /// Keeps it from being taken for a device code.
  static const _mark = 'R-';

  static List<int> of(DeviceFingerprint computer, String once) => sha256
      .convert(utf8.encode('hegazy-reset/v1\n${computer.hex}\n$once'))
      .bytes;

  static String encode(List<int> request) =>
      '$_mark${DeviceCode.encode(request)}';

  /// Throws [FormatException] when it is not all there.
  static List<int> decode(String text) {
    final clean = text.trim().toUpperCase();
    if (!clean.startsWith(_mark)) {
      throw const FormatException('Not a request');
    }
    return DeviceCode.decode(clean.substring(_mark.length));
  }
}

abstract final class ResetAnswer {
  /// The text a signature covers.
  static String unsigned(List<int> request, String keyId) => unsignedPayload(
    resetPrefix,
    {'key': keyId, 'request': encodePart(request)},
  );

  /// Throws [LicenseException] unless one of [keys] signed this for [request].
  static Future<void> verify(
    String text,
    List<int> request,
    Map<String, List<int>> keys,
  ) async {
    final payload = await verifiedPayload(resetPrefix, text, keys);
    if (payload['request'] != encodePart(request)) {
      throw const LicenseException(LicenseProblem.otherComputer);
    }
  }
}
