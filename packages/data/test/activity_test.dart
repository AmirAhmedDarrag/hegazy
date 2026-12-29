import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('a report holds all a user did, and nothing of others', () async {
    final db = FonkhanaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final admin = await addAdmin(db);
    final users = UserBook(db, hasher: quickHasher);
    final ahmed = await users.add(
      by: admin,
      username: 'ahmed',
      name: 'أحمد',
      password: 'secret2',
    );
    final line = await AccountBook(db, userId: admin).addLine(name: 'خط');
    await users.signIn('ahmed', 'secret2');
    final stock = StockBook(db, userId: ahmed);
    final ledger = Ledger(db, userId: ahmed);
    final from = DateTime.now().subtract(const Duration(minutes: 1));
    await Ledger(db, userId: admin).cashIn(p(1), note: 'مش هو');
    await ledger.walletIn(line, received: p(100), paidOut: p(95));
    final wrong = await ledger.walletIn(line, received: p(70), paidOut: p(65));
    await ledger.cancel(wrong);
    final phone = await stock.add(
      section: ProductSection.device,
      name: 'Oppo',
      price: p(50),
      first: Arrival(cost: p(40), serials: const ['1', '2'], fromDrawer: false),
    );
    await stock.receive(
      phone,
      Arrival(cost: p(40), serials: const ['3'], fromDrawer: true),
    );
    final piece = (await stock.details(phone)).pieces.first.id;
    await SaleBook(
      db,
      userId: ahmed,
    ).sell([SaleLine(productId: phone, pieceId: piece, price: p(50))]);
    await stock.edit(phone, name: 'Oppo A5', price: p(60));
    final repairs = RepairBook(db, userId: ahmed);
    final repair = await repairs.receive(
      RepairDetails(customer: 'سيد', device: 'A15', fault: 'x', cost: p(20)),
    );
    await repairs.deliver(repair, collected: p(20));
    final days = DayBook(db, userId: ahmed);
    await days.close(
      throughEntry: (await days.open()).throughEntry,
      counted: {},
    );

    final report = await ActivityBook(db, userId: admin).of(ahmed, from: from);
    expect(
      {for (final t in report.totals) t.kind: (t.count, t.amount)},
      {
        OperationKind.walletIn: (1, p(100)),
        OperationKind.goodsPurchase: (1, p(40)),
        OperationKind.sale: (1, p(50)),
        OperationKind.repairPayment: (1, p(20)),
      },
    );
    expect(report.cancellations, 1);
    expect((report.repairsTaken, report.repairsDelivered), (1, 1));
    expect(report.done.whereType<GoodsActivity>().single.quantity, 2);
    expect(report.done.whereType<ClosingActivity>(), hasLength(1));
    expect(
      [for (final a in report.done.whereType<OtherActivity>()) a.action],
      unorderedEquals([
        UserAction.signedIn,
        UserAction.itemAdded,
        UserAction.itemEdited,
      ]),
    );
    final money = report.done.whereType<MoneyActivity>();
    expect(money, hasLength(6));
    expect(money.where((m) => m.cancelled), hasLength(1));

    // Six of money, one arrival, two steps of a repair, one closing, and
    // two of the item itself.
    final own = await ActivityBook(db, userId: ahmed).received();
    expect(own.count, 12);
    expect(own.last, isNotNull);
    await expectLater(
      ActivityBook(db, userId: ahmed).of(admin, from: from),
      denies(null),
    );
    expect(
      (await ActivityBook(
        db,
        userId: admin,
      ).of(ahmed, from: DateTime(2100))).done,
      isEmpty,
    );
  });
}
