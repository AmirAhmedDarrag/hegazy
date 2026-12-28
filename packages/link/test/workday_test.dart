import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:fonkhana_link/server.dart';
import 'package:test/test.dart';

import 'fake_google.dart';
import 'link_test.dart' show MemoryStore, Wire;

const drawer = FonkhanaDatabase.drawerId;
const instapay = FonkhanaDatabase.instapayId;

/// What the shop should hold, worked out apart from the program.
class Expected {
  final money = <String, int>{};
  final stock = <String, int>{};
  var profit = 0, operations = 0;

  void move(Map<String, int> changes, {int earned = 0}) {
    changes.forEach((id, n) => money[id] = (money[id] ?? 0) + n);
    profit += earned;
    operations++;
  }
}

/// Everything an operation needs, on the computer or from a phone.
abstract class Worker {
  Worker(this.name);
  final String name;
  Future<void> money(
    OperationKind kind,
    String account,
    int first,
    int? second, {
    String? note,
    String? machine,
    String? owes,
  });
  Future<void> collect(String customer, int amount);
  Future<void> undo(String note);
  Future<void> sell(List<SaleLine> lines, String account);
  Future<void> giveBackOne();
  Future<void> repair(int cost, int paid);
}

class AtComputer extends Worker {
  AtComputer(this.db, this.user) : super('الكمبيوتر');
  final FonkhanaDatabase db;
  final String user;
  late final ledger = Ledger(db, userId: user);

  @override
  Future<void> money(
    kind,
    account,
    first,
    second, {
    note,
    machine,
    owes,
  }) async {
    switch (kind) {
      case OperationKind.walletIn:
        await ledger.walletIn(
          account,
          received: first,
          paidOut: second!,
          note: note,
        );
      case OperationKind.walletOut when owes != null:
        await ledger.onCredit(
          (id) => ledger.walletOut(
            account,
            sent: first,
            charged: second!,
            customerId: id,
            note: note,
          ),
          name: owes,
        );
      case OperationKind.walletOut:
        await ledger.walletOut(
          account,
          sent: first,
          charged: second!,
          note: note,
        );
      case OperationKind.machineService:
        await ledger.machineService(
          account,
          amount: first,
          charged: second!,
          note: note,
        );
      case OperationKind.cardWithdrawal:
        await ledger.cardWithdrawal(
          account,
          drawn: first,
          paidOut: second!,
          note: note,
        );
      case OperationKind.machineTopUp:
        await ledger.machineTopUp(account, first, note: note);
      case OperationKind.agentTopUp:
        await ledger.agentTopUp(account, machine!, first, note: note);
      case OperationKind.agentPayment:
        await ledger.agentPayment(account, first, note: note);
      case OperationKind.cashIn:
        await ledger.cashIn(first, note: note!);
      case OperationKind.cashOut:
        await ledger.cashOut(first, note: note!);
      default:
        fail('$kind is not tried here');
    }
  }

  @override
  Future<void> collect(customer, amount) async {
    final debt = (await ledger.customers()).singleWhere(
      (d) => d.name == customer,
    );
    await ledger.creditCollection(debt.id, amount);
  }

  @override
  Future<void> undo(note) async {
    final found = await DayBook(db, userId: user).movements(search: note);
    await ledger.cancel(found.single.id);
  }

  @override
  Future<void> sell(lines, account) =>
      SaleBook(db, userId: user).sell(lines, accountId: account);

  @override
  Future<void> giveBackOne() async {
    final book = SaleBook(db, userId: user);
    final sale = (await book.sales()).firstWhere((s) => s.by == 'الأدمن');
    await book.giveBack(sale.id, {sale.items.first.id: 1});
  }

  @override
  Future<void> repair(cost, paid) async {
    final book = RepairBook(db, userId: user);
    final id = await book.receive(
      RepairDetails(customer: 'زبون', device: 'A15', fault: 'شاشة', cost: cost),
      paid: paid,
    );
    await book.setReady(id, ready: true);
    await book.deliver(id, collected: cost - paid);
  }
}

class OnPhone extends Worker {
  OnPhone(this.link, super.name);
  final ShopLink link;
  late final shop = RemoteShop(link);

