import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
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
    await _db.note(userId, UserAction.accountAdded, clean);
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
    await _db.note(userId, UserAction.customerAdded, name.trim());
    return id;
  }

  /// Corrects the name or number of a customer, wherever they are named.
  Future<void> editCustomer(String id, {required String name, String? phone}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.creditRecord);
        await _customer(id);
        final clean = _name(name);
        final number = cleanCode(phone ?? '');
        final same =
            await (_db.select(_db.customers)..where(
                  (c) =>
                      c.name.equals(clean) &
                      c.id.equals(id).not() &
                      c.deleted.not(),
                ))
                .get();
        // Two people may share a name, but not a number too.
        if (same.any((c) => cleanCode(c.phone ?? '') == number)) {
          throw const MoneyException(MoneyProblem.duplicateName);
        }
        await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
          CustomersCompanion(
            name: Value(clean),
            phone: Value(number.isEmpty ? null : number),
          ),
        );
      });

  /// Takes away a customer who owes nothing. Their old operations keep the
  /// name.
  Future<void> deleteCustomer(String id) => _db.transaction(() async {
    await _users.require(userId, Permission.creditRecord);
    await _users.require(userId, Permission.cancel);
    await _customer(id);
    final (:count, :sum) = await _moved('customer_id', id);
    if (sum != 0) throw const MoneyException(MoneyProblem.hasBalance);
    if (count == 0) {
      await (_db.delete(_db.customers)..where((c) => c.id.equals(id))).go();
    } else {
      await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
        const CustomersCompanion(deleted: Value(true)),
      );
    }
  });

  Future<void> _customer(String id) async {
    final customer = await (_db.select(
      _db.customers,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    if (customer == null || customer.deleted) {
      throw const MoneyException(MoneyProblem.notFound);
    }
  }

  Future<({int count, int sum})> _moved(String column, String id) async {
    final row = await _db
        .customSelect(
          'SELECT count(*) AS count, ifnull(sum(amount), 0) AS sum '
          'FROM money_entries WHERE $column = ?1',
          variables: [Variable(id)],
        )
        .getSingle();
    return (count: row.read<int>('count'), sum: row.read<int>('sum'));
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
        if (account == null ||
            account.deleted ||
            !_named.contains(account.kind)) {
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
        await _db.note(userId, UserAction.accountEdited, clean);
      });

  /// Takes a line, a machine or an agent away. One that still holds money is
  /// refused, unless all it ever had is what it held at the start. Its old
  /// operations keep its name, which is free for another.
  Future<void> delete(String id) => _db.transaction(() async {
    await _users.requireAdmin(userId);
    final account = await (_db.select(
      _db.accounts,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    if (account == null || account.deleted || !_named.contains(account.kind)) {
      throw const MoneyException(MoneyProblem.notFound);
    }
    final worked = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM money_entries e '
          'JOIN money_operations o ON o.id = e.operation_id '
          'LEFT JOIN money_operations c ON c.id = o.cancels '
          "WHERE e.account_id = ?1 AND ifnull(c.kind, o.kind) <> 'opening') "
          'AS n',
          variables: [Variable(id)],
        )
        .getSingle();
    if (!worked.read<bool>('n')) {
      await Ledger(_db, userId: userId).setOpening(id, 0);
    }
    if ((await _moved('account_id', id)).sum != 0) {
      throw const MoneyException(MoneyProblem.hasBalance);
    }
    await _db.note(userId, UserAction.accountDeleted, account.name);
    final used = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM money_entries WHERE account_id = ?1) '
          'OR EXISTS (SELECT 1 FROM day_closing_lines WHERE account_id = ?1) '
          'AS n',
          variables: [Variable(id)],
        )
        .getSingle();
    if (!used.read<bool>('n')) {
      await (_db.delete(_db.accounts)..where((a) => a.id.equals(id))).go();
      return;
    }
    // Names are unique, and this one may be wanted again.
    var name = '${account.name} (ممسوح)';
    for (var n = 2; await _taken(name); n++) {
      name = '${account.name} (ممسوح $n)';
    }
    await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        name: Value(name),
        active: const Value(false),
        deleted: const Value(true),
      ),
    );
  });

  Future<bool> _taken(String name) async =>
      await (_db.select(
        _db.accounts,
      )..where((a) => a.name.equals(name))).getSingleOrNull() !=
      null;

  /// A closed account keeps its history and takes no new operations.
  Future<void> setActive(String id, {required bool active}) async {
    await _users.requireAdmin(userId);
    final changed =
        await (_db.update(_db.accounts)..where(
              (a) =>
                  a.id.equals(id) & a.kind.isInValues(_named) & a.deleted.not(),
            ))
            .write(AccountsCompanion(active: Value(active)));
    if (changed == 0) throw const MoneyException(MoneyProblem.notFound);
    final account = await (_db.select(
      _db.accounts,
    )..where((a) => a.id.equals(id))).getSingle();
    await _db.note(
      userId,
      active ? UserAction.accountOpened : UserAction.accountClosed,
      account.name,
    );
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
      for (final a in await (_db.select(
        _db.accounts,
      )..where((a) => a.deleted.not())).get())
        if (user.can(Permission.viewOf(a.kind))) a,
    ];
  }
}
