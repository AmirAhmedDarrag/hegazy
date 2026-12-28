import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/server.dart';
import 'package:fonkhana_owner/app.dart';
import 'package:fonkhana_owner/core/di/injection.dart';
import 'package:fonkhana_owner/core/localization/localization_service.dart';
import 'package:fonkhana_owner/core/navigation/app_router.dart';
import 'package:fonkhana_owner/features/lock/presentation/widgets/lock_panel.dart';
import 'package:fonkhana_owner/features/shop/data/shop_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../packages/link/test/fake_google.dart';

/// Set to a folder to keep pictures of the screens.
final _pictures = Platform.environment['FONKHANA_PICTURES'];

late FonkhanaDatabase db;
late PhoneServer server;
late String admin;
late DriveKeeper keeper;
late FakeGoogle google;
late Directory folder;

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

/// Longer than anything takes, for a computer that is busy with other work.
Future<void> untilTrue(WidgetTester tester, bool Function() isDone) async {
  for (var i = 0; i < 200 && !isDone(); i++) {
    await settle(tester, 2);
  }
}

Future<void> until(WidgetTester tester, Finder finder) async {
  await untilTrue(tester, () => finder.evaluate().isNotEmpty);
  expect(finder, findsWidgets);
}

Future<T> real<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

/// The computer with its Drive, and the app on a phone that was never paired.
Future<void> start(
  WidgetTester tester, {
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
    folder = await Directory.systemTemp.createTemp('fonkhana');
    final file = File('${folder.path}/fonkhana.db');
    FonkhanaDatabase.onItsOwn = false;
    db = FonkhanaDatabase.open(file);
    final users = UserBook(
      db,
      hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
    );
    admin = (await users.createAdmin(
      username: 'admin',
      name: 'الأدمن',
      password: 'secret1',
    )).id;
    await before?.call();
    google = await FakeGoogle.start();
    keeper = DriveKeeper(
      File('${folder.path}/drive.json'),
      client: google.client(),
      every: const Duration(hours: 1),
      onRemote: () => server.remoteChanged(),
    );
    _certificate = await ServerCertificate.make();
    await serve();
    await keeper.start(BackupBook(db, file), PhoneBook(db));
    ShopRepositoryImpl.address = google.address;
    ShopRepositoryImpl.folder = () =>
        Directory('${folder.path}/phone').create();
  });
  addTearDown(() async {
    await close(tester);
    await tester.runAsync(() async {
      await keeper.close();
      await server.stop();
      await db.close();
      await google.close();
      await folder.delete(recursive: true);
    });
  });
  await open(tester);
}

late ServerCertificate _certificate;

Future<void> serve([int at = 0]) async {
  server = PhoneServer(
    db,
    users: UserBook(db),
    certificate: _certificate,
    isOpen: () => true,
    remote: () => keeper.remote,
  );
  await server.start(address: InternetAddress.loopbackIPv4, at: at);
}

/// Opens the app as if it was not running.
Future<void> open(WidgetTester tester) async {
  await tester.runAsync(() async {
    await configureDependencies();
    await getIt<LocalizationService>().init();
  });
  AppRouter.refresh();
  await tester.pumpWidget(const App());
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester);
  await finish(tester, getIt.reset);
  // What the connection still waits for ends with it.
  await settle(tester, 2);
  await tester.pump(const Duration(seconds: 30));
}

/// Waits for [work] of the app's own, which moves only as the test's time does.
Future<void> finish(WidgetTester tester, Future<void> Function() work) async {
  var done = false;
  unawaited(work().whenComplete(() => done = true));
  for (var i = 0; i < 100 && !done; i++) {
    await settle(tester, 1);
  }
  expect(done, isTrue);
}

/// Pairs by the code's text, and chooses [pin].
Future<void> enter(WidgetTester tester, {String pin = '2580'}) async {
  await until(tester, find.text('الكاميرا مش شغالة؟'));
  await picture(tester, 'pair');
  final code = server.offer(['127.0.0.1'], owner: true, onPaired: () {});
  await press(tester, find.text('الكاميرا مش شغالة؟'));
  await type(tester, 'كود الربط', code.encode());
  await press(tester, find.text('اربط بالكود'));
  await until(tester, find.text('اختار رقم سري للتطبيق'));
  await picture(tester, 'choose');
  await digits(tester, pin);
  await until(tester, find.text('اكتبه مرة كمان'));
  await digits(tester, pin);
  await until(tester, find.byTooltip('تغيير الرقم السري'));
}

Future<void> digits(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(
      find.descendant(of: find.byType(LockPanel), matching: find.text(digit)),
    );
    await tester.pump();
  }
  await settle(tester);
}

/// The app goes behind another.
Future<void> leave(WidgetTester tester) async {
  for (final state in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
}

Future<void> comeBack(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await settle(tester);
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
