import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/pieces.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('the admin sees all that one user did, and only that', (
    tester,
  ) async {
    Future<void> fill() async {
      admin = (await users.createAdmin(
        username: 'admin',
        name: 'الحاج سامي',
        password: 'secret1',
      )).id;
      final ahmed = await users.add(
        by: admin,
        username: 'ahmed',
        name: 'أحمد',
        password: 'secret2',
      );
      final item = await StockBook(db, userId: admin).add(
        section: ProductSection.accessory,
        used: false,
        name: 'كابل Type-C',
        price: 9000,
        cost: 5000,
        first: const Arrival(quantity: 10, cost: 5000, fromDrawer: true),
      );
      await SaleBook(
        db,
        userId: ahmed,
      ).sell([SaleLine(productId: item, quantity: 2, price: 9000)]);
      final money = Ledger(db, userId: ahmed);
      await money.cashOut(5000, note: 'شاي');
      await money.cancel(await money.cashIn(7700, note: 'غلط'));
    }

    await start(tester, before: fill);
    await signIn(tester, 'admin', 'secret1');
    await press(tester, section(Section.staff));
    // The admin's own first.
    expect(find.text('ضاف مستخدم'), findsOneWidget);
    expect(find.textContaining('شاي'), findsNothing);

    await press(tester, find.byType(DropdownMenu<String>));
    await press(tester, find.widgetWithText(MenuItemButton, 'أحمد').last);
    await picture(tester, 'user_report');
    expect(find.textContaining('شاي'), findsOneWidget);
    expect(find.textContaining('كابل Type-C'), findsOneWidget);
    expect(find.text('ضاف مستخدم'), findsNothing);
    // Counted once each; what was cancelled is not money he made.
    expect(find.text('عمليات لغاها'), findsOneWidget);
    expect(find.text('180'), findsOneWidget);
    expect(find.textContaining('(ملغية)'), findsOneWidget);

    await press(tester, find.text('الشهر اللي فات'));
    expect(find.text('ما سجّلش حاجة في المدة دي.'), findsOneWidget);
  });

  testWidgets('home opens what was asked for, ready to type', (tester) async {
    await openAccounts(tester);
    await add(tester, 'خط فودافون كاش', 'اسم الخط', 'خط 1', opening: '1000');
    Finder action(String label) => find.widgetWithText(BigChoice, label);
    bool chosen(String label) =>
        tester.widget<BigChoice>(action(label)).selected;

    await press(tester, section(Section.home));
    await press(tester, action('إرسال تحويل'));
    expect(chosen('إرسال تحويل'), isTrue);
    await press(tester, section(Section.home));
    await press(tester, action('استقبال تحويل'));
    expect(chosen('استقبال تحويل'), isTrue);
    await press(tester, section(Section.home));
    await press(tester, action('تسجيل مصروف'));
    expect(chosen('خارج'), isTrue);
    await press(tester, section(Section.home));
    await press(tester, action('استلام صيانة'));
    expect(find.byType(AlertDialog), findsOneWidget);
    await press(tester, find.byTooltip('إغلاق'));

    // With no machine yet, it says where to add one, and goes there.
    await press(tester, section(Section.machines));
    await press(tester, find.text('ضيف حساب'));
    expect(find.text('كل الإعدادات'), findsOneWidget);
    expect(find.text('مندوب'), findsOneWidget);
  });
}
