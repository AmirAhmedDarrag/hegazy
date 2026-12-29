import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart' hide Hmac;
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_desktop/src/licensing/computer.dart';
import 'package:fonkhana_desktop/src/licensing/licensing.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

DeviceFingerprint computer(String serial) => DeviceFingerprint.fromIdentifiers({
  HardwareIdentifierKeys.systemUuid: 'UUID-$serial',
  HardwareIdentifierKeys.baseboardSerial: 'BOARD-$serial',
});

void main() {
  final shop = computer('SHOP');
  late SimpleKeyPair pair;
  late Map<String, List<int>> keys;
  late DateTime now, day0;
  late Duration open;
  late List<String?> kept;
  DateTime? recorded;

  Future<String> sign(
    DateTime issued, {
    int? days = 14,
    String? device,
    SimpleKeyPair? by,
  }) async {
    final text = License(
      id: 'L${issued.millisecondsSinceEpoch}',
      customer: 'محل النور',
      type: days == null ? LicenseType.lifetime : LicenseType.trial,
      device: device ?? shop.hex,
      issuedAt: issued,
      endsAt: days == null ? null : issued.add(Duration(days: days)),
    ).unsigned('k1');
    final signature = await Ed25519().sign(
      utf8.encode(text),
      keyPair: by ?? pair,
    );
    return '$text.${encodePart(signature.bytes)}';
  }

  /// The program, opened now.
  Licensing opened({DeviceFingerprint? on}) {
    open = Duration.zero;
    return Licensing(
      places: [
        for (final i in [0, 1])
          (read: () async => kept[i], write: (text) async => kept[i] = text),
      ],
      keys: keys,
      fingerprint: () async => on ?? shop,
      lastRecorded: () async => recorded,
      clock: () => now,
      running: () => open,
    );
  }

  Future<LicenseStatus> look(Licensing licensing) async {
    await licensing.check();
    return licensing.status;
  }

  Matcher refuses(LicenseProblem problem) => throwsA(
    isA<LicenseException>().having((e) => e.problem, 'problem', problem),
  );

  setUp(() async {
    pair = await Ed25519().newKeyPair();
    keys = {'k1': (await pair.extractPublicKey()).bytes};
    now = day0 = DateTime.utc(2026, 12, 28, 12);
    kept = [null, null];
    recorded = null;
  });

  test('14 days open and shut on time, and a renewal opens again', () async {
    final licensing = opened();
    expect((await look(licensing)).state, LicenseState.none);
    await licensing.activate(await sign(day0));
    expect(licensing.status.isOpen, isTrue);
    expect(licensing.status.daysLeft, 14);
    expect(licensing.status.endsSoon, isFalse);
    now = day0.add(const Duration(days: 12));
    expect((await look(opened())).endsSoon, isTrue);
    now = day0.add(const Duration(days: 14));
    expect((await look(opened())).state, LicenseState.ended);
    // The old code again does not open it.
    await expectLater(
      opened().activate(await sign(day0)),
      refuses(LicenseProblem.ended),
    );
    final renewed = opened();
    await renewed.activate(await sign(now, days: null));
    expect(renewed.status.isOpen, isTrue);
    expect(renewed.status.daysLeft, isNull);
    await expectLater(
      renewed.activate(await sign(day0, days: 90)),
      refuses(LicenseProblem.older),
    );
  });

  test('a clock set back locks it until a newer licence', () async {
    await opened().activate(await sign(day0));
    now = day0.add(const Duration(days: 10));
    expect((await look(opened())).daysLeft, 4);
    // A month back.
    now = day0.subtract(const Duration(days: 20));
    expect((await look(opened())).state, LicenseState.clockBack);
    // The same after deleting either place, and with the code again.
    final both = [...kept];
    for (final i in [0, 1]) {
      kept = [...both]..[i] = null;
      expect((await look(opened())).state, LicenseState.clockBack);
    }
    // Neither the right date nor the same code opens it again, even with the
    // lock taken out of one of the places.
    now = day0.add(const Duration(days: 11));
    for (final i in [0, 1]) {
      kept = [...both]..[i] = kept[i];
      expect((await look(opened())).state, LicenseState.clockBack);
    }
    await expectLater(
      opened().activate(await sign(day0)),
      refuses(LicenseProblem.locked),
    );
    // A new code is not used up while the clock is still behind.
    final fresh = await sign(now);
    now = day0;
    await expectLater(
      opened().activate(fresh),
      refuses(LicenseProblem.clockBehind),
    );
    now = day0.add(const Duration(days: 11));
    final licensing = opened();
    await licensing.activate(fresh);
    expect(licensing.status.daysLeft, 14);
    expect((await look(opened())).isOpen, isTrue);
  });

  test('set back while it is open, locked within its next look', () async {
    final licensing = opened();
    await licensing.activate(await sign(day0));
    // Summer time by hand is let through.
    now = day0.subtract(const Duration(hours: 1));
    expect((await look(licensing)).isOpen, isTrue);
    now = day0.subtract(const Duration(days: 1));
    expect((await look(licensing)).state, LicenseState.clockBack);
    now = day0.add(const Duration(hours: 1));
    expect((await look(licensing)).state, LicenseState.clockBack);
    expect((await look(opened())).state, LicenseState.clockBack);
  });

  test('time spent open counts though the clock stands still', () async {
    final licensing = opened();
    await licensing.activate(await sign(day0, days: 1));
    for (var hour = 1; hour <= 25; hour++) {
      open = Duration(hours: hour);
      now = day0;
      await licensing.check();
    }
    expect(licensing.status.isOpen, isFalse);
  });

  test('all that was kept deleted: the shop\'s operations tell', () async {
    recorded = day0.add(const Duration(days: 20));
    now = day0.add(const Duration(days: 1));
    await expectLater(
      opened().activate(await sign(day0)),
      refuses(LicenseProblem.ended),
    );
    recorded = day0.add(const Duration(days: 9));
    await expectLater(
      opened().activate(await sign(day0)),
      refuses(LicenseProblem.clockBehind),
    );
    now = day0.add(const Duration(days: 9));
    final licensing = opened();
    await licensing.activate(await sign(day0));
    expect(licensing.status.daysLeft, 5);
  });

  test('a new licence repairs a clock that was once ahead', () async {
    await opened().activate(await sign(day0));
    now = DateTime.utc(2030);
    expect((await look(opened())).state, LicenseState.ended);
    now = day0.add(const Duration(days: 1));
    expect((await look(opened())).state, LicenseState.clockBack);
    final licensing = opened();
    await licensing.activate(await sign(now));
    expect(licensing.status.daysLeft, 14);
  });

  test('another computer, another key, and edited codes', () async {
    final good = await sign(day0);
    final other = computer('OTHER');
    await expectLater(
      opened(on: other).activate(good),
      refuses(LicenseProblem.otherComputer),
    );
    await opened().activate(good);
    // What is kept, copied to another computer or edited, is nothing.
    expect((await look(opened(on: other))).state, LicenseState.none);
    final edited = (jsonDecode(kept[0]!) as Map)..['seen'] = 0;
    kept = [jsonEncode(edited), null];
    expect((await look(opened())).state, LicenseState.none);

    final parts = good.split('.');
    final payload =
        jsonDecode(utf8.decode(decodePart(parts[1]))) as Map<String, Object?>;
    payload['ends'] = DateTime.utc(2090).millisecondsSinceEpoch;
    final longer =
        '${parts[0]}.${encodePart(utf8.encode(jsonEncode(payload)))}.${parts[2]}';
    await expectLater(
      opened().activate(longer),
      refuses(LicenseProblem.notOurs),
    );
    await expectLater(
      opened().activate(await sign(day0, by: await Ed25519().newKeyPair())),
      refuses(LicenseProblem.notOurs),
    );
    for (final bad in ['', 'hello', 'HGZL1.a.b', good.substring(0, 200)]) {
      await expectLater(
        opened().activate(bad),
        refuses(LicenseProblem.malformed),
        reason: bad,
      );
    }
    // Wrapped by a chat program.
    await opened().activate(
      good.replaceAllMapped(RegExp('.{40}'), (m) => '${m[0]}\n '),
    );
  });

  test('a device code is read back, and a slip in it is refused', () {
    final code = shop.deviceCode;
    expect(DeviceCode.toFingerprintHex(code.toLowerCase()), shop.hex);
    final slip = code.replaceRange(0, 1, code[0] == '7' ? '8' : '7');
    expect(() => DeviceCode.decode(slip), throwsFormatException);
  });

  test('this computer has a code, and its files keep a licence', () async {
    final a = await computerFingerprint();
    expect(a.isHardwareBound || Platform.isWindows, isTrue);
    expect((await computerFingerprint()).hex, a.hex);
    final folder = await Directory.systemTemp.createTemp('fonkhana');
    addTearDown(() => folder.delete(recursive: true));
    final place = filePlace(File('${folder.path}/license.dat'));
    expect(await place.read(), isNull);
    await place.write('أ');
    await place.write('ب');
    expect(await place.read(), 'ب');
  });

  testWidgets('nothing but activation, then the program, then shut again', (
    tester,
  ) async {
    final licensing = opened();
    await start(tester, licensing: licensing);
    expect(find.text('تفعيل البرنامج'), findsOneWidget);
    expect(find.text(shop.deviceCode), findsOneWidget);
    await picture(tester, '30-activation');
    await press(tester, find.text('فعّل البرنامج'));
    expect(find.text('الصق كود التفعيل الأول.'), findsOneWidget);
    await type(tester, 'كود التفعيل', 'hello');
    await press(tester, find.text('فعّل البرنامج'));
    expect(find.textContaining('مش كود تفعيل'), findsOneWidget);
    final code = await real(tester, () => sign(day0));
    await type(tester, 'كود التفعيل', code);
    await press(tester, find.text('فعّل البرنامج'));
    expect(find.text('تفعيل البرنامج'), findsNothing);
    await makeAdmin(tester);
    expect(find.byType(Shell), findsOneWidget);
    expect(find.textContaining('قربت تخلص'), findsNothing);

    now = day0.add(const Duration(days: 12));
    await real(tester, licensing.check);
    await settle(tester);
    expect(find.textContaining('قربت تخلص: فاضل يومين'), findsOneWidget);
    await press(tester, section(Section.settings));
    await press(tester, find.text('التفعيل'));
    expect(find.text('باسم: محل النور'), findsOneWidget);
    await picture(tester, '31-license');

    // It ends while a window is open.
    await press(tester, find.text('كل الإعدادات'));
    await press(tester, find.text('المستخدمين والصلاحيات'));
    await press(tester, find.text('مستخدم جديد'));
    now = day0.add(const Duration(days: 15));
    await real(tester, licensing.check);
    await settle(tester);
    expect(find.byType(Shell), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('بياناتك كلها محفوظة'), findsOneWidget);
    await picture(tester, '32-ended');
    now = day0;
    await real(tester, licensing.check);
    await settle(tester);
    expect(find.textContaining('رجع لورا'), findsOneWidget);
  });

  testWidgets('a forgotten sign-in is answered once, on this computer', (
    tester,
  ) async {
    String? asked;
    Licensing withReset() => Licensing(
      places: [(read: () async => kept[0], write: (t) async => kept[0] = t)],
      keys: keys,
      fingerprint: () async => shop,
      lastRecorded: () async => null,
      resetPlace: (read: () async => asked, write: (t) async => asked = t),
      clock: () => now,
      running: () => Duration.zero,
    );
    Future<String> answer(String request) async {
      final text = ResetAnswer.unsigned(ResetRequest.decode(request), 'k1');
      final signature = await Ed25519().sign(utf8.encode(text), keyPair: pair);
      return '$text.${encodePart(signature.bytes)}';
    }

    // Made in real time too, or its first wait would be for the test's clock.
    final licensing = await real(tester, () async {
      final made = withReset();
      await made.activate(await sign(day0));
      return made;
    });
    await start(
      tester,
      licensing: licensing,
      before: () => users.createAdmin(
        username: 'fonkhana',
        name: 'الحاج سامي',
        password: 'secret1',
      ),
    );
    await press(tester, find.text('نسيت اسم المستخدم أو كلمة السر؟'));
    final request = tester
        .widget<SelectableText>(find.byKey(const ValueKey('reset-request')))
        .data!;
    await picture(tester, '33-forgot');
    // Still the same one after the program was closed.
    expect(await real(tester, withReset().resetRequest), request);

    await press(tester, find.text('كمّل'));
    expect(find.text('الصق كود الرجوع الأول.'), findsOneWidget);
    // A licence is no answer, nor is the answer to another request.
    await type(tester, 'كود الرجوع', await real(tester, () => sign(day0)));
    await press(tester, find.text('كمّل'));
    expect(find.textContaining('مش كود رجوع'), findsOneWidget);
    final other = ResetRequest.encode(ResetRequest.of(computer('X'), asked!));
    await type(tester, 'كود الرجوع', await real(tester, () => answer(other)));
    await press(tester, find.text('كمّل'));
    expect(find.textContaining('لطلب تاني'), findsOneWidget);

    final good = await real(tester, () => answer(request));
    await type(tester, 'كود الرجوع', good);
    await press(tester, find.text('كمّل'));
    // The name they forgot is there.
    expect(find.widgetWithText(TextField, 'fonkhana'), findsOneWidget);
    await picture(tester, '34-new-sign-in');
    await type(tester, 'اسم المستخدم', 'boss');
    await type(tester, 'كلمة السر', 'brandnew');
    await press(tester, find.text('احفظ وادخل'));
    expect(find.byType(Shell), findsOneWidget);
    expect(
      (await real(tester, () => users.signIn('boss', 'brandnew'))).isAdmin,
      isTrue,
    );
    // The same answer never works again.
    final again = await real(tester, () async {
      try {
        await licensing.checkReset(good);
        return null;
      } on LicenseException catch (e) {
        return e.problem;
      }
    });
    expect(again, LicenseProblem.otherComputer);
  });
}
