import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/backup_page.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('fonkhana_screen'));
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

  Finder button(String label) => find.widgetWithText(FilledButton, label);

  /// Closes the program before its folder goes.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  testWidgets('saved, taken back, and refused when it is no copy', (
    tester,
  ) async {
    final usb = '${folder.path}/usb.db';
    choosePlace = (name) async => usb;
    await start(
      tester,
      file: File('${folder.path}/fonkhana.db'),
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
    await press(tester, section(Section.settings));
    await press(tester, find.text('النسخ الاحتياطي'));
    // Today's own copy was made when the program opened.
    await settleUntil(tester, find.text('رجّعها'));
    await press(tester, button('احفظ نسخة'));
    await settleUntil(tester, find.text('النسخة اتحفظت واتراجعت.'));
    await picture(tester, '29-backups');

    await real(
      tester,
      () => Ledger(db, userId: admin).cashIn(77700, note: 'بعد'),
    );
    await settle(tester);

    final photo = '${folder.path}/photo.db';
    File(photo).writeAsStringSync('no database');
    chooseBackup = () async => photo;
    await press(tester, find.text('رجّع نسخة من ملف'));
    await settleUntil(
      tester,
      find.textContaining('مش نسخة من برنامج فون خانة'),
    );

    chooseBackup = () async => usb;
    await press(tester, find.text('رجّع نسخة من ملف'));
    await settleUntil(tester, find.textContaining('عدد العمليات: 1 ·'));
    await picture(tester, '30-restore');
    await settleUntil(tester, button('رجّع النسخة'));
    await press(tester, button('رجّع النسخة'));
    await settleUntil(tester, find.text('تسجيل الدخول'));
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.textContaining('النسخة رجعت'), findsOneWidget);
    await signIn(tester, 'admin', 'secret1');
    await settleUntil(tester, find.byType(Shell));
    expect(find.text('100'), findsWidgets);
    expect(find.text('877'), findsNothing);
    // What was there before is kept.
    await press(tester, section(Section.settings));
    await press(tester, find.text('النسخ الاحتياطي'));
    await settleUntil(tester, find.textContaining('قبل ما ترجّع نسخة'));
    await leave(tester);
  });

  testWidgets('a new computer starts from a copy', (tester) async {
    final usb = '${folder.path}/usb.db';
    await tester.runAsync(() async {
      final old = File('${folder.path}/old.db');
      final db = FonkhanaDatabase.open(old);
      final id = (await UserBook(
        db,
        hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
      ).createAdmin(username: 'boss', name: 'صاحب', password: 'secret9')).id;
      await BackupBook(db, old).saveTo(usb, by: id);
      await db.close();
    });
    chooseBackup = () async => usb;
    await start(tester, file: File('${folder.path}/fonkhana.db'));
    expect(find.text('أول مرة: اعمل حساب الأدمن'), findsOneWidget);
    await press(tester, find.text('عندي نسخة احتياطية، رجّعها'));
    await settleUntil(tester, button('رجّع النسخة'));
    await press(tester, button('رجّع النسخة'));
    await settleUntil(tester, find.text('تسجيل الدخول'));
    await signIn(tester, 'boss', 'secret9');
    await settleUntil(tester, find.byType(Shell));
    await leave(tester);
  });
}
