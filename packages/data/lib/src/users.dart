import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'passwords.dart';

/// Why a user could not be saved or let in. The screens put it into words.
enum UserProblem {
  nameMissing,
  badUsername,
  shortPassword,
  usernameTaken,
  notFound,
  adminExists,

  /// The admin always keeps every permission and cannot be stopped.
  adminIsFixed,

  /// One answer for an unknown name and a wrong password.
  wrongSignIn,
  stopped,
  tooManyTries,
}

class UserException implements Exception {
  const UserException(this.problem);
  final UserProblem problem;

  @override
  String toString() => 'UserException: ${problem.name}';
}

const minPasswordLength = 6;

/// The people who use the program, and what each may do.
///
/// Permissions are read from the database at every use, so what the admin
/// changes holds from the next operation on.
class UserBook {
  UserBook(
    this._db, {
    this._hasher = const PasswordHasher(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final PasswordHasher _hasher;
  final DateTime Function() _clock;

  static const _triesBeforeWait = 5;
  static const _wait = Duration(seconds: 30);
  final _failures = <String, ({int count, DateTime last})>{};

  /// Signing in ---------------------------------------------------------------

  /// Whether the program is new and has no admin yet.
  Future<bool> needsAdmin() async =>
      (await (_db.select(_db.users)..limit(1)).get()).isEmpty;

  /// The first user of a new program. Refused once there is any.
  Future<SignedInUser> createAdmin({
    required String username,
    required String name,
    required String password,
  }) async {
    final row = await _newUser(username, name, password, isAdmin: true);
    await _db.transaction(() async {
      if (!await needsAdmin()) {
        throw const UserException(UserProblem.adminExists);
      }
      await _db.into(_db.users).insert(row);
    });
    return current(row.id.value);
  }

  Future<SignedInUser> signIn(String username, String password) async {
    final clean = _clean(username);
    final failed = _failures[clean];
    if (failed != null && failed.count >= _triesBeforeWait) {
      if (_clock().difference(failed.last) < _wait) {
        throw const UserException(UserProblem.tooManyTries);
      }
      _failures.remove(clean);
    }
    // Counted before the slow check, so tries sent together are counted too.
    _failures[clean] = (
      count: (_failures[clean]?.count ?? 0) + 1,
      last: _clock(),
    );
    final user =
        await (_db.select(_db.users)
              ..where((u) => u.username.equals(clean) & u.deleted.not()))
            .getSingleOrNull();
    // An unknown name takes as long as a wrong password.
    final right = user == null
        ? await _hasher.hash(password).then((_) => false)
        : await PasswordHasher.verify(password, user.passwordHash);
    if (!right) throw const UserException(UserProblem.wrongSignIn);
    _failures.remove(clean);
    if (!user!.active) throw const UserException(UserProblem.stopped);
    await _db.note(user.id, UserAction.signedIn, '', at: _clock());
    return current(user.id);
  }

  /// The user as they are now. Throws [NotSignedIn] when stopped or unknown.
  Future<SignedInUser> current(String userId) async {
    final user = await _find(userId);
    if (user == null || !user.active) throw const NotSignedIn();
    return SignedInUser(
      id: user.id,
      username: user.username,
      name: user.name,
      isAdmin: user.isAdmin,
      permissions: await permissionsOf(userId),
    );
  }

  /// The shop's owner on their own phone: the admin's sight, without the
  /// admin's hand. The books still ask for a user, so it carries the admin's id.
  Future<SignedInUser> viewer() async {
    final admin = await _admin();
    return SignedInUser(
      id: admin.id,
      username: admin.username,
      name: admin.name,
      isAdmin: false,
      permissions: Permission.viewing,
    );
  }

  /// [current], again after every change; null once they are stopped.
  Stream<SignedInUser?> watch(String userId) =>
      _db.changesOf({_db.users, _db.userPermissions}).asyncMap((_) async {
        try {
          return await current(userId);
        } on NotSignedIn {
          return null;
        }
      });

  Future<Set<Permission>> permissionsOf(String userId) async {
    final user = await _find(userId);
    if (user == null) return {};
    if (user.isAdmin) return Permission.values.toSet();
    final rows = await (_db.select(
      _db.userPermissions,
    )..where((p) => p.userId.equals(userId))).get();
    return {for (final r in rows) r.permission};
  }

  /// Checks -------------------------------------------------------------------

  Future<void> require(String userId, Permission permission) async {
    if (!(await current(userId)).can(permission)) {
      throw AccessDenied(permission);
    }
  }

  Future<void> requireAdmin(String userId) async {
    if (!(await current(userId)).isAdmin) throw const AccessDenied(null);
  }

  /// The admin's work ---------------------------------------------------------

  /// A new user may do everything in [Permission.defaults] unless the admin
  /// chose otherwise.
  Future<String> add({
    required String by,
    required String username,
    required String name,
    required String password,
    Set<Permission>? permissions,
  }) async {
    await requireAdmin(by);
    final row = await _newUser(username, name, password, isAdmin: false);
    await _db.transaction(() async {
      await requireAdmin(by);
      final same = await (_db.select(
        _db.users,
      )..where((u) => u.username.equals(row.username.value))).getSingleOrNull();
      if (same != null) throw const UserException(UserProblem.usernameTaken);
      await _db.into(_db.users).insert(row);
      await _write(row.id.value, permissions ?? Permission.defaults);
      await _db.note(by, UserAction.userAdded, row.name.value);
    });
    return row.id.value;
  }

  Future<void> setPermissions(
    String userId,
    Set<Permission> permissions, {
    required String by,
  }) => _db.transaction(() async {
    await requireAdmin(by);
    await _staff(userId);
    await (_db.delete(
      _db.userPermissions,
    )..where((p) => p.userId.equals(userId))).go();
    await _write(userId, permissions);
    await _noteOn(userId, UserAction.permissionsChanged, by);
  });

  /// Corrects the name or the username of anyone, the admin too.
  Future<void> edit(
    String userId, {
    required String name,
    required String username,
    required String by,
  }) => _db.transaction(() async {
    await requireAdmin(by);
    final user = await _find(userId);
    if (user == null || user.deleted) {
      throw const UserException(UserProblem.notFound);
    }
    if (name.trim().isEmpty) {
      throw const UserException(UserProblem.nameMissing);
    }
    final clean = _checkUsername(username);
    final same = await (_db.select(
      _db.users,
    )..where((u) => u.username.equals(clean))).getSingleOrNull();
    if (same != null && same.id != userId) {
      throw const UserException(UserProblem.usernameTaken);
    }
    await _update(
      userId,
      UsersCompanion(name: Value(name.trim()), username: Value(clean)),
    );
    _failures.remove(user.username);
    await _noteOn(userId, UserAction.userEdited, by);
  });

  /// Takes a user away for good, and out of every phone at once. Their username
  /// is free again. What they recorded keeps their name.
  Future<void> delete(String userId, {required String by}) => _db.transaction(
    () async {
      await requireAdmin(by);
      await _staff(userId);
      await _noteOn(userId, UserAction.userDeleted, by);
      await _leavePhones(userId);
      await (_db.delete(
        _db.userPermissions,
      )..where((p) => p.userId.equals(userId))).go();
      final recorded = await _db
          .customSelect(
            'SELECT EXISTS (SELECT 1 FROM money_operations WHERE user_id = ?1) '
            'OR EXISTS (SELECT 1 FROM day_closings WHERE user_id = ?1) '
            'OR EXISTS (SELECT 1 FROM stock_movements WHERE user_id = ?1) '
            'OR EXISTS (SELECT 1 FROM user_actions WHERE user_id = ?1) '
            'OR EXISTS (SELECT 1 FROM repair_events WHERE user_id = ?1) AS n',
            variables: [Variable(userId)],
          )
          .getSingle();
      if (recorded.read<bool>('n')) {
        await _update(
          userId,
          UsersCompanion(
            // Nobody can type it: a username has no space.
            username: Value('deleted $userId'),
            active: const Value(false),
            deleted: const Value(true),
          ),
        );
      } else {
        await (_db.delete(_db.users)..where((u) => u.id.equals(userId))).go();
      }
    },
  );

  /// A stopped user is out at once. What they recorded keeps their name.
  Future<void> setActive(
    String userId, {
    required bool active,
    required String by,
  }) => _db.transaction(() async {
    await requireAdmin(by);
    await _staff(userId);
    await _update(userId, UsersCompanion(active: Value(active)));
    if (!active) await _leavePhones(userId);
    await _noteOn(
      userId,
      active ? UserAction.userResumed : UserAction.userStopped,
      by,
    );
  });

  /// Works for the admin's own password too.
  Future<void> setPassword(
    String userId,
    String password, {
    required String by,
  }) async {
    await requireAdmin(by);
    _checkPassword(password);
    final hash = await _hasher.hash(password);
    await _db.transaction(() async {
      await requireAdmin(by);
      final user = await _find(userId);
      if (user == null || user.deleted) {
        throw const UserException(UserProblem.notFound);
      }
      await _update(userId, UsersCompanion(passwordHash: Value(hash)));
      await _leavePhones(userId);
      _failures.remove(user.username);
      await _noteOn(userId, UserAction.passwordChanged, by);
    });
  }

  Future<String> adminUsername() async => (await _admin()).username;

  /// For an admin who forgot how to sign in. Nothing here says who is asking:
  /// the caller must have checked the answer of the program's owner first.
  Future<SignedInUser> resetAdmin({
    required String username,
    required String password,
  }) async {
    final clean = _checkUsername(username);
    _checkPassword(password);
    final hash = await _hasher.hash(password);
    final id = await _db.transaction(() async {
      final admin = await _admin();
      final same = await (_db.select(
        _db.users,
      )..where((u) => u.username.equals(clean))).getSingleOrNull();
      if (same != null && same.id != admin.id) {
        throw const UserException(UserProblem.usernameTaken);
      }
      await _update(
        admin.id,
        UsersCompanion(username: Value(clean), passwordHash: Value(hash)),
      );
      await _leavePhones(admin.id);
      return admin.id;
    });
    _failures.clear();
    return current(id);
  }

  /// Everyone, the admin first.
  Stream<List<User>> watchAll({required String by}) async* {
    await requireAdmin(by);
    yield* (_db.select(_db.users)
          ..where((u) => u.deleted.not())
          ..orderBy([
            (u) => OrderingTerm.desc(u.isAdmin),
            (u) => OrderingTerm.asc(u.name),
          ]))
        .watch();
  }

  /// Inside -------------------------------------------------------------------

  Future<UsersCompanion> _newUser(
    String username,
    String name,
    String password, {
    required bool isAdmin,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const UserException(UserProblem.nameMissing);
    final cleanUsername = _checkUsername(username);
    _checkPassword(password);
    return UsersCompanion.insert(
      id: const Uuid().v4(),
      username: cleanUsername,
      name: cleanName,
      passwordHash: await _hasher.hash(password),
      isAdmin: Value(isAdmin),
    );
  }

  static String _clean(String username) => username.trim().toLowerCase();

  static String _checkUsername(String username) {
    final clean = _clean(username);
    if (clean.isEmpty || clean.contains(RegExp(r'\s'))) {
      throw const UserException(UserProblem.badUsername);
    }
    return clean;
  }

  Future<User> _admin() =>
      (_db.select(_db.users)..where((u) => u.isAdmin)).getSingle();

  void _checkPassword(String password) {
    if (password.length < minPasswordLength) {
      throw const UserException(UserProblem.shortPassword);
    }
  }

  Future<void> _noteOn(String id, UserAction action, String by) async =>
      _db.note(by, action, (await _find(id))!.name);

  Future<User?> _find(String id) =>
      (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<void> _staff(String id) async {
    final user = await _find(id);
    if (user == null || user.deleted) {
      throw const UserException(UserProblem.notFound);
    }
    if (user.isAdmin) throw const UserException(UserProblem.adminIsFixed);
  }

  Future<void> _update(String id, UsersCompanion change) =>
      (_db.update(_db.users)..where((u) => u.id.equals(id))).write(change);

  /// Signs the user out of every phone, as after a new password.
  Future<void> _leavePhones(String userId) =>
      (_db.update(_db.phones)..where((p) => p.userId.equals(userId))).write(
        const PhonesCompanion(userId: Value(null)),
      );

  Future<void> _write(String userId, Set<Permission> permissions) => _db.batch(
    (b) => b.insertAll(_db.userPermissions, [
      for (final p in Permission.complete(permissions))
        UserPermissionsCompanion.insert(userId: userId, permission: p),
    ]),
  );
}
