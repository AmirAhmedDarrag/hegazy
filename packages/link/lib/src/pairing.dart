import 'dart:convert';

/// Raised when the two sides stop understanding each other.
const linkVersion = 1;

/// What the computer's QR holds. [token] works once, for a few minutes.
class PairingCode {
  /// Where the computer listens: the first of these that is free.
  static const ports = [47815, 47816, 47817, 47818, 47819];

  const PairingCode({
    required this.hosts,
    required this.port,
    required this.fingerprint,
    required this.token,
    this.owner = false,
  });

  /// Throws [FormatException] for any other QR.
  factory PairingCode.decode(String text) {
    final clean = text.trim();
    final owner = clean.startsWith(_ownerStart);
    if (!owner && !clean.startsWith(_start)) {
      throw const FormatException('not ours');
    }
    try {
      final json = jsonDecode(
        utf8.decode(
          base64Url.decode(base64Url.normalize(clean.substring(_start.length))),
        ),
      );
      return PairingCode(
        hosts: [for (final h in json['h'] as List) h as String],
        port: json['p'] as int,
        fingerprint: json['f'] as String,
        token: json['t'] as String,
        owner: owner,
      );
    } on TypeError {
      throw const FormatException('damaged');
    }
  }

  static const _start = 'FNKP1.', _ownerStart = 'FNKO1.';
  static const lifetime = Duration(minutes: 5);

  /// Every address of the computer; the phone finds which one it can reach.
  final List<String> hosts;
  final int port;

  /// SHA-256 of the computer's certificate. Nothing else is trusted.
  final String fingerprint;
  final String token;

  /// Whether it is for the owner's app, not the staff's.
  final bool owner;

  String encode() =>
      '${owner ? _ownerStart : _start}${base64Url.encode(utf8.encode(jsonEncode({'h': hosts, 'p': port, 'f': fingerprint, 't': token}))).replaceAll('=', '')}';
}

/// What a phone keeps to find its computer again and be known by it.
class Pairing {
  const Pairing({
    required this.hosts,
    required this.port,
    required this.fingerprint,
    required this.phoneId,
    required this.secret,
    required this.shop,
    this.color,
  });

  factory Pairing.fromJson(Map<String, Object?> json) => Pairing(
    hosts: [for (final h in json['hosts']! as List) h as String],
    port: json['port']! as int,
    fingerprint: json['fingerprint']! as String,
    phoneId: json['phoneId']! as String,
    secret: json['secret']! as String,
    shop: json['shop']! as String,
    color: json['color'] as int?,
  );

  final List<String> hosts;
  final int port;
  final String fingerprint, phoneId, secret, shop;

  /// The shop's own colour, as ARGB.
  final int? color;

  Pairing at(List<String> hosts, {required String shop, required int? color}) =>
      Pairing(
        hosts: hosts,
        port: port,
        fingerprint: fingerprint,
        phoneId: phoneId,
        secret: secret,
        shop: shop,
        color: color,
      );

  Map<String, Object?> toJson() => {
    'hosts': hosts,
    'port': port,
    'fingerprint': fingerprint,
    'phoneId': phoneId,
    'secret': secret,
    'shop': shop,
    'color': ?color,
  };
}
