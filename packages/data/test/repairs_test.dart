import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

Matcher refusesRepair(RepairProblem problem) => throwsA(
  isA<RepairException>().having((e) => e.problem, 'problem', problem),
);

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late Ledger ledger;
  late RepairBook repairs;
  late String admin;
  const drawer = FonkhanaDatabase.drawerId;

  setUp(() async {
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher);
    admin = await addAdmin(db);
    ledger = Ledger(db, userId: admin);
    repairs = RepairBook(db, userId: admin);
  });
  tearDown(() => db.close());

  RepairDetails screen({num? cost = 500, String customer = 'محمد'}) =>
      RepairDetails(
        customer: customer,
        phone: '٠١٠٠ 123',
        device: 'Samsung A15',
        fault: 'شاشة مكسورة',
        cost: cost == null ? null : p(cost),
      );
  Future<int> inDrawer() => ledger.balance(drawer);

  test('500 with 200 paid is delivered by collecting 300', () async {
    final id = await repairs.receive(screen(), paid: p(200));
    expect(await inDrawer(), p(200));
    var r = await repairs.repair(id);
    expect((r.number, r.left, r.status), (1, p(300), RepairStatus.received));
    await repairs.setReady(id, ready: true);
    await expectLater(
      repairs.deliver(id, collected: p(200)),
      refusesRepair(RepairProblem.changed),
    );
    await repairs.deliver(id, collected: p(300));
    expect(await inDrawer(), p(500));
    r = await repairs.repair(id);
    expect((r.left, r.status), (0, RepairStatus.delivered));
    expect(r.closedAt, isNotNull);
    expect(r.steps.map((s) => s.event), [
      RepairEvent.received,
      RepairEvent.ready,
      RepairEvent.delivered,
    ]);
    for (final again in <Future<void> Function()>[
      () => repairs.deliver(id, collected: 0),
      () => repairs.pay(id, 1),
      () => repairs.edit(id, screen()),
      () => repairs.setReady(id, ready: true),
      () => repairs.giveBackUnrepaired(id, refund: 0),
    ]) {
      await expectLater(again(), refusesRepair(RepairProblem.closed));
    }
    expect(await inDrawer(), p(500));
  });

  test('a cost agreed on later, and paid in parts', () async {
    final id = await repairs.receive(screen(cost: null), paid: p(100));
    expect((await repairs.repair(id)).left, isNull);
    await expectLater(
      repairs.deliver(id, collected: 0),
      refusesRepair(RepairProblem.costMissing),
    );
    await expectLater(
      repairs.edit(id, screen(cost: 50)),
      refusesRepair(RepairProblem.costBelowPaid),
    );
    await repairs.edit(id, screen(cost: 400));
    await repairs.pay(id, p(150), operationId: 'x');
    await repairs.pay(id, p(150), operationId: 'x');
    expect((await repairs.repair(id)).left, p(150));
    await expectLater(
      repairs.pay(id, p(151)),
      refusesRepair(RepairProblem.tooMuch),
    );
    await expectLater(repairs.pay(id, 0), refuses(MoneyProblem.notPositive));
    final change = (await repairs.repair(id)).steps.last;
    expect((change.event, change.cost), (RepairEvent.costChanged, p(400)));
  });

  test('given back without repair, with all or part of the money', () async {
    final id = await repairs.receive(screen(), paid: p(200));
    await expectLater(
      repairs.giveBackUnrepaired(id, refund: p(201)),
      refusesRepair(RepairProblem.tooMuch),
    );
    await repairs.giveBackUnrepaired(id, refund: p(150));
    expect(await inDrawer(), p(50));
    final r = await repairs.repair(id);
    expect((r.status, r.paid), (RepairStatus.unrepaired, p(50)));
  });

  test('a mistaken delivery is opened, then its payment undone', () async {
    final id = await repairs.receive(screen(), paid: p(200));
    await repairs.deliver(id, collected: p(300));
    final last = (await ledger.latest(drawer)).first;
    expect(last.kind, OperationKind.repairPayment);
    expect(last.note, 'صيانة 1: Samsung A15 · محمد');
    await expectLater(
      ledger.cancel(last.id),
      refuses(MoneyProblem.repairClosed),
    );
    await repairs.reopen(id);
    await ledger.cancel(last.id);
    expect(await inDrawer(), p(200));
    expect((await repairs.repair(id)).left, p(300));
    // What was given back cannot also be undone as a payment.
    await repairs.giveBackUnrepaired(id, refund: p(200));
    await repairs.reopen(id);
    final first = (await ledger.latest(drawer)).last;
    await expectLater(
      ledger.cancel(first.id),
      refuses(MoneyProblem.cannotCancel),
    );
  });

  test('refuses what is missing, and keeps nothing of it', () async {
    RepairDetails d({String c = 'x', String v = 'x', String f = 'x'}) =>
        RepairDetails(customer: c, device: v, fault: f, cost: p(10));
    await expectLater(
      repairs.receive(d(c: ' ')),
      refusesRepair(RepairProblem.customerMissing),
    );
    await expectLater(
      repairs.receive(d(v: '')),
      refusesRepair(RepairProblem.deviceMissing),
    );
    await expectLater(
      repairs.receive(d(f: '')),
      refusesRepair(RepairProblem.faultMissing),
    );
    await expectLater(
      repairs.receive(d(), paid: p(11)),
      refusesRepair(RepairProblem.tooMuch),
    );
    await expectLater(
      repairs.receive(d(), paid: -1),
      refuses(MoneyProblem.notPositive),
    );
    expect(await repairs.repairs(), isEmpty);
    expect(await inDrawer(), 0);
    await repairs.receive(d(), id: 'a', paid: p(10));
    await repairs.receive(d(), id: 'a', paid: p(10));
    expect(await repairs.repairs(), hasLength(1));
    expect(await inDrawer(), p(10));
  });

  test('finding by barcode, number, name, phone, device, status', () async {
    final a = await repairs.receive(screen());
    final b = await repairs.receive(
      const RepairDetails(customer: 'Ali', device: 'iPhone', fault: 'x'),
    );
    final code = (await repairs.repair(b)).barcode;
    expect(code, '2100000000029');
    expect(await repairs.find('٢١٠٠٠٠٠٠٠٠٠٢٩'), b);
    expect(await repairs.find('2100000000024'), isNull, reason: 'check digit');
    expect(await repairs.find('2'), isNull);
    Future<List<String>> found(String text) async => [
      for (final r in await repairs.repairs(search: text)) r.id,
    ];
    expect(await found(''), [b, a]);
    expect(await found(code), [b]);
    expect(await found('1'), [a]);
    expect(await found('محمد'), [a]);
    expect(await found('0100123'), [a]);
    expect(await found('IPHONE'), [b]);
    expect(await found("%'"), isEmpty);
    await repairs.setReady(a, ready: true);
    expect(
      (await repairs.repairs(statuses: {RepairStatus.ready})).single.id,
      a,
    );
  });

  test('permissions', () async {
    final id = await repairs.receive(screen(), paid: p(200));
    final staff = await users.add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: {Permission.repairsView, Permission.movementsView},
    );
    final other = RepairBook(db, userId: staff);
    expect(await other.repairs(), hasLength(1));
    // Its money is among the movements they may see.
    expect(await DayBook(db, userId: staff).movements(), hasLength(1));
    for (final work in <Future<void> Function()>[
      () => other.receive(screen()),
      () => other.edit(id, screen()),
      () => other.setReady(id, ready: true),
      () => other.pay(id, 1),
      () => other.deliver(id, collected: p(300)),
      () => other.giveBackUnrepaired(id, refund: 0),
      () => other.reopen(id),
    ]) {
      await expectLater(work(), denies(Permission.repairsRecord));
    }
    await users.setPermissions(staff, {Permission.repairsRecord}, by: admin);
    await other.deliver(id, collected: p(300));
    await expectLater(other.reopen(id), denies(Permission.cancel));
    await users.setPermissions(staff, {Permission.salesView}, by: admin);
    await expectLater(other.repairs(), denies(Permission.repairsView));
    await expectLater(other.repair(id), denies(Permission.repairsView));
    await expectLater(other.find('1'), denies(Permission.repairsView));
  });

  test('two who edit one repair do not undo each other', () async {
    final id = await repairs.receive(screen());
    final seen = (await repairs.repair(id)).details;
    await repairs.edit(id, screen(cost: 600), seen: seen);
    await expectLater(
      repairs.edit(id, screen(customer: 'محمود'), seen: seen),
      refusesRepair(RepairProblem.edited),
    );
    expect((await repairs.repair(id)).details.cost, p(600));
  });

  test('the repair with the number searched for comes first', () async {
    final first = await repairs.receive(screen());
    await repairs.receive(screen());
    expect((await repairs.repairs(search: '1')).first.id, first);
  });
}
