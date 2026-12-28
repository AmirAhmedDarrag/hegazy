import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:injectable/injectable.dart';

import '../../../core/base/base_repository.dart';
import '../../../core/domain/failure.dart';
import '../../../core/storage/secure_data_storage.dart';
import '../domain/customer.dart';
import '../domain/license_repository.dart';
import 'signing_key.dart';

@LazySingleton(as: LicenseRepository)
class LicenseRepositoryImpl extends BaseRepository
    implements LicenseRepository {
  LicenseRepositoryImpl(this._storage);

  static const _format = 'HGZKEY1';

  final SecureDataStorage _storage;

  /// Both only while the app is unlocked.
  SigningKey? _key;
  String? _password;

  @override
  bool get isUnlocked => _key != null;

  @override
  void lock() {
    _key = null;
    _password = null;
  }

  @override
  Future<Either<Failure, bool>> hasKey() =>
      execute(() async => await _storage.getSigningKey() != null);

  @override
  Future<Either<Failure, Unit>> importKey({
    required String file,
    required String filePassword,
    required String newPassword,
  }) => execute(() async {
    final content = _readFile(file);
    final kept = await _storage.getSigningKey();
    if (kept != null && _readFile(kept)['key'] != content['key']) {
      throw const LocalException(LocalProblem.keyExists);
    }
    final seed = await _open(
      content['seed']! as Map<String, Object?>,
      filePassword,
    );
    final key = await SigningKey.fromSeed(seed);
    if (key.id != content['key']) {
      throw const LocalException(LocalProblem.badKeyFile);
    }
    final customers = content['customers'];
    // Those on the phone are newer than any backup.
    if (customers is Map<String, Object?> &&
        await _storage.getCustomers() == null) {
      final text = utf8.decode(await _open(customers, filePassword));
      await _decode(text, key);
      await _storage.setCustomers(text);
    }
    await _storage.setSigningKey(jsonEncode(await _fileOf(key, newPassword)));
    _key = key;
    _password = newPassword;
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> unlock(String password) => execute(() async {
    final content = _readFile(await _storage.getSigningKey() ?? '');
    _key = await SigningKey.fromSeed(
      await _open(content['seed']! as Map<String, Object?>, password),
    );
    _password = password;
    return unit;
  });

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Either<Failure, List<Customer>>> customers() =>
      execute(() => _customers(_unlocked));

  @override
  Future<Either<Failure, Customer>> issue(LicenseRequest request) =>
      execute(() async {
        final key = _unlocked;
        final String device;
        try {
          device = DeviceCode.toFingerprintHex(request.deviceCode);
        } on FormatException {
          throw const LocalException(LocalProblem.badDeviceCode);
        }
        final all = await _customers(key);
        final old = request.customerId == null
            ? null
            : all.firstWhere((c) => c.id == request.customerId);
        // Whole milliseconds, as they are written in the license.
        var now = DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
          isUtc: true,
        );
        // The program refuses a license older than the one it has.
        final before = old?.current?.issuedAt;
        if (before != null && !now.isAfter(before)) {
          now = before.add(const Duration(milliseconds: 1));
        }
        final endsAt = endOf(request, now, old?.current);
        if (endsAt != null && !endsAt.isAfter(now)) {
          throw const LocalException(LocalProblem.badEnd);
        }
        final license = License(
          id: _newId(),
          customer: request.name.trim(),
          type: request.type,
          device: device,
          issuedAt: now,
          endsAt: endsAt,
        );
        final customer = Customer(
          id: old?.id ?? _newId(),
          name: request.name.trim(),
          phone: request.phone.trim(),
          licenses: [
            IssuedLicense(license: license, code: await key.sign(license)),
            ...?old?.licenses,
          ],
        );
        await _storage.setCustomers(
          _encode([
            customer,
            for (final c in all)
              if (c.id != customer.id) c,
          ]),
        );
        _changes.add(null);
        return customer;
      });

  @override
  Future<Either<Failure, String>> answerReset(String request) =>
      execute(() async {
        final key = _unlocked;
        final List<int> asked;
        try {
          asked = ResetRequest.decode(request);
        } on FormatException {
          throw const LocalException(LocalProblem.badResetRequest);
        }
        return key.signReset(asked);
      });

  @override
  Future<Either<Failure, String>> backup() => execute(() async {
    final password = _password;
    final content = await _fileOf(_unlocked, password!);
    final customers = await _storage.getCustomers();
    if (customers != null) {
      content['customers'] = await seal(utf8.encode(customers), password);
    }
    return jsonEncode(content);
  });

  /// What is left of a running license is kept when a period is added to it.
  static DateTime? endOf(LicenseRequest request, DateTime now, License? old) {
    final oldEnd = old?.endsAt;
    final from = oldEnd != null && oldEnd.isAfter(now) ? oldEnd : now;
    return switch (request.type) {
      LicenseType.trial => now.add(Duration(days: request.trialDays)),
      LicenseType.month => _monthsAfter(from, 1),
      LicenseType.quarter => _monthsAfter(from, 3),
      LicenseType.year => _monthsAfter(from, 12),
      LicenseType.custom => switch (request.endsOn) {
        // Until that day is over.
        final day? => DateTime(day.year, day.month, day.day + 1).toUtc(),
        null => throw const LocalException(LocalProblem.badEnd),
      },
      LicenseType.lifetime => null,
    };
  }

  /// 31 January and a month is the end of February.
  static DateTime _monthsAfter(DateTime from, int months) {
    final last = DateTime.utc(from.year, from.month + months + 1, 0).day;
    return DateTime.utc(
      from.year,
      from.month + months,
      min(from.day, last),
      from.hour,
      from.minute,
    );
  }

  SigningKey get _unlocked =>
      _key ?? (throw const LocalException(LocalProblem.locked));

  static String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }

  static Future<Map<String, Object?>> _fileOf(
    SigningKey key,
    String password,
  ) async => {
    'format': _format,
    'key': key.id,
    'seed': await seal(await key.seed, password),
  };

  /// A new key as a file, for the first phone.
  static Future<String> newKeyFile(SigningKey key, String password) async =>
      jsonEncode(await _fileOf(key, password));

  static Map<String, Object?> _readFile(String text) {
    try {
      // A phone's keyboard may curl the quotes.
      final straight = text.replaceAll(RegExp('[“”]'), '"');
      if (jsonDecode(straight) case final Map<String, Object?> content
          when content['format'] == _format &&
              content['seed'] is Map<String, Object?>) {
        return content;
      }
    } on FormatException {
      // Said below.
    }
    throw const LocalException(LocalProblem.badKeyFile);
  }

  static Future<List<int>> _open(
    Map<String, Object?> sealed,
    String password,
  ) async {
    try {
      return await unseal(sealed, password);
    } on WrongPasswordException {
      throw const LocalException(LocalProblem.wrongPassword);
    }
  }

  Future<List<Customer>> _customers(SigningKey key) async =>
      _decode(await _storage.getCustomers() ?? '[]', key);

  static String _encode(List<Customer> all) => jsonEncode([
    for (final c in all)
      {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'codes': [for (final l in c.licenses) l.code],
      },
  ]);

  /// The codes hold everything else about a license.
  static Future<List<Customer>> _decode(String text, SigningKey key) async {
    final keys = {key.id: key.publicKey};
    return [
      for (final row in (jsonDecode(text) as List).cast<Map<String, Object?>>())
        Customer(
          id: row['id']! as String,
          name: row['name']! as String,
          phone: row['phone']! as String,
          licenses: [
            for (final code in (row['codes']! as List).cast<String>())
              IssuedLicense(
                license: await License.verify(code, keys),
                code: code,
              ),
          ],
        ),
    ];
  }
}
