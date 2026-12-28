import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/server.dart';
import 'package:fonkhana_staff/app.dart';
import 'package:fonkhana_staff/core/di/injection.dart';
import 'package:fonkhana_staff/core/localization/localization_service.dart';
import 'package:fonkhana_staff/core/navigation/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Set to a folder to keep pictures of the screens.
final _pictures = Platform.environment['FONKHANA_PICTURES'];

late FonkhanaDatabase db;
late PhoneServer server;
late String admin;
late String staff;

int pounds(num n) => (n * 100).round();

/// The connection works outside the test's fake time.
Future<void> settle(WidgetTester tester, [int times = 8]) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await settle(tester, 2);
  }
  expect(finder, findsWidgets);
}

Future<T> real<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

/// The computer, with an admin and one of the staff, and the app on a phone
/// that was never paired.
Future<void> start(
  WidgetTester tester, {
  Set<Permission>? may,
  Future<void> Function()? before,
}) async {
  // A small phone, where things fit the least.
  tester.view.physicalSize = const Size(360, 690) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  HttpOverrides.global = null;
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({});
  await tester.runAsync(() async {
    await _loadFonts();
    db = FonkhanaDatabase(NativeDatabase.memory());
    final users = UserBook(
      db,
      hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
    );
    admin = (await users.createAdmin(
      username: 'admin',
      name: 'الأدمن',
      password: 'secret1',
    )).id;
    staff = await users.add(
      by: admin,
      username: 'ahmed',
      name: 'أحمد',
      password: 'secret2',
    );
    if (may != null) await users.setPermissions(staff, may, by: admin);
    await before?.call();
    server = PhoneServer(
      db,
      users: users,
      certificate: await ServerCertificate.make(),
      isOpen: () => true,
    );
    await server.start(address: InternetAddress.loopbackIPv4, at: 0);
    await getIt.reset();
    await configureDependencies();
    await getIt<LocalizationService>().init();
  });
  AppRouter.refresh();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await tester.runAsync(() async {
      await getIt.reset();
      await server.stop();
      await db.close();
    });
    // What the connection still waits for ends with it.
    await settle(tester, 2);
    await tester.pump(const Duration(seconds: 30));
  });
  await tester.pumpWidget(const App());
}

/// Pairs by the code's text, then signs in.
Future<void> enter(WidgetTester tester) async {
  await until(tester, find.text('الكاميرا مش شغالة؟'));
  await picture(tester, 'pair');
  final code = server.offer(['127.0.0.1'], onPaired: () {});
  await press(tester, find.text('الكاميرا مش شغالة؟'));
  await type(tester, 'كود الربط', code.encode());
  await press(tester, find.text('اربط بالكود'));
  await until(tester, find.text('دخول'));
  await picture(tester, 'sign_in');
  await type(tester, 'اسم المستخدم', 'ahmed');
  await type(tester, 'كلمة السر', 'secret2');
  await press(tester, find.text('دخول'));
  await until(tester, find.byTooltip('خروج'));
}

Finder fieldOf(String label) => find.byWidgetPredicate(
  (w) =>
      w is TextField &&
      (w.decoration?.labelText == label || w.decoration?.hintText == label),
);

Future<void> type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(fieldOf(label));
  await tester.enterText(fieldOf(label), text);
  await tester.pump();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.last);
  await tester.pump();
  await tester.tap(finder.last);
  await settle(tester);
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

Future<void> picture(WidgetTester tester, String name) async {
  if (_pictures == null) return;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_pictures/$name.png'),
  );
}

Future<void> _loadFonts() async {
  Future<ByteData> read(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  final text = FontLoader('packages/fonkhana_design/IBMPlexSansArabic');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    text.addFont(
      read('../../packages/design/assets/fonts/IBMPlexSansArabic-$weight.ttf'),
    );
  }
  await text.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  await (FontLoader('MaterialIcons')..addFont(
        read(
          '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      ))
      .load();
}