  /// How often the network failed, and how often work was to be done again.
  var falls = 0, told = 0;

  /// As a person does: what was said not to be recorded is done again.
  Future<T> insist<T>(Future<T> Function() what) async {
    for (var i = 0; i < 60; i++) {
      if (!link.state.isOnline) {
        await link.states
            .firstWhere((s) => s.isOnline)
            .timeout(const Duration(seconds: 10));
      }
      try {
        return await what();
      } on LinkException {
        told++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }
    fail('$name never got through');
  }

  @override
  Future<void> money(kind, account, first, second, {note, machine, owes}) =>
      insist(
        () => shop.recordMoney(
          kind,
          account,
          first: first,
          second: second,
          note: note,
          machine: machine,
          owes: owes == null ? null : (id: null, name: owes, phone: null),
          what: 'عملية',
        ),
      );

  @override
  Future<void> collect(customer, amount) async {
    final all = await insist(() => shop.watchCustomers().first);
    final debt = all.singleWhere((d) => d.name == customer);
    await insist(() => shop.collect(debt.id, amount, what: 'تحصيل'));
  }

  @override
  Future<void> undo(note) async {
    final found = await insist(() => shop.watchMovements(search: note).first);
    await insist(() => shop.cancel(found.single.id, what: 'إلغاء'));
  }

  @override
  Future<void> sell(lines, account) =>
      insist(() => shop.sell(lines, account: account, what: 'بيع'));

  @override
  Future<void> giveBackOne() async {
    final sales = await insist(() => shop.watchSales().first);
    final sale = sales.firstWhere((s) => s.by == name);
    await insist(
      () => shop.giveBack(sale.id, {sale.items.first.id: 1}, what: 'مرتجع'),
    );
  }

  @override
  Future<void> repair(cost, paid) async {
    final id = await insist(
      () => shop.receiveRepair(
        RepairDetails(
          customer: 'زبون',
          device: 'A15',
          fault: 'شاشة',
          cost: cost,
        ),
        paid: paid,
        what: 'استلام',
      ),
    );
    await insist(() => shop.setRepairReady(id, ready: true, what: 'جاهز'));
    await insist(
      () => shop.deliverRepair(id, collected: cost - paid, what: 'تسليم'),
    );
  }
}

void main() {
  test(
    'a whole day from the computer and two phones, on a bad network, closes '
    'without a difference, and the owner sees it in the shop and away',
    () async {
      final folder = await Directory.systemTemp.createTemp('fonkhana');
      final kept = await Directory('${folder.path}/owner').create();
      final file = File('${folder.path}/fonkhana.db');
      final db = FonkhanaDatabase.open(file);
      final users = UserBook(
        db,
        hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
      );
      final admin = (await users.createAdmin(
        username: 'admin',
        name: 'الأدمن',
        password: 'secret1',
      )).id;
      for (final (user, name) in [('ahmed', 'أحمد'), ('mona', 'منى')]) {
        await users.add(
          by: admin,
          username: user,
          name: name,
          password: 'secret2',
        );
      }
      final expected = Expected();
      final book = AccountBook(db, userId: admin);
      final lines = [
        await book.addLine(name: 'خط 1'),
        await book.addLine(name: 'خط 2'),
        instapay,
      ];
      final machines = [
        await book.addMachine('مكنة 1'),
        await book.addMachine('مكنة 2'),
      ];
      final agent = await book.addAgent(name: 'مندوب');
      final ledger = Ledger(db, userId: admin);
      for (final id in [drawer, ...lines, ...machines]) {
        await ledger.opening(id, 5000000);
        expected.move({id: 5000000});
      }
      final stock = StockBook(db, userId: admin);
      final cover = await stock.add(
        section: ProductSection.accessory,
        name: 'جراب',
        price: 10000,
        first: const Arrival(cost: 6000, fromDrawer: true, quantity: 500),
      );
      expected.move({drawer: -3000000});
      expected.stock[cover] = 500;

      final google = await FakeGoogle.start();
      late PhoneServer server;
      final keeper = DriveKeeper(
        File('${folder.path}/drive.json'),
        client: google.client(),
        every: const Duration(hours: 1),
        onRemote: () => server.remoteChanged(),
      );
      server = PhoneServer(
        db,
        users: users,
        certificate: await ServerCertificate.make(),
        isOpen: () => true,
        remote: () => keeper.remote,
      );
      await server.start(address: InternetAddress.loopbackIPv4, at: 0);
      await keeper.start(BackupBook(db, file), PhoneBook(db));
      await keeper.connect(browser: google.browser);

      final wires = <Wire>[];
      Future<OnPhone> phone(String user, String name) async {
        final wire = await Wire.to(server.port);
        wires.add(wire);
        final code = server.offer(['127.0.0.1'], onPaired: () {});
        final link = ShopLink(MemoryStore());
        await link.pair(
          PairingCode(
            hosts: code.hosts,
            port: wire.port,
            fingerprint: code.fingerprint,
            token: code.token,
          ),
          name: name,
        );
        await link.states
            .firstWhere((s) => s.isOnline)
            .timeout(const Duration(seconds: 5), onTimeout: () => link.state);
        await link.signIn(user, 'secret2');
        final worker = OnPhone(link, name);
        link.states.listen((s) {
          if (!s.isOnline) worker.falls++;
        });
        return worker;
      }

      final phones = [await phone('ahmed', 'أحمد'), await phone('mona', 'منى')];
      final owner = ShopWatch(
        MemoryStore(),
        () async => kept,
        patience: const Duration(milliseconds: 50),
        address: google.address,
      );
      await owner.open();
      await owner.pair(
        server.offer(['127.0.0.1'], owner: true, onPaired: () {}),
        name: 'المالك',
      );
      addTearDown(() async {
        await owner.close();
        for (final p in phones) {
          await p.link.close();
        }
        for (final w in wires) {
          await w.close();
        }
        await keeper.close();
        await server.stop();
        await db.close();
        await google.close();
        await folder.delete(recursive: true);
      });

      // The network: answers are lost, then the connection falls.
      var working = true;
      final trouble = () async {
        final luck = Random(7);
        while (working) {
          await Future<void>.delayed(
            Duration(milliseconds: 40 + luck.nextInt(80)),
          );
          final wire = wires[luck.nextInt(wires.length)];
          wire.losesAnswers = true;
          await Future<void>.delayed(
            Duration(milliseconds: 5 + luck.nextInt(25)),
          );
          wire
            ..cut()
            ..losesAnswers = false;
        }
      }();

      Future<void> work(Worker who, int seed, int count) async {
        final luck = Random(seed);
        String one(List<String> of) => of[luck.nextInt(of.length)];
        final debtor = 'مدين ${who.name}';
        for (var i = 0; i < count; i++) {
          // Nobody works as fast as the network can fall.
          await Future<void>.delayed(const Duration(milliseconds: 25));
          final n = (luck.nextInt(400) + 1) * 100, fee = luck.nextInt(20) * 50;
          final note = '${who.name}-$seed-$i-آخر';
          final line = one(lines), machine = one(machines);
          switch (i % 14) {
            case 0 || 1:
              await who.money(
                OperationKind.walletIn,
                line,
                n + fee,
                n,
                note: note,
              );
              expected.move({line: n + fee, drawer: -n}, earned: fee);
            case 2:
              await who.money(
                OperationKind.walletOut,
                line,
                n,
                n + fee,
                note: note,
              );
              expected.move({line: -n, drawer: n + fee}, earned: fee);
            case 3:
              await who.money(
                OperationKind.walletOut,
                line,
                n,
                n + fee,
                note: note,
                owes: debtor,
              );
              expected.move({
                line: -n,
                FonkhanaDatabase.creditId: n + fee,
              }, earned: fee);
              await who.collect(debtor, n);
              expected.move({drawer: n, FonkhanaDatabase.creditId: -n});
            case 4 || 5:
              await who.money(
                OperationKind.machineService,
                machine,
                n,
                n + fee,
                note: note,
              );
              expected.move({machine: -n, drawer: n + fee}, earned: fee);
            case 6:
              await who.money(
                OperationKind.cardWithdrawal,
                machine,
                n + fee,
                n,
                note: note,
              );
              expected.move({machine: n + fee, drawer: -n}, earned: fee);
            case 7:
              await who.money(
                OperationKind.agentTopUp,
                agent,
                n,
                null,
                machine: machine,
                note: note,
              );
              expected.move({machine: n, agent: -n});
              await who.money(OperationKind.agentPayment, agent, n, null);
              expected.move({drawer: -n, agent: n});
            case 8:
              await who.money(
                OperationKind.cashOut,
                drawer,
                n,
                null,
                note: note,
              );
              expected.move({drawer: -n});
            case 9:
              // A mistake, and its cancellation.
              await who.money(
                OperationKind.cashIn,
                drawer,
                n,
                null,
                note: note,
              );
              await who.undo(note);
              expected.operations += 2;
            case 10 || 11:
              final into = luck.nextBool() ? drawer : line;
              await who.sell([
                SaleLine(productId: cover, price: 9000, quantity: 2),
              ], into);
              expected.move({into: 18000}, earned: 6000);
              expected.stock[cover] = expected.stock[cover]! - 2;
            case 12:
              await who.giveBackOne();
              expected.move({drawer: -9000}, earned: -3000);
              expected.stock[cover] = expected.stock[cover]! + 1;
            case 13:
              await who.repair(50000, 20000);
              expected.move({drawer: 50000}, earned: 50000);
              expected.operations++;
          }
        }
      }

      final desk = AtComputer(db, admin);
      Future<void> check(String when) async {
        final balances = await ledger.balances();
        for (final MapEntry(key: id, value: n) in expected.money.entries) {
          expect(balances[id] ?? 0, n, reason: '$when: $id');
        }
        expect(
          (await stock.details(cover)).item.quantity,
          expected.stock[cover],
          reason: when,
        );
        expect(
          (await db.select(db.moneyOperations).get()).length,
          expected.operations,
          reason: '$when: every operation once',
        );
        expect(
          (await ReportBook(db, userId: admin).report()).profit,
          expected.profit,
          reason: when,
        );
      }

      await Future.wait([
        work(desk, 1, 70),
        work(phones[0], 2, 70),
        work(phones[1], 3, 70),
      ]);
      working = false;
      await trouble;
      await check('the day');
      // The network was really bad, or this proves little.
      for (final p in phones) {
        printOnFailure('${p.name}: fell ${p.falls}, done again ${p.told}');
        expect(p.falls, greaterThan(3), reason: p.name);
      }

      // In the shop the owner sees the same.
      final seen = await RemoteShop(owner).watchBalances().first;
      expect(seen[drawer], expected.money[drawer]);

      // Closed from a phone, by what was worked out apart: no difference.
      final shop = phones[0].shop;
      final day = await phones[0].insist(() => shop.watchOpenDay().first);
      final counted = {
        for (final l in day.lines) l.accountId: expected.money[l.accountId]!,
      };
      expect(counted.keys, containsAll([drawer, ...lines, ...machines]));
      await phones[0].insist(
        () => shop.closeDay(
          throughEntry: day.throughEntry,
          counted: counted,
          what: 'تقفيل',
        ),
      );
      final book1 = DayBook(db, userId: admin);
      final closing = (await book1.closed()).single;
      for (final l in await book1.linesOf(closing.id)) {
        expect(l.counted, l.expected, reason: l.name);
      }

      // The next day begins with what was left.
      expected.profit = 0;
      for (final l in (await book1.open()).lines) {
        expect(l.opened, expected.money[l.accountId], reason: l.name);
        expect((l.moneyIn, l.moneyOut), (0, 0));
      }
      await Future.wait([work(desk, 4, 14), work(phones[1], 5, 14)]);
      await check('the next day');

      // Out of the shop, from Drive.
      await keeper.sendNow();
      for (var i = 0; i < 200 && owner.state.copyAt == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await server.stop();
      for (var i = 0; i < 200 && owner.state.isLive; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await owner.refresh();
      final away = RemoteShop(owner);
      final far = await away.watchBalances().first;
      for (final id in [drawer, ...lines, ...machines]) {
        expect(far[id], expected.money[id], reason: 'away: $id');
      }
      expect((await away.watchReport().first).profit, expected.profit);
      expect(await away.watchClosedDays().first, hasLength(1));
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
