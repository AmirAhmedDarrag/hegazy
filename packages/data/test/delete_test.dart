import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late FonkhanaDatabase db;
  late String admin;
  late UserBook users;
  late Ledger ledger;
  late AccountBook accounts;
  late StockBook stock;
  late SaleBook sales;
  late RepairBook repairs;
  const drawer = FonkhanaDatabase.drawerId;

  setUp(() async {
    db = FonkhanaDatabase(NativeDatabase.memory());
    admin = await addAdmin(db);
    users = UserBook(db, hasher: quickHasher);
    ledger = Ledger(db, userId: admin);
    accounts = AccountBook(db, userId: admin);
    stock = StockBook(db, userId: admin);
    sales = SaleBook(db, userId: admin);
    repairs = RepairBook(db, userId: admin);
    await ledger.opening(drawer, p(1000));
  });
  tearDown(() => db.close());

  Future<String> staff(String username, {Set<Permission>? may}) => users.add(
    by: admin,
    username: username,
    name: 'أحمد',
    password: 'secret2',
    permissions: may,
  );
  Future<int> cash() => ledger.balance(drawer);
  Matcher gone(StockProblem x) =>
      throwsA(isA<StockException>().having((e) => e.problem, 'problem', x));

  group('users', () {
    test('one who recorded nothing leaves no trace', () async {
      final id = await staff('ahmed');
      await users.delete(id, by: admin);
      expect(await db.select(db.users).get(), hasLength(1));
      await expectLater(
        users.signIn('ahmed', 'secret2'),
        refusesUser(UserProblem.wrongSignIn),
      );
    });

    test('one who worked is out, and the work keeps the name', () async {
      final id = await staff('ahmed');
      final phone = await PhoneBook(db).add(name: 'x', secretHash: 'x');
      await PhoneBook(db).signedIn(phone, id);
      await Ledger(db, userId: id).cashIn(p(5), note: 'x');
      await users.delete(id, by: admin);
      expect((await PhoneBook(db).find(phone))!.userId, isNull);
      expect(await users.watchAll(by: admin).first, hasLength(1));
      expect((await ledger.latest(drawer)).first.by, 'أحمد');
      for (final name in ['ahmed', 'deleted $id']) {
        await expectLater(
          users.signIn(name, 'secret2'),
          refusesUser(UserProblem.wrongSignIn),
        );
      }
      await expectLater(
        Ledger(db, userId: id).cashIn(p(5), note: 'x'),
        throwsA(isA<NotSignedIn>()),
      );
      for (final again in [
        () => users.setActive(id, active: true, by: admin),
        () => users.setPassword(id, 'secret3', by: admin),
        () => users.edit(id, name: 'x', username: 'x', by: admin),
        () => users.delete(id, by: admin),
      ]) {
        await expectLater(again(), refusesUser(UserProblem.notFound));
      }
      // The username is free again.
      await staff('ahmed');
      await users.signIn('ahmed', 'secret2');
    });

    test('the admin is never deleted, and only the admin deletes', () async {
      final id = await staff('ahmed');
      await expectLater(
        users.delete(admin, by: admin),
        refusesUser(UserProblem.adminIsFixed),
      );
      await expectLater(users.delete(id, by: id), denies(null));
      await expectLater(
        users.edit(id, name: 'x', username: 'x', by: id),
        denies(null),
      );
    });

    test('a name and a username are corrected', () async {
      final id = await staff('ahmed');
      await expectLater(
        users.edit(id, name: 'أحمد', username: 'ADMIN', by: admin),
        refusesUser(UserProblem.usernameTaken),
      );
      await users.edit(id, name: 'أحمد علي', username: 'Ali', by: admin);
      expect((await users.signIn('ali', 'secret2')).name, 'أحمد علي');
      await users.edit(admin, name: 'المدير', username: 'admin', by: admin);
      expect((await users.current(admin)).name, 'المدير');
    });
  });

  group('accounts', () {
    test('one added by mistake goes, with what it held at the start', () async {
      final clean = await accounts.addMachine('غلط');
      await accounts.delete(clean);
      final line = await accounts.addLine(name: 'خط', phone: '010');
      final agent = await accounts.addAgent(name: 'مندوب');
      await ledger.setOpening(line, p(500));
      await ledger.setOpening(agent, p(50));
      await accounts.delete(line);
      await accounts.delete(agent);
      expect(
        [for (final a in await accounts.all()) a.kind],
        [AccountKind.drawer, AccountKind.instapay, AccountKind.credit],
      );
      expect((await ledger.balances())[line], 0);
    });

    test('one that holds money stays, and its name is free after', () async {
      final line = await accounts.addLine(name: 'خط');
      final op = await ledger.walletIn(line, received: p(100), paidOut: p(95));
      await expectLater(
        accounts.delete(line),
        refuses(MoneyProblem.hasBalance),
      );
      await ledger.walletOut(line, sent: p(100), charged: p(105));
      await accounts.delete(line);
      expect((await accounts.all()).where((a) => a.id == line), isEmpty);
      expect(
        (await ledger.latest(drawer)).first.entries.first.account,
        'خط (ممسوح)',
      );
      final second = await accounts.addLine(name: 'خط');
      await ledger.walletIn(second, received: p(10), paidOut: p(9));
      await ledger.walletOut(second, sent: p(10), charged: p(11));
      await accounts.delete(second);
      await expectLater(
        ledger.walletIn(line, received: p(1), paidOut: p(1)),
        refuses(MoneyProblem.accountClosed),
      );
      // Money never sits out of sight.
      await ledger.cancel(op);
      final back = (await accounts.all()).singleWhere((a) => a.id == line);
      expect(back.active, isFalse);
      expect((await ledger.balances())[line], -p(100));
    });

    test(
      'the drawer and InstaPay are always there; staff delete none',
      () async {
        for (final id in [drawer, FonkhanaDatabase.instapayId]) {
          await expectLater(
            accounts.delete(id),
            refuses(MoneyProblem.notFound),
          );
        }
        final id = await staff('ahmed');
        final line = await accounts.addLine(name: 'خط');
        await expectLater(
          AccountBook(db, userId: id).delete(line),
          denies(null),
        );
      },
    );
  });

  group('customers', () {
    test('corrected, and deleted once nothing is owed', () async {
      late String id;
      Future<String> owes(int amount) => ledger.onCredit(
        (c) {
          id = c;
          return ledger.opening(
            FonkhanaDatabase.creditId,
            amount,
            customerId: c,
          );
        },
        name: 'سامي',
        phone: '0100',
      );
      final debt = await owes(p(50));
      await accounts.addCustomer(name: 'علي', phone: '0111');
      await expectLater(
        accounts.editCustomer(id, name: 'علي', phone: '0111'),
        refuses(MoneyProblem.duplicateName),
      );
      await accounts.editCustomer(id, name: 'سامي حسن', phone: '٠١٢٢');
      final sami = (await ledger.customers()).firstWhere((c) => c.id == id);
      expect((sami.name, sami.phone), ('سامي حسن', '0122'));
      await expectLater(
        accounts.deleteCustomer(id),
        refuses(MoneyProblem.hasBalance),
      );
      final paid = await ledger.creditCollection(id, p(50));
      final noCancel = await staff(
        'ahmed',
        may: {Permission.creditView, Permission.creditRecord},
      );
      await expectLater(
        AccountBook(db, userId: noCancel).deleteCustomer(id),
        denies(Permission.cancel),
      );
      await accounts.deleteCustomer(id);
      expect([for (final c in await ledger.customers()) c.name], ['علي']);
      expect(debt, isNotEmpty);
      await ledger.cancel(paid);
      expect((await ledger.customers()).first.owed, p(50));
    });
  });

  group('items', () {
    test('one with goods goes with them, and its codes are free', () async {
      final id = await stock.add(
        section: ProductSection.device,
        name: 'iPhone',
        price: p(100),
        barcode: '777',
        first: Arrival(cost: p(80), serials: ['1', '2'], fromDrawer: true),
      );
      final piece = (await stock.details(id)).pieces.first.id;
      final sale = await sales.sell([
        SaleLine(productId: id, pieceId: piece, price: p(100)),
      ]);
      final before = await cash();
      await stock.delete(id);
      expect(await stock.items(), isEmpty);
      expect(await stock.items(active: false), isEmpty);
      expect(await stock.find('777'), isNull);
      expect(await stock.find('2'), isNull);
      await expectLater(stock.details(id), gone(StockProblem.notFound));
      expect(await cash(), before);
      expect((await sales.sales()).single.items.single.name, 'iPhone');
      await stock.add(
        section: ProductSection.device,
        name: 'iPhone',
        price: p(100),
        barcode: '777',
        first: Arrival(cost: p(80), serials: ['2'], fromDrawer: false),
      );
      // What the customer brings back has a place to go.
      await sales.cancel(sale);
      expect((await stock.details(id)).item.quantity, 1);
    });

    test('one added by mistake leaves no trace', () async {
      final id = await stock.add(
        section: ProductSection.accessory,
        name: 'كابل',
        price: p(10),
      );
      await stock.delete(id);
      expect(await db.select(db.products).get(), isEmpty);
    });
  });

  test('a sale is corrected or cancelled with its returns', () async {
    final id = await stock.add(
      section: ProductSection.accessory,
      name: 'كابل',
      price: p(10),
      first: Arrival(cost: p(4), quantity: 3, fromDrawer: false),
    );
    SaleLine line(int n, {int each = 10}) =>
        SaleLine(productId: id, price: p(each), quantity: n);
    Future<int> left() async => (await stock.details(id)).item.quantity;
    final first = await sales.sell([line(3)]);
    // The three it had are there for it again.
    final second = await sales.replace(first, [line(3, each: 9)]);
    expect((await cash(), await left()), (p(1027), 0));
    await expectLater(
      sales.replace(second, [line(4)]),
      gone(StockProblem.notEnough),
    );
    expect((await sales.sale(second)).cancelled, isFalse);
    final item = (await sales.sale(second)).items.single;
    expect(item.productId, id);
    await sales.giveBack(second, {item.id: 1});
    await expectLater(
      sales.replace(second, [line(1)]),
      refuses(MoneyProblem.hasReturns),
    );
    await sales.cancel(second);
    expect((await cash(), await left()), (p(1000), 3));
  });

  test('a repair goes with its money, whatever became of it', () async {
    const details = RepairDetails(
      customer: 'سامي',
      device: 'iPhone',
      fault: 'شاشة',
      cost: 10000,
    );
    final open = await repairs.receive(details, paid: p(30));
    final delivered = await repairs.receive(details, paid: p(30));
    await repairs.deliver(delivered, collected: p(70));
    final refunded = await repairs.receive(details, paid: p(30));
    await repairs.pay(refunded, p(20));
    await repairs.giveBackUnrepaired(refunded, refund: p(45));
    expect(await cash(), p(1000 + 30 + 100 + 5));
    for (final id in [open, delivered, refunded]) {
      await repairs.delete(id);
      await expectLater(repairs.repair(id), throwsA(isA<RepairException>()));
    }
    expect(await cash(), p(1000));
    expect(await repairs.repairs(), isEmpty);
    expect(await repairs.find(RepairBook.barcodeOf(1)), isNull);
    final next = await repairs.receive(details);
    expect((await repairs.repair(next)).number, 4);
  });

  test('every plain operation is corrected on its own accounts', () async {
    final line = await accounts.addLine(name: 'خط');
    final machine = await accounts.addMachine('مكنة');
    final agent = await accounts.addAgent(name: 'مندوب');
    final customer = await accounts.addCustomer(name: 'سامي');
    Future<Map<String, int>> now() async => {
      ...await ledger.balances(),
      'customer': await ledger.owedBy(customer),
    };
    await ledger.agentTopUp(agent, machine, p(500));
    await ledger.walletOut(
      line,
      sent: p(300),
      charged: p(300),
      customerId: customer,
    );
    final all = <Future<String> Function(int n)>[
      (n) => ledger.walletIn(line, received: n + 10, paidOut: n),
      (n) => ledger.walletOut(line, sent: n + 10, charged: n),
      (n) => ledger.walletOut(
        line,
        sent: n + 10,
        charged: n,
        customerId: customer,
      ),
      (n) => ledger.machineService(machine, amount: n + 10, charged: n),
      (n) => ledger.cardWithdrawal(machine, drawn: n + 10, paidOut: n),
      (n) => ledger.machineTopUp(machine, n + 10),
      (n) => ledger.agentTopUp(agent, machine, n + 10),
      (n) => ledger.agentPayment(agent, n + 10),
      (n) => ledger.creditCollection(customer, n + 10),
      (n) => ledger.cashIn(n + 10, note: 'x'),
      (n) => ledger.cashOut(n + 10, note: 'x'),
    ];
    for (final record in all) {
      // What it should come to, had it been right from the start.
      final right = await record(p(70));
      final wanted = await now();
      await ledger.cancel(right);
      final wrong = await record(p(20));
      final fixed = await ledger.correct(
        wrong,
        first: p(70) + 10,
        second: p(70),
        note: 'اتصلحت',
      );
      expect(await now(), wanted);
      final shown = await ledger.latest(drawer, limit: 100);
      final kind = (await (db.select(
        db.moneyOperations,
      )..where((o) => o.id.equals(fixed))).getSingle());
      expect(kind.note, 'اتصلحت');
      expect(shown, isNotEmpty);
      await ledger.cancel(fixed);
    }
    // Nothing is cancelled when the new amount is refused.
    final paid = await ledger.agentPayment(agent, p(100));
    final before = await now();
    await expectLater(
      ledger.correct(paid, first: p(9000)),
      refuses(MoneyProblem.moreThanOwed),
    );
    expect(await now(), before);
    final opening = await ledger.opening(line, p(5));
    await expectLater(
      ledger.correct(opening, first: p(6)),
      refuses(MoneyProblem.cannotCancel),
    );
  });
}
