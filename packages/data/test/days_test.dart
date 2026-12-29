import 'dart:io';

import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late Ledger ledger;
  late AccountBook book;
  late DayBook days;
  late String admin, line, fawry;
  var now = DateTime(2026, 12, 28, 12);
  const drawer = FonkhanaDatabase.drawerId;

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher);
    admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin, clock: () => now);
    book = AccountBook(db, userId: admin);
    days = DayBook(db, userId: admin, clock: () => now);
    line = await book.addLine(name: 'خط 1');
    fawry = await book.addMachine('فوري 1');
    await ledger.opening(drawer, p(1000));
  });
  tearDown(() => db.close());

  Future<DayLine> open(String id) async =>
      (await days.open()).lines.firstWhere((l) => l.accountId == id);
  Future<String> close([Map<String, int> counted = const {}]) async => days
      .close(throughEntry: (await days.open()).throughEntry, counted: counted);
  (int, int, int, int) figures(DayLine l) =>
      (l.opened ~/ 100, l.moneyIn ~/ 100, l.moneyOut ~/ 100, l.expected ~/ 100);

  test('a day runs to its closing, past midnight and wrong clocks', () async {
    await ledger.walletIn(line, received: p(100), paidOut: p(90));
    now = DateTime(2026, 12, 29, 1);
    await ledger.cashIn(p(5), note: 'x');
    expect(figures(await open(drawer)), (1000, 5, 90, 915));
    await close();
    // The computer's clock goes back; the next day is still the next day.
    now = DateTime(2026, 12, 27);
    await ledger.cashIn(p(7), note: 'y');
    expect(figures(await open(drawer)), (915, 7, 0, 922));
    expect(await days.movements(), hasLength(1));
  });

  test('a difference is recorded, kept, and opens the next day', () async {
    final id = await close({drawer: p(980), line: 0});
    final lines = {for (final l in await days.linesOf(id)) l.accountId: l};
    expect(lines[drawer]!.counted, p(980));
    expect(lines[drawer]!.difference, p(-20));
    expect(lines[line]!.difference, 0);
    expect(lines[fawry]!.counted, isNull, reason: 'nobody counted it');
    expect(await ledger.balance(drawer), p(980));
    expect(figures(await open(drawer)), (980, 0, 0, 980));

    final moved = await days.movements(closingId: id);
    expect(moved.first.kind, OperationKind.adjustment);
    expect(moved.first.by, 'الأدمن');
    await expectLater(
      ledger.cancel(moved.first.id),
      refuses(MoneyProblem.cannotCancel),
    );
    expect(await ledger.profit(from: DateTime(2020), to: DateTime(2100)), 0);
  });

  test('cancelling: in the same day nothing shows, later it does', () async {
    await ledger.cancel(await ledger.cashIn(p(50), note: 'x'));
    expect(figures(await open(drawer)), (1000, 0, 0, 1000));
    final kept = await ledger.cashIn(p(30), note: 'x');
    final id = await close();
    await ledger.cancel(kept);
    expect(figures(await open(drawer)), (1030, 0, 30, 1000));
    // The closed day did not change.
    final closed = (await days.linesOf(id)).first;
    expect(figures(closed), (1000, 30, 0, 1030));
  });

  test('a closed day cannot be changed or deleted', () async {
    await close();
    for (final sql in [
      'UPDATE day_closings SET at = 1',
      'DELETE FROM day_closings',
      'UPDATE day_closing_lines SET counted = 1',
      'DELETE FROM day_closing_lines',
    ]) {
      await expectLater(db.customStatement(sql), throwsA(anything));
    }
  });

  test('refuses a day that moved on, an empty one, and bad counts', () async {
    final seen = (await days.open()).throughEntry;
    await ledger.cashIn(p(1), note: 'from a phone');
    await expectLater(
      days.close(throughEntry: seen, counted: {drawer: p(1000)}),
      refuses(MoneyProblem.dayChanged),
    );
    await expectLater(close({drawer: -1}), refuses(MoneyProblem.notPositive));
    await expectLater(close({'x': 1}), refuses(MoneyProblem.wrongAccount));
    expect(await days.closed(), isEmpty);
    await close();
    await expectLater(close(), refuses(MoneyProblem.nothingToClose));
    // An empty day whose count differs is worth closing.
    await close({drawer: p(1)});
    final closed = await days.closed();
    expect(closed, hasLength(2));
    expect(closed.first.since, closed.last.at);
    expect(closed.last.since, isNull);
  });

  test('permissions', () async {
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.closingView},
    );
    final other = DayBook(db, userId: staff);
    final day = await other.open();
    await expectLater(
      other.close(throughEntry: day.throughEntry, counted: {}),
      denies(Permission.closingRecord),
    );
    await expectLater(other.movements(), denies(Permission.movementsView));
    await users.setPermissions(staff, {Permission.closingRecord}, by: admin);
    await other.close(throughEntry: day.throughEntry, counted: {drawer: 1});
    await users.setPermissions(staff, {}, by: admin);
    await expectLater(other.open(), denies(Permission.closingView));
    await expectLater(other.closed(), denies(Permission.closingView));
    await expectLater(other.linesOf('x'), denies(Permission.closingView));
  });

  test('movements: by day, by search, and only what may be seen', () async {
    await ledger.walletIn(line, received: p(100), paidOut: p(90), note: 'سيد');
    final first = await close();
    await ledger.onCredit(
      name: 'محمد',
      phone: '0123',
      (id) => ledger.machineService(
        fawry,
        amount: p(9),
        charged: p(10),
        customerId: id,
      ),
    );
    await ledger.cashOut(p(33.5), note: 'كهربا 100%');

    Future<List<OperationKind>> kinds(
      DayBook book, {
      String? closing,
      bool all = false,
      String search = '',
      int? amount,
    }) async => [
      for (final o in await book.movements(
        closingId: closing,
        all: all,
        search: search,
        amount: amount,
      ))
        o.kind,
    ];
    const service = OperationKind.machineService;
    const out = OperationKind.cashOut, arrived = OperationKind.walletIn;
    expect(await kinds(days), [out, service]);
    expect(await kinds(days, closing: first), [arrived, OperationKind.opening]);
    expect(await kinds(days, all: true), hasLength(4));
    expect(await kinds(days, all: true, search: 'سيد'), [arrived]);
    expect(await kinds(days, search: 'سيد'), isEmpty);
    expect(await kinds(days, search: 'محمد'), [service]);
    expect(await kinds(days, search: '0123'), [service]);
    expect(await kinds(days, search: '%'), [out]);
    expect(await kinds(days, search: '33.5', amount: p(33.5)), [out]);
    expect(await kinds(days, search: "'"), isEmpty);
    expect((await days.movements()).last.entries, hasLength(2));

    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.movementsView, Permission.machinesView},
    );
    final other = DayBook(db, userId: staff);
    expect(await kinds(other, all: true), [service]);
    expect(
      (await other.movements()).single.entries.last.account,
      'الآجل',
      reason: 'the customer is not named',
    );
    expect(await kinds(other, search: 'محمد'), isEmpty);
    // The cash that moved with a transfer does not show the transfer.
    await users.setPermissions(staff, {
      Permission.movementsView,
      Permission.cashView,
    }, by: admin);
    expect(await kinds(other, all: true), [out, OperationKind.opening]);
  });

  test('any number of agents, each on any machine', () async {
    final opay = await book.addMachine('أوباي');
    final a = await book.addAgent(name: 'لاشين', phone: '012');
    final b = await book.addAgent(name: 'سامح');
    await ledger.agentTopUp(a, fawry, p(100));
    await ledger.agentTopUp(a, opay, p(50));
    await ledger.agentTopUp(b, opay, p(20));
    await ledger.agentPayment(a, p(120));
    expect(await ledger.owedToAgent(a), p(30));
    expect(await ledger.owedToAgent(b), p(20));
    expect(await ledger.balance(opay), p(70));
    await book.edit(a, name: 'محمد لاشين', phone: '012');
    await book.setActive(b, active: false);
    await expectLater(
      ledger.agentTopUp(b, opay, p(1)),
      refuses(MoneyProblem.accountClosed),
    );
    await expectLater(
      ledger.agentTopUp(fawry, opay, p(1)),
      refuses(MoneyProblem.wrongAccount),
    );
  });

  test('data from before closings and free agents is kept', () async {
    final dir = Directory.systemTemp.createTempSync('fonkhana');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/fonkhana.db');
    final fresh = FonkhanaDatabase.open(file);
    final id = await addAdmin(fresh);
    final old = Ledger(fresh, userId: id);
    await old.opening(drawer, p(10));
    final machine = await AccountBook(fresh, userId: id).addMachine('أمان');
    final agent = await AccountBook(fresh, userId: id).addAgent(name: 'مندوب');
    await old.agentTopUp(agent, machine, p(5));
    await fresh.close();
    // As the first version had it.
    sqlite3.open(file.path)
      ..execute('DROP TABLE user_actions')
      ..execute('DROP INDEX entries_sum')
      ..execute('DROP INDEX entries_owed')
      ..execute('DROP INDEX operations_by_time')
      ..execute('DROP TABLE phones')
      ..execute('DROP TABLE phone_requests')
      ..execute('DROP TABLE repair_events')
      ..execute('DROP TABLE repair_payments')
      ..execute('DROP TABLE repairs')
      ..execute('DROP TABLE sale_items')
      ..execute('DROP TABLE sales')
      ..execute('DROP TABLE stock_movements')
      ..execute('DROP TABLE product_pieces')
      ..execute('DROP TABLE products')
      ..execute('DROP TABLE day_closing_lines')
      ..execute('DROP TABLE day_closings')
      ..execute('ALTER TABLE users DROP COLUMN deleted')
      ..execute('ALTER TABLE accounts DROP COLUMN deleted')
      ..execute('ALTER TABLE customers DROP COLUMN deleted')
      ..execute(
        'ALTER TABLE accounts ADD COLUMN machine_id TEXT REFERENCES accounts (id)',
      )
      ..execute(
        "UPDATE accounts SET machine_id = '$machine' "
        "WHERE id = '$agent'",
      )
      ..execute('PRAGMA user_version = 1')
      ..close();

    final upgraded = FonkhanaDatabase.open(file);
    addTearDown(upgraded.close);
    final again = Ledger(upgraded, userId: id);
    expect(await again.balance(drawer), p(10));
    expect(await again.owedToAgent(agent), p(5));
    final book = DayBook(upgraded, userId: id);
    await book.close(
      throughEntry: (await book.open()).throughEntry,
      counted: {},
    );
    await expectLater(
      upgraded.customStatement('DELETE FROM day_closings'),
      throwsA(anything),
    );
    // The goods came later still; they work as in a new database.
    final stock = StockBook(upgraded, userId: id);
    await stock.add(
      section: ProductSection.accessory,
      name: 'سماعة',
      price: p(2),
      first: Arrival(cost: p(1), quantity: 3, fromDrawer: true),
    );
    expect((await stock.items()).single.quantity, 3);
    final sales = SaleBook(upgraded, userId: id);
    await sales.sell([
      SaleLine(
        productId: (await stock.items()).single.id,
        quantity: 2,
        price: p(2),
      ),
    ]);
    expect((await sales.sales()).single.total, p(4));
    await expectLater(
      upgraded.customStatement('DELETE FROM sale_items'),
      throwsA(anything),
    );
    await expectLater(
      upgraded.customStatement('DELETE FROM stock_movements'),
      throwsA(anything),
    );
    final repairs = RepairBook(upgraded, userId: id);
    await repairs.receive(
      const RepairDetails(customer: 'محمد', device: 'A15', fault: 'شاشة'),
      paid: p(5),
    );
    expect((await repairs.repairs()).single.paid, p(5));
    await expectLater(
      upgraded.customStatement('DELETE FROM repair_payments'),
      throwsA(anything),
    );
    final indexes = await upgraded
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND (name LIKE 'stock_%' OR name LIKE 'pieces_%')",
        )
        .get();
    expect(indexes, hasLength(5));
    final broken = await upgraded
        .customSelect('PRAGMA foreign_key_check')
        .get();
    expect(broken, isEmpty);
  });
}
