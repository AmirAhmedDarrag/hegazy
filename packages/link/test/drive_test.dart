import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:fonkhana_link/server.dart';
import 'package:fonkhana_link/src/sealed.dart';
import 'package:test/test.dart';

import 'fake_google.dart';

class MemoryStore implements LinkStore {
  final kept = <String, String>{};
  @override
  Future<String?> read(String key) async => kept[key];
  @override
  Future<void> write(String key, String? value) async =>
      value == null ? kept.remove(key) : kept[key] = value;
}

Matcher drive(DriveProblem problem) =>
    throwsA(isA<DriveException>().having((e) => e.problem, 'problem', problem));

Future<void> until(FutureOr<bool> Function() what) async {
  final watch = Stopwatch()..start();
  while (!await what()) {
    if (watch.elapsed.inSeconds > 8) fail('it did not happen');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late Directory folder, phone;
  late FonkhanaDatabase db;
  late UserBook users;
  late String admin;
  late FakeGoogle google;
  late DriveKeeper keeper;
  late BackupBook book;
  late PhoneServer server;
  late ServerCertificate certificate;
  late DateTime now;
  final watches = <ShopWatch>[];

  setUpAll(() async => certificate = await ServerCertificate.make());

  Future<void> serve([int at = 0]) async {
    server = PhoneServer(
      db,
      users: users,
      certificate: certificate,
      isOpen: () => true,
      remote: () => keeper.remote,
    );
    await server.start(address: InternetAddress.loopbackIPv4, at: at);
  }

  setUp(() async {
    now = DateTime(2026, 12, 28, 12);
    folder = await Directory.systemTemp.createTemp('fonkhana');
    phone = await Directory('${folder.path}/phone').create();
    final file = File('${folder.path}/fonkhana.db');
    db = FonkhanaDatabase.open(file);
    users = UserBook(
      db,
      hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
    );
    admin = (await users.createAdmin(
      username: 'admin',
      name: 'صاحب المحل',
      password: 'secret-1',
    )).id;
    await Ledger(db, userId: admin).cashIn(50000, note: 'أول النهار');
    book = BackupBook(db, file, clock: () => now);
    google = await FakeGoogle.start();
    keeper = DriveKeeper(
      File('${folder.path}/drive.json'),
      client: google.client(),
      every: const Duration(hours: 1),
      onRemote: () => server.remoteChanged(),
      clock: () => now,
    );
    await serve();
    await keeper.start(book, PhoneBook(db));
  });

  tearDown(() async {
    for (final w in watches) {
      await w.close();
    }
    watches.clear();
    await keeper.close();
    await server.stop();
    await db.close();
    await google.close();
    await folder.delete(recursive: true);
  });

  Future<ShopWatch> pair({MemoryStore? store}) async {
    final watch = ShopWatch(
      store ?? MemoryStore(),
      () async => phone,
      patience: const Duration(milliseconds: 50),
      address: google.address,
    );
    watches.add(watch);
    await watch.open();
    await watch.pair(
      server.offer(['127.0.0.1'], owner: true, onPaired: () {}),
      name: 'phone',
    );
    await until(() => watch.state.isLive);
    return watch;
  }

  Future<int> drawer(ShopWatch watch) async =>
      (await RemoteShop(watch).watchBalances().first)['drawer']!;

  test('the owner sees it at once in the shop, and records nothing', () async {
    final watch = await pair();
    final seen = <int>[];
    final follow = RemoteShop(watch)
        .watchBalances()
        .listen((b) => seen.add(b['drawer']!));
    await until(() => seen.contains(50000));
    await Ledger(db, userId: admin).cashIn(2500, note: 'بيع');
    await until(() => seen.last == 52500);
    await follow.cancel();

    final user = watch.state.link.user!;
    expect(user.isAdmin, isFalse);
    expect(user.can(Permission.profitView), isTrue);
    expect(user.can(Permission.cashRecord), isFalse);
    expect(user.can(Permission.cancel), isFalse);
    // Even an app that asks anyway is refused by the computer.
    final store = MemoryStore();
    final rogue = ShopLink(store, owner: true);
    addTearDown(rogue.close);
    await rogue.open();
    await rogue.pair(
      server.offer(['127.0.0.1'], owner: true, onPaired: () {}),
      name: 'rogue',
    );
    await until(() => rogue.state.isOnline);
    await expectLater(
      rogue.record('cashIn', {'first': 100, 'note': 'x'}, what: 'x'),
      throwsA(isA<AccessDenied>()),
    );
    await expectLater(
      rogue.signIn('admin', 'secret-1'),
      throwsA(isA<AccessDenied>()),
    );
    expect(await drawer(watch), 52500);
  });

  test('each app takes only its own code', () async {
    final staff = ShopLink(MemoryStore());
    addTearDown(staff.close);
    await staff.open();
    final code = server.offer(['127.0.0.1'], owner: true, onPaired: () {});
    expect(PairingCode.decode(code.encode()).owner, isTrue);
    await expectLater(staff.pair(code, name: 'x'), throwsFormatException);
  });

  test('away, the copy in Drive is shown, then the last one kept', () async {
    await keeper.connect(browser: google.browser);
    expect(keeper.email, 'shop@example.com');
    final store = MemoryStore();
    final watch = await pair(store: store);
    await keeper.sendNow();
    await until(() => watch.state.copyAt != null);
    expect(google.shared, hasLength(1));

    final seen = <int>[];
    final follow = RemoteShop(watch)
        .watchBalances()
        .listen((b) => seen.add(b['drawer']!));
    await until(() => seen.isNotEmpty);
    // Out of the shop.
    await server.stop();
    await until(() => !watch.state.isLive);
    await Ledger(db, userId: admin).cashIn(1000, note: 'بعد ما خرج');
    now = now.add(const Duration(minutes: 5));
    await keeper.sendNow();
    expect(seen.last, 50000);
    await watch.refresh();
    await until(() => seen.last == 51000);
    expect(watch.state.copyAt, now);
    expect(watch.state.problem, isNull);
    // The same file again is not brought twice in full.
    await watch.refresh();
    expect(watch.state.copyAt, now);

    // Everything the screens ask is answered from the copy.
    final shop = RemoteShop(watch);
    expect((await shop.watchMovements(all: true).first), hasLength(2));
    expect(await shop.watchReport().first, isNotNull);
    expect(await shop.watchClosedDays().first, isEmpty);
    expect((await shop.watchOpenDay().first), isNotNull);
    expect(await shop.watchItems().first, isEmpty);
    expect(await shop.findItem('nothing'), isNull);
    expect(() => shop.collect('x', 5, what: 'x'), throwsA(isA<AccessDenied>()));
    await follow.cancel();

    // No internet at all, and the app was closed.
    google.down = true;
    await watch.close();
    watches.remove(watch);
    final again = ShopWatch(store, () async => phone, address: google.address);
    watches.add(again);
    await again.open();
    await until(() => again.state.problem != null);
    expect(again.state.problem, WatchProblem.offline);
    expect(again.state.copyAt, now);
    expect(await drawer(again), 51000);
  });

  test('back in the shop it is live again', () async {
    await keeper.connect(browser: google.browser);
    final watch = await pair();
    await keeper.sendNow();
    await until(() => watch.state.copyAt != null);
    final port = server.port;
    await server.stop();
    await until(() => !watch.state.isLive);
    final seen = <int>[];
    final follow = RemoteShop(watch)
        .watchBalances()
        .listen((b) => seen.add(b['drawer']!));
    await until(() => seen.isNotEmpty);
    await Ledger(db, userId: admin).cashIn(700, note: 'x');
    await serve(port);
    await until(() => watch.state.isLive && seen.last == 50700);
    await follow.cancel();
  });

  test('what lies in Drive says nothing without its key', () async {
    await keeper.connect(browser: google.browser);
    await pair();
    await keeper.sendNow();
    final id = google.shared.single;
    final sealed = Uint8List.fromList(google.contents[id]!);
    final text = latin1.decode(sealed);
    expect(text, isNot(contains('SQLite')));
    expect(text, isNot(contains('admin')));
    final to = File('${folder.path}/stolen.db');
    expect(await Sealed.open(sealed, to, Sealed.newKey()), isFalse);
    expect(await to.exists(), isFalse);

    // With it: the shop, but no password and no phone.
    final key = keeper.remote!['key']! as String;
    expect(await Sealed.open(sealed, to, key), isTrue);
    final copy = FonkhanaDatabase.open(to);
    expect((await copy.select(copy.users).get()).single.passwordHash, '');
    expect(await copy.select(copy.phones).get(), isEmpty);
    await copy.close();
    expect(latin1.decode(await to.readAsBytes()), isNot(contains('argon2id')));

    // One byte changed anywhere, the time included, and it is refused.
    for (final i in [8, 20, 100, sealed.length - 1]) {
      final bad = Uint8List.fromList(sealed)..[i] ^= 1;
      expect(await Sealed.open(bad, to, key), isFalse);
    }
  });

  test(
    'a cancelled phone forgets the shop and its key opens no more',
    () async {
      await keeper.connect(browser: google.browser);
      final watch = await pair();
      await keeper.sendNow();
      await until(() => watch.state.copyAt != null);
      final before = keeper.remote!;
      final other = ShopLink(MemoryStore(), owner: true);
      addTearDown(other.close);
      await other.open();
      await other.pair(
        server.offer(['127.0.0.1'], owner: true, onPaired: () {}),
        name: 'other',
      );
      final phones = PhoneBook(db);
      final all = await phones.watchAll(by: admin).first;
      await phones.cancel(
        all.firstWhere((x) => x.name == 'phone').id,
        by: admin,
      );
      // Without internet it is still done, later.
      google.down = true;
      await keeper.renewWatching();
      await keeper.sendNow();
      expect(keeper.problem, DriveProblem.offline);
      google.down = false;
      await keeper.sendNow();
      expect(google.files, isNot(contains(before['file'])));
      expect(keeper.remote!['key'], isNot(before['key']));
      expect(google.shared, contains(keeper.remote!['file']));
      await until(() => watch.state.link.stage == LinkStage.cancelled);
      await until(() => watch.state.copyAt == null);
      await until(() => !File('${phone.path}/watch.db').existsSync());
    },
  );

  test('nothing is shared before an owner phone is paired', () async {
    await keeper.connect(browser: google.browser);
    await keeper.sendNow();
    expect(google.shared, isEmpty);
    expect(google.files, hasLength(1));
    expect(keeper.backedUpAt, now);
  });

  test('the backup is one file, always brought up to date', () async {
    await keeper.connect(browser: google.browser);
    await keeper.sendNow();
    for (var i = 0; i < 32; i++) {
      now = now.add(const Duration(hours: 23));
      await Ledger(db, userId: admin).cashIn(100, note: 'x');
      await keeper.sendNow();
      expect(keeper.problem, isNull);
    }
    final all = await keeper.backups();
    expect(all, hasLength(1));
    await expectLater(
      keeper.bring(all.first.id, code: 'ABCD'),
      drive(DriveProblem.wrongCode),
    );
    await expectLater(
      keeper.bring(all.first.id, code: RecoveryCode.make()),
      drive(DriveProblem.wrongCode),
    );
    // As a person copies it from paper.
    final typed = keeper.recoveryCode!.toLowerCase().replaceAll('-', ' ');
    final file = await keeper.bring(all.first.id, code: typed);
    final checked = await book.check(file.path, by: admin);
    expect(checked.operations, 33);
    expect(checked.users, 1);
    expect(RecoveryCode.tidy(typed), keeper.recoveryCode);
  });

  test('the connection outlives the program, and its end is told', () async {
    await keeper.connect(browser: google.browser);
    await keeper.sendNow();
    await keeper.close();
    keeper = DriveKeeper(
      File('${folder.path}/drive.json'),
      client: google.client(),
      clock: () => now,
    );
    google.revoked = true;
    await keeper.start(book, PhoneBook(db));
    expect(keeper.isConnected, isTrue);
    now = now.add(const Duration(days: 1));
    await keeper.sendNow();
    expect(keeper.problem, DriveProblem.signedOut);
    google.revoked = false;
    google.full = true;
    await keeper.sendNow();
    expect(keeper.problem, DriveProblem.full);
    google.full = false;
    await keeper.sendNow();
    expect(keeper.problem, isNull);
    await keeper.disconnect();
    expect(keeper.isConnected, isFalse);
    expect(keeper.recoveryCode, isNotNull);
    expect(google.revoked, isTrue);
  });

  test('a file deleted from Drive by hand is made again', () async {
    await keeper.connect(browser: google.browser);
    await pair();
    await keeper.sendNow();
    final before = keeper.remote!['file'];
    google.files.remove(before);
    await Ledger(db, userId: admin).cashIn(100, note: 'x');
    await keeper.sendNow();
    expect(keeper.problem, isNull);
    expect(keeper.remote!['file'], isNot(before));
    expect(google.shared, contains(keeper.remote!['file']));
  });

  test('saying no to Google, or stopping, connects nothing', () async {
    google.sayNo = true;
    await expectLater(
      keeper.connect(browser: google.browser),
      drive(DriveProblem.refused),
    );
    await expectLater(
      keeper.connect(browser: (_) async {}, cancelled: Future.value()),
      drive(DriveProblem.refused),
    );
    expect(keeper.isConnected, isFalse);
  });

  test(
    'another computer does not write over the backup of a lost one',
    () async {
      await keeper.connect(browser: google.browser);
      await keeper.sendNow();
      final code = keeper.recoveryCode!;
      final old = (await keeper.backups()).single;
      // The new computer: another admin first, then the same account.
      final other = await Directory('${folder.path}/other').create();
      final file = File('${other.path}/fonkhana.db');
      final fresh = FonkhanaDatabase.open(file);
      await UserBook(
        fresh,
        hasher: const PasswordHasher(memoryKiB: 8, iterations: 1),
      ).createAdmin(username: 'new', name: 'x', password: 'secret-1');
      final second = DriveKeeper(
        File('${other.path}/drive.json'),
        client: google.client(),
        every: const Duration(hours: 1),
        clock: () => now,
      );
      addTearDown(() async {
        await second.close();
        await fresh.close();
      });
      await second.start(BackupBook(fresh, file), PhoneBook(fresh));
      await second.connect(browser: google.browser);
      await second.sendNow();
      expect(await second.backups(), hasLength(2));
      final back = await second.bring(old.id, code: code);
      expect(await back.length(), greaterThan(0));
      // Its own is still one.
      now = now.add(const Duration(hours: 4));
      await ShopBook(fresh).save(
        const ShopSettings(name: 'x'),
        by: (await fresh.select(fresh.users).get()).single.id,
      );
      await second.sendNow();
      expect(await second.backups(), hasLength(2));
    },
  );

  test(
    'a refused link leaves one file, and the backup is still kept',
    () async {
      google.noSharing = true;
      await keeper.connect(browser: google.browser);
      await pair();
      for (var i = 0; i < 3; i++) {
        await Ledger(db, userId: admin).cashIn(100, note: 'x');
        now = now.add(const Duration(days: 1));
        await keeper.sendNow();
      }
      expect(keeper.problem, isNotNull);
      expect(keeper.remote, isNull);
      expect(await keeper.backups(), hasLength(1));
      expect(
        google.files.values.where((f) => f['name'] == 'fonkhana-watch.fnk'),
        hasLength(1),
      );
      google.noSharing = false;
      await keeper.sendNow();
      expect(keeper.problem, isNull);
      expect(keeper.remote, isNotNull);
    },
  );

  test('a phone coming by sends nothing again', () async {
    await keeper.connect(browser: google.browser);
    final watch = await pair();
    await keeper.sendNow();
    final sent = google.uploads;
    await watch.wake();
    await PhoneBook(db).seen((await db.select(db.phones).get()).single.id);
    await keeper.sendNow();
    expect(google.uploads, sent);
  });

  test('a renewal cut short is finished at the next start', () async {
    await keeper.connect(browser: google.browser);
    await pair();
    await keeper.sendNow();
    final before = keeper.remote!;
    final kept = File('${folder.path}/drive.json');
    await keeper.stop();
    final json = jsonDecode(await kept.readAsString()) as Map;
    await kept.writeAsString(jsonEncode({...json, 'renewing': true}));
    await keeper.start(book, PhoneBook(db));
    await keeper.sendNow();
    expect(keeper.remote!['key'], isNot(before['key']));
    expect(google.files, isNot(contains(before['file'])));
  });
}
