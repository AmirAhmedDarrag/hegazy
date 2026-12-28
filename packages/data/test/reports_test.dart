import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'client_day.dart';
import 'support.dart';

void main() {
  late FonkhanaDatabase db;
  late String admin;
  late ReportBook reports;
  var now = DateTime(2026, 12, 28, 20);
  DateTime clock() => now;

  setUp(() async {
    now = DateTime(2026, 12, 28, 20);
    db = FonkhanaDatabase(NativeDatabase.memory());
    admin = await addAdmin(db);
    reports = ReportBook(db, userId: admin);
  });
  tearDown(() => db.close());

  test('28 December: 707 from transfers and machines, by account', () async {
    await recordClientDay(db, admin, clock: clock);
    final r = await reports.report();
    expect((r.profit, r.transfers, r.sales.profit), (p(707), p(707), 0));
    expect(
      {for (final a in r.accounts) a.name: (a.count, a.profit ~/ 100)},
      {
        'خط 1': (1, 5),
        'خط 2': (13, 460),
        'إنستا باي': (2, 10),
        'فوري 1': (17, 219),
        'أوباي': (6, 13),
      },
    );
    expect(
      r.transfers,
      await Ledger(
        db,
        userId: admin,
      ).profit(from: DateTime(2026, 12, 28), to: DateTime(2026, 12, 29)),
    );
    expect(r.days.single.total, p(707));
    // Paying agents and filling machines earns nothing.
    expect((r.cashOut, r.goodsBought, r.differences), (0, 0, 0));
  });

  test('sales, returns, repairs and cash, over days and closings', () async {
    final ledger = Ledger(db, userId: admin, clock: clock);
    final stock = StockBook(db, userId: admin, clock: clock);
    final sales = SaleBook(db, userId: admin, clock: clock);
    final repairs = RepairBook(db, userId: admin, clock: clock);
    final days = DayBook(db, userId: admin, clock: clock);
    await ledger.opening(FonkhanaDatabase.drawerId, p(1000));
    final cable = await stock.add(
      name: 'كابل',
      section: ProductSection.accessory,
      price: p(90),
      first: Arrival(cost: p(50), quantity: 10, fromDrawer: true),
    );
    Future<String> sell(int quantity) => sales.sell([
      SaleLine(productId: cable, price: p(90), quantity: quantity),
    ], accountId: FonkhanaDatabase.drawerId);

    final first = await sell(3); // 120
    final item = (await sales.sale(first)).items.single.id;
    await sales.giveBack(first, {item: 1}); // -40
    await repairs.receive(
      RepairDetails(customer: 'م', device: 'A', fault: 'ش', cost: p(500)),
      paid: p(200),
    );
    await ledger.cashOut(p(30), note: 'شاي');
    await ledger.cashIn(p(10), note: 'فكة');
    var r = await reports.report();
    expect((r.sales.count, r.sales.sold, r.sales.returned), (1, p(270), p(90)));
    expect((r.sales.profit, r.repairs, r.profit), (p(80), p(200), p(280)));
    expect((r.cashIn, r.cashOut, r.goodsBought), (p(10), p(30), p(500)));

    // The drawer is found one pound over. That belongs to the day closed.
    final open = await days.open();
    await days.close(
      throughEntry: open.throughEntry,
      counted: {FonkhanaDatabase.drawerId: open.lines.first.expected + p(1)},
    );
    r = await reports.report();
    expect((r.profit, r.differences, r.days.length), (0, 0, 0));
    expect(r.from!.isAfter(now), isTrue);

    now = DateTime(2026, 12, 29, 1);
    final wrong = await sell(1); // 40
    now = DateTime(2026, 12, 30, 12);
    await ledger.cancel(wrong); // -40
    r = await reports.report(from: DateTime(2026, 12, 28));
    expect(r.differences, p(1));
    expect((r.sales.count, r.sales.sold, r.profit), (1, p(270), p(280)));
    expect(
      [for (final d in r.days) (d.day.day, d.total)],
      [(30, -p(40)), (29, p(40)), (28, p(280))],
    );
    r = await reports.report(
      from: DateTime(2026, 12, 29),
      to: DateTime(2026, 12, 30),
    );
    expect(r.profit, p(40));
    expect(
      r.sales.profit,
      await sales.profit(
        from: DateTime(2026, 12, 29),
        to: DateTime(2026, 12, 30),
      ),
    );
  });

  test('the drawer day by day, without openings', () async {
    final ledger = Ledger(db, userId: admin, clock: clock);
    await ledger.opening(FonkhanaDatabase.drawerId, p(1000));
    await ledger.cashIn(p(50), note: 'فكة');
    final wrong = await ledger.cashOut(p(30), note: 'شاي');
    now = DateTime(2026, 12, 29, 12);
    await ledger.cancel(wrong);
    await ledger.cashOut(p(10), note: 'شاي');
    final first = DateTime(2026, 12, 28);
    final second = DateTime(2026, 12, 29);
    final all = await reports.cash(from: first);
    expect(all, {
      first: (cashIn: p(50), cashOut: p(30)),
      second: (cashIn: 0, cashOut: -p(20)),
    });
    expect((await reports.cash(from: second)).keys, [second]);
    expect(await ReportBook.lastRecorded(db), now);
  });

  test('only for who may see profit', () async {
    final users = UserBook(db, hasher: quickHasher);
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
    );
    final theirs = ReportBook(db, userId: staff);
    await expectLater(theirs.report(), denies(Permission.profitView));
    await expectLater(theirs.watch().first, denies(Permission.profitView));
    await users.setPermissions(staff, {Permission.profitView}, by: admin);
    expect((await theirs.report()).profit, 0);
    await expectLater(
      theirs.cash(from: DateTime(2026)),
      denies(Permission.cashView),
    );
  });
}
