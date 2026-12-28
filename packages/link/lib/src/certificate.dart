import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:basic_utils/basic_utils.dart';
import 'package:crypto/crypto.dart';

/// The computer's own certificate. Phones trust its fingerprint from the QR,
/// so no public authority and no fixed address are needed.
class ServerCertificate {
  ServerCertificate(this.certificatePem, this.privateKeyPem, {this.port});

  /// Reads the one kept in [file], or makes it. It stays out of the database:
  /// a copy of the shop's data must not be able to pass for the computer.
  static Future<ServerCertificate> keptIn(File file) async {
    try {
      final json = jsonDecode(await file.readAsString());
      return ServerCertificate(
        json['certificate'] as String,
        json['key'] as String,
        port: json['port'] as int?,
      );
    } on PathNotFoundException {
      final made = await make();
      await made.keepIn(file);
      return made;
    }
  }

  static Future<ServerCertificate> make() => Isolate.run(() {
    final pair = CryptoUtils.generateEcKeyPair();
    final key = pair.privateKey as ECPrivateKey;
    final request = X509Utils.generateEccCsrPem(
      {'CN': 'fonkhana-desktop'},
      key,
      pair.publicKey as ECPublicKey,
    );
    return ServerCertificate(
      X509Utils.generateSelfSignedCertificate(
        key,
        request,
        3650,
        serialNumber: '${Random.secure().nextInt(1 << 31) + 1}',
      ),
      CryptoUtils.encodeEcPrivateKeyToPem(key),
    );
  });

  final String certificatePem, privateKeyPem;

  /// Where phones found the computer last.
  final int? port;

  late final fingerprint = sha256
      .convert(
        base64.decode(
          certificatePem.replaceAll(RegExp(r'-----[A-Z ]+-----|\s'), ''),
        ),
      )
      .toString();

  SecurityContext get context => SecurityContext()
    ..useCertificateChainBytes(utf8.encode(certificatePem))
    ..usePrivateKeyBytes(utf8.encode(privateKeyPem));

  ServerCertificate on(int port) =>
      ServerCertificate(certificatePem, privateKeyPem, port: port);

  Future<void> keepIn(File file) async {
    final part = File('${file.path}.part');
    await part.writeAsString(
      jsonEncode({
        'certificate': certificatePem,
        'key': privateKeyPem,
        'port': port,
      }),
      flush: true,
    );
    // Windows keeps the user's folder from other users by itself.
    if (!Platform.isWindows) await Process.run('chmod', ['600', part.path]);
    await part.rename(file.path);
  }
}
