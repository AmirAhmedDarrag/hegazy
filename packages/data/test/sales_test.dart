import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Matcher refusesStock(StockProblem problem) =>
    throwsA(isA<StockException>().having((e) => e.problem, 'problem', problem));

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late Ledger ledger;
  late AccountBook book;
  late StockBook stock;
  late SaleBook sales;
  late String admin, line, fawry, phone, cable, piece;
  var now = DateTime(2026, 12, 28, 12);
  const drawer = FonkhanaDatabase.drawerId;

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher);
    admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin, clock: () => now);
    book = AccountBook(db, userId: admin);
    stock = StockBook(db, userId: admin, clock: () => now);
    sales = SaleBook(db, userId: admin, clock: () => now);
    line = await book.addLine(name: 'خط 1');
    fawry = await book.addMachine('فوري 1');
    phone = await stock.add(
      section: ProductSection.device,
      name: 'iPhone 13',
      price: p(12000),
      first: Arrival(
        cost: p(10000),
        serials: const ['S1', 'S2'],
        fromDrawer: false,
      ),
    );
    cable = await stock.add(
      section: ProductSection.accessory,
      name: 'كابل',
      price: p(90),
      first: Arrival(cost: p(50), quantity: 10, fromDrawer: false),
    );
    piece = (await stock.details(phone)).pieces.first.id;
  });
  tearDown(() => db.close());

  SaleLine device([num price = 12000]) =>
      SaleLine(productId: phone, pieceId: piece, price: p(price));
  SaleLine cables(int quantity, [num price = 90]) =>
      SaleLine(productId: cable, quantity: quantity, price: p(price));
  Future<int> left(String id) async => (await stock.details(id)).item.quantity;
  Future<int> profit() =>
      sales.profit(from: DateTime(2020), to: DateTime(2100));

  test('a sale moves goods and money, and a full return undoes both', () async {
    final id = await sales.sell([device(11500), cables(3)]);
    expect(await ledger.balance(drawer), p(11770));
    expect((await left(phone), await left(cable)), (1, 7));
    expect(await stock.find('S1'), isNull);
    expect(await profit(), p(1500 + 120));
    var sale = await sales.sale(id);
    expect((sale.number, sale.total, sale.by), (1, p(11770), 'الأدمن'));
    expect(sale.items.first.serial, 'S1');

    await sales.giveBack(id, {for (final i in sale.items) i.id: i.quantity});
    expect(await ledger.balance(drawer), 0);
    expect((await left(phone), await left(cable)), (2, 10));
    expect((await stock.find('S1'))!.pieceId, piece);
    expect(await profit(), 0);
    sale = await sales.sale(id);
    expect(sale.returned, sale.total);
    expect(sale.returns.single.total, p(11770));
  });

  test('part of a sale comes back, never more than was sold', () async {
    final id = await sales.sell([cables(5)]);
    final item = (await sales.sale(id)).items.single.id;
    await sales.giveBack(id, {item: 2});
    expect(await ledger.balance(drawer), p(270));
    expect(await left(cable), 7);
    await expectLater(
      sales.giveBack(id, {item: 4}),
      refusesStock(StockProblem.notEnough),
    );
    await expectLater(
      sales.giveBack(id, {item: -1}),
      refusesStock(StockProblem.notEnough),
    );
    await expectLater(
      sales.giveBack(id, {item: 0}),
      refusesStock(StockProblem.quantityMissing),
    );
    await expectLater(
      sales.giveBack(id, {999: 1}),
      refusesStock(StockProblem.notFound),
    );
    // The return is undone before the sale.
    await expectLater(ledger.cancel(id), refuses(MoneyProblem.hasReturns));
    await ledger.cancel((await sales.sale(id)).returns.single.id);
    expect((await sales.sale(id)).items.single.left, 5);
    await ledger.cancel(id);
    expect(await ledger.balance(drawer), 0);
    expect(await left(cable), 10);
    expect(await profit(), 0);
    await expectLater(
      sales.giveBack(id, {item: 1}),
      refuses(MoneyProblem.alreadyCancelled),
    );
  });

  test('each way of paying fills its own account', () async {
    final wallet = await sales.sell([cables(1)], accountId: line);
    await sales.sell([cables(1)], accountId: fawry);
    await sales.sell([cables(1)], accountId: FonkhanaDatabase.instapayId);
    expect(await ledger.balance(line), p(90));
    expect(await ledger.balance(fawry), p(90));
    expect(await ledger.balance(FonkhanaDatabase.instapayId), p(90));
    expect(await ledger.balance(drawer), 0);
    // Transfers' own profit does not count them.
    expect(await ledger.profit(from: DateTime(2020), to: DateTime(2100)), 0);

    final item = (await sales.sale(wallet)).items.single.id;
    await sales.giveBack(wallet, {item: 1}, toSameAccount: true);
    expect(await ledger.balance(line), 0);
    final agent = await book.addAgent(name: 'لاشين');
    for (final wrong in [agent, FonkhanaDatabase.creditId, 'x']) {
      await expectLater(
        sales.sell([cables(1)], accountId: wrong),
        refuses(MoneyProblem.wrongAccount),
      );
    }
  });

  test('on credit: a return comes off the debt, then in cash', () async {
    final customer = await book.addCustomer(name: 'محمد', phone: '0100');
    final id = await sales.sell([cables(10, 100)], customerId: customer);
    expect(await ledger.owedBy(customer), p(1000));
    expect(await ledger.balance(drawer), 0);
    expect((await sales.sale(id)).customer, 'محمد');
    await ledger.creditCollection(customer, p(600));
    await expectLater(ledger.cancel(id), refuses(MoneyProblem.cannotCancel));
    final item = (await sales.sale(id)).items.single.id;
    await sales.giveBack(id, {item: 3});
    expect(await ledger.owedBy(customer), p(100));
    expect(await ledger.balance(drawer), p(600));
    final second = await sales.giveBack(id, {item: 7});
    expect(await ledger.owedBy(customer), 0);
    expect(await ledger.balance(drawer), 0);
    await ledger.cancel(second);
    expect(await ledger.owedBy(customer), p(100));
    expect(await ledger.balance(drawer), p(600));
  });

  test('refuses what is not there, and keeps nothing of it', () async {
    await expectLater(
      sales.sell([device(), cables(11)]),
      refusesStock(StockProblem.notEnough),
    );
    await expectLater(
      sales.sell([cables(6), cables(6)]),
      refusesStock(StockProblem.notEnough),
    );
    await expectLater(
      sales.sell([device(), device()]),
      refusesStock(StockProblem.goodsGone),
    );
    await expectLater(
      sales.sell([SaleLine(productId: phone, price: 1)]),
      refusesStock(StockProblem.serialMissing),
    );
    await expectLater(
      sales.sell([SaleLine(productId: cable, pieceId: piece, price: 1)]),
      refusesStock(StockProblem.quantityMissing),
    );
    await expectLater(sales.sell([]), refuses(MoneyProblem.notPositive));
    await expectLater(
      sales.sell([cables(-1)]),
      refuses(MoneyProblem.notPositive),
    );
    expect(await sales.sales(), isEmpty);
    expect(await ledger.balance(drawer), 0);
    expect((await left(phone), await left(cable)), (2, 10));
  });

  test('a free gift with a phone, returned alone', () async {
    final id = await sales.sell([device(), cables(1, 0)]);
    expect(await ledger.balance(drawer), p(12000));
    expect(await profit(), p(1950));
    final gift = (await sales.sale(id)).items.last.id;
    await sales.giveBack(id, {gift: 1});
    expect(await ledger.balance(drawer), p(12000));
    expect(await left(cable), 10);
  });

  test('a later price, cost or name changes no sale', () async {
    final id = await sales.sell([cables(1)]);
    await stock.receive(
      cable,
      Arrival(cost: p(70), quantity: 1, fromDrawer: false),
    );
    await stock.edit(cable, name: 'كابل جديد', price: p(200));
    final item = (await sales.sale(id)).items.single;
    expect((item.name, item.price), ('كابل', p(90)));
    expect(await profit(), p(40));
    await expectLater(
      db.customStatement('UPDATE sale_items SET price = 1'),
      throwsA(anything),
    );
  });

  test('a phone bought back cannot also be returned', () async {
    final id = await sales.sell([device()]);
    await stock.add(
      section: ProductSection.device,
      used: true,
      name: 'iPhone 13',
      price: p(9000),
      first: Arrival(cost: p(8000), serials: const ['S1'], fromDrawer: false),
    );
    final item = (await sales.sale(id)).items.single.id;
    await expectLater(
      sales.giveBack(id, {item: 1}),
      refusesStock(StockProblem.codeTaken),
    );
    await expectLater(ledger.cancel(id), refusesStock(StockProblem.codeTaken));
    expect(await ledger.balance(drawer), p(12000));
  });

  test('a return brings a stopped item back', () async {
    final id = await sales.sell([cables(10)]);
    await stock.setActive(cable, active: false);
    final item = (await sales.sale(id)).items.single.id;
    await sales.giveBack(id, {item: 1});
    expect((await stock.items()).map((i) => i.id), contains(cable));
  });

  test('the same id twice sells and returns once', () async {
    await sales.sell([device()], id: 'a');
    await sales.sell([device()], id: 'a');
    expect(await ledger.balance(drawer), p(12000));
    final item = (await sales.sale('a')).items.single.id;
    await sales.giveBack('a', {item: 1}, id: 'b');
    await sales.giveBack('a', {item: 1}, id: 'b');
    expect(await ledger.balance(drawer), 0);
    expect(await left(phone), 2);
  });

  test('finding a sale, and its movement', () async {
    final customer = await book.addCustomer(name: 'محمد', phone: '0100');
    final first = await sales.sell([device()], customerId: customer);
    final second = await sales.sell([cables(2)]);
    Future<List<String>> found(String text) async => [
      for (final s in await sales.sales(search: text)) s.id,
    ];
    expect(await found(''), [second, first]);
    expect(await found('٢'), [second]);
    expect(await found('IPHONE'), [first]);
    expect(await found('s1'), [first]);
    expect(await found('محمد'), [first]);
    expect(await found('0100'), [first]);
    expect(await found("%'"), isEmpty);
    final days = DayBook(db, userId: admin);
    final moved = await days.movements(search: 'S1');
    expect(moved.single.kind, OperationKind.sale);
    expect(moved.single.note, 'iPhone 13 (S1)');
    expect((await days.movements(search: 'كابل')).single.note, 'كابل × 2');
  });

  test('profit is taken back on the day of the return', () async {
    final id = await sales.sell([cables(2)]);
    now = DateTime(2026, 12, 29, 12);
    final item = (await sales.sale(id)).items.single.id;
    await sales.giveBack(id, {item: 1});
    Future<int> on(int day) => sales.profit(
      from: DateTime(2026, 12, day),
      to: DateTime(2026, 12, day + 1),
    );
    expect(await on(28), p(80));
    expect(await on(29), p(-40));
  });

  test('permissions', () async {
    final id = await sales.sell([cables(1)]);
    final item = (await sales.sale(id)).items.single.id;
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.salesView},
    );
    final other = SaleBook(db, userId: staff);
    expect(await other.sales(), hasLength(1));
    await expectLater(other.sell([cables(1)]), denies(Permission.salesRecord));
    await expectLater(
      other.giveBack(id, {item: 1}),
      denies(Permission.salesRecord),
    );
    await expectLater(
      other.profit(from: now, to: now),
      denies(Permission.profitView),
    );
    // A seller finds goods without the goods' section, and sees no cost.
    await users.setPermissions(staff, {Permission.salesRecord}, by: admin);
    final shelf = StockBook(db, userId: staff);
    expect((await shelf.items(search: 'كابل')).single.cost, isNull);
    expect((await shelf.details(phone)).pieces.first.cost, isNull);
    await other.sell([cables(1)]);
    await expectLater(
      other.sell([cables(1)], accountId: line),
      denies(Permission.vodafoneRecord),
    );
    final customer = await book.addCustomer(name: 'محمد');
    await expectLater(
      other.sell([cables(1)], customerId: customer),
      denies(Permission.creditRecord),
    );
    // Cash sales are among the movements of who may see sales.
    await users.setPermissions(staff, {
      Permission.salesView,
      Permission.movementsView,
    }, by: admin);
    final moved = await DayBook(db, userId: staff).movements();
    expect(moved.map((o) => o.kind).toSet(), {OperationKind.sale});
    await users.setPermissions(staff, {Permission.productsView}, by: admin);
    await expectLater(other.sales(), denies(Permission.salesView));
    await expectLater(other.sale(id), denies(Permission.salesView));
  });

  test('an invoice of gifts alone is shown, and comes back', () async {
    await expectLater(sales.sell([]), throwsA(isA<MoneyException>()));
    final id = await sales.sell([cables(2, 0)]);
    expect(await ledger.balance(drawer), 0);
    expect(await left(cable), 8);
    final sale = (await sales.sales()).single;
    expect((sale.id, sale.total, sale.accountId), (id, 0, drawer));
    await sales.giveBack(id, {sale.items.single.id: 2});
    expect(await left(cable), 10);
    expect((await sales.sale(id)).items.single.left, 0);
  });

  test('the invoice with the number searched for comes first', () async {
    final first = await sales.sell([cables(1)]);
    // Its serial has the number in it.
    await sales.sell([device()]);
    expect((await sales.sales(search: '1')).first.id, first);
  });

  test('a cancelled sale says what was cancelled', () async {
    final id = await sales.sell([cables(1)]);
    await ledger.cancel(id);
    final now = await ledger.latest(drawer);
    expect(now.first.kind, OperationKind.cancellation);
    expect(now.first.about, OperationKind.sale);
    final moved = await DayBook(db, userId: admin).movements();
    expect(moved.first.about, OperationKind.sale);
  });

  test('a purchase cancelled takes its cost with it', () async {
    await ledger.cashIn(p(20000), note: 'x');
    Future<int?> cost() async => (await stock.details(cable)).item.cost;
    await stock.receive(
      cable,
      Arrival(cost: p(500), quantity: 1, fromDrawer: true),
    );
    expect(await cost(), p(500));
    await ledger.cancel((await ledger.latest(drawer)).first.id);
    expect(await cost(), p(50));

    // What was corrected after it stays.
    await stock.receive(
      cable,
      Arrival(cost: p(500), quantity: 1, fromDrawer: true),
    );
    final bad = (await ledger.latest(drawer)).first.id;
    await stock.edit(cable, name: 'كابل', price: p(90), cost: p(55));
    await ledger.cancel(bad);
    expect(await cost(), p(55));
  });

  test('without the prices goods were bought at, no list tells them', () async {
    await ledger.cashIn(p(20000), note: 'x');
    await stock.receive(
      cable,
      Arrival(cost: p(70), quantity: 1, fromDrawer: true),
    );
    final other = await users.add(
      by: admin,
      username: 'b',
      name: 'أحمد',
      password: 'secret',
      permissions: {...Permission.values}..remove(Permission.costsView),
    );
    final latest = await Ledger(db, userId: other).latest(drawer);
    final moved = await DayBook(db, userId: other).movements();
    for (final all in [latest, moved]) {
      final bought = all.firstWhere(
        (o) => o.kind == OperationKind.goodsPurchase,
      );
      expect(bought.note, isNull);
    }
    expect(await DayBook(db, userId: other).movements(search: 'كابل'), isEmpty);
    expect((await ledger.latest(drawer)).first.note, contains('كابل'));
  });
}
