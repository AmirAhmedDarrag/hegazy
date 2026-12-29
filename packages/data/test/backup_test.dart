import 'dart:io';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:test/test.dart';

import 'client_day.dart';
import 'support.dart';

Matcher refusesBackup(BackupProblem problem) => throwsA(
  isA<BackupException>().having((e) => e.problem, 'problem', problem),
);

void main() {
  late Directory folder;
  late File file;
  late FonkhanaDatabase db;
  late String admin;
  var now = DateTime(2026, 12, 28, 20);

  setUp(() async {
    now = DateTime(2026, 12, 28, 20);
    folder = await Directory.systemTemp.createTemp('fonkhana_backup');
    file = File(path.join(folder.path, 'fonkhana.db'));
    db = FonkhanaDatabase.open(file);
    admin = await addAdmin(db);
  });
  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  BackupBook book() => BackupBook(db, file, clock: () => now);
  String at(String name) => path.join(folder.path, name);

  /// Every row of every table.
  Future<Map<String, List<Object>>> everything(FonkhanaDatabase db) async => {
    for (final t in db.allTables)
      t.actualTableName: [
        for (final r
            in await db
                .customSelect('SELECT * FROM ${t.actualTableName}')
                .get())
          '${r.data}',
      ],
  };

  test('a copy comes back whole, and what followed it is kept aside', () async {
    await recordClientDay(db, admin);
    final before = await everything(db);
    final balances = await Ledger(db, userId: admin).balances();
    await book().saveTo(at('usb.db'), by: admin);

    await Ledger(db, userId: admin).cashIn(p(999), note: 'بعد النسخة');
    final after = await everything(db);
    final checked = await book().check(at('usb.db'), by: admin);
    expect(
      (checked.users, checked.operations),
      (1, before['money_operations']!.length),
    );
    expect(checked.last, isNotNull);
    // Looking changes nothing.
    expect(await everything(db), after);

    final result = await book().restore(checked, by: admin);
    db = result.db;
    expect(result.restored, isTrue);
    expect(await everything(db), before);
    expect(await Ledger(db, userId: admin).balances(), balances);
    final user = await UserBook(db).signIn('admin', 'secret1');
    expect(user.isAdmin, isTrue);
    // The history is as closed as it was.
    await expectLater(
      db.customStatement('DELETE FROM money_entries'),
      throwsA(anything),
    );
    await Ledger(db, userId: admin).cashIn(p(1), note: 'شغالة');

    // The restore itself can be undone.
    final aside = (await book().kept(by: admin)).single;
    expect(aside.beforeRestore, isTrue);
    db = (await book().restore(
      await book().check(aside.path, by: admin),
      by: admin,
    )).db;
    expect(await everything(db), after);
    expect(
      folder.listSync().map((f) => path.basename(f.path)),
      isNot(contains(anyOf('restoring.db', 'saving.db', contains('.part')))),
    );
  });

  test('refuses what is no copy, and leaves the shop as it was', () async {
    await recordClientDay(db, admin);
    final before = await everything(db);
    await book().saveTo(at('good.db'), by: admin);
    final good = File(at('good.db')).readAsBytesSync();

    File(at('photo.db')).writeAsStringSync('not a database at all');
    File(at('empty.db')).writeAsStringSync('');
    sqlite3.open(at('other.db'))
      ..execute('CREATE TABLE notes (a)')
      ..userVersion = 3
      ..close();
    File(at('cut.db')).writeAsBytesSync(good.sublist(0, good.length ~/ 2));
    File(at('newer.db')).writeAsBytesSync(good);
    sqlite3.open(at('newer.db'))
      ..userVersion = db.schemaVersion + 1
      ..close();
    final scratched = [...good];
    for (var i = 4096 * 2; i < 4096 * 12; i++) {
      scratched[i] = 0x5A;
    }
    File(at('scratched.db')).writeAsBytesSync(scratched);

    for (final (name, problem) in [
      ('gone.db', BackupProblem.unreadable),
      ('photo.db', BackupProblem.notABackup),
      ('empty.db', BackupProblem.notABackup),
      ('other.db', BackupProblem.notABackup),
      ('cut.db', BackupProblem.damaged),
      ('scratched.db', BackupProblem.damaged),
      ('newer.db', BackupProblem.newer),
    ]) {
      await expectLater(
        book().check(at(name), by: admin),
        refusesBackup(problem),
        reason: name,
      );
    }
    expect(await everything(db), before);
    await expectLater(
      book().saveTo(at('no/such/folder.db'), by: admin),
      refusesBackup(BackupProblem.notSaved),
    );
  });

  test('a new computer takes a copy before it has an admin', () async {
    await recordClientDay(db, admin);
    final before = await everything(db);
    await book().saveTo(at('usb.db'), by: admin);
    await expectLater(book().check(at('usb.db'), by: null), denies(null));

    final fresh = File(at('fresh.db'));
    final empty = FonkhanaDatabase.open(fresh);
    final theirs = BackupBook(empty, fresh);
    final result = await theirs.restore(
      await theirs.check(at('usb.db'), by: null),
      by: null,
    );
    addTearDown(result.db.close);
    expect(result.restored, isTrue);
    expect(await everything(result.db), before);
  });

  test('one copy a day, brought up to date, thirty kept', () async {
    final books = book();
    for (var day = 1; day <= 33; day++) {
      now = DateTime(2027, 1, day, 10);
      await books.keepToday();
    }
    var kept = await books.kept(by: admin);
    expect(kept, hasLength(BackupBook.daysKept));
    expect(File(at('backups/fonkhana-2027-01-03.db')).existsSync(), isFalse);
    final today = File(at('backups/fonkhana-2027-02-02.db'));
    final size = (await books.check(today.path, by: admin)).operations;
    await Ledger(db, userId: admin).cashIn(p(5), note: 'x');
    await books.keepToday();
    expect((await books.check(today.path, by: admin)).operations, size + 1);
    kept = await books.kept(by: admin);
    expect(kept, hasLength(BackupBook.daysKept));
  });

  test('a cancelled phone does not come back with an old copy', () async {
    final phones = PhoneBook(db);
    final gone = await phones.add(name: 'أندرويد', secretHash: 'a');
    await phones.signedIn(gone, admin);
    await book().saveTo(at('usb.db'), by: admin);
    await phones.cancel(gone, by: admin);
    final kept = await phones.add(name: 'آيفون', secretHash: 'b');
    await phones.signedIn(kept, admin);
    db = (await book().restore(
      await book().check(at('usb.db'), by: admin),
      by: admin,
    )).db;
    final left = (await db.select(db.phones).get()).single;
    expect((left.id, left.userId), (kept, null));
  });

  test('the admin alone', () async {
    final staff = await UserBook(db, hasher: quickHasher).add(
      by: admin,
      username: 'a',
      name: 'أحمد',
      password: 'secret',
      permissions: Permission.values.toSet(),
    );
    await book().keepToday();
    final copy = (await book().kept(by: admin)).single.path;
    await expectLater(book().saveTo(at('x.db'), by: staff), denies(null));
    await expectLater(book().kept(by: staff), denies(null));
    await expectLater(book().check(copy, by: staff), denies(null));
    final checked = await book().check(copy, by: admin);
    await expectLater(book().restore(checked, by: staff), denies(null));
    expect(File(at('x.db')).existsSync(), isFalse);
  });

  test('phones paired before the owner had an app stay the staff\'s', () async {
    final old = File('${Directory.systemTemp.createTempSync('v7').path}/v7.db');
    var now = FonkhanaDatabase.open(old);
    await PhoneBook(now).add(name: 'قديم', secretHash: 'x');
    await now.customStatement('ALTER TABLE phones DROP COLUMN owner');
    for (final since in [
      'DROP TABLE user_actions',
      'DROP INDEX entries_sum',
      'DROP INDEX entries_owed',
      'DROP INDEX operations_by_time',
      'ALTER TABLE stock_movements DROP COLUMN cost',
      'ALTER TABLE stock_movements DROP COLUMN cost_before',
      for (final t in ['users', 'accounts', 'customers', 'products', 'repairs'])
        'ALTER TABLE $t DROP COLUMN deleted',
    ]) {
      await now.customStatement(since);
    }
    await now.customStatement('PRAGMA user_version = 7');
    await now.close();
    now = FonkhanaDatabase.open(old);
    expect((await now.select(now.phones).get()).single.owner, isFalse);
    expect(await PhoneBook(now).hasOwner(), isFalse);
    await now.close();
    old.parent.deleteSync(recursive: true);
  });
}
