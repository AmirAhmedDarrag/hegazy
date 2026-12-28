import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show SqliteException, sqlite3;

import 'access.dart';
import 'database.dart';
import 'users.dart';

/// Why a copy was not saved or not taken back. The screens put it into words.
enum BackupProblem {
  notSaved,
  unreadable,
  notABackup,
  damaged,

  /// Written by a newer version of the program.
  newer,
}

class BackupException implements Exception {
  const BackupException(this.problem);
  final BackupProblem problem;

  @override
  String toString() => 'BackupException: ${problem.name}';
}

/// A copy the program keeps by itself.
typedef KeptBackup = ({String path, DateTime at, bool beforeRestore});

/// A copy that was looked at and may be taken back.
class CheckedBackup {
  const CheckedBackup._(
    this._staged, {
    required this.operations,
    required this.users,
    required this.last,
  });

  /// Already brought to this version of the program, beside the shop's file.
  final File _staged;
  final int operations, users;

  /// When the last operation in it was recorded; null when there is none.
  final DateTime? last;
}

/// Copies of the shop's file, and taking one back.
class BackupBook {
  BackupBook(this._db, this._file, {DateTime Function()? clock})
    : _users = UserBook(_db),
      _clock = clock ?? DateTime.now;

  final HegazyDatabase _db;
  final File _file;
  final UserBook _users;
  final DateTime Function() _clock;

  /// How many days, and how many copies from before a restore, are kept.
  static const daysKept = 30, restoresKept = 5;

  static final _daily = RegExp(r'^hegazy-\d{4}-\d\d-\d\d\.db$');
  static final _before = RegExp(r'^before-restore-[\d-]+\.db$');

  Directory get _folder => Directory(p.join(_file.parent.path, 'backups'));
  int? _seen;

  /// Saving -------------------------------------------------------------------

  /// Saves a whole copy at [path], and reads it back to be sure.
  Future<void> saveTo(String path, {required String by}) async {
    await _users.requireAdmin(by);
    final made = File(p.join(_file.parent.path, 'saving.db'));
    try {
      await _copyInto(made);
      // Written straight to the place chosen: the system may allow no other
      // file beside it.
      await made.copy(path);
      if (!await _same(made, File(path))) {
        throw const BackupException(BackupProblem.notSaved);
      }
    } on FileSystemException {
      throw const BackupException(BackupProblem.notSaved);
    } on SqliteException {
      throw const BackupException(BackupProblem.notSaved);
    } finally {
      await _remove(made);
    }
  }

  /// Keeps one copy a day, brought up to date whenever this is called after a
  /// change, and drops the oldest.
  Future<void> keepToday() async {
    if (await _users.needsAdmin()) return;
    final changes = await this.changes();
    final now = _clock();
    final today = File(p.join(_folder.path, 'hegazy-${_date(now)}.db'));
    if (changes == _seen && await today.exists()) return;
    await _copyInto(today);
    _seen = changes;
    await _drop(_daily, daysKept);
  }

  /// Changes whenever something was written since the program opened.
  Future<int> changes() async =>
      (await _db.customSelect('SELECT total_changes() AS n').getSingle())
          .read<int>('n');

  /// A copy to leave the computer, at [to]. One [forWatching] can show the
  /// shop but holds nothing to sign in or to connect with.
  Future<void> copyTo(File to, {required bool forWatching}) async {
    await _copyInto(to);
    if (!forWatching) return;
    final path = to.path;
    await Isolate.run(() {
      final db = sqlite3.open(path);
      try {
        db
          ..execute("UPDATE users SET password_hash = ''")
          ..execute('DELETE FROM phone_requests')
          ..execute('DELETE FROM phones')
          // What was erased is still in the file until it is written anew.
          ..execute('VACUUM');
      } finally {
        db.close();
      }
    });
  }

  Future<bool> hasAdmin() async => !await _users.needsAdmin();

  /// Newest first.
  Future<List<KeptBackup>> kept({required String by}) async {
    await _users.requireAdmin(by);
    if (!await _folder.exists()) return const [];
    final found = <KeptBackup>[
      await for (final f in _folder.list())
        if (f is File)
          if ((
                _daily.hasMatch(p.basename(f.path)),
                _before.hasMatch(p.basename(f.path)),
              )
              case (final daily, final before) when daily || before)
            (path: f.path, at: await f.lastModified(), beforeRestore: before),
    ];
    return found..sort((a, b) => b.at.compareTo(a.at));
  }

  /// Taking one back ----------------------------------------------------------

  /// Looks at the copy at [path] and prepares it. Nothing of the shop's
  /// changes. [by] is the admin, or null in a new program that has none yet.
  Future<CheckedBackup> check(String path, {required String? by}) async {
    await _mayRestore(by);
    final staged = File(p.join(_file.parent.path, 'restoring.db'));
    try {
      await _remove(staged);
      await File(path).copy(staged.path);
    } on FileSystemException {
      throw const BackupException(BackupProblem.unreadable);
    }
    try {
      await _checkFile(staged);
      // An older copy is brought up here, so a failure harms only the copy.
      final copy = HegazyDatabase.open(staged);
      try {
        final broken = await copy
            .customSelect('PRAGMA foreign_key_check')
            .get();
        if (broken.isNotEmpty) {
          throw const BackupException(BackupProblem.damaged);
        }
        final row = await copy
            .customSelect(
              'SELECT (SELECT count(*) FROM money_operations) AS operations, '
              '(SELECT max(at) FROM money_operations) AS last, '
              '(SELECT count(*) FROM users) AS users, '
              '(SELECT count(*) FROM users WHERE is_admin) AS admins',
            )
            .getSingle();
        // Nobody could sign in to manage it.
        if (row.read<int>('admins') == 0) {
          throw const BackupException(BackupProblem.notABackup);
        }
        await _settle(copy);
        return CheckedBackup._(
          staged,
          operations: row.read('operations'),
          users: row.read('users'),
          last: switch (row.read<int?>('last')) {
            null => null,
            final at => DateTime.fromMillisecondsSinceEpoch(at),
          },
        );
      } finally {
        await copy.close();
      }
    } catch (error) {
      await _remove(staged);
      if (error is BackupException) rethrow;
      throw const BackupException(BackupProblem.damaged);
    }
  }

