import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  // The reopening test closes one database before it opens the next.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FonkhanaDatabase db;
  late Ledger ledger;
  late AccountBook book;
  late String line, fawry, agent, customer;
  var now = DateTime(2026, 12, 28, 12);

  const drawer = FonkhanaDatabase.drawerId;
  const instapay = FonkhanaDatabase.instapayId;
  const credit = FonkhanaDatabase.creditId;

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    db = FonkhanaDatabase(NativeDatabase.memory());
    final admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin, clock: () => now);
    book = AccountBook(db, userId: admin);
    line = await book.addLine(name: 'خط 1', phone: '01000000000');
    fawry = await book.addMachine('فوري 1');
    agent = await book.addAgent(name: 'لاشين');
    customer = await book.addCustomer(name: 'عميل');
  });
  tearDown(() => db.close());

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');

  group('the plan\'s examples', () {
    // name, record, wallet or machine, drawer, profit (pounds)
    final examples =
        <(String, Future<String> Function(), String Function(), int, int, int)>[
          (
            'transfer in',
            () => ledger.walletIn(line, received: p(1000), paidOut: p(990)),
            () => line,
            1000,
            -990,
            10,
          ),
          (
            'transfer in, InstaPay',
            () => ledger.walletIn(instapay, received: p(1000), paidOut: p(990)),
            () => instapay,
            1000,
            -990,
            10,
          ),
          (
            'machine service',
            () => ledger.machineService(fawry, amount: p(100), charged: p(105)),
            () => fawry,
            -100,
            105,
            5,
          ),
          (
            'transfer out',
            () => ledger.walletOut(line, sent: p(1000), charged: p(1010)),
            () => line,
            -1000,
            1010,
            10,
          ),
          (
            'machine top-up from the drawer',
            () => ledger.machineTopUp(fawry, p(500)),
            () => fawry,
            500,
            -500,
            0,
          ),
          (
            'card withdrawal',
            () =>
                ledger.cardWithdrawal(fawry, drawn: p(5050), paidOut: p(4950)),
            () => fawry,
            5050,
            -4950,
            100,
          ),
        ];
    for (final (name, record, account, other, cash, profit) in examples) {
      test('$name, then cancelled', () async {
        final id = await record();
        expect(await ledger.balance(account()), p(other));
        expect(await ledger.balance(drawer), p(cash));
        expect(await ledger.profitOf(id), p(profit));

        await ledger.cancel(id);
        expect((await ledger.balances()).values, everyElement(0));
        expect(
          await ledger.profit(from: DateTime(2026), to: DateTime(2027)),
          0,
        );
        expect(await count('money_operations'), 2, reason: 'both stay');
      });
    }

    test('agent: filled now, paid in parts', () async {
      await ledger.agentTopUp(agent, fawry, p(5000));
      expect(await ledger.balance(fawry), p(5000));
      expect(await ledger.balance(drawer), 0);
      expect(await ledger.owedToAgent(agent), p(5000));

      await ledger.agentPayment(agent, p(2000));
      expect(await ledger.owedToAgent(agent), p(3000));
      await ledger.agentPayment(agent, p(3000));
      expect(await ledger.owedToAgent(agent), 0);
      expect(await ledger.balance(drawer), p(-5000));
      expect(await ledger.profit(from: DateTime(2026), to: DateTime(2027)), 0);
    });

    test('credit: transfer now, collected in parts', () async {
      final id = await ledger.walletOut(
        line,
        sent: p(1000),
        charged: p(1010),
        customerId: customer,
      );
      expect(await ledger.balance(line), p(-1000));
      expect(await ledger.balance(drawer), 0);
      expect(await ledger.owedBy(customer), p(1010));
      expect(await ledger.profitOf(id), p(10));

      final part = await ledger.creditCollection(customer, p(400));
      expect(await ledger.owedBy(customer), p(610));
      expect(await ledger.profitOf(part), 0);
      await ledger.creditCollection(customer, p(610));
      expect(await ledger.owedBy(customer), 0);
      expect(await ledger.balance(credit), 0);
      expect(await ledger.balance(drawer), p(1010));
    });
  });

  test('cash in and out is never profit, and needs a note', () async {
    await ledger.cashIn(p(300), note: 'فكة');
    await ledger.cashOut(p(50), note: 'مصاريف');
    expect(await ledger.balance(drawer), p(250));
    expect(await ledger.profit(from: DateTime(2026), to: DateTime(2027)), 0);
    await expectLater(
      ledger.cashOut(p(1), note: ' '),
      refuses(MoneyProblem.noteMissing),
    );
  });

  test('a failure half way leaves nothing', () async {
    await db.customStatement(
      'CREATE TRIGGER fail BEFORE INSERT ON money_entries '
      "WHEN NEW.account_id = 'drawer' BEGIN SELECT RAISE(ABORT, 'x'); END",
    );
    await expectLater(
      ledger.walletIn(line, received: p(1000), paidOut: p(990)),
      throwsA(anything),
    );
    expect(await count('money_operations'), 0);
    expect(await count('money_entries'), 0);
  });

  test('the same id is recorded once', () async {
    for (var i = 0; i < 2; i++) {
      final id = await ledger.walletIn(
        line,
        received: p(1000),
        paidOut: p(990),
        id: 'from-phone',
      );
      expect(id, 'from-phone');
    }
    expect(await ledger.balance(line), p(1000));
  });

  test('operations sent together are all counted', () async {
    await Future.wait([
      for (var i = 0; i < 20; i++)
        ledger.walletIn(line, received: p(100), paidOut: p(99)),
    ]);
    expect(await ledger.balance(line), p(2000));
    expect(await ledger.balance(drawer), p(-1980));
  });

  test('history cannot be changed or deleted', () async {
    await ledger.cashIn(p(10), note: 'x');
    for (final sql in [
      'UPDATE money_entries SET amount = 1',
      'DELETE FROM money_entries',
      "UPDATE money_operations SET note = 'y'",
      'DELETE FROM money_operations',
    ]) {
      await expectLater(db.customStatement(sql), throwsA(anything));
    }
    expect(await ledger.balance(drawer), p(10));
  });

  test('opening balances, once for each account', () async {
    await ledger.opening(drawer, p(28230));
    await ledger.opening(fawry, p(13914));
    await ledger.opening(agent, p(700));
    final debt = await ledger.opening(credit, p(200), customerId: customer);
    expect(await ledger.balance(drawer), p(28230));
    expect(await ledger.owedToAgent(agent), p(700));
    expect(await ledger.owedBy(customer), p(200));
    await expectLater(
      ledger.opening(drawer, p(1)),
      refuses(MoneyProblem.openingExists),
    );
    await expectLater(
      ledger.opening(credit, p(1)),
      refuses(MoneyProblem.customerUnknown),
    );
    // A second customer has an opening of their own.
    final other = await book.addCustomer(name: 'تاني');
    await ledger.opening(credit, p(5), customerId: other);
    // Entered wrongly, cancelled, entered again.
    await ledger.cancel(debt);
    await ledger.opening(credit, p(250), customerId: customer);
    expect(await ledger.owedBy(customer), p(250));
    expect(await ledger.profit(from: DateTime(2026), to: DateTime(2027)), 0);
  });

  group('refuses', () {
    test('zero, negative, wrong and closed accounts', () async {
      await expectLater(
        ledger.walletIn(line, received: 0, paidOut: p(1)),
        refuses(MoneyProblem.notPositive),
      );
      await expectLater(
        ledger.walletOut(line, sent: p(1), charged: -1),
        refuses(MoneyProblem.notPositive),
      );
      await expectLater(
        ledger.walletIn(fawry, received: p(1), paidOut: p(1)),
        refuses(MoneyProblem.wrongAccount),
      );
      await expectLater(
        ledger.machineTopUp(line, p(1)),
        refuses(MoneyProblem.wrongAccount),
      );
      await book.setActive(line, active: false);
      await expectLater(
        ledger.walletIn(line, received: p(1), paidOut: p(1)),
        refuses(MoneyProblem.accountClosed),
      );
      await expectLater(
        book.setActive(drawer, active: false),
        refuses(MoneyProblem.notFound),
      );
      expect(await count('money_operations'), 0);
    });

    test('more than is owed', () async {
      await expectLater(
        ledger.creditCollection(customer, p(1)),
        refuses(MoneyProblem.moreThanOwed),
      );
      await expectLater(
        ledger.agentPayment(agent, p(1)),
        refuses(MoneyProblem.moreThanOwed),
      );
    });

    test(
      'an unknown customer',
      () => expectLater(
        ledger.walletOut(line, sent: 1, charged: 1, customerId: 'nobody'),
        refuses(MoneyProblem.customerUnknown),
      ),
    );

    test('cancelling twice, a cancellation, or nothing', () async {
      final id = await ledger.cashIn(p(10), note: 'x');
      final undo = await ledger.cancel(id);
      await expectLater(
        ledger.cancel(id),
        refuses(MoneyProblem.alreadyCancelled),
      );
      await expectLater(
        ledger.cancel(undo),
        refuses(MoneyProblem.cannotCancel),
      );
      await expectLater(ledger.cancel('none'), refuses(MoneyProblem.notFound));
    });

    test('cancelling a debt already settled, until that is undone', () async {
      final debt = await ledger.machineService(
        fawry,
        amount: p(100),
        charged: p(105),
        customerId: customer,
      );
      final paid = await ledger.creditCollection(customer, p(105));
      await expectLater(
        ledger.cancel(debt),
        refuses(MoneyProblem.cannotCancel),
      );
      await ledger.cancel(paid);
      await ledger.cancel(debt);

      final fill = await ledger.agentTopUp(agent, fawry, p(500));
      final pay = await ledger.agentPayment(agent, p(500));
      await expectLater(
        ledger.cancel(fill),
        refuses(MoneyProblem.cannotCancel),
      );
      await ledger.cancel(pay);
      await ledger.cancel(fill);
      expect((await ledger.balances()).values, everyElement(0));
    });

    test('an empty or repeated account name', () async {
      await expectLater(
        book.addLine(name: ' '),
        refuses(MoneyProblem.nameMissing),
      );
      await expectLater(
        book.addMachine('فوري 1 '),
        refuses(MoneyProblem.duplicateName),
      );
    });
  });

  test('profit belongs to its day, and a cancellation to its own', () async {
    final id = await ledger.walletIn(line, received: p(1000), paidOut: p(990));
    now = DateTime(2026, 12, 29, 9);
    await ledger.walletOut(line, sent: p(200), charged: p(205));
    await ledger.cancel(id);
    final d28 = DateTime(2026, 12, 28), d29 = DateTime(2026, 12, 29);
    expect(await ledger.profit(from: d28, to: d29), p(10));
    expect(
      await ledger.profit(from: d29, to: DateTime(2026, 12, 30)),
      p(5 - 10),
    );
  });

  test('everything is still there after the program is reopened', () async {
    final dir = Directory.systemTemp.createTempSync('fonkhana');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/fonkhana.db');
    final first = FonkhanaDatabase.open(file);
    final admin = await addAdmin(first);
    await Ledger(first, userId: admin).cashIn(p(12.75), note: 'x');
    await first.close();
    final again = FonkhanaDatabase.open(file);
    expect(await Ledger(again, userId: admin).balance(drawer), 1275);
    expect(await AccountBook(again, userId: admin).all(), hasLength(3));
    await again.close();
  });
}
