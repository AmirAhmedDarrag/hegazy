import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const search = 'باركود، سيريال، أو اسم';
  const drawer = FonkhanaDatabase.drawerId;
  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  Future<void> open(WidgetTester tester) async {
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        await Ledger(db, userId: admin).opening(drawer, 5000000);
      },
    );
    await signIn(tester, 'admin', 'secret1');
    await press(tester, section(Section.products));
  }

  /// As a scanner does: the code, then Enter.
  Future<void> scan(WidgetTester tester, String label, String code) async {
    await tester.tap(find.widgetWithText(TextField, label));
    await type(tester, label, code);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  testWidgets('devices by serial, and a repeated serial', (tester) async {
    await open(tester);
    await press(tester, find.text('صنف جديد'));
    await type(tester, 'اسم الصنف', 'iPhone 13');
    await type(tester, 'سعر الشراء', '10000');
    await type(tester, 'سعر البيع', '12000');
    await scan(tester, 'السيريال', '356001');
    await scan(tester, 'السيريال', '356002');
    await press(tester, find.text('حفظ'));
    expect(find.textContaining('التمن خرج من الدرج ولا لأ'), findsOneWidget);
    await press(tester, chip('خرج من الدرج'));
    expect(find.textContaining('هيخرج من الدرج 20,000'), findsOneWidget);
    await picture(tester, '15-add-device');
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('الأجهزة المتاحة'), findsOneWidget);
    expect((await balances(tester))[drawer], 30000);

    // The same phone again, on another item.
    await press(tester, find.text('صنف جديد'));
    await press(tester, chip('جهاز مستعمل'));
    await type(tester, 'اسم الصنف', 'iPhone 13');
    await type(tester, 'سعر الشراء', '7000');
    await type(tester, 'سعر البيع', '8000');
    await type(tester, 'السيريال', '356002');
    await tester.pump();
    await press(tester, chip('لأ'));
    await press(tester, find.text('حفظ'));
    expect(find.textContaining('متسجل قبل كده على «iPhone 13»'), findsOne);
    await tester.tap(find.byTooltip('شيل 356002'));
    await type(tester, 'السيريال', '356003');
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    expect((await balances(tester))[drawer], 30000);

    // A scanned serial opens its item.
    await scan(tester, search, '356001');
    expect(find.text('جهاز جديد'), findsOneWidget);
    await picture(tester, '16-devices');
    await scan(tester, search, '999');
    expect(find.text('مفيش صنف بالباركود أو السيريال ده'), findsOneWidget);
    expect(find.text('مفيش أصناف هنا.'), findsOneWidget);

    await type(tester, search, '');
    await settle(tester);
    await press(tester, find.text('شيل').first);
    await press(tester, find.widgetWithText(FilledButton, 'شيل'));
    expect(find.text('اكتب السبب'), findsOneWidget);
    await type(tester, 'السبب', 'اتكسر');
    await press(tester, find.widgetWithText(FilledButton, 'شيل'));
    expect(find.textContaining('تصحيح · 356001 · اتكسر'), findsOneWidget);
  });

  testWidgets('accessories by quantity and barcode', (tester) async {
    await open(tester);
    await press(tester, find.text('صنف جديد'));
    await press(tester, chip('إكسسوار'));
    await type(tester, 'اسم الصنف', 'كابل Type-C');
    await press(tester, find.text('اعمل باركود'));
    await type(tester, 'سعر الشراء', '50');
    await type(tester, 'سعر البيع', '90');
    await type(tester, 'الكمية', '10');
    await tester.pump();
    await press(tester, chip('خرج من الدرج'));
    await press(tester, find.text('حفظ'));
    expect(find.byType(AlertDialog), findsNothing);
    expect((await balances(tester))[drawer], 49500);

    await press(tester, find.text('بضاعة وصلت').first);
    await type(tester, 'سعر الشراء', '55');
    await type(tester, 'الكمية', '5');
    await tester.pump();
    await press(tester, chip('لأ'));
    await press(tester, find.text('حفظ'));
    expect(find.text('المتاح 15'), findsOneWidget);

    await press(tester, find.text('تصحيح الكمية'));
    await type(tester, 'الموجود فعلًا', '14');
    await type(tester, 'السبب', 'ناقص واحد');
    await press(tester, find.text('حفظ'));
    expect(find.text('المتاح 14'), findsOneWidget);

    await press(tester, find.text('تعديل'));
    await type(tester, 'سعر البيع', '95');
    await press(tester, find.text('حفظ'));
    expect(find.text('95'), findsNWidgets(2));

    // Found by its barcode from another filter's empty list too.
    await press(tester, chip('أجهزة جديدة'));
    expect(find.text('مفيش أصناف هنا.'), findsOneWidget);
    await press(tester, chip('إكسسوارات'));
    await scan(tester, search, '2000000000015');
    expect(find.text('المتاح 14'), findsOneWidget);
    await picture(tester, '17-accessory');

    // The purchase is among the movements; cancelled, it takes both back.
    await press(tester, section(Section.movements));
    expect(chip('البضاعة (1)'), findsOneWidget);
    await press(tester, chip('البضاعة (1)'));
    expect(find.textContaining('شراء بضاعة'), findsOneWidget);
    await press(tester, find.widgetWithText(TextButton, 'إلغاء'));
    await press(tester, find.widgetWithText(FilledButton, 'إلغاء العملية'));
    expect((await balances(tester))[drawer], 50000);
    final items = await real(
      tester,
      () => StockBook(db, userId: admin).items(),
    );
    expect(items.single.quantity, 4);
  });

  testWidgets('who may only look', (tester) async {
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        await StockBook(db, userId: admin).add(
          section: ProductSection.device,
          name: 'A15',
          price: 700000,
          first: const Arrival(
            cost: 612300,
            serials: ['S1'],
            fromDrawer: false,
          ),
        );
        await users.add(
          by: admin,
          username: 'ahmed',
          name: 'أحمد',
          password: 'secret2',
          permissions: {Permission.productsView},
        );
      },
    );
    await signIn(tester, 'ahmed', 'secret2');
    await press(tester, section(Section.products));
    await press(tester, find.text('A15'));
    expect(find.text('S1'), findsOneWidget);
    expect(find.text('صنف جديد'), findsNothing);
    expect(find.text('تعديل'), findsNothing);
    expect(find.text('شيل'), findsNothing);
    expect(find.textContaining('6,123'), findsNothing);
    expect(find.text('آخر سعر شراء'), findsNothing);
  });
}
