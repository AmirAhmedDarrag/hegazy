import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late FonkhanaDatabase db;
  late String admin;
  late ImportBook book;

  setUp(() async {
    db = FonkhanaDatabase(NativeDatabase.memory());
    admin = await addAdmin(db);
    book = ImportBook(db, userId: admin);
  });
  tearDown(() => db.close());

  final shop = [
    ImportItem(
      section: ProductSection.device,
      name: 'iPhone 13',
      price: p(12000),
      cost: p(10000),
      serials: const ['1', '2'],
    ),
    // The same item on a second row.
    ImportItem(
      section: ProductSection.device,
      name: 'iPhone 13 ',
      price: p(12000),
      cost: p(10500),
      serials: const ['3'],
    ),
    ImportItem(
      section: ProductSection.accessory,
      name: 'كابل',
      price: p(90),
      cost: p(50),
      quantity: 7,
      barcode: '6221',
    ),
    ImportItem(section: ProductSection.accessory, name: 'جراب', price: p(100)),
    ImportAccount(kind: AccountKind.drawer, balance: p(3000)),
    ImportAccount(kind: AccountKind.instapay),
    ImportAccount(
      kind: AccountKind.line,
      name: 'خط 1',
      phone: '0100',
      balance: p(500),
    ),
    ImportAccount(kind: AccountKind.machine, name: 'فوري', balance: p(200)),
    ImportAccount(kind: AccountKind.agent, name: 'مندوب', balance: p(150)),
    ImportCustomer(name: 'علي', phone: '0111', owes: p(75)),
    const ImportCustomer(name: 'سامي'),
    ImportRepair(
      RepairDetails(
        customer: 'سيد',
        device: 'Oppo',
        fault: 'شاشة',
        cost: p(300),
      ),
    ),
  ];

  Future<int> items() async =>
      (await StockBook(db, userId: admin).items()).length;

  test('checking keeps nothing; running brings all in, and once', () async {
    final seen = await book.check(shop);
    expect(seen.problems, isEmpty);
    expect(seen.skipped, [5]);
    expect(await items(), 0);

    final done = await book.run(shop);
    expect(done.added, hasLength(shop.length - 1));
    final stock = StockBook(db, userId: admin);
    expect(
      {for (final i in await stock.items()) i.name: i.quantity},
      {'iPhone 13': 3, 'كابل': 7, 'جراب': 0},
    );
    expect(await stock.find('3'), isNotNull);
    final ledger = Ledger(db, userId: admin);
    final accounts = await AccountBook(db, userId: admin).all();
    final held = await ledger.balances();
    expect({
      for (final a in accounts) a.name: held[a.id]! ~/ 100,
    }, containsPair('خط 1', 500));
    // What was bought before the program does not leave the drawer now.
    expect(held[FonkhanaDatabase.drawerId], p(3000));
    expect(
      held[accounts.firstWhere((a) => a.kind == AccountKind.agent).id],
      -p(150),
    );
    expect(
      {for (final c in await ledger.customers()) c.name: c.owed},
      {'علي': p(75), 'سامي': 0},
    );
    expect(await RepairBook(db, userId: admin).repairs(), hasLength(1));

    // The same sheet again changes nothing.
    final again = await book.run(shop);
    expect(again.added, isEmpty);
    expect(again.problems, isEmpty);
    expect(await ledger.balances(), held);
  });

  test('one wrong row stops all, and each wrong row is told', () async {
    final result = await book.run([
      shop[2],
      ImportItem(
        section: ProductSection.accessory,
        name: 'شاحن',
        price: p(90),
        quantity: 2,
      ),
      ImportItem(
        section: ProductSection.device,
        name: 'Oppo',
        price: p(90),
        cost: p(80),
        quantity: 2,
        serials: const ['9'],
      ),
      ImportItem(
        section: ProductSection.accessory,
        name: 'سماعة',
        price: p(90),
        barcode: '6221',
      ),
      const ImportAccount(kind: AccountKind.line),
    ]);
    expect(result.problems.keys, [1, 2, 3, 4]);
    expect(result.added, [0]);
    expect(await items(), 0);
  });

  test('only the admin brings things in', () async {
    final staff = await UserBook(
      db,
      hasher: quickHasher,
    ).add(by: admin, username: 'ahmed', name: 'أحمد', password: 'secret2');
    await expectLater(ImportBook(db, userId: staff).run(shop), denies(null));
  });
}
