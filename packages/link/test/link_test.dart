import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:fonkhana_link/server.dart';
import 'package:test/test.dart';

const quick = PasswordHasher(memoryKiB: 8, iterations: 1);
int p(num pounds) => (pounds * 100).round();

class MemoryStore implements LinkStore {
  final kept = <String, String>{};
  @override
  Future<String?> read(String key) async => kept[key];
  @override
  Future<void> write(String key, String? value) async =>
      value == null ? kept.remove(key) : kept[key] = value;
}

/// Stands between a phone and the computer, and can lose what passes.
class Wire {
  Wire(this._server, this._to);
  final ServerSocket _server;
  int _to;
  final _open = <Socket>{};
  var losesAnswers = false, refuses = false;
  int get port => _server.port;

  static Future<Wire> to(int port) async {
    final wire = Wire(await ServerSocket.bind('127.0.0.1', 0), port);
    wire._server.listen((phone) async {
      if (wire.refuses) return phone.destroy();
      final Socket computer;
      try {
        computer = await Socket.connect('127.0.0.1', wire._to);
      } on SocketException {
        // The computer is off.
        return phone.destroy();
      }
      wire._open.addAll([phone, computer]);
      void end([Object? _]) {
        phone.destroy();
        computer.destroy();
      }

      unawaited(phone.done.catchError((_) {}));
      unawaited(computer.done.catchError((_) {}));
      phone.listen(computer.add, onDone: end, onError: end);
      computer.listen(
        (bytes) {
          if (!wire.losesAnswers) phone.add(bytes);
        },
        onDone: end,
        onError: end,
      );
    });
    return wire;
  }

  void cut() {
    for (final s in _open) {
      s.destroy();
    }
    _open.clear();
  }

  void moveTo(int port) => _to = port;
  Future<void> close() async {
    cut();
    await _server.close();
  }
}

