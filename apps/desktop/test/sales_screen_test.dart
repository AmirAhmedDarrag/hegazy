import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/printer.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const search = 'امسح الباركود، أو اكتب السيريال أو الاسم';
  const drawer = FonkhanaDatabase.drawerId;
  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
  late List<(Uint8List, String)> printed;

  Future<void> open(WidgetTester tester) async {
    printed = [];
    printDocument = (job) async {
      printed.add((await job.layout(job.page), job.name));
      return Printed.sent;
    };
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        final book = AccountBook(db, userId: admin);
        await book.addLine(name: 'خط 1');
        await book.addLine(name: 'خط 2');
        await book.addMachine('فوري 1');
        final stock = StockBook(db, userId: admin);
        await stock.add(
          section: ProductSection.device,
          name: 'iPhone 13',
          price: 1200000,
          first: const Arrival(
            cost: 1000000,
            serials: ['356001', '356002'],
            fromDrawer: false,
          ),
        );
        await stock.add(
          section: ProductSection.accessory,
          name: 'كابل Type-C',
          barcode: '6221',
          price: 9000,
          first: const Arrival(cost: 5000, quantity: 3, fromDrawer: false),
        );
      },
    );
    await signIn(tester, 'admin', 'secret1');
    await press(tester, section(Section.sales));
  }

  Future<void> scan(WidgetTester tester, String code) async {
    await type(tester, search, code);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  Future<List<int>> quantities(WidgetTester tester) => real(
    tester,
    () async => [
      for (final i in await StockBook(db, userId: admin).items()) i.quantity,
    ],
  );

  testWidgets('scan, sell and print; then part of it back', (tester) async {
    await open(tester);
    await scan(tester, '356002');
    await scan(tester, '6221');
    await scan(tester, '٦٢٢١');
    expect(find.text('12,180'), findsOneWidget);
    await scan(tester, '356002');
    expect(find.text('الجهاز ده موجود في الفاتورة'), findsOneWidget);
    await scan(tester, '6221');
    await scan(tester, '6221');
    expect(find.textContaining('أكتر من المتاح'), findsOneWidget);
    await press(tester, find.byTooltip('قلّل'));
    await tester.enterText(
      find.widgetWithText(TextField, 'السعر').first,
      '11900',
    );
    await tester.pump();
    expect(find.text('12,080'), findsOneWidget);
    await picture(tester, '18-sale');

    await press(tester, find.text('بيع + طباعة'));
    // Drawing the paper takes real time.
    for (var i = 0; i < 20 && printed.isEmpty; i++) {
      await settle(tester);
    }
    expect(tester.takeException(), isNull);
    expect(printed.single.$2, 'فاتورة 1');
    final pdf = printed.single.$1;
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(pdf.length, greaterThan(5000));
    final keep = Platform.environment['FONKHANA_PICTURES'];
    if (keep != null) File('$keep/invoice.pdf').writeAsBytesSync(pdf);
    await picture(tester, '19-invoice');
    await press(tester, find.text('قفل'));
    expect((await balances(tester))[drawer], 12080);
    expect(await quantities(tester), [1, 1]);

    await press(tester, chip('الفواتير والمرتجع'));
    await press(tester, find.textContaining('1 · iPhone 13'));
    await press(tester, find.text('مرتجع'));
    await press(tester, find.text('رجّع'));
    expect(find.text('اختار اللي رجع'), findsOneWidget);
    await press(tester, find.byTooltip('زوّد كابل Type-C'));
    expect(find.text('90'), findsOneWidget);
    await picture(tester, '20-return');
    await press(tester, find.text('رجّع'));
    expect(find.byType(AlertDialog), findsNothing);
    expect((await balances(tester))[drawer], 11990);
    expect(await quantities(tester), [1, 2]);
    expect(find.textContaining('رجع 1'), findsOneWidget);
    await picture(tester, '21-invoices');

    await press(tester, section(Section.movements));
    expect(chip('البيع (2)'), findsOneWidget);
    expect(find.textContaining('(356002)'), findsOneWidget);
  });

  testWidgets('by name, into a wallet, a machine, and on credit', (
    tester,
  ) async {
    await open(tester);
    // Of two devices, which one leaves is asked.
    await type(tester, search, 'iphone');
    await settle(tester);
    await press(tester, find.widgetWithText(ListTile, 'iPhone 13'));
    await press(tester, find.text('356001'));
    await press(tester, chip('محفظة'));
    await press(tester, find.text('بيع'));
    expect(find.textContaining('اختار الفلوس دخلت على'), findsOneWidget);
    await press(tester, find.byType(DropdownMenu<String>));
    await press(tester, find.text('خط 2').last);
    await press(tester, find.widgetWithText(OutlinedButton, 'بيع'));
    expect(find.textContaining('فاتورة 1 بـ12,000'), findsOneWidget);
    expect(printed, isEmpty);
    final line = await idOf(tester, 'خط 2');
    expect((await balances(tester))[line], 12000);

    await scan(tester, '6221');
    await press(tester, chip('فيزا'));
    expect(find.text('هتدخل على فوري 1'), findsOneWidget);
    await press(tester, find.widgetWithText(OutlinedButton, 'بيع'));
    final machine = await idOf(tester, 'فوري 1');
    expect((await balances(tester))[machine], 90);

    await scan(tester, 'كابل');
    await press(tester, chip('آجل'));
    await press(tester, find.widgetWithText(OutlinedButton, 'بيع'));
    expect(find.text('اكتب الاسم'), findsOneWidget);
    await type(tester, 'اسم العميل', 'محمد');
    await press(tester, find.widgetWithText(OutlinedButton, 'بيع'));
    final now = await balances(tester);
    expect((now[FonkhanaDatabase.creditId], now[drawer]), (90, 0));
    expect(await quantities(tester), [1, 1]);

    await scan(tester, 'مش موجود');
    expect(find.textContaining('مفيش صنف'), findsOneWidget);
  });

  testWidgets('a printer that fails loses no sale', (tester) async {
    await open(tester);
    var asked = false;
    printDocument = (_) async {
      asked = true;
      throw Exception('no printer');
    };
    await scan(tester, '6221');
    await press(tester, find.text('بيع + طباعة'));
    final told = find.textContaining('بس كل حاجة متسجلة');
    for (var i = 0; i < 20 && told.evaluate().isEmpty; i++) {
      await settle(tester);
    }
    expect(told, findsOneWidget);
    expect(asked, isTrue);
    expect((await balances(tester))[drawer], 90);
  });

  testWidgets('who may only look', (tester) async {
    await open(tester);
    await scan(tester, '6221');
    await press(tester, find.widgetWithText(OutlinedButton, 'بيع'));
    await tester.runAsync(
      () => users.add(
        by: admin,
        username: 'ahmed',
        name: 'أحمد',
        password: 'secret2',
        permissions: {Permission.salesView},
      ),
    );
    await press(tester, find.byTooltip('خروج'));
    await signIn(tester, 'ahmed', 'secret2');
    await press(tester, section(Section.sales));
    expect(find.text('بيع جديد'), findsNothing);
    await press(tester, find.textContaining('1 · كابل'));
    expect(find.text('الفاتورة'), findsOneWidget);
    expect(find.text('مرتجع'), findsNothing);
  });
}
