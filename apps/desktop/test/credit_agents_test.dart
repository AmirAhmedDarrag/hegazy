import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:fonkhana_desktop/src/pieces.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const drawer = FonkhanaDatabase.drawerId, credit = FonkhanaDatabase.creditId;

  testWidgets('a transfer on credit, collected in parts', (tester) async {
    await openAccounts(tester);
    await add(
      tester,
      'خط فودافون كاش',
      'اسم الخط',
      'خط 1',
      phone: '010',
      opening: '5000',
    );
    await add(tester, 'مكنة', 'اسم المكنة', 'فوري 1', opening: '2000');
    final line = await idOf(tester, 'خط 1');
    final fawry = await idOf(tester, 'فوري 1');

    await press(tester, section(Section.wallets));
    // Money given to the customer has nothing to pay later.
    expect(find.byType(FilterChip), findsNothing);
    await press(tester, find.widgetWithText(BigChoice, 'إرسال تحويل'));
    await type(tester, 'خرج من المحفظة', '1000');
    await type(tester, 'العميل دفع', '1010');
    await press(tester, find.byType(FilterChip));
    await press(tester, find.text('تسجيل'));
    expect(find.text('اكتب الاسم'), findsOneWidget);
    await type(tester, 'اسم العميل', 'محمد علي');
    await type(tester, 'تليفون العميل', '0100');
    await settle(tester);
    expect(find.text('على العميل بعد العملية'), findsOneWidget);
    expect(find.text('الدرج بعد العملية'), findsNothing);
    await picture(tester, '9-credit-transfer');
    await press(tester, find.text('تسجيل'));
    var now = await balances(tester);
    expect([now[line], now[drawer], now[credit]], [4000, 0, 1010]);
    // The next one is paid in cash unless told otherwise.
    expect(find.text('اسم العميل'), findsNothing);

    // The same customer again, from the list, on a machine.
    await press(tester, section(Section.machines));
    await type(tester, 'خرج من المكنة', '100');
    await type(tester, 'العميل دفع', '105');
    await press(tester, find.byType(FilterChip));
    await tester.tap(find.widgetWithText(TextField, 'اسم العميل'));
    await type(tester, 'اسم العميل', 'محمد');
    await settle(tester);
    await press(tester, find.widgetWithText(ListTile, 'محمد علي'));
    expect(find.text('1,115'), findsOneWidget, reason: 'owed after this');
    await press(tester, find.text('تسجيل'));
    now = await balances(tester);
    expect([now[fawry], now[drawer], now[credit]], [1900, 0, 1115]);

    await press(tester, section(Section.credit));
    expect(find.text('محمد علي'), findsOneWidget, reason: 'one customer');
    await press(tester, find.text('محمد علي'));
    expect(find.text('إرسال تحويل'), findsOneWidget);
    expect(find.text('خدمة'), findsOneWidget);
    await type(tester, 'المبلغ', '1200');
    await press(tester, find.text('تحصيل'));
    expect(find.text('المبلغ أكبر من الباقي'), findsOneWidget);
    await type(tester, 'المبلغ', '400');
    await settle(tester);
    expect(find.text('715'), findsOneWidget, reason: 'left after this');
    await press(tester, find.text('تحصيل'));
    now = await balances(tester);
    expect([now[drawer], now[credit]], [400, 715]);
    await picture(tester, '10-credit');

    // The transfer was partly paid for, so it cannot simply vanish.
    await press(tester, find.widgetWithText(TextButton, 'إلغاء').last);
    await press(tester, find.widgetWithText(FilledButton, 'إلغاء العملية'));
    expect(find.textContaining('ما ينفعش تتعدّل أو تتلغي'), findsOneWidget);
    expect((await balances(tester))[credit], 715);

    await press(tester, find.text('الباقي كله: 715'));
    await press(tester, find.text('تحصيل'));
    now = await balances(tester);
    expect([now[drawer], now[credit]], [1115, 0]);
    expect(find.text('محمد علي مفيش عليه حاجة.'), findsOneWidget);
  });

  testWidgets('a debt from before the program', (tester) async {
    await openAccounts(tester);
    await press(tester, section(Section.credit));
    expect(find.text('مفيش حد عليه فلوس.'), findsOneWidget);
    await press(tester, find.text('دين من قبل البرنامج'));
    await type(tester, 'اسم العميل', 'سيد');
    await type(tester, 'عليه كام', '250');
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    final now = await balances(tester);
    expect([now[drawer], now[credit]], [0, 250]);
    expect(find.text('سيد'), findsOneWidget);
    await type(tester, 'بحث بالاسم أو التليفون', 'حد تاني');
    await settle(tester);
    expect(find.text('سيد'), findsNothing);
  });

  testWidgets('an agent fills a machine and is paid in parts', (tester) async {
    await openAccounts(tester);
    await add(tester, 'مكنة', 'اسم المكنة', 'أوباي', opening: '1000');
    await add(tester, 'مكنة', 'اسم المكنة', 'أمان', opening: '0');
    // One was owed something when the program began.
    await add(tester, 'مندوب', 'اسم المندوب', 'سامح', opening: '300');
    await add(tester, 'مندوب', 'اسم المندوب', 'محمود', opening: '');
    await picture(tester, '5-accounts');
    final opay = await idOf(tester, 'أوباي');
    final agent = await idOf(tester, 'سامح');

    await press(tester, section(Section.agents));
    await press(tester, find.byKey(ValueKey(agent)));
    await record(tester, 'شحن من المندوب', {'المبلغ': '5000'});
    expect(find.text('اختار المكنة اللي اتشحنت'), findsOneWidget);
    await press(tester, find.widgetWithText(ChoiceChip, 'أوباي'));
    await press(tester, find.text('تسجيل'));
    var now = await balances(tester);
    expect([now[opay], now[drawer], now[agent]], [6000, 0, -5300]);
    expect(find.text('5,300'), findsNWidgets(2), reason: 'his, and the total');

    await record(tester, 'دفع للمندوب', {'المبلغ': '6000'});
    expect(find.text('المبلغ أكبر من الباقي'), findsOneWidget);
    await type(tester, 'المبلغ', '2000');
    await settle(tester);
    expect(find.text('3,300'), findsOneWidget, reason: 'left after this');
    expect(find.text('المبلغ أكبر من الباقي'), findsNothing);
    expect(find.text('الباقي لسامح'), findsNWidgets(2));
    expect(find.text('+5,000'), findsNWidgets(2));
    await picture(tester, '11-agents');
    await press(tester, find.text('تسجيل'));
    now = await balances(tester);
    expect([now[opay], now[drawer], now[agent]], [6000, -2000, -3300]);

    await press(tester, find.text('الباقي كله: 3,300'));
    await press(tester, find.text('تسجيل'));
    now = await balances(tester);
    expect([now[opay], now[drawer], now[agent]], [6000, -5300, 0]);
  });

  testWidgets('without the credit permission there is no credit', (
    tester,
  ) async {
    await openAccounts(tester);
    await add(tester, 'مكنة', 'اسم المكنة', 'أمان', opening: '100');
    await tester.runAsync(
      () => users.add(
        by: admin,
        username: 'ahmed',
        name: 'أحمد',
        password: 'secret2',
        permissions: {Permission.machinesRecord},
      ),
    );
    await press(tester, find.byTooltip('خروج'));
    await signIn(tester, 'ahmed', 'secret2');
    expect(section(Section.credit), findsNothing);
    expect(section(Section.agents), findsNothing);
    await press(tester, section(Section.machines));
    expect(find.text('تسجيل'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
  });
}
