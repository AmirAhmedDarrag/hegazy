import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Begins every licence: `HGZL1.<payload>.<signature>`.
const licensePrefix = 'HGZL1';
const _product = 'hegazy.desktop';

enum LicenseType { trial, month, quarter, year, custom, lifetime }

enum LicenseProblem {
  malformed,

  /// Changed after it was signed, or signed with another key.
  notOurs,
  otherComputer,
  ended,

  /// A newer one is already in use.
  older,

  /// The computer's clock is behind; the code is not used up.
  clockBehind,

  /// The clock was set back under this one: only a newer one opens.
  locked,
}

class LicenseException implements Exception {
  const LicenseException(this.problem);
  final LicenseProblem problem;
  @override
  String toString() => 'LicenseException(${problem.name})';
}

const _malformed = LicenseException(LicenseProblem.malformed);

String encodePart(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

List<int> decodePart(String part) =>
    base64Url.decode(base64Url.normalize(part));

/// `<prefix>.<payload>`, for a signature to cover.
String unsignedPayload(String prefix, Map<String, Object?> payload) =>
    '$prefix.${encodePart(utf8.encode(jsonEncode({'product': _product, ...payload})))}';

/// What [text] says, if one of [keys] signed exactly that under [prefix].
Future<Map<String, Object?>> verifiedPayload(
  String prefix,
  String text,
  Map<String, List<int>> keys,
) async {
  // A long code is often wrapped when it is copied.
  final parts = text.replaceAll(RegExp(r'\s'), '').split('.');
  if (parts.length != 3 || parts[0] != prefix) throw _malformed;
  final Object? payload;
  final List<int> signature;
  try {
    payload = jsonDecode(utf8.decode(decodePart(parts[1])));
    signature = decodePart(parts[2]);
  } on FormatException {
    throw _malformed;
  }
  if (payload is! Map<String, Object?> || signature.length != 64) {
    throw _malformed;
  }
  final key = keys[payload['key']];
  if (key == null ||
      payload['product'] != _product ||
      !await Ed25519().verify(
        utf8.encode('${parts[0]}.${parts[1]}'),
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(key, type: KeyPairType.ed25519),
        ),
      )) {
    throw const LicenseException(LicenseProblem.notOurs);
  }
  return payload;
}

/// What one computer may do, and until when.
class License {
  const License({
    required this.id,
    required this.customer,
    required this.type,
    required this.device,
    required this.issuedAt,
    required this.endsAt,
  });

  final String id, customer;
  final LicenseType type;

  /// The fingerprint of the only computer it works on, in hex.
  final String device;
  final DateTime issuedAt;

  /// Null for ever.
  final DateTime? endsAt;

  /// The text a signature covers.
  String unsigned(String keyId) => unsignedPayload(licensePrefix, {
    'key': keyId,
    'id': id,
    'customer': customer,
    'type': type.name,
    'device': device,
    'issued': issuedAt.millisecondsSinceEpoch,
    'ends': endsAt?.millisecondsSinceEpoch,
  });

  /// The licence in [text], if one of [keys] signed exactly that. Which computer
  /// it is for and its dates are for the caller to check.
  static Future<License> verify(
    String text,
    Map<String, List<int>> keys,
  ) async {
    final payload = await verifiedPayload(licensePrefix, text, keys);
    if (payload case {
      'id': final String id,
      'customer': final String customer,
      'type': final String typeName,
      'device': final String device,
      'issued': final int issued,
      'ends': final int? ends,
    }) {
      final type = LicenseType.values.asNameMap()[typeName];
      // Only one for ever may be without an end.
      if (type != null && (type == LicenseType.lifetime) == (ends == null)) {
        return License(
          id: id,
          customer: customer,
          type: type,
          device: device,
          issuedAt: DateTime.fromMillisecondsSinceEpoch(issued, isUtc: true),
          endsAt: ends == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(ends, isUtc: true),
        );
      }
    }
    throw _malformed;
  }
}
