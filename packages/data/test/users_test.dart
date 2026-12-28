import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late FonkhanaDatabase db;
  late UserBook users;
  late String admin, staff, line, fawry, agent, customer;
  late Ledger owner, ledger;
  var now = DateTime(2026, 12, 28, 12);

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    db = FonkhanaDatabase(NativeDatabase.memory());
    users = UserBook(db, hasher: quickHasher, clock: () => now);
    admin = await addAdmin(db);
    staff = await users.add(
      by: admin,
      username: ' Ahmed ',
      name: 'أحمد',
      password: 'secret2',
    );
    final book = AccountBook(db, userId: admin);
    line = await book.addLine(name: 'خط 1');
    fawry = await book.addMachine('فوري 1');
    agent = await book.addAgent(name: 'لاشين');
    customer = await book.addCustomer(name: 'عميل');
    owner = Ledger(db, userId: admin);
    ledger = Ledger(db, userId: staff);
  });
  tearDown(() => db.close());

  Future<void> take(Permission gone) async => users.setPermissions(
    staff,
    Permission.without(await users.permissionsOf(staff), gone),
    by: admin,
  );
  Future<int> operations() async =>
      (await db.select(db.moneyOperations).get()).length;

  group('signing in', () {
    test('with the right password, whatever the case of the name', () async {
      final user = await users.signIn('AHMED', 'secret2');
      expect(user.id, staff);
      expect(user.isAdmin, isFalse);
    });

    test('a wrong password and an unknown name get one answer', () async {
      for (final (name, password) in [('ahmed', 'secret1'), ('no', 'x')]) {
        await expectLater(
          users.signIn(name, password),
          refusesUser(UserProblem.wrongSignIn),
        );
      }
    });

    test('five wrong tries make even the right one wait', () async {
      await Future.wait([
        for (var i = 0; i < 5; i++)
          expectLater(
            users.signIn('ahmed', 'wrong$i'),
            refusesUser(UserProblem.wrongSignIn),
          ),
      ]);
      await expectLater(
        users.signIn('ahmed', 'secret2'),
        refusesUser(UserProblem.tooManyTries),
      );
      // Only that name waits.
      await users.signIn('admin', 'secret1');
      now = now.add(const Duration(seconds: 31));
      await users.signIn('ahmed', 'secret2');
    });

    test('the password itself is not stored', () async {
      final rows = await db.select(db.users).get();
      for (final u in rows) {
        expect(u.passwordHash, startsWith(r'argon2id$'));
        expect(u.passwordHash, isNot(contains('secret')));
      }
      expect({for (final u in rows) u.passwordHash}, hasLength(2));
    });

    test('works at the real cost', () async {
      final hash = await const PasswordHasher().hash('كلمة سر');
      expect(await PasswordHasher.verify('كلمة سر', hash), isTrue);
      expect(await PasswordHasher.verify('كلمة سر ', hash), isFalse);
    });

    test('a new password replaces the old one', () async {
      await users.setPassword(staff, 'another', by: admin);
      await expectLater(
        users.signIn('ahmed', 'secret2'),
        refusesUser(UserProblem.wrongSignIn),
      );
      await users.signIn('ahmed', 'another');
    });
  });

  group('saving a user', () {
    test('the first admin is made once', () async {
      await expectLater(
        users.createAdmin(username: 'x', name: 'x', password: 'secret3'),
        refusesUser(UserProblem.adminExists),
      );
    });

    test('refuses missing, short and repeated values', () async {
      Future<String> add(String username, String name, String password) => users
          .add(by: admin, username: username, name: name, password: password);
      await expectLater(
        add('a', ' ', 'secret'),
        refusesUser(UserProblem.nameMissing),
      );
      for (final bad in ['', 'a b']) {
        await expectLater(
          add(bad, 'n', 'secret'),
          refusesUser(UserProblem.badUsername),
        );
      }
      await expectLater(
        add('a', 'n', '12345'),
        refusesUser(UserProblem.shortPassword),
      );
      await expectLater(
        add('AHMED', 'n', 'secret'),
        refusesUser(UserProblem.usernameTaken),
      );
    });

    test('is the admin\'s alone, and the admin stays whole', () async {
      for (final attempt in [
        () =>
            users.add(by: staff, username: 'z', name: 'z', password: 'zzzzzz'),
        () => users.setPermissions(staff, Permission.values.toSet(), by: staff),
        () => users.setPassword(admin, 'zzzzzz', by: staff),
        () => users.setActive(staff, active: true, by: staff),
        () => users.watchAll(by: staff).first,
      ]) {
        await expectLater(attempt(), denies(null));
      }
      await expectLater(
        users.setActive(admin, active: false, by: admin),
        refusesUser(UserProblem.adminIsFixed),
      );
      await expectLater(
        users.setPermissions(admin, {}, by: admin),
        refusesUser(UserProblem.adminIsFixed),
      );
    });
  });

  group('permissions', () {
    test('a new user has all but profit', () async {
      final user = await users.current(staff);
      expect(Permission.values.where((x) => !user.can(x)), [
        Permission.profitView,
      ]);
    });

    test('recording brings seeing; losing sight loses recording', () {
      expect(Permission.complete([Permission.cashRecord]), {
        Permission.cashRecord,
        Permission.cashView,
      });
      expect(
        Permission.without(Permission.defaults, Permission.cashView),
        isNot(contains(Permission.cashRecord)),
      );
    });

    test('a new user can record every kind, under their name', () async {
      await ledger.walletIn(line, received: p(10), paidOut: p(9));
      await ledger.walletOut(
        FonkhanaDatabase.instapayId,
        sent: p(9),
        charged: p(10),
        customerId: customer,
      );
      await ledger.machineService(fawry, amount: p(9), charged: p(10));
      await ledger.cardWithdrawal(fawry, drawn: p(10), paidOut: p(9));
      await ledger.machineTopUp(fawry, p(5));
      await ledger.agentTopUp(agent, fawry, p(5));
      await ledger.agentPayment(agent, p(5));
      await ledger.creditCollection(customer, p(10));
      await ledger.cancel(await ledger.cashIn(p(1), note: 'x'));
      final rows = await db.select(db.moneyOperations).get();
      expect(rows, hasLength(10));
      expect({for (final r in rows) r.userId}, {staff});
    });

    // For each permission: what the user loses with it. The admin still can.
    final losses = <(Permission, Future<Object?> Function(Ledger))>[
      (
        Permission.vodafoneRecord,
        (l) => l.walletIn(line, received: p(10), paidOut: p(9)),
      ),
      (
        Permission.instapayRecord,
        (l) => l.walletOut(
          FonkhanaDatabase.instapayId,
          sent: p(9),
          charged: p(10),
        ),
      ),
      (
        Permission.machinesRecord,
        (l) => l.machineService(fawry, amount: p(9), charged: p(10)),
      ),
      (
        Permission.machinesRecord,
        (l) => l.cardWithdrawal(fawry, drawn: p(10), paidOut: p(9)),
      ),
      (Permission.machinesRecord, (l) => l.machineTopUp(fawry, p(5))),
      (Permission.agentsRecord, (l) => l.agentTopUp(agent, fawry, p(5))),
      (Permission.agentsRecord, (l) => l.agentPayment(agent, p(5))),
      (Permission.creditRecord, (l) => l.creditCollection(customer, p(1))),
      (
        Permission.creditRecord,
        (l) => l.machineService(
          fawry,
          amount: p(9),
          charged: p(10),
          customerId: customer,
        ),
      ),
      (
        Permission.creditRecord,
        (l) => AccountBook(db, userId: l.userId).addCustomer(name: 'x'),
      ),
      (Permission.cashRecord, (l) => l.cashIn(p(1), note: 'x')),
      (Permission.cashRecord, (l) => l.cashOut(p(1), note: 'x')),
      (Permission.vodafoneView, (l) => l.balance(line)),
      (Permission.instapayView, (l) => l.balance(FonkhanaDatabase.instapayId)),
      (Permission.machinesView, (l) => l.balance(fawry)),
      (Permission.cashView, (l) => l.balance(FonkhanaDatabase.drawerId)),
      (Permission.creditView, (l) => l.owedBy(customer)),
      (Permission.agentsView, (l) => l.owedToAgent(agent)),
      (Permission.movementsView, (l) => l.entriesOf('any')),
    ];
    for (final (i, (permission, attempt)) in losses.indexed) {
      test('without ${permission.name} ($i)', () async {
        // Something owed on both sides, so that only permission can refuse.
        await owner.agentTopUp(agent, fawry, p(100));
        await owner.walletOut(
          line,
          sent: p(100),
          charged: p(100),
          customerId: customer,
        );
        await attempt(ledger);
        await take(permission);
        final before = await operations();
        await expectLater(attempt(ledger), denies(permission));
        expect(await operations(), before);
        await attempt(owner);
      });
    }

    test('profit is closed until the admin opens it', () async {
      final id = await ledger.walletIn(line, received: p(10), paidOut: p(9));
      final from = DateTime(2020), to = DateTime(2100);
      await expectLater(ledger.profitOf(id), denies(Permission.profitView));
      await expectLater(
        ledger.profit(from: from, to: to),
        denies(Permission.profitView),
      );
      await users.setPermissions(staff, {Permission.profitView}, by: admin);
      expect(await ledger.profit(from: from, to: to), p(1));
    });

    test('cancelling needs its own permission and the section\'s', () async {
      final id = await owner.machineService(
        fawry,
        amount: p(9),
        charged: p(10),
      );
      await take(Permission.cancel);
      await expectLater(ledger.cancel(id), denies(Permission.cancel));
      await users.setPermissions(staff, {...Permission.defaults}, by: admin);
      await take(Permission.machinesRecord);
      await expectLater(ledger.cancel(id), denies(Permission.machinesRecord));
      await users.setPermissions(staff, Permission.defaults, by: admin);
      await ledger.cancel(id);
    });

    test('openings, lines and machines are the admin\'s alone', () async {
      final book = AccountBook(db, userId: staff);
      final opened = await owner.opening(line, p(5));
      for (final attempt in <Future<Object?> Function()>[
        () => ledger.opening(fawry, p(1)),
        () => ledger.cancel(opened),
        () => book.addLine(name: 'x'),
        () => book.addMachine('x'),
        () => book.addAgent(name: 'x'),
        () => book.setActive(line, active: false),
      ]) {
        await expectLater(attempt(), denies(null));
      }
    });

    test('lists leave out what the user may not see', () async {
      await take(Permission.machinesView);
      await take(Permission.cashView);
      final book = AccountBook(db, userId: staff);
      final seen = {for (final a in await book.all()) a.id};
      expect(seen, isNot(contains(fawry)));
      expect(seen, isNot(contains(FonkhanaDatabase.drawerId)));
      expect(seen, contains(line));
      expect((await ledger.balances()).keys.toSet(), seen);
    });
  });

  group('a stopped user', () {
    test('is out at once, and back when allowed', () async {
      final seen = <SignedInUser?>[];
      final watching = users.watch(staff).listen(seen.add);
      addTearDown(watching.cancel);
      await pumpEventQueue();
      expect(seen.last?.id, staff);

      final id = await ledger.cashIn(p(1), note: 'x', id: 'phone-1');
      await users.setActive(staff, active: false, by: admin);
      await pumpEventQueue();
      expect(seen.last, isNull);
      final out = throwsA(isA<NotSignedIn>());
      await expectLater(ledger.cashIn(p(1), note: 'x'), out);
      await expectLater(ledger.cashIn(p(1), note: 'x', id: id), out);
      await expectLater(ledger.balances(), out);
      await expectLater(
        users.signIn('ahmed', 'secret2'),
        refusesUser(UserProblem.stopped),
      );

      await users.setActive(staff, active: true, by: admin);
      await users.signIn('ahmed', 'secret2');
      expect(await operations(), 1);
    });

    test('changed permissions reach the open screen', () async {
      final seen = <SignedInUser?>[];
      final watching = users.watch(staff).listen(seen.add);
      addTearDown(watching.cancel);
      await pumpEventQueue();
      await take(Permission.salesView);
      await pumpEventQueue();
      expect(seen.last!.can(Permission.salesView), isFalse);
      expect(seen.last!.can(Permission.salesRecord), isFalse);
    });
  });

  test('a forgotten admin gets a new name and password, and no more', () async {
    await expectLater(users.adminUsername(), completion('admin'));
    final before = await users.permissionsOf(staff);
    Future<void> refused(String name, String word, UserProblem problem) =>
        expectLater(
          users.resetAdmin(username: name, password: word),
          throwsA(
            isA<UserException>().having((e) => e.problem, 'problem', problem),
          ),
        );
    await refused('ahmed', 'newword', UserProblem.usernameTaken);
    await refused('a b', 'newword', UserProblem.badUsername);
    await refused('boss', '123', UserProblem.shortPassword);
    // Locked out by wrong tries, and let in again by the reset.
    for (var i = 0; i < 6; i++) {
      await expectLater(
        users.signIn('boss', 'nothing'),
        throwsA(isA<UserException>()),
      );
    }
    final reset = await users.resetAdmin(
      username: ' Boss ',
      password: 'newword',
    );
    expect(reset.id, admin);
    expect(reset.isAdmin, isTrue);
    expect((await users.signIn('boss', 'newword')).id, admin);
    await expectLater(
      users.signIn('admin', 'secret1'),
      throwsA(isA<UserException>()),
    );
    expect((await users.signIn('ahmed', 'secret2')).id, staff);
    expect(await users.permissionsOf(staff), before);
  });
}
