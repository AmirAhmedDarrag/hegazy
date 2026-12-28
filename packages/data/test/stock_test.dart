import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Matcher refusesStock(StockProblem problem, {String? item}) => throwsA(
  isA<StockException>()
      .having((e) => e.problem, 'problem', problem)
      .having((e) => item ?? e.item, 'item', item ?? anything),
);

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late Ledger ledger;
  late StockBook stock;
  late String admin;
  const drawer = FonkhanaDatabase.drawerId;
  const device = ProductSection.device, accessory = ProductSection.accessory;

  setUp(() async {
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher);
    admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin);
    stock = StockBook(db, userId: admin);
    await ledger.opening(drawer, p(50000));
  });
  tearDown(() => db.close());

  Arrival phones(List<String> serials, {num cost = 10000, bool paid = false}) =>
      Arrival(cost: p(cost), serials: serials, fromDrawer: paid);
  Arrival boxes(int quantity, {num cost = 50, bool paid = false}) =>
      Arrival(cost: p(cost), quantity: quantity, fromDrawer: paid);
  Future<StockItem> item(String id) async => (await stock.details(id)).item;

  test('devices by serial, paid from the drawer or not', () async {
    final id = await stock.add(
      section: device,
      name: 'iPhone 13',
      price: p(12000),
      first: phones(['a1', ' ٣٥٦ 1 '], paid: true),
    );
    expect(await ledger.balance(drawer), p(30000));
    await stock.receive(id, phones(['A3'], cost: 11000));
    expect(await ledger.balance(drawer), p(30000));
    final details = await stock.details(id);
    expect(details.item.quantity, 3);
    expect(details.item.cost, p(11000));
    expect(details.pieces.map((e) => e.serial), ['A1', '3561', 'A3']);
    expect(details.pieces.first.cost, p(10000));
    expect(details.history.map((h) => h.paid), [false, true, true]);
    expect(await ledger.profit(from: DateTime(2020), to: DateTime(2100)), 0);
  });

  test('no code is in the shop twice', () async {
    final id = await stock.add(
      section: device,
      name: 'A15',
      price: p(1),
      barcode: '622 100',
      first: phones(['S1']),
    );
    await expectLater(
      stock.receive(id, phones(['S2', 's1'], paid: true)),
      refusesStock(StockProblem.codeTaken, item: 'A15'),
    );
    await expectLater(
      stock.receive(id, phones(['S2', 's 2'])),
      refusesStock(StockProblem.serialRepeated),
    );
    // Nothing of a refused arrival stays, money included.
    expect((await item(id)).quantity, 1);
    expect(await ledger.balance(drawer), p(50000));
    for (final code in ['622100', '٦٢٢١٠٠', 's1']) {
      await expectLater(
        stock.add(section: accessory, name: 'x', price: 1, barcode: code),
        refusesStock(StockProblem.codeTaken),
      );
    }
    await expectLater(
      stock.receive(id, phones(['622100'])),
      refusesStock(StockProblem.codeTaken),
    );
    final piece = (await stock.details(id)).pieces.single.id;
    await expectLater(
      stock.setSerial(piece, '622100'),
      refusesStock(StockProblem.codeTaken),
    );
    // Once it left, it may come back.
    await stock.removePiece(piece, reason: 'اتسرق');
    expect(await stock.find('S1'), isNull);
    await stock.receive(id, phones(['S1']));
    expect((await stock.find('s1'))!.itemId, id);
  });

  test('finding by barcode, serial and name', () async {
    final phone = await stock.add(
      section: device,
      name: 'iPhone 13',
      price: p(1),
      first: phones(['SN9']),
    );
    final cable = await stock.add(
      section: accessory,
      name: 'كابل Type-C',
      price: p(1),
      barcode: '6221',
      first: boxes(5),
    );
    expect((await stock.find('٦٢٢١'))!.itemId, cable);
    expect((await stock.find('6221'))!.pieceId, isNull);
    final found = (await stock.find('sn9'))!;
    expect(found.itemId, phone);
    expect(found.pieceId, isNotNull);
    expect(await stock.find('622'), isNull, reason: 'a scan is exact');
    expect(await stock.find(' '), isNull);

    Future<List<String>> search(String text) async => [
      for (final i in await stock.items(search: text)) i.id,
    ];
    expect(await search('IPHONE'), [phone]);
    expect(await search('type-c'), [cable]);
    expect(await search('622'), [cable]);
    expect(await search('sn'), [phone]);
    expect(await search("'%"), isEmpty);
    expect(await search(''), hasLength(2));
    expect((await stock.items(section: device)).single.id, phone);
    expect(await stock.items(used: true), isEmpty);
  });

  test('cancelling a purchase takes back money and goods', () async {
    final id = await stock.add(
      section: accessory,
      name: 'جراب',
      price: p(100),
      first: boxes(10, paid: true),
    );
    final bought = (await ledger.latest(drawer)).first;
    expect(bought.kind, OperationKind.goodsPurchase);
    expect(bought.note, 'جراب × 10');
    await stock.correct(id, seen: 10, counted: 8, reason: 'ناقص');
    await expectLater(
      ledger.cancel(bought.id),
      refusesStock(StockProblem.goodsGone),
    );
    expect(await ledger.balance(drawer), p(49500));
    await stock.correct(id, seen: 8, counted: 10, reason: 'لقيتهم');
    await ledger.cancel(bought.id);
    expect(await ledger.balance(drawer), p(50000));
    expect((await item(id)).quantity, 0);

    final phone = await stock.add(
      section: device,
      name: 'A15',
      price: p(1),
      first: phones(['S1', 'S2'], paid: true),
    );
    await ledger.cancel((await ledger.latest(drawer)).first.id);
    expect((await stock.details(phone)).pieces, isEmpty);
    await stock.receive(phone, phones(['S1']));
  });

  test('corrections need a reason and the quantity that was seen', () async {
    final id = await stock.add(
      section: accessory,
      name: 'جراب',
      price: p(100),
      first: boxes(10),
    );
    await expectLater(
      stock.correct(id, seen: 9, counted: 8, reason: 'x'),
      refusesStock(StockProblem.quantityChanged),
    );
    await expectLater(
      stock.correct(id, seen: 10, counted: 8, reason: ' '),
      refusesStock(StockProblem.reasonMissing),
    );
    await expectLater(
      stock.correct(id, seen: 10, counted: -1, reason: 'x'),
      refusesStock(StockProblem.quantityMissing),
    );
    await stock.correct(id, seen: 10, counted: 8, reason: 'x');
    final change = (await stock.details(id)).history.first;
    expect((change.quantity, change.note, change.by), (-2, 'x', 'الأدمن'));
    await expectLater(
      db.customStatement('UPDATE stock_movements SET quantity = 9'),
      throwsA(anything),
    );
  });

  test('refuses what is missing or repeated', () async {
    Future<String> add({
      String name = 'x',
      int price = 1,
      ProductSection section = accessory,
      bool used = false,
      Arrival? first,
    }) => stock.add(
      section: section,
      name: name,
      price: price,
      used: used,
      first: first,
    );
    await expectLater(add(name: ' '), refusesStock(StockProblem.nameMissing));
    await expectLater(add(price: 0), refusesStock(StockProblem.priceMissing));
    await expectLater(
      add(first: boxes(0)),
      refusesStock(StockProblem.quantityMissing),
    );
    await expectLater(
      add(section: device, first: boxes(3)),
      refusesStock(StockProblem.serialMissing),
    );
    await expectLater(
      add(first: boxes(1, cost: 0, paid: true)),
      refusesStock(StockProblem.costMissing),
    );
    expect(await stock.items(), isEmpty, reason: 'nothing half made');
    await add(name: 'Case');
    await expectLater(
      add(name: 'case'),
      refusesStock(StockProblem.duplicateName),
    );
    // Two used phones of one model are two items, each at its own price.
    await add(name: 'iPhone 11', section: device, used: true);
    await add(name: 'iPhone 11', section: device, used: true, price: 2);
  });

  test('editing and stopping an item', () async {
    final id = await stock.add(
      section: accessory,
      name: 'جراب',
      price: p(100),
      barcode: '1',
      first: boxes(1),
    );
    await stock.edit(id, name: 'جراب شفاف', price: p(120), barcode: '1');
    var now = await item(id);
    expect((now.name, now.price, now.cost), ('جراب شفاف', p(120), p(50)));
    await stock.edit(id, name: 'جراب', price: p(120), cost: p(60));
    now = await item(id);
    expect((now.barcode, now.cost), (null, p(60)));
    await expectLater(
      stock.setActive(id, active: false),
      refusesStock(StockProblem.stockLeft),
    );
    await stock.correct(id, seen: 1, counted: 0, reason: 'x');
    await stock.setActive(id, active: false);
    expect(await stock.items(), isEmpty);
    expect(await stock.items(active: false), hasLength(1));
    await expectLater(
      stock.receive(id, boxes(1)),
      refusesStock(StockProblem.stopped),
    );
  });

  test('made barcodes are valid and never repeat', () async {
    final first = await stock.newBarcode();
    expect(first, '2000000000015');
    await stock.add(section: accessory, name: 'a', price: 1, barcode: first);
    final second = await stock.newBarcode();
    expect(second, '2000000000022');
    await stock.add(
      section: device,
      name: 'b',
      price: 1,
      first: phones([second]),
    );
    expect(await stock.newBarcode(), '2000000000039');
  });

  test('permissions', () async {
    final id = await stock.add(
      section: device,
      name: 'A15',
      price: p(2),
      first: phones(['S1']),
    );
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.productsView},
    );
    final other = StockBook(db, userId: staff);
    final seen = await other.details(id);
    expect(seen.item.cost, isNull);
    expect(seen.pieces.single.cost, isNull);
    expect((await other.items()).single.cost, isNull);
    final piece = seen.pieces.single.id;
    for (final work in <Future<Object?> Function()>[
      () => other.add(section: device, name: 'x', price: 1),
      () => other.edit(id, name: 'x', price: 1),
      () => other.receive(id, phones(['S2'])),
      () => other.correct(id, seen: 1, counted: 0, reason: 'x'),
      () => other.removePiece(piece, reason: 'x'),
      () => other.setSerial(piece, 'x'),
      () => other.setActive(id, active: false),
      other.newBarcode,
    ]) {
      await expectLater(work(), denies(Permission.productsRecord));
    }
    await users.setPermissions(staff, {Permission.productsRecord}, by: admin);
    await other.receive(id, phones(['S2'], paid: true));
    await expectLater(
      other.edit(id, name: 'x', price: 1, cost: 1),
      denies(Permission.costsView),
    );
    // Cancelling it needs what recording it needed.
    final bought = (await ledger.latest(drawer)).first.id;
    final theirs = Ledger(db, userId: staff);
    await expectLater(theirs.cancel(bought), denies(Permission.cancel));
    await users.setPermissions(staff, {
      Permission.productsRecord,
      Permission.cancel,
    }, by: admin);
    await theirs.cancel(bought);

    await users.setPermissions(staff, {Permission.salesView}, by: admin);
    await expectLater(other.items(), denies(Permission.productsView));
    await expectLater(other.details(id), denies(Permission.productsView));
    await expectLater(other.find('S1'), denies(Permission.productsView));
  });

  test('two who edit one item do not undo each other', () async {
    final id = await stock.add(
      section: accessory,
      name: 'جراب',
      price: p(100),
      first: boxes(1),
    );
    final now = await item(id);
    final seen = (
      name: now.name,
      price: now.price,
      barcode: now.barcode,
      cost: now.cost,
    );
    await stock.edit(id, name: 'جراب', price: p(120), seen: seen);
    await expectLater(
      stock.edit(id, name: 'جراب جلد', price: p(100), seen: seen),
      refusesStock(StockProblem.edited),
    );
    expect((await item(id)).price, p(120));
  });
}
