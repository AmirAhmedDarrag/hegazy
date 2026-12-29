import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/main.dart';
import 'package:fonkhana_desktop/src/drive_page.dart';
import 'package:fonkhana_desktop/src/qr.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../../packages/link/test/fake_google.dart';
import 'support.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('fonkhana_drive'));
  tearDown(() async {
    // Windows lets go of a closed file a moment later.
    for (var left = 50; ; left--) {
      try {
        return folder.deleteSync(recursive: true);
      } on FileSystemException {
        if (left == 0) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  testWidgets('the account is connected, and a lost computer comes back', (
    tester,
  ) async {
    // The tests' own client answers nothing.
    HttpOverrides.global = null;
    final google = (await tester.runAsync(FakeGoogle.start))!;
    addTearDown(() => tester.runAsync(google.close));
    openBrowser = google.browser;

    Future<void> open(String name, {Future<void> Function()? before}) async {
      Directory('${folder.path}/$name').createSync();
      final file = File('${folder.path}/$name/fonkhana.db');
      await start(tester, file: file, before: before);
      await tester.pumpWidget(
        FonkhanaApp(
          key: ValueKey(name),
          db: db,
          users: users,
          file: file,
          google: google.client(),
        ),
      );
      await settle(tester);
    }

    await open(
      'first',
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        await Ledger(db, userId: admin).cashIn(10000, note: 'قبل');
      },
    );
    await signIn(tester, 'admin', 'secret1');
    await settleUntil(tester, section(Section.settings));
    await press(tester, section(Section.settings));
    await press(tester, find.text('صاحب المحل وDrive'));
    await picture(tester, 'owner_before');
    await settleUntil(tester, find.text('ربط حساب Google'));
    await press(tester, find.text('ربط حساب Google'));
    await settleUntil(tester, find.textContaining('shop@example.com'));
    await settle(tester);
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    expect(code, matches(RegExp(r'^(\w{4}-){7}\w{4}$')));
    for (var i = 0; i < 60 && google.uploads == 0; i++) {
      await settle(tester);
    }
    await settle(tester);
    expect(google.uploads, 1);
    await settleUntil(tester, find.textContaining('آخر نسخة متابعة: لسه'));
    await picture(tester, 'owner_connected');
    await press(tester, find.text('ربط موبايل صاحب المحل'));
    await settle(tester);
    if (find.byType(QrBox).evaluate().isNotEmpty) {
      expect(find.textContaining('فون خانة المالك'), findsWidgets);
      await picture(tester, 'owner_pair');
    }
    await press(tester, find.text('قفل'));

    // Another computer, with nothing on it.
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await open('second');
    await settleUntil(tester, find.text('رجّع نسخة من Google Drive'));
    await press(tester, find.text('رجّع نسخة من Google Drive'));
    await settleUntil(tester, find.text('هات النسخة'));
    await picture(tester, 'bring');
    await type(tester, 'رمز الاسترجاع', 'ABCD');
    await press(tester, find.text('هات النسخة'));
    await settleUntil(tester, find.textContaining('رمز الاسترجاع غلط'));
    await type(tester, 'رمز الاسترجاع', code.toLowerCase());
    await press(tester, find.text('هات النسخة'));
    await settleUntil(tester, find.text('رجّع النسخة'));
    expect(find.textContaining('عدد العمليات: 1'), findsOneWidget);
    await press(tester, find.text('رجّع النسخة'));
    await settleUntil(tester, find.text('دخول'));
    await signIn(tester, 'admin', 'secret1');
    await settleUntil(tester, section(Section.settings));
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });
}
