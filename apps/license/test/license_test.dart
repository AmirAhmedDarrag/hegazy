import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_license/core/domain/failure.dart';
import 'package:fonkhana_license/core/storage/secure_data_storage.dart';
import 'package:fonkhana_license/features/licenses/data/license_repository_impl.dart';
import 'package:fonkhana_license/features/licenses/data/signing_key.dart';
import 'package:fonkhana_license/features/licenses/domain/customer.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';

class _Storage implements SecureDataStorage {
  String? key;
  String? saved;
  @override
  Future<String?> getSigningKey() async => key;
  @override
  Future<void> setSigningKey(String value) async => key = value;
  @override
  Future<String?> getCustomers() async => saved;
  @override
  Future<void> setCustomers(String value) async => saved = value;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

T ok<T>(Either<Failure, T> result) =>
    result.fold((f) => throw TestFailure('$f'), (value) => value);

Matcher fails(LocalProblem problem) => predicate<Either<Failure, Object?>>(
  (r) => r.fold((f) => f is LocalFailure && f.problem == problem, (_) => false),
  'fails with ${problem.name}',
);

void main() {
  final device = DeviceFingerprint.fromIdentifiers({
    HardwareIdentifierKeys.systemUuid: 'UUID-SHOP',
    HardwareIdentifierKeys.baseboardSerial: 'BOARD-SHOP',
  });
  LicenseRequest ask(
    LicenseType type, {
    String? customerId,
    String? code,
    DateTime? endsOn,
  }) => LicenseRequest(
    customerId: customerId,
    name: 'محل النور',
    phone: '010',
    deviceCode: code ?? device.deviceCode,
    type: type,
    endsOn: endsOn,
  );

  test('from the key file to a code, a renewal and a new phone', () async {
    final key = await SigningKey.create();
    final file = await LicenseRepositoryImpl.newKeyFile(key, 'file-pass');
    expect(file, isNot(contains(base64.encode(await key.seed))));
    final storage = _Storage();
    final app = LicenseRepositoryImpl(storage);
    expect(ok(await app.hasKey()), isFalse);
    Future<Either<Failure, Unit>> take(String text, String password) =>
        app.importKey(
          file: text,
          filePassword: password,
          newPassword: 'my-own-pass',
        );
    expect(await take(file, 'wrong'), fails(LocalProblem.wrongPassword));
    expect(await take('hello', 'x'), fails(LocalProblem.badKeyFile));
    ok(await take(file.replaceAll('"', '”'), 'file-pass'));
    final foreign = await LicenseRepositoryImpl.newKeyFile(
      await SigningKey.create(),
      'file-pass',
    );
    expect(await take(foreign, 'file-pass'), fails(LocalProblem.keyExists));

    app.lock();
    expect(await app.customers(), fails(LocalProblem.locked));
    expect(await app.unlock('file-pass'), fails(LocalProblem.wrongPassword));
    ok(await app.unlock('my-own-pass'));

    // What the shop's program checks, with the public half alone.
    final [id, public] = key.publicText.split(':');
    final keys = {id: decodePart(public)};
    var customer = ok(await app.issue(ask(LicenseType.trial)));
    final trial = await License.verify(customer.licenses.first.code, keys);
    expect(trial.device, device.hex);
    expect(trial.customer, 'محل النور');
    expect(trial.endsAt!.difference(trial.issuedAt), const Duration(days: 14));

    // A month is added to what is left, and is newer than the trial.
    customer = ok(
      await app.issue(ask(LicenseType.month, customerId: customer.id)),
    );
    final month = await License.verify(customer.licenses.first.code, keys);
    expect(month.issuedAt.isAfter(trial.issuedAt), isTrue);
    expect(
      month.endsAt!.difference(trial.endsAt!).inDays,
      inInclusiveRange(28, 31),
    );
    expect(customer.licenses.length, 2);

    final slip = device.deviceCode.replaceRange(
      0,
      1,
      device.deviceCode[0] == '7' ? '8' : '7',
    );
    expect(
      await app.issue(ask(LicenseType.year, code: slip)),
      fails(LocalProblem.badDeviceCode),
    );
    expect(
      await app.issue(ask(LicenseType.custom, endsOn: DateTime(2020))),
      fails(LocalProblem.badEnd),
    );
    expect(
      ok(await app.issue(ask(LicenseType.lifetime))).current!.endsAt,
      isNull,
    );

    // The answer to a forgotten sign-in is for that request alone.
    final request = ResetRequest.of(device, 'one');
    final answer = ok(await app.answerReset(ResetRequest.encode(request)));
    await ResetAnswer.verify(answer, request, keys);
    await expectLater(
      ResetAnswer.verify(answer, ResetRequest.of(device, 'two'), keys),
      throwsA(isA<LicenseException>()),
    );
    await expectLater(
      License.verify(answer, keys),
      throwsA(isA<LicenseException>()),
    );
    expect(
      await app.answerReset(device.deviceCode),
      fails(LocalProblem.badResetRequest),
    );

    // The app's own password forgotten: the key file again, customers kept.
    app.lock();
    expect(
      await app.answerReset(ResetRequest.encode(request)),
      fails(LocalProblem.locked),
    );
    final before = storage.saved;
    expect(await take(file, 'wrong'), fails(LocalProblem.wrongPassword));
    ok(await take(file, 'file-pass'));
    expect(storage.saved, before);

    final backup = ok(await app.backup());
    expect(backup, isNot(contains('محل')));
    final other = LicenseRepositoryImpl(_Storage());
    ok(
      await other.importKey(
        file: backup,
        filePassword: 'my-own-pass',
        newPassword: 'another-pass',
      ),
    );
    final moved = ok(await other.customers());
    expect(moved.length, 2);
    expect(
      moved.last.licenses.map((l) => l.code),
      customer.licenses.map((l) => l.code),
    );
  });

  test('a month from the last day of January ends in February', () {
    final now = DateTime.utc(2027, 1, 31, 10);
    expect(
      LicenseRepositoryImpl.endOf(ask(LicenseType.month), now, null),
      DateTime.utc(2027, 2, 28, 10),
    );
    expect(
      LicenseRepositoryImpl.endOf(ask(LicenseType.year), now, null),
      DateTime.utc(2028, 1, 31, 10),
    );
  });
}
