import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../../packages/data/test/client_day.dart';
import 'support.dart';

void main() {
  /// Starts with the client's 28 December already recorded.
  Future<Map<String, String>> clientDay(WidgetTester tester) async {
    late Map<String, String> accounts;
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        accounts = await recordClientDay(db, admin);
      },
    );
    await signIn(tester, 'admin', 'secret1');
    return accounts;
  }

  Finder count(String id) => find.byKey(ValueKey('counted $id'));

  testWidgets('closing 28 December', (tester) async {
    final accounts = await clientDay(tester);
    final drawer = accounts['الدرج']!, line2 = accounts['خط 2']!;
    await press(tester, section(Section.closing));
    // The sheet's own figures.
    for (final figure in [
      '15,545',
      '26,330',
      '11,933',
      '305',
      '15,568',
      '8,497',
    ]) {
      expect(find.text(figure), findsOneWidget, reason: figure);
    }

    await tester.enterText(count(drawer), '15546');
    await tester.enterText(count(line2), '26330');
    await settle(tester);
    expect(find.text('+1'), findsOneWidget);
    await picture(tester, '12-closing');
    await press(tester, find.text('قفل اليوم'));
    expect(find.textContaining('ما اتعدّش: خط 1'), findsOneWidget);
    await press(tester, find.text('رجوع'));
    expect(await real(tester, () => db.select(db.dayClosings).get()), isEmpty);

    // A phone records while the dialog is open: nothing is closed on figures
    // that nobody saw.
    await press(tester, find.text('قفل اليوم'));
    await tester.runAsync(
      () => Ledger(db, userId: admin).cashIn(500, note: 'من موبايل'),
    );
    await press(tester, find.widgetWithText(FilledButton, 'قفل'));
    expect(find.textContaining('راجع الأرقام'), findsOneWidget);
    expect(await real(tester, () => db.select(db.dayClosings).get()), isEmpty);
    expect(find.text('15,550'), findsOneWidget);
    expect(find.text('-4'), findsOneWidget, reason: 'the count was kept');

    await press(tester, find.text('قفل اليوم'));
    await press(tester, find.widgetWithText(FilledButton, 'قفل'));
    // The closed day is shown, and cannot be typed in.
    expect(find.textContaining('قفله الحاج سامي'), findsOneWidget);
    expect(count(drawer), findsNothing);
    expect(find.text('ما اتعدّش'), findsNWidgets(6));
    await picture(tester, '13-closed');
    expect((await balances(tester))[drawer], 15546);
  });

  testWidgets('movements of 28 December', (tester) async {
    final accounts = await clientDay(tester);
    await press(tester, section(Section.movements));
    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
    // Counted from the sheet: 8 in and 6 out on the lines, with two openings.
    expect(chip('فودافون كاش (16)'), findsOneWidget);
    expect(chip('الفيزا (2)'), findsOneWidget);
    expect(chip('فوري 1 (18)'), findsOneWidget);
    expect(chip('أوباي (8)'), findsOneWidget);
    expect(chip('المناديب (4)'), findsOneWidget);
    await picture(tester, '14-movements');
    await press(tester, chip('الفيزا (2)'));
    expect(find.text('سحب فيزا'), findsNWidgets(2));

    await press(tester, find.widgetWithText(ChoiceChip, 'الفيزا (2)'));
    await press(tester, find.textContaining('الكل ('));
    await type(tester, 'بحث: اسم، بيان، أو مبلغ', 'لاشين');
    await settle(tester);
    expect(chip('الكل (2)'), findsOneWidget);
    await type(tester, 'بحث: اسم، بيان، أو مبلغ', '10,200');
    await settle(tester);
    expect(chip('الكل (1)'), findsOneWidget);
    // Cancelled from here too.
    await press(tester, find.widgetWithText(TextButton, 'إلغاء'));
    await press(tester, find.widgetWithText(FilledButton, 'إلغاء العملية'));
    final now = await balances(tester);
    expect(now[accounts['خط 2']!], 26330 - 10200);
    expect(now[accounts['الدرج']!], 15545 + 10000);

    // After closing, the open day is empty and the closed one has them.
    await tester.runAsync(() async {
      final days = DayBook(db, userId: admin);
      await days.close(
        throughEntry: (await days.open()).throughEntry,
        counted: {},
      );
    });
    await type(tester, 'بحث: اسم، بيان، أو مبلغ', '');
    await settle(tester);
    expect(find.text('مفيش عمليات هنا.'), findsOneWidget);
    await press(tester, find.byType(DropdownMenu<String?>));
    await press(tester, find.textContaining('اتقفل').last);
    expect(chip('الفيزا (2)'), findsOneWidget);
  });
}
