import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

/// What the screens read.
void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late Ledger ledger;
  late AccountBook book;
  late String admin, line, fawry;

  setUp(() async {
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher);
    admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin);
    book = AccountBook(db, userId: admin);
    line = await book.addLine(name: 'خط 1', phone: '010');
    fawry = await book.addMachine('فوري');
  });
  tearDown(() => db.close());

  test('balances and lists follow another user\'s operation', () async {
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
    );
    final seen = <Map<String, int>>[];
    // As in the program, where every part of the screen follows its own.
    final lists = <List<RecordedOperation>>[], accounts = <List<Account>>[];
    for (final watching in [
      users.watch(admin).listen((_) {}),
      book.watchAll().listen(accounts.add),
      ledger.watchBalances().listen(seen.add),
      ledger.watchLatest(line).listen(lists.add),
    ]) {
      addTearDown(watching.cancel);
    }
    await pumpEventQueue();
    final other = Ledger(db, userId: staff);
    final id = await other.walletIn(
      line,
      received: p(1000),
      paidOut: p(990),
      note: 'n',
    );
    await pumpEventQueue();
    expect(seen.last[line], p(1000));
    expect(lists.last, hasLength(1));
    await book.addMachine('أمان');
    await pumpEventQueue();
    expect(accounts.last, hasLength(accounts.first.length + 1));

    await ledger.cashIn(p(5), note: 'x');
    var list = await ledger.latest(line);
    expect(list.single.by, 'أحمد');
    expect(list.single.note, 'n');
    expect(list.single.cancelled, isFalse);
    expect(list.single.entries, [
      (account: 'خط 1', kind: AccountKind.line, amount: p(1000)),
      (account: 'الدرج', kind: AccountKind.drawer, amount: p(-990)),
    ]);
    await ledger.cancel(id);
    list = await ledger.latest(line);
    expect(
      [for (final o in list) o.kind],
      [OperationKind.cancellation, OperationKind.walletIn],
      reason: 'newest first',
    );
    expect(list.last.cancelled, isTrue);
    expect(await ledger.latest(line, limit: 1), hasLength(1));

    await users.setPermissions(staff, {}, by: admin);
    await expectLater(other.latest(line), denies(Permission.vodafoneView));
  });

  test('an opening can be corrected and taken away', () async {
    await ledger.setOpening(line, p(100));
    await ledger.setOpening(line, p(250));
    expect(await ledger.balance(line), p(250));
    expect(await ledger.openings(), {line: p(250)});
    await ledger.walletIn(line, received: p(10), paidOut: p(9));
    await ledger.setOpening(line, 0);
    expect(await ledger.balance(line), p(10));
    expect(await ledger.openings(), isEmpty);
  });

  test('credit finds the customer, or adds them with the operation', () async {
    Future<String> sell(String name, {String? phone, int pounds = 10}) =>
        ledger.onCredit(
          name: name,
          phone: phone,
          (id) => ledger.machineService(
            fawry,
            amount: p(9),
            charged: p(pounds),
            customerId: id,
          ),
        );
    await sell('محمد');
    // The number typed later belongs to the same person; another number does
    // not.
    await sell(' محمد ', phone: '010', pounds: 20);
    await sell('محمد', phone: '011', pounds: 5);
    var all = await ledger.customers();
    expect(
      [for (final c in all) (c.name, c.phone, c.owed)],
      [('محمد', '010', p(30)), ('محمد', '011', p(5))],
    );
    await expectLater(sell('محمد'), refuses(MoneyProblem.customerUnclear));
    await sell('محمد', phone: '011');
    await expectLater(sell(' '), refuses(MoneyProblem.nameMissing));

    // The operation fails, so its new customer is not kept.
    await expectLater(
      sell('جديد', pounds: 0),
      refuses(MoneyProblem.notPositive),
    );
    all = await ledger.customers();
    expect(all, hasLength(2));

    final first = await ledger.latest(
      FonkhanaDatabase.creditId,
      customerId: all.first.id,
    );
    expect(first, hasLength(2));
    expect(first.first.entries.last.account, 'آجل على محمد');

    // Who may not see credit learns no name from the machine's list.
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.machinesView},
    );
    final other = Ledger(db, userId: staff);
    final seen = await other.latest(fawry);
    expect(seen.first.entries.last.account, 'الآجل');
    await expectLater(other.customers(), denies(Permission.creditView));
    await expectLater(
      other.onCredit(name: 'x', (_) async => ''),
      denies(Permission.creditRecord),
    );
  });

  test('names can be corrected, by the admin only', () async {
    await book.edit(line, name: 'خط محمد', phone: '011');
    await book.edit(fawry, name: 'فوري 1');
    final all = {for (final a in await book.all()) a.id: a};
    expect(all[line]!.name, 'خط محمد');
    expect(all[line]!.phone, '011');
    await expectLater(
      book.edit(line, name: 'فوري 1'),
      refuses(MoneyProblem.duplicateName),
    );
    await expectLater(
      book.edit(FonkhanaDatabase.drawerId, name: 'x'),
      refuses(MoneyProblem.notFound),
    );
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
    );
    await expectLater(
      AccountBook(db, userId: staff).edit(line, name: 'y'),
      denies(null),
    );
    await expectLater(
      Ledger(db, userId: staff).setOpening(line, 1),
      denies(null),
    );
  });
}
