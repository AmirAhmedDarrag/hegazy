import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const _drawer = FonkhanaDatabase.drawerId;

void main() {
  late String admin, line;

  /// A shop with one of everything a person can add.
  Future<void> open(WidgetTester tester) async {
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        final ledger = Ledger(db, userId: admin);
        await ledger.opening(_drawer, 100000);
        final staff = await users.add(
          by: admin,
          username: 'ahmed',
          name: 'أحمد',
          password: 'secret2',
        );
        final book = AccountBook(db, userId: admin);
        line = await book.addLine(name: 'خط قديم');
        await Ledger(
          db,
          userId: staff,
        ).walletIn(line, received: 10000, paidOut: 9500);
        await book.addMachine('مكنة غلط');
        final customer = await book.addCustomer(name: 'علي', phone: '0100');
        final cable = await StockBook(db, userId: admin).add(
          section: ProductSection.accessory,
          name: 'كابل',
          price: 1000,
          first: const Arrival(cost: 400, quantity: 3, fromDrawer: false),
        );
        await SaleBook(
          db,
          userId: admin,
        ).sell([SaleLine(productId: cable, price: 1000, quantity: 3)]);
        await RepairBook(db, userId: admin).receive(
          const RepairDetails(
            customer: 'سيد',
            device: 'Oppo',
            fault: 'بطارية',
            cost: 5000,
          ),
          paid: 2000,
        );
        expect(customer, isNotEmpty);
      },
    );
    await signIn(tester, 'admin', 'secret1');
  }

  Finder button(String text) => find.ancestor(
    of: find.text(text),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  Finder sure(String text) => find.widgetWithText(FilledButton, text);
  Future<void> fill(WidgetTester tester, String label, String text) =>
      tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, label),
        ),
        text,
      );
  Finder inRow(String name, String text) => find.descendant(
    of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
    matching: find.text(text),
  );
  Future<int> cash(WidgetTester tester) =>
      real(tester, () => Ledger(db, userId: admin).balance(_drawer));

  testWidgets('a user is corrected, stopped, and deleted', (tester) async {
    await open(tester);
    await press(tester, section(Section.settings));
    await press(tester, find.text('المستخدمين والصلاحيات'));
    await press(tester, find.widgetWithText(ListTile, 'أحمد'));
    await press(tester, button('تعديل'));
    await fill(tester, 'الاسم', 'أحمد علي');
    await fill(tester, 'اسم المستخدم', 'admin');
    await press(tester, find.text('حفظ'));
    expect(find.text('اسم المستخدم ده موجود قبل كده'), findsOneWidget);
    await fill(tester, 'اسم المستخدم', 'ali');
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(ListTile, 'أحمد علي'), findsOneWidget);
    await press(tester, button('إيقاف الحساب'));
    expect(find.text('موقوف'), findsOneWidget);
    await picture(tester, 'crud_user');
    await press(tester, button('مسح'));
    await picture(tester, 'crud_user_delete');
    await press(tester, find.text('رجوع'));
    expect(find.widgetWithText(ListTile, 'أحمد علي'), findsOneWidget);
    await press(tester, button('مسح'));
    await press(tester, sure('مسح المستخدم'));
    expect(find.text('أحمد علي'), findsNothing);
    // The admin has no such button.
    await press(tester, find.widgetWithText(ListTile, 'الحاج سامي').last);
    expect(button('مسح'), findsNothing);
    expect(button('تعديل'), findsOneWidget);
  });

  testWidgets('an account goes unless it holds money', (tester) async {
    await open(tester);
    await press(tester, section(Section.settings));
    await press(tester, find.text('الخطوط والمكن والمناديب'));
    await picture(tester, 'crud_accounts');
    await press(tester, inRow('مكنة غلط', 'مسح'));
    await press(tester, sure('مسح الحساب'));
    expect(find.text('مكنة غلط'), findsNothing);
    await press(tester, inRow('خط قديم', 'مسح'));
    await press(tester, sure('مسح الحساب'));
    expect(find.textContaining('رصيده مش صفر'), findsOneWidget);
    expect(find.text('خط قديم'), findsOneWidget);
  });

  testWidgets('an operation is corrected where it is listed', (tester) async {
    await open(tester);
    await press(tester, section(Section.wallets));
    await press(tester, find.widgetWithText(ListTile, 'خط قديم'));
    await press(tester, find.widgetWithText(TextButton, 'تعديل').first);
    await fill(tester, 'العميل استلم', '0');
    await press(tester, find.text('حفظ'));
    expect(find.textContaining('أكبر من صفر'), findsOneWidget);
    await fill(tester, 'العميل استلم', '90');
    await picture(tester, 'crud_operation');
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(await cash(tester), 100000 + 3000 + 2000 - 9000);
    await picture(tester, 'crud_operations');
  });

  testWidgets('a customer is corrected and deleted', (tester) async {
    await open(tester);
    await press(tester, section(Section.credit));
    expect(find.text('علي'), findsNothing);
    await press(tester, find.text('كل العملا'));
    await press(tester, find.text('علي'));
    await press(tester, button('تعديل العميل'));
    await fill(tester, 'اسم العميل', 'علي حسن');
    await press(tester, find.text('حفظ'));
    expect(find.widgetWithText(ListTile, 'علي حسن'), findsOneWidget);
    await picture(tester, 'crud_customer');
    await press(tester, button('مسح العميل'));
    await press(tester, sure('مسح العميل'));
    expect(find.text('علي حسن'), findsNothing);
  });

  testWidgets('an invoice is corrected with its own goods, then cancelled', (
    tester,
  ) async {
    await open(tester);
    await press(tester, section(Section.sales));
    final past = find.widgetWithText(ChoiceChip, 'الفواتير والمرتجع');
    await press(tester, past);
    await press(tester, find.textContaining('1 · كابل'));
    await picture(tester, 'crud_invoice');
    await press(tester, button('تعديل'));
    expect(find.textContaining('بتعدّل فاتورة 1'), findsOneWidget);
    // None is on the shelf, but the three it holds are its own.
    await press(tester, find.byTooltip('قلّل'));
    await press(tester, find.byTooltip('زوّد'));
    await press(tester, find.byTooltip('زوّد'));
    expect(find.textContaining('أكتر من المتاح'), findsOneWidget);
    await picture(tester, 'crud_correct');
    await press(tester, find.text('سيبها زي ما هي'));
    expect(find.textContaining('بتعدّل'), findsNothing);
    expect(await cash(tester), 100000 + 3000 + 2000 - 9500);

    await press(tester, past);
    await press(tester, button('تعديل'));
    await tester.enterText(find.widgetWithText(TextField, 'السعر'), '8');
    await press(tester, find.text('حفظ التعديل'));
    expect(find.textContaining('اتعدلت. فاتورة 2'), findsOneWidget);
    expect(find.text('بيع'), findsWidgets);
    expect(await cash(tester), 100000 + 2400 + 2000 - 9500);

    await press(tester, past);
    await press(tester, find.textContaining('2 · كابل'));
    await press(tester, button('إلغاء الفاتورة'));
    await press(tester, sure('إلغاء الفاتورة'));
    expect(find.text('فاتورة 2 (ملغية)'), findsOneWidget);
    expect(await cash(tester), 100000 + 2000 - 9500);
  });

  testWidgets('an item and a repair go for good', (tester) async {
    await open(tester);
    await press(tester, section(Section.products));
    await press(tester, find.widgetWithText(ListTile, 'كابل'));
    await picture(tester, 'crud_product');
    await press(tester, button('مسح الصنف'));
    await press(tester, sure('مسح الصنف'));
    expect(find.text('كابل'), findsNothing);
    expect(find.textContaining('اختار صنف'), findsOneWidget);

    await press(tester, section(Section.repairs));
    await press(tester, find.textContaining('Oppo'));
    await picture(tester, 'crud_repair');
    await press(tester, button('مسح الصيانة'));
    expect(find.textContaining('العميل دفع عليها 20'), findsOneWidget);
    await press(tester, sure('مسح الصيانة'));
    expect(find.textContaining('Oppo'), findsNothing);
    expect(await cash(tester), 100000 + 3000 - 9500);
  });
}
