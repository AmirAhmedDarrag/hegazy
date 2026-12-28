import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../../packages/data/test/client_day.dart';
import 'support.dart';

void main() {
  Future<void> seed() async {
    admin = (await users.createAdmin(
      username: 'admin',
      name: 'الحاج سامي',
      password: 'secret1',
    )).id;
    await recordClientDay(db, admin);
    final stock = StockBook(db, userId: admin);
    final cable = await stock.add(
      name: 'كابل Type-C',
      section: ProductSection.accessory,
      price: 9000,
      first: const Arrival(cost: 5000, quantity: 10, fromDrawer: true),
    );
    await SaleBook(
      db,
      userId: admin,
    ).sell([SaleLine(productId: cable, price: 9000, quantity: 2)]);
    final repairs = RepairBook(db, userId: admin);
    await repairs.receive(
      const RepairDetails(
        customer: 'محمد',
        device: 'Samsung A15',
        fault: 'شاشة',
        cost: 50000,
      ),
      paid: 20000,
    );
    final ready = await repairs.receive(
      const RepairDetails(customer: 'سيد', device: 'Oppo', fault: 'بطارية'),
    );
    await repairs.setReady(ready, ready: true);
    await users.add(
      by: admin,
      username: 'ahmed',
      name: 'أحمد',
      password: 'secret2',
    );
  }

  testWidgets('home shows the balances, and the report its profit', (
    tester,
  ) async {
    await start(tester, before: seed);
    await signIn(tester, 'admin', 'secret1');
    // 15545, less 500 of goods, plus 180 sold and 200 for a repair.
    expect(find.text('15,425'), findsOneWidget);
    expect(find.text('26,330'), findsOneWidget);
    expect(find.text('ليك عند العملاء (آجل)'), findsOneWidget);
    expect(find.text('أجهزة في الصيانة: 2'), findsOneWidget);
    // 707 from transfers, 80 from the sale, 200 from the repair.
    expect(find.text('987'), findsOneWidget);
    await picture(tester, '26-home');

    // It follows what happens anywhere.
    await real(
      tester,
      () => Ledger(db, userId: admin).cashIn(10000, note: 'فكة'),
    );
    await settle(tester);
    expect(find.text('15,525'), findsOneWidget);

    await press(tester, find.text('أوباي').first);
    expect(find.text(Section.machines.label), findsNWidgets(2));

    await press(tester, section(Section.reports));
    expect(find.text('987'), findsOneWidget);
    expect(find.text('460'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await picture(tester, '27-reports');
    for (final period in ['آخر 7 أيام', 'الشهر ده']) {
      await press(tester, find.text(period));
      expect(find.text('987'), findsOneWidget, reason: period);
    }
    await press(tester, find.text('الشهر اللي فات'));
    expect(find.text('987'), findsNothing);
    expect(find.text('مفيش عمليات في المدة دي.'), findsOneWidget);

    await press(tester, find.text('من يوم ليوم'));
    await tester.pump(const Duration(seconds: 1));
    // One day: today, chosen as the first and as the last.
    final today = find.descendant(
      of: find.byType(DateRangePickerDialog),
      matching: find.text('${DateTime.now().day}'),
    );
    await press(tester, today.last);
    await press(tester, today.last);
    await picture(tester, '28-range');
    await press(tester, find.text('اعرض'));
    expect(find.byType(DateRangePickerDialog), findsNothing);
    expect(find.text('987'), findsOneWidget);
  });

  testWidgets('staff see neither the profit nor what was taken from them', (
    tester,
  ) async {
    await start(tester, before: seed);
    await signIn(tester, 'ahmed', 'secret2');
    expect(find.text('15,425'), findsOneWidget);
    expect(find.textContaining('أرباح'), findsNothing);
    expect(find.text('987'), findsNothing);
    final ahmed = (await real(
      tester,
      () => db.select(db.users).get(),
    )).firstWhere((u) => !u.isAdmin).id;
    await real(
      tester,
      () => users.setPermissions(ahmed, {Permission.machinesView}, by: admin),
    );
    await settle(tester);
    expect(find.text('15,425'), findsNothing);
    expect(find.text('8,497'), findsOneWidget);
    expect(find.textContaining('حركات اليوم'), findsNothing);
    expect(find.textContaining('أجهزة في الصيانة'), findsNothing);
  });
}