Matcher link(LinkProblem problem) =>
    throwsA(isA<LinkException>().having((e) => e.problem, 'problem', problem));

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late PhoneServer server;
  late ServerCertificate certificate;
  late Wire wire;
  late String admin, staff, line;
  late DateTime now;
  var open = true, sends = 0;
  final phones = <ShopLink>[];

  setUpAll(() async => certificate = await ServerCertificate.make());

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    open = true;
    sends = 0;
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quick);
    admin = (await users.createAdmin(
      username: 'admin',
      name: 'الأدمن',
      password: 'secret1',
    )).id;
    staff = await users.add(
      by: admin,
      username: 'ahmed',
      name: 'أحمد',
      password: 'secret2',
    );
    line = await AccountBook(db, userId: admin).addLine(name: 'خط 1');
    server = PhoneServer(
      db,
      users: users,
      certificate: certificate,
      isOpen: () => open,
      onSend: () => sends++,
      clock: () => now,
    );
    await server.start(address: InternetAddress.loopbackIPv4, at: 0);
    wire = await Wire.to(server.port);
  });

  tearDown(() async {
    for (final f in phones) {
      await f.close();
    }
    phones.clear();
    await wire.close();
    await server.stop();
    await db.close();
  });

  PairingCode offer({void Function()? onPaired}) {
    final code = server.offer(['127.0.0.1'], onPaired: onPaired ?? () {});
    return PairingCode(
      hosts: code.hosts,
      port: wire.port,
      fingerprint: code.fingerprint,
      token: code.token,
    );
  }

  Future<void> until(ShopLink phone, bool Function(LinkState) right) async {
    if (right(phone.state)) return;
    await phone.states.firstWhere(right).timeout(const Duration(seconds: 6));
  }

  Future<ShopLink> phone({
    MemoryStore? store,
    String? user = 'ahmed',
    String password = 'secret2',
    Duration wait = const Duration(seconds: 5),
  }) async {
    final link = ShopLink(store ?? MemoryStore(), answerWait: wait);
    phones.add(link);
    await link.pair(offer(), name: 'أندرويد');
    await until(link, (s) => s.isOnline);
    if (user != null) await link.signIn(user, password);
    return link;
  }

  Future<int> operations() async =>
      (await db.select(db.moneyOperations).get()).length;

  Future<void> transfer(ShopLink from, {num received = 1000}) =>
      RemoteShop(from).recordMoney(
        OperationKind.walletIn,
        line,
        first: p(received),
        second: p(received - 10),
        what: 'استقبال تحويل',
      );

  test('a code pairs one phone, once, for five minutes', () async {
    var paired = 0;
    final code = PairingCode.decode(offer(onPaired: () => paired++).encode());
    final one = ShopLink(MemoryStore()), two = ShopLink(MemoryStore());
    phones.addAll([one, two]);
    await one.pair(code, name: 'أندرويد');
    expect(paired, 1);
    await expectLater(two.pair(code, name: 'x'), link(LinkProblem.codeExpired));
    final late = offer();
    now = now.add(const Duration(minutes: 5));
    await expectLater(two.pair(late, name: 'x'), link(LinkProblem.codeExpired));
    expect(await db.select(db.phones).get(), hasLength(1));
    expect(
      () => PairingCode.decode('https://example.com'),
      throwsFormatException,
    );
  });

  test('a phone trusts no other computer', () async {
    final other = await ServerCertificate.make();
    final code = offer();
    final phone = ShopLink(MemoryStore());
    phones.add(phone);
    await expectLater(
      phone.pair(
        PairingCode(
          hosts: code.hosts,
          port: code.port,
          fingerprint: other.fingerprint,
          token: code.token,
        ),
        name: 'x',
      ),
      link(LinkProblem.offline),
    );
  });

  test('what one phone records reaches the computer and the others', () async {
    final a = await phone(),
        b = await phone(user: 'admin', password: 'secret1');
    final seen = Completer<int>();
    final there = RemoteShop(b).watchBalances().listen((all) {
      if (all[line] == p(1000) && !seen.isCompleted) seen.complete(all[line]!);
    });
    final here = Ledger(
      db,
      userId: admin,
    ).watchLatest(line).firstWhere((all) => all.isNotEmpty);
    final clock = Stopwatch()..start();
    await transfer(a);
    await seen.future.timeout(const Duration(seconds: 2));
    expect((await here).single.by, 'أحمد');
    expect(clock.elapsedMilliseconds, lessThan(1000));
    // And from the computer to a phone.
    final back = RemoteShop(a)
        .watchLatest(line)
        .firstWhere((all) => all.length == 2);
    await Ledger(
      db,
      userId: admin,
    ).walletOut(line, sent: p(100), charged: p(105));
    final both = await back.timeout(const Duration(seconds: 2));
    expect(both.first.kind, OperationKind.walletOut);
    expect(both.last.entries.map((e) => e.amount), [p(1000), p(-990)]);
    await there.cancel();
  });

  test('a phone is told what the computer has of its work', () async {
    final a = await phone();
    final shop = RemoteShop(a);
    expect((await shop.received()).count, 0);
    await transfer(a);
    // What others did is not counted.
    await Ledger(db, userId: admin).cashIn(p(5), note: 'x');
    final got = await shop.received();
    expect(got.count, 1);
    expect(got.last, isNotNull);
    expect(sends, 2);
  });

  test('a lost answer is asked about, not recorded again', () async {
    final a = await phone();
    final shown = <LinkStage>[];
    a.states.listen((s) => shown.add(s.stage));
    wire.losesAnswers = true;
    final done = transfer(a);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(await operations(), 1);
    wire
      ..losesAnswers = false
      ..cut();
    await done;
    expect(shown, contains(LinkStage.searching));
    expect(await operations(), 1);
    await transfer(a);
    expect(await operations(), 2);
  });

  test('a request lost on its way is said not to be recorded', () async {
    final a = await phone();
    // The connection is dead, and nobody knows yet.
    await server.stop();
    final again = PhoneServer(
      db,
      users: users,
      certificate: certificate,
      isOpen: () => open,
    );
    final done = expectLater(transfer(a), throwsA(isA<LinkException>()));
    await again.start(address: InternetAddress.loopbackIPv4, at: 0);
    wire.moveTo(again.port);
    server = again;
    await done;
    expect(await operations(), 0);
    await until(a, (s) => s.isOnline);
    await transfer(a);
    expect(await operations(), 1);
  });

  test('with no computer nothing is asked for', () async {
    final a = await phone();
    wire
      ..refuses = true
      ..cut();
    await until(a, (s) => s.stage == LinkStage.searching);
    await expectLater(transfer(a), link(LinkProblem.offline));
    wire.refuses = false;
    await until(a, (s) => s.isOnline);
    expect(a.state.user?.name, 'أحمد', reason: 'still signed in');
    expect(await operations(), 0);
  });

  test('an app closed before the answer tells when it opens', () async {
    final store = MemoryStore();
    final a = await phone(store: store);
    wire.losesAnswers = true;
    unawaited(transfer(a).then((_) {}, onError: (_) {}));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(store.kept['link.pending'], isNotNull);
    final kept = {...store.kept};
    await a.close();
    wire
      ..losesAnswers = false
      ..cut();
    final again = ShopLink(MemoryStore()..kept.addAll(kept));
    phones.add(again);
    final told = again.settled.first;
    await again.open();
    expect(await told.timeout(const Duration(seconds: 5)), (
      what: 'استقبال تحويل',
      recorded: true,
    ));
    expect(await operations(), 1);
  });

  test('permissions, a stopped user and a new password hold at once', () async {
    final a = await phone();
    final shop = RemoteShop(a);
    await users.setPermissions(staff, {Permission.salesView}, by: admin);
    await until(a, (s) => s.user?.permissions.length == 1);
    await expectLater(
      transfer(a),
      throwsA(
        isA<AccessDenied>().having(
          (e) => e.permission,
          'permission',
          Permission.vodafoneRecord,
        ),
      ),
    );
    expect(await shop.watchAccounts().first, isEmpty);
    await expectLater(shop.watchOpenDay().first, throwsA(isA<AccessDenied>()));
    await users.setPassword(staff, 'secret3', by: admin);
    await until(a, (s) => s.user == null);
    await expectLater(transfer(a), throwsA(isA<NotSignedIn>()));
    await expectLater(
      a.signIn('ahmed', 'secret2'),
      throwsA(isA<UserException>()),
    );
    await a.signIn('ahmed', 'secret3');
    await users.setActive(staff, active: false, by: admin);
    await until(a, (s) => s.user == null);
  });

  test('a cancelled phone is out and stays out', () async {
    final store = MemoryStore();
    final a = await phone(store: store);
    final book = PhoneBook(db);
    final all = await book.watchAll(by: admin).first;
    expect(all.single.user, 'أحمد');
    await expectLater(
      book.cancel(all.single.id, by: staff),
      throwsA(isA<AccessDenied>()),
    );
    await book.cancel(all.single.id, by: admin);
    await until(a, (s) => s.stage == LinkStage.cancelled);
    final again = ShopLink(store);
    phones.add(again);
    await again.open();
    await until(again, (s) => s.stage == LinkStage.cancelled);
  });

  test('the end of the licence locks the phones, and it comes back', () async {
    final a = await phone();
    final balances = <Map<String, int>>[];
    RemoteShop(a).watchBalances().listen(balances.add);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    open = false;
    server.licenseChanged();
    await until(a, (s) => s.locked);
    await expectLater(transfer(a), link(LinkProblem.locked));
    open = true;
    server.licenseChanged();
    await until(a, (s) => !s.locked);
    balances.clear();
    await transfer(a);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(balances.last[line], p(1000));
  });

  test('a stranger gets nothing', () async {
    final http = HttpClient(context: SecurityContext(withTrustedRoots: false))
      ..badCertificateCallback = (_, _, _) => true;
    final socket = await WebSocket.connect(
      'wss://127.0.0.1:${server.port}/',
      customClient: http,
    );
    final heard = StreamIterator(socket);
    Future<Map<String, Object?>> ask(Map<String, Object?> what) async {
      socket.add(jsonEncode(what));
      await heard.moveNext();
      return jsonDecode(heard.current as String) as Map<String, Object?>;
    }

    for (final call in [
      {
        'i': 1,
        'do': 'signIn',
        'a': {'username': 'admin', 'password': 'secret1'},
      },
      {'i': 2, 'follow': 'balances'},
      {
        'i': 3,
        'do': 'item',
        'a': {'id': 'x'},
      },
      {
        'i': 4,
        'do': 'hello',
        'a': {'v': 1, 'phone': 'x', 'secret': 'y'},
      },
    ]) {
      expect((await ask(call))['no'], isNotNull, reason: '$call');
    }
    await socket.close();
    http.close(force: true);
  });

  test('the whole shop goes through the wire as it is', () async {
    final a = await phone(user: 'admin', password: 'secret1');
    final shop = RemoteShop(a);
    await shop.addItem(
      section: ProductSection.device,
      name: 'A15',
      price: p(6000),
      barcode: await shop.newBarcode(),
      first: Arrival(
        cost: p(5000),
        fromDrawer: true,
        serials: ['111111111111111', '222222222222222'],
      ),
      what: 'x',
    );
    await shop.addItem(
      section: ProductSection.accessory,
      name: 'جراب',
      price: p(50),
      first: Arrival(cost: p(20), fromDrawer: false, quantity: 10),
      what: 'x',
    );
    final found = (await shop.findItem('222222222222222'))!;
    final details = await shop.item(found.itemId);
    expect(details.pieces, hasLength(2));
    expect(details.pieces.last.cost, p(5000));
    final cover = (await shop.watchItems(search: 'جراب').first).single;
    final sale = await shop.sell(
      [
        SaleLine(
          productId: found.itemId,
          pieceId: found.pieceId,
          price: p(5900),
        ),
        SaleLine(productId: cover.id, quantity: 2, price: p(50)),
      ],
      owes: (id: null, name: 'محمد', phone: '010'),
      what: 'بيع',
    );
    expect((sale.number, sale.total, sale.customer), (1, p(6000), 'محمد'));
    await shop.giveBack(sale.id, {sale.items.last.id: 1}, what: 'مرتجع');
    expect((await shop.watchSales().first).single.returned, p(50));
    final owes = (await shop.watchCustomers().first).single;
    expect(owes.owed, p(5950));
    await shop.collect(owes.id, p(950), what: 'x');

    final repair = await shop.receiveRepair(
      RepairDetails(
        customer: 'سعيد',
        device: 'S21',
        fault: 'شاشة',
        cost: p(400),
      ),
      paid: p(100),
      what: 'x',
    );
    await shop.setRepairReady(repair, ready: true, what: 'x');
    await shop.deliverRepair(repair, collected: p(300), what: 'x');
    final done = await shop.watchRepair(repair).first;
    expect((done.status, done.paid), (RepairStatus.delivered, p(400)));
    expect(await shop.findRepair(done.barcode), repair);

    final report = await shop.watchReport().first;
    final here = await ReportBook(db, userId: admin).report();
    expect(report.profit, here.profit);
    expect(report.days.single.day, here.days.single.day);
    final day = await shop.watchOpenDay().first;
    final closed = await shop.closeDay(
      throughEntry: day.throughEntry,
      counted: {FonkhanaDatabase.drawerId: 0},
      what: 'x',
    );
    expect((await shop.watchClosedDays().first).single.id, closed);
    final lines = await shop.dayLines(closed);
    expect(lines.first.counted, 0);
    expect(await shop.watchMovements(closing: closed).first, isNotEmpty);
    await expectLater(
      shop.sell([
        SaleLine(productId: cover.id, quantity: 99, price: p(50)),
      ], what: 'x'),
      throwsA(
        isA<StockException>()
            .having((e) => e.problem, 'problem', StockProblem.notEnough)
            .having((e) => e.item, 'item', 'جراب'),
      ),
    );
  });
}
