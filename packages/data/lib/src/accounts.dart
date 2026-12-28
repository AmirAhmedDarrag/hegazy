import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'money_error.dart';
import 'stock.dart';
import 'users.dart';

/// The lines, machines, agents and customers the shop deals with, for one user.
/// All but customers are the admin's to add and close.
class AccountBook {
  AccountBook(this._db, {required this.userId}) : _users = UserBook(_db);

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;

  Future<String> addLine({required String name, String? phone}) =>
      _db.transaction(() => _add(AccountKind.line, name, phone: phone));

  Future<String> addMachine(String name) =>
      _db.transaction(() => _add(AccountKind.machine, name));

  /// Someone who fills the shop's machines and is paid now or later.
  Future<String> addAgent({required String name, String? phone}) =>
      _db.transaction(() => _add(AccountKind.agent, name, phone: phone));

  Future<String> _add(AccountKind kind, String name, {String? phone}) async {
    await _users.requireAdmin(userId);
    final clean = _name(name);
    final same = await (_db.select(
      _db.accounts,
    )..where((a) => a.name.equals(clean))).getSingleOrNull();
    if (same != null) throw const MoneyException(MoneyProblem.duplicateName);
    final id = const Uuid().v4();
    await _db
        .into(_db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: id,
            kind: kind,
            name: clean,
            phone: Value(phone == null ? null : cleanCode(phone)),
          ),
        );
    return id;
  }

  Future<String> addCustomer({required String name, String? phone}) async {
    await _users.require(userId, Permission.creditRecord);
    final id = const Uuid().v4();
    await _db
        .into(_db.customers)
        .insert(
          CustomersCompanion.insert(
            id: id,
            name: _name(name),
            phone: Value(phone?.trim()),
          ),
        );
    return id;
  }

  String _name(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw const MoneyException(MoneyProblem.nameMissing);
    return clean;
  }

  /// Corrects the name or number of a line, a machine or an agent.
  Future<void> edit(String id, {required String name, String? phone}) =>
      _db.transaction(() async {
        await _users.requireAdmin(userId);
        final clean = _name(name);
        final account = await (_db.select(
          _db.accounts,
        )..where((a) => a.id.equals(id))).getSingleOrNull();
        if (account == null || !_named.contains(account.kind)) {
          throw const MoneyException(MoneyProblem.notFound);
        }
        if (clean == account.name && phone?.trim() == account.phone) return;
        final same =
            await (_db.select(_db.accounts)
                  ..where((a) => a.name.equals(clean) & a.id.equals(id).not()))
                .getSingleOrNull();
        if (same != null) {
          throw const MoneyException(MoneyProblem.duplicateName);
        }
        await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
          AccountsCompanion(name: Value(clean), phone: Value(phone?.trim())),
        );
      });

  /// A closed account keeps its history and takes no new operations.
  Future<void> setActive(String id, {required bool active}) async {
    await _users.requireAdmin(userId);
    final changed =
        await (_db.update(_db.accounts)
              ..where((a) => a.id.equals(id) & a.kind.isInValues(_named)))
            .write(AccountsCompanion(active: Value(active)));
    if (changed == 0) throw const MoneyException(MoneyProblem.notFound);
  }

  /// The open machines, for who records what agents fill, even when they may
  /// not see the machines' balances.
  Future<List<Account>> machines() async {
    final user = await _users.current(userId);
    if (!user.can(Permission.machinesView)) {
      await _users.require(userId, Permission.agentsRecord);
    }
    return (_db.select(_db.accounts)..where(
          (a) =>
              a.kind.equalsValue(AccountKind.machine) & a.active.equals(true),
        ))
        .get();
  }

  /// Those the admin adds, names and closes.
  static const _named = [
    AccountKind.line,
    AccountKind.machine,
    AccountKind.agent,
  ];

  /// [all], again after every change.
  Stream<List<Account>> watchAll() => _db
      .changesOf({_db.accounts, _db.users, _db.userPermissions})
      .asyncMap((_) => all());

  /// Those the user may see.
  Future<List<Account>> all() async {
    final user = await _users.current(userId);
    return [
      for (final a in await _db.select(_db.accounts).get())
        if (user.can(Permission.viewOf(a.kind))) a,
    ];
  }
}
