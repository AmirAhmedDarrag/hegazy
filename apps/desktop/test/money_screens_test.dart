import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:fonkhana_desktop/src/pieces.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const drawer = FonkhanaDatabase.drawerId,
      instapay = FonkhanaDatabase.instapayId;

  testWidgets('every kind of operation, from the screens, by staff', (
    tester,
  ) async {
    await openAccounts(tester);
    await add(
      tester,
      'خط فودافون كاش',
      'اسم الخط',
      'خط 1',
      phone: '01000000001',
      opening: '5,000',
    );
    await add(
      tester,
      'خط فودافون كاش',
      'اسم الخط',
      'خط 2',
      phone: '01000000002',
      opening: '٣٠٠٠',
    );
    await add(tester, 'مكنة', 'اسم المكنة', 'فوري 1', opening: '2000');
    // The drawer's own opening, then a correction of it.
    for (final amount in ['9000', '10000']) {
      await press(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey(drawer)),
          matching: find.text('تعديل'),
        ),
      );
      await type(tester, 'رصيد أول المدة', amount);
      await press(tester, find.text('حفظ'));
    }
    await picture(tester, '5-accounts');
    final line1 = await idOf(tester, 'خط 1');
    final line2 = await idOf(tester, 'خط 2');
    final fawry = await idOf(tester, 'فوري 1');
    var now = await balances(tester);
    expect(
      [now[drawer], now[line1], now[line2], now[fawry], now[instapay]],
      [10000, 5000, 3000, 2000, 0],
    );

    await tester.runAsync(
      () => users.add(
        by: admin,
        username: 'ahmed',
        name: 'أحمد',
        password: 'secret2',
      ),
    );
    await press(tester, find.byTooltip('خروج'));
    await signIn(tester, 'ahmed', 'secret2');

    /// Checks that only these moved, by this much.
    Future<void> moved(Map<String, int> by) async {
      final next = await balances(tester);
      expect({
        for (final id in next.keys)
          if (next[id] != now[id]) id: next[id]! - now[id]!,
      }, by);
      now = next;
    }

    await press(tester, section(Section.wallets));
    expect(find.text('8,000'), findsOneWidget, reason: 'the lines together');
    await press(tester, find.byKey(ValueKey(line2)));
    await tester.tap(find.widgetWithText(BigChoice, 'استقبال تحويل'));
    await tester.pump();
    await type(tester, 'وصل المحفظة', '1000');
    await type(tester, 'العميل استلم', '990');
    await tester.pump();
    // Shown before anything is saved.
    expect(find.text('4,000'), findsOneWidget);
    expect(find.text('9,010'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
    await moved({});
    await settle(tester);
    await picture(tester, '6-wallet');
    await press(tester, find.text('تسجيل'));
    await moved({line2: 1000, drawer: -990});

    await record(tester, 'إرسال تحويل', {
      'خرج من المحفظة': '1000',
      'العميل دفع': '1010',
    });
    await moved({line2: -1000, drawer: 1010});

    await press(tester, find.byKey(const ValueKey(instapay)));
    await record(tester, 'استقبال تحويل', {
      'وصل المحفظة': '500',
      'العميل استلم': '495',
    });
    await moved({instapay: 500, drawer: -495});

    await press(tester, section(Section.machines));
    await record(tester, 'خدمة', {'خرج من المكنة': '100', 'العميل دفع': '105'});
    await moved({fawry: -100, drawer: 105});
    await record(tester, 'سحب فيزا', {
      'اتسحب من الفيزا': '5050',
      'العميل استلم': '4950',
    });
    await moved({fawry: 5050, drawer: -4950});
    await record(tester, 'شحن من الدرج', {'المبلغ': '500'});
    await moved({fawry: 500, drawer: -500});
    await picture(tester, '7-machine');

    await press(tester, section(Section.cash));
    await record(tester, 'خارج', {'المبلغ': '50'});
    expect(find.text('اكتب البيان'), findsOneWidget);
    await moved({});
    await record(tester, 'خارج', {'المبلغ': '50', 'البيان': 'كهربا'});
    await moved({drawer: -50});
    await record(tester, 'داخل', {'المبلغ': '20', 'البيان': 'فكة'});
    await moved({drawer: 20});
    await picture(tester, '8-cash');

    // The newest is first; cancelling asks, then gives the money back.
    await press(tester, find.widgetWithText(TextButton, 'إلغاء').first);
    await press(tester, find.text('رجوع'));
    await moved({});
    await press(tester, find.widgetWithText(TextButton, 'إلغاء').first);
    await press(tester, find.widgetWithText(FilledButton, 'إلغاء العملية'));
    await moved({drawer: -20});
    expect(find.text('نقدية داخل · فكة · (ملغية)'), findsOneWidget);
  });

  testWidgets('warns, refuses, follows other users, and shows only', (
    tester,
  ) async {
    await openAccounts(tester);
    await add(tester, 'مكنة', 'اسم المكنة', 'أمان', opening: '100');
    await press(tester, find.text('مكنة'));
    await type(tester, 'اسم المكنة', 'أمان');
    await press(tester, find.text('حفظ'));
    expect(find.text('الاسم ده موجود قبل كده'), findsOneWidget);
    await press(tester, find.text('رجوع'));
    final aman = await idOf(tester, 'أمان');

    await press(tester, section(Section.machines));
    await type(tester, 'خرج من المكنة', '150');
    await type(tester, 'العميل دفع', '140');
    await tester.pump();
    expect(find.textContaining('تحت الصفر'), findsOneWidget);
    expect(find.text('خسارة'), findsOneWidget);
    for (final bad in ['', 'x', '0', '1.234']) {
      await type(tester, 'العميل دفع', bad);
      await press(tester, find.text('تسجيل'));
      expect(find.textContaining('أكبر من صفر'), findsOneWidget, reason: bad);
    }
    expect((await balances(tester))[aman], 100);

    // Someone else records; this screen changes by itself.
    await tester.runAsync(
      () => Ledger(db, userId: admin).machineTopUp(aman, 700000),
    );
    await settle(tester);
    expect(find.textContaining('شحن من الدرج'), findsNWidgets(2));
    expect(find.text('+7,000'), findsOneWidget);

    // Sees the machines, records nothing, and is not told the drawer.
    await tester.runAsync(
      () => users.add(
        by: admin,
        username: 'viewer',
        name: 'منى',
        password: 'secret3',
        permissions: {Permission.machinesView},
      ),
    );
    await press(tester, find.byTooltip('خروج'));
    await signIn(tester, 'viewer', 'secret3');
    await press(tester, section(Section.machines));
    expect(find.text('مسموح لك بالمشاهدة بس.'), findsOneWidget);
    expect(find.text('تسجيل'), findsNothing);
    expect(find.widgetWithText(TextButton, 'إلغاء'), findsNothing);
    expect(section(Section.wallets), findsNothing);
  });
}
