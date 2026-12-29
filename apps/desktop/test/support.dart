import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/main.dart';
import 'package:fonkhana_desktop/src/licensing/licensing.dart';
import 'package:fonkhana_desktop/src/pieces.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

/// Set to a folder to keep pictures of the screens.
final _pictures = Platform.environment['FONKHANA_PICTURES'];

late FonkhanaDatabase db;
late UserBook users;

/// The database and the password hash work outside the test's fake time.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// For work with files, which takes more turns than [settle] gives.
Future<void> settleUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 15 && finder.evaluate().isEmpty; i++) {
    await settle(tester);
  }
  expect(finder, findsWidgets);
}

/// [before] fills the database before the program opens: many operations at
/// once would wait for ever on a screen that is following them in fake time.
Future<void> start(
  WidgetTester tester, {
  Future<void> Function()? before,
  File? file,
  Licensing? licensing,
}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The test font is wider than any real one, and would not fit.
  await tester.runAsync(_loadFonts);
  FonkhanaDatabase.onItsOwn = false;
  db = file == null
      ? FonkhanaDatabase(NativeDatabase.memory())
      : FonkhanaDatabase.open(file);
  users = UserBook(
    db,
    hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
  );
  // A test may start more than once, and each file has to be let go.
  final opened = db;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await tester.runAsync(opened.close);
  });
  if (before != null) await tester.runAsync(before);
  await tester.pumpWidget(
    FonkhanaApp(db: db, users: users, file: file, licensing: licensing),
  );
  await settle(tester);
}

Future<void> type(WidgetTester tester, String label, String text) =>
    tester.enterText(find.widgetWithText(TextField, label), text);

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> picture(WidgetTester tester, String name) async {
  if (_pictures == null) return;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_pictures/$name.png'),
  );
}

Future<void> makeAdmin(WidgetTester tester) async {
  await type(tester, 'الاسم', 'الحاج سامي');
  await type(tester, 'اسم المستخدم', 'admin');
  await type(tester, 'كلمة السر', 'secret1');
  await press(tester, find.text('ابدأ'));
  await press(tester, find.text('بعدين'));
}

Future<void> signIn(WidgetTester tester, String name, String word) async {
  await type(tester, 'اسم المستخدم', name);
  await type(tester, 'كلمة السر', word);
  await press(tester, find.text('دخول'));
}

Finder section(Section s) => find.byKey(ValueKey(s));

late String admin;

Future<T> real<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

Future<Map<String, int>> balances(WidgetTester tester) => real(
  tester,
  () async => {
    for (final MapEntry(:key, :value) in (await Ledger(
      db,
      userId: admin,
    ).balances()).entries)
      key: value ~/ 100,
  },
);

/// Makes the admin, then opens the lines, machines and openings.
Future<void> openAccounts(WidgetTester tester) async {
  await start(tester);
  await makeAdmin(tester);
  admin = (await real(tester, () => db.select(db.users).get())).single.id;
  await press(tester, section(Section.settings));
  await press(tester, find.text('الخطوط والمكن والمناديب'));
}

Future<void> add(
  WidgetTester tester,
  String button,
  String nameLabel,
  String name, {
  String? phone,
  required String opening,
}) async {
  await press(tester, find.text(button));
  await type(tester, nameLabel, name);
  if (phone != null) await type(tester, 'رقم الخط', phone);
  await type(
    tester,
    button == 'مندوب' ? 'الباقي له أول المدة' : 'رصيد أول المدة',
    opening,
  );
  await press(tester, find.text('حفظ'));
  expect(find.byType(AlertDialog), findsNothing);
}

Future<void> record(
  WidgetTester tester,
  String form,
  Map<String, String> fields,
) async {
  await press(tester, find.widgetWithText(BigChoice, form));
  for (final MapEntry(:key, :value) in fields.entries) {
    await type(tester, key, value);
  }
  await tester.pump();
  await press(tester, find.text('تسجيل'));
}

Future<String> idOf(WidgetTester tester, String name) async => (await real(
  tester,
  () => db.select(db.accounts).get(),
)).firstWhere((a) => a.name == name).id;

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
