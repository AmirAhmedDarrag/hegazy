import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart' hide Table;
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import 'support.dart';

class _Kept implements LinkStore {
  final _all = <String, String>{};
  @override
  Future<String?> read(String key) async => _all[key];
  @override
  Future<void> write(String key, String? value) async =>
      value == null ? _all.remove(key) : _all[key] = value;
}

Future<int> _count(
  WidgetTester tester,
  TableInfo<Table, Object?> table,
) async => (await real(tester, () => db.select(table).get())).length;

Future<int> _drawer(WidgetTester tester) => real(
  tester,
  () async =>
      (await Ledger(db, userId: admin).balances())[FonkhanaDatabase.drawerId] ??
      0,
);

/// A shop with something of everything.
Future<void> _fill() async {
  final accounts = AccountBook(db, userId: admin);
  await accounts.addLine(name: 'خط 1');
  await accounts.addMachine('مكنة فوري');
  await accounts.addAgent(name: 'لاشين');
  final stock = StockBook(db, userId: admin);
  await stock.add(
    section: ProductSection.accessory,
    name: 'شاحن سريع',
    price: pounds(150),
    first: Arrival(cost: pounds(90), quantity: 5, fromDrawer: false),
  );
  await stock.add(
    section: ProductSection.device,
    name: 'سامسونج A15',
    price: pounds(7000),
    first: Arrival(
      cost: pounds(6200),
      serials: const ['351111111111111', '352222222222222'],
      fromDrawer: false,
    ),
  );
  await RepairBook(db, userId: admin).receive(
    RepairDetails(
      customer: 'محمود علي',
      phone: '01000000000',
      device: 'آيفون 11',
      fault: 'الشاشة مكسورة',
      cost: pounds(900),
    ),
    paid: pounds(200),
  );
}