  /// Puts [backup] in place of the shop's file, after keeping a copy of what
  /// is there. This database is closed; the one returned is the shop's from
  /// now on. When [restored] is false it is the old one, untouched.
  Future<({HegazyDatabase db, bool restored})> restore(
    CheckedBackup backup, {
    required String? by,
  }) async {
    await _mayRestore(by);
    if (by != null) {
      final now = _clock();
      String two(int n) => '$n'.padLeft(2, '0');
      await _copyInto(
        File(
          p.join(
            _folder.path,
            'before-restore-${_date(now)}-'
            '${two(now.hour)}${two(now.minute)}${two(now.second)}.db',
          ),
        ),
      );
      await _drop(_before, restoresKept);
    }
    await _keepPhones(backup._staged);
    await _settle(_db);
    await _db.close();
    var restored = false;
    try {
      final log = File('${_file.path}-wal');
      // What is still in the log is not in the file yet, and must not be lost.
      if (!await log.exists() || await log.length() == 0) {
        await _remove(_file, itself: false);
        await backup._staged.rename(_file.path);
        restored = true;
      }
    } on FileSystemException {
      // The old file is still in its place.
    }
    return (db: HegazyDatabase.open(_file), restored: restored);
  }

  /// Parts --------------------------------------------------------------------

  Future<void> _mayRestore(String? by) async {
    if (by != null) return _users.requireAdmin(by);
    if (!await _users.needsAdmin()) throw const AccessDenied(null);
  }

  /// SQLite's own copy: whole, whatever is being written meanwhile. It takes
  /// its name only once it is finished.
  Future<void> _copyInto(File to) async {
    await to.parent.create(recursive: true);
    final part = File('${to.path}.part');
    await _remove(part);
    await _db.customStatement('VACUUM INTO ?', [part.path]);
    await part.rename(to.path);
  }

  /// Before the program opens it as its own: any other database would be
  /// filled with the program's tables.
  Future<void> _checkFile(File file) async {
    final start = await file
        .openRead(0, 16)
        .fold(<int>[], (all, some) => all..addAll(some));
    if (String.fromCharCodes(start) != 'SQLite format 3\u0000') {
      throw const BackupException(BackupProblem.notABackup);
    }
    final db = sqlite3.open(file.path);
    try {
      final whole = db.select('PRAGMA integrity_check').first.values.first;
      if (whole != 'ok') throw const BackupException(BackupProblem.damaged);
      final ours = db.select(
        "SELECT count(*) AS n FROM sqlite_master WHERE type = 'table' "
        "AND name IN ('users', 'accounts', 'money_operations', "
        "'money_entries')",
      );
      final version = db.userVersion;
      if (ours.first['n'] != 4 || version < 1) {
        throw const BackupException(BackupProblem.notABackup);
      }
      if (version > _db.schemaVersion) {
        throw const BackupException(BackupProblem.newer);
      }
    } finally {
      db.close();
    }
  }

  /// Phones are paired with the computer, not with a copy: one that was
  /// cancelled does not come back with it. Everyone signs in again.
  Future<void> _keepPhones(File staged) async {
    final phones = await _db.select(_db.phones).get();
    final copy = HegazyDatabase.open(staged);
    try {
      await copy.transaction(() async {
        await copy.delete(copy.phones).go();
        await copy.batch(
          (b) => b.insertAll(copy.phones, [
            for (final p in phones) p.copyWith(userId: const Value(null)),
          ]),
        );
      });
      await _settle(copy);
    } finally {
      await copy.close();
    }
  }

  /// Moves everything from the log into the file itself.
  Future<void> _settle(HegazyDatabase db) =>
      db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();

  Future<void> _drop(RegExp names, int keep) async {
    // The names hold the time, so they sort by it.
    final all = [
      await for (final f in _folder.list())
        if (f is File && names.hasMatch(p.basename(f.path))) f,
    ]..sort((a, b) => b.path.compareTo(a.path));
    for (final old in all.skip(keep)) {
      await old.delete();
    }
  }

  static Future<void> _remove(File file, {bool itself = true}) async {
    for (final end in [if (itself) '', '-wal', '-shm', '-journal']) {
      final f = File('${file.path}$end');
      if (await f.exists()) await f.delete();
    }
  }

  static Future<bool> _same(File a, File b) async {
    final (one, two) = (await a.readAsBytes(), await b.readAsBytes());
    if (one.length != two.length) return false;
    for (var i = 0; i < one.length; i++) {
      if (one[i] != two[i]) return false;
    }
    return true;
  }

  static String _date(DateTime at) =>
      '${at.year}-${'${at.month}'.padLeft(2, '0')}-${'${at.day}'.padLeft(2, '0')}';
}