void main() {
  testWidgets('a phone pairs, signs in, and works in every section', (
    tester,
  ) async {
    await start(tester, before: _fill);
    await enter(tester);
    await press(tester, find.text('ابعت البيانات'));
    await until(tester, find.textContaining('مفيش حاجة مسجّلة لك'));
    await picture(tester, 'home');

    // A sale of an accessory and of one of two devices.
    await press(tester, find.text('البيع'));
    await press(tester, find.text('بيع جديد'));
    await type(tester, 'اكتب الاسم أو السيريال', 'شاحن');
    await settle(tester);
    await picture(tester, 'found');
    await press(tester, find.text('شاحن سريع'));
    await type(tester, 'اكتب الاسم أو السيريال', 'سامسونج');
    await settle(tester);
    await press(tester, find.text('سامسونج A15'));
    await until(tester, find.text('352222222222222'));
    await press(tester, find.text('352222222222222'));
    await picture(tester, 'sell');
    await press(tester, find.widgetWithText(FilledButton, 'بيع'));
    await until(tester, find.textContaining('اتباع. فاتورة 1'));
    expect(await _count(tester, db.sales), 1);
    expect(await _drawer(tester), pounds(7350));
    await back(tester);
    await until(tester, find.textContaining('1 · '));
    await picture(tester, 'sales');

    // The charger comes back.
    await press(tester, find.textContaining('1 · '));
    await press(tester, find.text('مرتجع'));
    await press(tester, find.byTooltip('زوّد').first);
    await picture(tester, 'return');
    await press(tester, find.text('رجّع'));
    await until(tester, find.textContaining('مرتجع من فاتورة 1'));
    expect(await _count(tester, db.sales), 2);
    await back(tester);
    await back(tester);

    // A transfer.
    await press(tester, find.text('المحافظ'));
    await until(tester, find.text('خط 1'));
    await press(tester, find.text('خط 1'));
    await picture(tester, 'line');
    await type(tester, 'وصل المحفظة', '1000');
    await type(tester, 'العميل استلم', '990');
    await press(tester, find.text('تسجيل'));
    await until(tester, find.textContaining('اتسجلت'));
    await picture(tester, 'line_after');
    await back(tester);
    await back(tester);

    // Goods received.
    await press(tester, find.text('البضاعة'));
    await until(tester, find.text('شاحن سريع'));
    await picture(tester, 'products');
    await press(tester, find.text('شاحن سريع'));
    await until(tester, find.text('بضاعة وصلت'));
    await picture(tester, 'product');
    await press(tester, find.widgetWithText(FilledButton, 'بضاعة وصلت'));
    await type(tester, 'الكمية', '10');
    await press(tester, find.text('خرج من الدرج'));
    await picture(tester, 'receive');
    await press(tester, find.text('حفظ'));
    await until(tester, find.text('15'));
    await back(tester);
    await press(tester, find.text('صنف جديد'));
    await until(tester, fieldOf('اسم الصنف'));
    await picture(tester, 'add_product');
    await back(tester);
    await back(tester);

    // A repair taken in, and another handed over.
    await press(tester, find.text('الصيانة'));
    await until(tester, find.textContaining('آيفون 11'));
    await press(tester, find.text('استلام جهاز'));
    await type(tester, 'اسم العميل', 'سعيد');
    await type(tester, 'الجهاز', 'ريدمي 12');
    await type(tester, 'العطل', 'مش بيشحن');
    await picture(tester, 'repair_form');
    await press(tester, find.widgetWithText(FilledButton, 'استلام جهاز'));
    await until(tester, find.textContaining('ريدمي 12'));
    await picture(tester, 'repairs');
    await press(tester, find.textContaining('آيفون 11'));
    await until(tester, find.text('تسليم'));
    await picture(tester, 'repair');
    await press(tester, find.text('تسليم'));
    await picture(tester, 'deliver');
    await press(tester, find.text('تسليم'));
    await until(tester, find.textContaining('افتحها تاني'));
    await back(tester);
    await back(tester);

    // Two sales, a transfer, goods and two repairs: four steps and a payment.
    await press(tester, find.text('ابعت البيانات'));
    await until(tester, find.textContaining('كل حاجة وصلت للكمبيوتر'));
    await picture(tester, 'home_sent');

    // The rest only opens.
    for (final (name, title) in [
      ('machines', 'المكن'),
      ('agents', 'المناديب'),
      ('cash', 'النقدية'),
      ('credit', 'الآجل'),
      ('movements', 'الحركات'),
    ]) {
      await press(tester, find.text(title));
      await settle(tester);
      await picture(tester, name);
      await back(tester);
    }
    expect(find.text('الأرباح'), findsNothing);

    // The day is counted and closed.
    await press(tester, find.text('تقفيل اليوم'));
    await until(tester, find.text('الفعلي'));
    await tester.enterText(find.byType(TextField).first, '1');
    await settle(tester);
    await picture(tester, 'closing');
    await press(tester, find.widgetWithText(FilledButton, 'قفل اليوم'));
    await picture(tester, 'closing_ask');
    await press(tester, find.text('قفل اليوم'));
    await until(tester, find.text('أيام اتقفلت'));
    expect(await _count(tester, db.dayClosings), 1);
    await press(tester, find.text('أيام اتقفلت'));
    await press(tester, find.byType(ListTile));
    await until(tester, find.text('ما اتعدّش'));
    await picture(tester, 'closed_day');
    expect(tester.takeException(), isNull);
  });

  testWidgets('what others record shows by itself', (tester) async {
    await start(tester, before: _fill);
    await enter(tester);
    await press(tester, find.text('النقدية'));
    await until(tester, find.textContaining('دفعة صيانة'));

    // The other phone.
    late final ShopLink other;
    addTearDown(() => tester.runAsync(() => other.close()));
    await tester.runAsync(() async {
      // Made here, for its futures to belong to real time.
      other = ShopLink(_Kept());
      await other.open();
      await other.pair(
        server.offer(['127.0.0.1'], onPaired: () {}),
        name: 'موبايل تاني',
      );
      if (!other.state.isOnline) {
        await other.states
            .firstWhere((s) => s.isOnline)
            .timeout(const Duration(seconds: 5));
      }
      await other.signIn('admin', 'secret1');
      await RemoteShop(other).recordMoney(
        OperationKind.cashIn,
        FonkhanaDatabase.drawerId,
        first: pounds(300),
        note: 'عربون',
        what: 'نقدية',
      );
    });
    final clock = Stopwatch()..start();
    await until(tester, find.textContaining('عربون'));
    expect(clock.elapsed, lessThan(const Duration(seconds: 2)));
  });

  testWidgets('with no computer it says nothing was recorded', (tester) async {
    await start(tester, before: _fill);
    await enter(tester);
    await press(tester, find.text('النقدية'));
    await until(tester, find.textContaining('دفعة صيانة'));
    await tester.runAsync(server.stop);
    await until(tester, find.textContaining('مفيش اتصال بكمبيوتر المحل'));
    await type(tester, 'المبلغ', '100');
    await type(tester, 'البيان', 'فاتورة كهربا');
    await press(tester, find.text('تسجيل'));
    await until(tester, find.textContaining('ما اتسجلش حاجة'));
    await picture(tester, 'offline');
    expect(await _count(tester, db.moneyOperations), 1);
    // What was typed is kept, to be sent again by the person.
    expect(find.text('فاتورة كهربا'), findsOneWidget);
  });

  testWidgets('who may only see the sales gets nothing else', (tester) async {
    await start(tester, may: {Permission.salesView}, before: _fill);
    await enter(tester);
    expect(find.text('البيع'), findsOneWidget);
    for (final other in ['المحافظ', 'النقدية', 'البضاعة', 'تقفيل اليوم']) {
      expect(find.text(other), findsNothing);
    }
    await press(tester, find.text('البيع'));
    await until(tester, find.text('مفيش فواتير هنا.'));
    expect(find.text('بيع جديد'), findsNothing);
  });

  testWidgets('the profits are for who may see them', (tester) async {
    await start(tester, may: {...Permission.values}, before: _fill);
    await enter(tester);
    await press(tester, find.text('الأرباح'));
    await until(tester, find.text('الإجمالي'));
    await picture(tester, 'reports');
    await press(tester, find.text('آخر 7 أيام'));
    expect(tester.takeException(), isNull);
  });
}
