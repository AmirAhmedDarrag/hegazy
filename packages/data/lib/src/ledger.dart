import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'accounts.dart';
import 'database.dart';
import 'kinds.dart';
import 'money_error.dart';
import 'repairs.dart';
import 'sales.dart';
import 'stock.dart';
import 'users.dart';

typedef _Entry = ({String account, int amount, String? customer});

/// One operation as a list shows it.
class RecordedOperation {
  const RecordedOperation({
    required this.id,
    required this.kind,
    required this.at,
    required this.by,
    required this.note,
    required this.cancelled,
    required this.entries,
    this.undoes,
  });

  final String id;
  final OperationKind kind;

  /// What a cancellation took back; null for anything else.
  final OperationKind? undoes;

  /// The kind of work it belongs to, also when it is a cancellation.
  OperationKind get about => undoes ?? kind;
  final DateTime at;

  /// The name of who recorded it.
  final String by;
  final String? note;
  final bool cancelled;

  /// The accounts it moved, by name.
  final List<({String account, AccountKind kind, int amount})> entries;

  /// Whether its amounts can be corrected here. The others are corrected where
  /// they were made: a sale from its invoice, an opening from its account.
  bool get isPlain => const {
    OperationKind.walletIn,
    OperationKind.walletOut,
    OperationKind.machineService,
    OperationKind.cardWithdrawal,
    OperationKind.machineTopUp,
    OperationKind.agentTopUp,
    OperationKind.agentPayment,
    OperationKind.creditCollection,
    OperationKind.cashIn,
    OperationKind.cashOut,
  }.contains(kind);

  /// Whether [user] may cancel it. The ledger decides again when they do.
  bool canBeCancelledBy(SignedInUser user) {
    if (cancelled ||
        kind == OperationKind.cancellation ||
        kind == OperationKind.adjustment ||
        !user.can(Permission.cancel)) {
      return false;
    }
    final needs = Permission.toRecord(kind, [for (final e in entries) e.kind]);
    return needs?.every(user.can) ?? user.isAdmin;
  }
}

/// A customer and what they owe now.
class CustomerDebt {
  const CustomerDebt({
    required this.id,
    required this.name,
    required this.phone,
    required this.owed,
  });

  final String id, name;
  final String? phone;
  final int owed;
}

/// Records every movement of money. One operation is written whole or not at
/// all, and a balance is always the sum of the entries.
///
/// Every recording method takes an optional `id`. Sending the same id again
/// changes nothing, so a phone may repeat a request it got no answer to.
///
/// It works for one user, [userId]. What they may do is checked here, in the
/// same transaction as the write, whatever the screen showed them.
class Ledger {
  Ledger(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final DateTime Function() _clock;

  static const _drawer = FonkhanaDatabase.drawerId;
  static const _credit = FonkhanaDatabase.creditId;

  /// Operations ---------------------------------------------------------------

  /// What [accountId] held at the start. Once for each account. For an agent
  /// it is what the shop owed them; for credit, what [customerId] owed. The
  /// admin's alone.
  Future<String> opening(
    String accountId,
    int amount, {
    String? customerId,
    String? id,
  }) => _record(id, OperationKind.opening, () async {
    await _users.requireAdmin(userId);
    _positive([amount]);
    final account = await _account(accountId, AccountKind.values);
    final isCredit = account.kind == AccountKind.credit;
    if (isCredit != (customerId != null)) {
      throw const MoneyException(MoneyProblem.customerUnknown);
    }
    if (await _opened(accountId, customerId)) {
      throw const MoneyException(MoneyProblem.openingExists);
    }
    return [
      (
        account: accountId,
        amount: account.kind == AccountKind.agent ? -amount : amount,
        customer: customerId,
      ),
    ];
  });

  /// Corrects what an account held at the start; 0 takes it away. The admin's
  /// alone, and not for customers' debts.
  Future<void> setOpening(String accountId, int amount) =>
      _db.transaction(() async {
        await _users.requireAdmin(userId);
        if (amount < 0) throw const MoneyException(MoneyProblem.notPositive);
        final old = await _db
            .customSelect(
              'SELECT o.id FROM money_operations o '
              'JOIN money_entries e ON e.operation_id = o.id '
              "WHERE o.kind = 'opening' AND e.account_id = ? "
              'AND e.customer_id IS NULL AND NOT EXISTS '
              '(SELECT 1 FROM money_operations c WHERE c.cancels = o.id)',
              variables: [Variable(accountId)],
            )
            .getSingleOrNull();
        if (old != null) await cancel(old.read('id'));
        if (amount > 0) await opening(accountId, amount);
      });

  /// What each account held at the start, by account id. The admin's alone.
  Future<Map<String, int>> openings() async {
    await _users.requireAdmin(userId);
    final rows = await _db
        .customSelect(
          'SELECT e.account_id AS id, sum(e.amount) AS n '
          'FROM money_operations o JOIN money_entries e '
          "ON e.operation_id = o.id WHERE o.kind = 'opening' AND NOT EXISTS "
          '(SELECT 1 FROM money_operations c WHERE c.cancels = o.id) '
          'GROUP BY e.account_id',
        )
        .get();
    return {for (final r in rows) r.read<String>('id'): r.read<int>('n')};
  }

  /// [received] arrived in the wallet and the customer was given [paidOut].
  Future<String> walletIn(
    String walletId, {
    required int received,
    required int paidOut,
    String? note,
    String? id,
  }) => _record(id, OperationKind.walletIn, note: note, () async {
    _positive([received, paidOut]);
    await _account(walletId, _wallets);
    return [_entry(walletId, received), _entry(_drawer, -paidOut)];
  });

  /// [sent] left the wallet and the customer pays [charged], in cash or, with
  /// [customerId], later.
  Future<String> walletOut(
    String walletId, {
    required int sent,
    required int charged,
    String? customerId,
    String? note,
    String? id,
  }) => _record(id, OperationKind.walletOut, note: note, () async {
    _positive([sent, charged]);
    await _account(walletId, _wallets);
    return [_entry(walletId, -sent), await _paid(charged, customerId)];
  });

  /// [amount] left the machine's balance and the customer pays [charged], in
  /// cash or, with [customerId], later.
  Future<String> machineService(
    String machineId, {
    required int amount,
    required int charged,
    String? customerId,
    String? note,
    String? id,
  }) => _record(id, OperationKind.machineService, note: note, () async {
    _positive([amount, charged]);
    await _account(machineId, _machines);
    return [_entry(machineId, -amount), await _paid(charged, customerId)];
  });

  /// [drawn] from a card went to the machine's balance and the customer was
  /// given [paidOut].
  Future<String> cardWithdrawal(
    String machineId, {
    required int drawn,
    required int paidOut,
    String? note,
    String? id,
  }) => _record(id, OperationKind.cardWithdrawal, note: note, () async {
    _positive([drawn, paidOut]);
    await _account(machineId, _machines);
    return [_entry(machineId, drawn), _entry(_drawer, -paidOut)];
  });

  Future<String> machineTopUp(
    String machineId,
    int amount, {
    String? note,
    String? id,
  }) => _record(id, OperationKind.machineTopUp, note: note, () async {
    _positive([amount]);
    await _account(machineId, _machines);
    return [_entry(machineId, amount), _entry(_drawer, -amount)];
  });

  /// The agent filled the machine; the shop owes them until [agentPayment].
  Future<String> agentTopUp(
    String agentId,
    String machineId,
    int amount, {
    String? note,
    String? id,
  }) => _record(id, OperationKind.agentTopUp, note: note, () async {
    _positive([amount]);
    await _account(agentId, _agents);
    await _account(machineId, _machines, needs: Permission.agentsRecord);
    return [_entry(machineId, amount), _entry(agentId, -amount)];
  });

  Future<String> agentPayment(
    String agentId,
    int amount, {
    String? note,
    String? id,
  }) => _record(id, OperationKind.agentPayment, note: note, () async {
    _positive([amount]);
    await _account(agentId, _agents);
    if (amount > -await _balance(agentId)) {
      throw const MoneyException(MoneyProblem.moreThanOwed);
    }
    return [_entry(agentId, amount), _entry(_drawer, -amount)];
  });

  Future<String> creditCollection(
    String customerId,
    int amount, {
    String? note,
    String? id,
  }) => _record(id, OperationKind.creditCollection, note: note, () async {
    await _may(Permission.creditRecord);
    _positive([amount]);
    await _customer(customerId);
    if (amount > await _owedBy(customerId)) {
      throw const MoneyException(MoneyProblem.moreThanOwed);
    }
    return [
      (account: _credit, amount: -amount, customer: customerId),
      _entry(_drawer, amount),
    ];
  });

  /// Runs [record] with a customer who will owe: [customerId], or the one
  /// customer called [name], or a new one. A customer added for an operation
  /// that then fails is not kept.
  Future<String> onCredit(
    Future<String> Function(String customerId) record, {
    String? customerId,
    required String name,
    String? phone,
  }) => _db.transaction(() async {
    await _may(Permission.creditRecord);
    return record(customerId ?? await _customerFor(name.trim(), phone?.trim()));
  });

  Future<String> _customerFor(String name, String? phone) async {
    // However it was typed, it is one number.
    final typed = cleanCode(phone ?? '');
    final same = [
      for (final c in await (_db.select(
        _db.customers,
      )..where((c) => c.name.equals(name) & c.deleted.not())).get())
        // Another number is another person.
        if (typed.isEmpty ||
            (c.phone ?? '').isEmpty ||
            cleanCode(c.phone!) == typed)
          c,
    ];
    // The full match wins over a customer with no number.
    final exact = [
      for (final c in same)
        if (typed.isNotEmpty && cleanCode(c.phone ?? '') == typed) c,
    ];
    final found = exact.isEmpty ? same : exact;
    if (found.length > 1) {
      throw const MoneyException(MoneyProblem.customerUnclear);
    }
    if (found.isEmpty) {
      return AccountBook(
        _db,
        userId: userId,
      ).addCustomer(name: name, phone: typed);
    }
    if (typed.isNotEmpty && found.single.phone != typed) {
      await (_db.update(_db.customers)
            ..where((c) => c.id.equals(found.single.id)))
          .write(CustomersCompanion(phone: Value(typed)));
    }
    return found.single.id;
  }

  Future<String> cashIn(int amount, {required String note, String? id}) =>
      _cash(OperationKind.cashIn, amount, note, id);

  Future<String> cashOut(int amount, {required String note, String? id}) =>
      _cash(OperationKind.cashOut, amount, note, id);

  Future<String> _cash(
    OperationKind kind,
    int amount,
    String note,
    String? id,
  ) => _record(id, kind, note: note, () async {
    await _may(Permission.cashRecord);
    _positive([amount]);
    if (note.trim().isEmpty) {
      throw const MoneyException(MoneyProblem.noteMissing);
    }
    return [_entry(_drawer, kind == OperationKind.cashIn ? amount : -amount)];
  });

  /// Pays for goods from the drawer. [StockBook.receive] calls it, so that the
  /// goods come in with it.
  Future<String> goodsPurchase(int amount, {String? note}) =>
      _record(null, OperationKind.goodsPurchase, note: note, () async {
        await _may(Permission.productsRecord);
        _positive([amount]);
        return [_entry(_drawer, -amount)];
      });

  /// The price of sold goods, into the drawer, a wallet or a machine; or, with
  /// [customerId], owed. [SaleBook.sell] calls it, and writes the rest in
  /// [after].
  Future<String> sale(
    int total, {
    required Future<void> Function(String id) after,
    String accountId = _drawer,
    String? customerId,
    String? note,
    String? id,
  }) => _record(id, OperationKind.sale, note: note, after: after, () async {
    await _may(Permission.salesRecord);
    // Only gifts: goods leave the shop and no money moves.
    if (total == 0) return const [];
    _positive([total]);
    return [
      customerId != null
          ? await _paid(total, customerId)
          : await _soldInto(accountId, total),
    ];
  });

  /// Gives [refund] back, from [accountId]; or, with [customerId], off what they
  /// owe, and in cash what is more than that. [SaleBook.giveBack] calls it.
  Future<String> saleReturn(
    int refund, {
    required Future<void> Function(String id) after,
    String accountId = _drawer,
    String? customerId,
    String? note,
    String? id,
  }) =>
      _record(id, OperationKind.saleReturn, note: note, after: after, () async {
        await _may(Permission.salesRecord);
        // Something that was given free may come back alone.
        if (refund == 0) return const [];
        _positive([refund]);
        if (customerId == null) return [await _soldInto(accountId, -refund)];
        final owed = await _owedBy(customerId);
        final off = owed < refund ? (owed < 0 ? 0 : owed) : refund;
        return [
          if (off > 0) await _paid(-off, customerId),
          if (refund > off) _entry(_drawer, off - refund),
        ];
      });

  Future<_Entry> _soldInto(String accountId, int amount) async {
    if (accountId != _drawer) {
      await _account(accountId, const [..._wallets, ..._machines]);
    }
    return _entry(accountId, amount);
  }

  /// Cash for a repair. [RepairBook] calls it, and ties it to the repair in
  /// [after].
  Future<String> repairPayment(
    int amount, {
    required Future<void> Function(String id) after,
    String? note,
    String? id,
  }) => _repair(OperationKind.repairPayment, amount, note, id, after);

  /// Cash given back for a device that was not repaired.
  Future<String> repairRefund(
    int amount, {
    required Future<void> Function(String id) after,
    String? note,
  }) => _repair(OperationKind.repairRefund, amount, note, null, after);

  Future<String> _repair(
    OperationKind kind,
    int amount,
    String? note,
    String? id,
    Future<void> Function(String id) after,
  ) => _record(id, kind, note: note, after: after, () async {
    await _may(Permission.repairsRecord);
    _positive([amount]);
    return [
      _entry(_drawer, kind == OperationKind.repairPayment ? amount : -amount),
    ];
  });

  /// Brings an account to what was counted when the day was closed.
  Future<String> adjustment(String accountId, int difference) =>
      _record(null, OperationKind.adjustment, () async {
        await _may(Permission.closingRecord);
        return [_entry(accountId, difference)];
      });

  /// Writes the opposite of [operationId], and takes back the goods that moved
  /// with it. Both stay in the history. Needs
  /// [Permission.cancel] and what recording the operation needed.
  Future<String> cancel(String operationId, {String? note, String? id}) =>
      _record(
        id,
        OperationKind.cancellation,
        note: note,
        cancels: operationId,
        after: (id) => StockBook.undo(_db, operationId, by: id),
        () async {
          await _may(Permission.cancel);
          final operation = await _operation(operationId);
          if (operation == null) {
            throw const MoneyException(MoneyProblem.notFound);
          }
          // An adjustment belongs to a closed day.
          if (operation.kind == OperationKind.cancellation ||
              operation.kind == OperationKind.adjustment) {
            throw const MoneyException(MoneyProblem.cannotCancel);
          }
          if (await _cancelled(operationId)) {
            throw const MoneyException(MoneyProblem.alreadyCancelled);
          }
          final returned = await _sum(
            'SELECT count(*) AS n FROM sales s WHERE s.returns = ? AND NOT '
            'EXISTS (SELECT 1 FROM money_operations c WHERE c.cancels = s.id)',
            [operationId],
          );
          if (returned > 0) {
            throw const MoneyException(MoneyProblem.hasReturns);
          }
          await RepairBook.mayUndo(_db, operationId);
          final entries = await _entriesOf(operationId);
          await _mayRecordAgain(operation.kind, entries);
          for (final e in entries) {
            // Undoing a debt that was already collected would leave the shop
            // owing the customer; the collection is undone first. The same
            // for an agent who was paid.
            final left = switch (e.accountId) {
              _credit => await _owedBy(e.customerId!) - e.amount,
              _ when e.amount < 0 && await _isAgent(e.accountId) =>
                -await _balance(e.accountId) + e.amount,
              _ => 0,
            };
            if (left < 0) {
              throw const MoneyException(MoneyProblem.cannotCancel);
            }
          }
          return [
            for (final e in entries)
              (account: e.accountId, amount: -e.amount, customer: e.customerId),
          ];
        },
      );

  /// Corrects the amounts or the note of an operation: cancels it and records
  /// it again on the same accounts, now. [first] is what moved on the account,
  /// and [second] what the customer paid or was given, for those that have both.
  /// Both stay in the history, as with [cancel].
  Future<String> correct(
    String operationId, {
    required int first,
    int? second,
    String? note,
  }) => _db.transaction(() async {
    final operation = await _operation(operationId);
    if (operation == null) throw const MoneyException(MoneyProblem.notFound);
    final entries = await _entriesOf(operationId);
    // Checked before anything is written.
    final again = switch (operation.kind) {
      OperationKind.walletIn => () => walletIn(
        entries.first.accountId,
        received: first,
        paidOut: second!,
        note: note,
      ),
      OperationKind.walletOut => () => walletOut(
        entries.first.accountId,
        sent: first,
        charged: second!,
        customerId: entries.last.customerId,
        note: note,
      ),
      OperationKind.machineService => () => machineService(
        entries.first.accountId,
        amount: first,
        charged: second!,
        customerId: entries.last.customerId,
        note: note,
      ),
      OperationKind.cardWithdrawal => () => cardWithdrawal(
        entries.first.accountId,
        drawn: first,
        paidOut: second!,
        note: note,
      ),
      OperationKind.machineTopUp => () => machineTopUp(
        entries.first.accountId,
        first,
        note: note,
      ),
      OperationKind.agentTopUp => () => agentTopUp(
        entries.last.accountId,
        entries.first.accountId,
        first,
        note: note,
      ),
      OperationKind.agentPayment => () => agentPayment(
        entries.first.accountId,
        first,
        note: note,
      ),
      OperationKind.creditCollection => () => creditCollection(
        entries.first.customerId!,
        first,
        note: note,
      ),
      OperationKind.cashIn => () => cashIn(first, note: note ?? ''),
      OperationKind.cashOut => () => cashOut(first, note: note ?? ''),
      _ => throw const MoneyException(MoneyProblem.cannotCancel),
    };
    await cancel(operationId);
    return again();
  });

  /// Balances -----------------------------------------------------------------

  Future<int> balance(String accountId) async {
    final account = await _find(accountId);
    if (account == null) throw const MoneyException(MoneyProblem.wrongAccount);
    await _may(Permission.viewOf(account.kind));
    return _balance(accountId);
  }

  /// The balance of every account the user may see, by account id.
  Future<Map<String, int>> balances() async {
    final user = await _users.current(userId);
    final rows = await _db
        .customSelect(
          'SELECT a.id, a.kind, ifnull(sum(e.amount), 0) AS n FROM accounts a '
          'LEFT JOIN money_entries e ON e.account_id = a.id GROUP BY a.id',
          readsFrom: {_db.accounts, _db.moneyEntries},
        )
        .get();
    return {
      for (final r in rows)
        if (user.can(
          Permission.viewOf(AccountKind.values.byName(r.read('kind'))),
        ))
          r.read<String>('id'): r.read<int>('n'),
    };
  }

  /// [balances], again after every change, whoever made it.
  Stream<Map<String, int>> watchBalances() =>
      _changes.asyncMap((_) => balances());

  /// The newest operations that moved [accountId], again after every change.
  /// With [customerId], only those of that customer's debt.
  Stream<List<RecordedOperation>> watchLatest(
    String accountId, {
    String? customerId,
    int limit = 20,
  }) => _changes.asyncMap(
    (_) => latest(accountId, customerId: customerId, limit: limit),
  );

  /// Every customer, those who owe most first.
  Future<List<CustomerDebt>> customers() async {
    await _may(Permission.creditView);
    final rows = await _db
        .customSelect(
          'SELECT c.id, c.name, c.phone, ifnull(sum(e.amount), 0) AS owed '
          'FROM customers c LEFT JOIN money_entries e ON e.customer_id = c.id '
          'WHERE NOT c.deleted GROUP BY c.id ORDER BY owed DESC, c.name',
        )
        .get();
    return [
      for (final r in rows)
        CustomerDebt(
          id: r.read('id'),
          name: r.read('name'),
          phone: r.read('phone'),
          owed: r.read('owed'),
        ),
    ];
  }

  Stream<List<CustomerDebt>> watchCustomers() =>
      _changes.asyncMap((_) => customers());

  Stream<void> get _changes => _db.changesOf({
    _db.accounts,
    _db.customers,
    _db.moneyOperations,
    _db.moneyEntries,
    _db.users,
    _db.userPermissions,
  });

  Future<List<RecordedOperation>> latest(
    String accountId, {
    String? customerId,
    int limit = 20,
  }) async {
    final account = await _find(accountId);
    if (account == null) throw const MoneyException(MoneyProblem.wrongAccount);
    await _may(Permission.viewOf(account.kind));
    final rows = await _db
        .customSelect(
          'SELECT o.id, o.kind, o.at, o.note, u.name, '
          '(SELECT kind FROM money_operations b WHERE b.id = o.cancels) '
          'AS undoes, EXISTS (SELECT 1 FROM money_operations c WHERE c.cancels = o.id) '
          'AS cancelled FROM money_operations o '
          'JOIN users u ON u.id = o.user_id WHERE EXISTS (SELECT 1 '
          'FROM money_entries e WHERE e.operation_id = o.id '
          'AND e.account_id = ?1 AND (?2 IS NULL OR e.customer_id = ?2)) '
          'ORDER BY o.at DESC, o.rowid DESC LIMIT ?3',
          variables: [
            Variable(accountId),
            Variable(customerId),
            Variable(limit),
          ],
        )
        .get();
    final user = await _users.current(userId);
    final named = user.can(Permission.creditView);
    final costs = user.can(Permission.costsView);
    return [
      for (final r in rows)
        RecordedOperation(
          id: r.read('id'),
          kind: OperationKind.values.byName(r.read('kind')),
          undoes: OperationKind.values.asNameMap()[r.read<String?>('undoes')],
          at: DateTime.fromMillisecondsSinceEpoch(r.read('at')),
          by: r.read('name'),
          // Beside the amount, the item's name says what it was bought at.
          note:
              costs ||
                  (r.read<String?>('undoes') ?? r.read<String>('kind')) !=
                      OperationKind.goodsPurchase.name
              ? r.read('note')
              : null,
          cancelled: r.read('cancelled'),
          entries: [
            for (final e in await _entriesOf(r.read('id')))
              (
                account: e.customerId != null && named
                    ? 'آجل على ${await _customerName(e.customerId!)}'
                    : (await _find(e.accountId))!.name,
                kind: (await _find(e.accountId))!.kind,
                amount: e.amount,
              ),
          ],
        ),
    ];
  }

  Future<int> owedBy(String customerId) async {
    await _may(Permission.creditView);
    return _owedBy(customerId);
  }

  Future<int> owedToAgent(String agentId) async {
    await _may(Permission.agentsView);
    return -await _balance(agentId);
  }

  /// Profit of one operation; 0 for those that earn nothing.
  Future<int> profitOf(String operationId) =>
      _profit('o.id = ?', [operationId]);

  /// Profit of transfers and machines from [from] up to, not including, [to].
  /// A cancellation takes the profit back on the day it is made.
  Future<int> profit({required DateTime from, required DateTime to}) => _profit(
    'o.at >= ? AND o.at < ?',
    [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
  );

  Future<int> _profit(String where, List<Object> args) async {
    await _may(Permission.profitView);
    final earning = [
      for (final k in OperationKind.values)
        if (k.earns) "'${k.name}'",
    ].join(',');
    return _sum(
      'SELECT sum(e.amount) AS n FROM money_operations o '
      'JOIN money_entries e ON e.operation_id = o.id '
      'LEFT JOIN money_operations c ON c.id = o.cancels '
      'WHERE ifnull(c.kind, o.kind) IN ($earning) AND $where',
      args,
    );
  }

  Future<List<MoneyEntry>> entriesOf(String operationId) async {
    await _may(Permission.movementsView);
    return _entriesOf(operationId);
  }

  Future<List<MoneyEntry>> _entriesOf(String operationId) =>
      (_db.select(_db.moneyEntries)
            ..where((e) => e.operationId.equals(operationId))
            ..orderBy([(e) => OrderingTerm.asc(e.id)]))
          .get();

  /// Writing ------------------------------------------------------------------

  static const _wallets = [AccountKind.line, AccountKind.instapay];
  static const _machines = [AccountKind.machine];
  static const _agents = [AccountKind.agent];

  Future<String> _record(
    String? id,
    OperationKind kind,
    Future<List<_Entry>> Function() entries, {
    String? note,
    String? cancels,
    Future<void> Function(String id)? after,
  }) => _db.transaction(() async {
    // Also when it was recorded before: a stopped user gets no answer.
    await _users.current(userId);
    if (id != null && await _operation(id) != null) return id;
    // Checked inside the transaction: nothing changes between check and write.
    final lines = await entries();
    final operationId = id ?? const Uuid().v4();
    final words = note?.trim();
    await _db
        .into(_db.moneyOperations)
        .insert(
          MoneyOperationsCompanion.insert(
            id: operationId,
            kind: kind,
            at: _clock().millisecondsSinceEpoch,
            userId: userId,
            note: Value(words == null || words.isEmpty ? null : words),
            cancels: Value(cancels),
          ),
        );
    for (final l in lines) {
      await _db
          .into(_db.moneyEntries)
          .insert(
            MoneyEntriesCompanion.insert(
              operationId: operationId,
              accountId: l.account,
              customerId: Value(l.customer),
              amount: l.amount,
            ),
          );
    }
    await _bringBack(lines);
    await after?.call(operationId);
    return operationId;
  });

  /// What was deleted and holds money again, after an old operation of it was
  /// cancelled, is not left out of sight.
  Future<void> _bringBack(List<_Entry> lines) async {
    for (final l in lines) {
      if ((await _find(l.account))!.deleted && await _balance(l.account) != 0) {
        await (_db.update(_db.accounts)..where((a) => a.id.equals(l.account)))
            .write(const AccountsCompanion(deleted: Value(false)));
      }
      if (l.customer case final id?) {
        final customer = await (_db.select(
          _db.customers,
        )..where((c) => c.id.equals(id))).getSingle();
        if (customer.deleted && await _owedBy(id) != 0) {
          await (_db.update(_db.customers)..where((c) => c.id.equals(id)))
              .write(const CustomersCompanion(deleted: Value(false)));
        }
      }
    }
  }

  _Entry _entry(String account, int amount) =>
      (account: account, amount: amount, customer: null);

  /// Cash into the drawer, or a debt of the customer.
  Future<_Entry> _paid(int amount, String? customerId) async {
    if (customerId == null) return _entry(_drawer, amount);
    await _may(Permission.creditRecord);
    await _customer(customerId);
    return (account: _credit, amount: amount, customer: customerId);
  }

  void _positive(List<int> amounts) {
    if (amounts.any((a) => a <= 0)) {
      throw const MoneyException(MoneyProblem.notPositive);
    }
  }

  Future<void> _may(Permission permission) =>
      _users.require(userId, permission);

  Future<void> _mayRecordAgain(
    OperationKind kind,
    List<MoneyEntry> entries,
  ) async {
    final needs = Permission.toRecord(kind, [
      for (final e in entries) (await _find(e.accountId))!.kind,
    ]);
    if (needs == null) await _users.requireAdmin(userId);
    for (final permission in needs ?? const <Permission>{}) {
      await _may(permission);
    }
  }

  /// An open account of one of [kinds] that the user may record on.
  Future<Account> _account(
    String id,
    List<AccountKind> kinds, {
    Permission? needs,
  }) async {
    final account = await _find(id);
    if (account == null || !kinds.contains(account.kind)) {
      throw const MoneyException(MoneyProblem.wrongAccount);
    }
    await _may(needs ?? Permission.recordOf(account.kind));
    if (!account.active) throw const MoneyException(MoneyProblem.accountClosed);
    return account;
  }

  Future<Account?> _find(String id) => (_db.select(
    _db.accounts,
  )..where((a) => a.id.equals(id))).getSingleOrNull();

  Future<void> _customer(String id) async {
    final customer = await (_db.select(
      _db.customers,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    if (customer == null) {
      throw const MoneyException(MoneyProblem.customerUnknown);
    }
  }

  Future<String> _customerName(String id) async => (await (_db.select(
    _db.customers,
  )..where((c) => c.id.equals(id))).getSingle()).name;

  Future<bool> _isAgent(String accountId) async {
    return (await _find(accountId))!.kind == AccountKind.agent;
  }

  Future<MoneyOperation?> _operation(String id) => (_db.select(
    _db.moneyOperations,
  )..where((o) => o.id.equals(id))).getSingleOrNull();

  Future<bool> _cancelled(String id) async =>
      await (_db.select(
        _db.moneyOperations,
      )..where((o) => o.cancels.equals(id))).getSingleOrNull() !=
      null;

  /// An opening that was cancelled may be entered again.
  Future<bool> _opened(String accountId, String? customerId) async =>
      await _sum(
        'SELECT count(*) AS n FROM money_operations o '
        'JOIN money_entries e ON e.operation_id = o.id '
        "WHERE o.kind = 'opening' AND e.account_id = ? "
        'AND e.customer_id IS ? '
        'AND NOT EXISTS (SELECT 1 FROM money_operations c WHERE c.cancels = o.id)',
        [accountId, customerId],
      ) >
      0;

  Future<int> _balance(String accountId) => _sum(
    'SELECT sum(amount) AS n FROM money_entries WHERE account_id = ?',
    [accountId],
  );

  Future<int> _owedBy(String customerId) => _sum(
    'SELECT sum(amount) AS n FROM money_entries WHERE customer_id = ?',
    [customerId],
  );

  Future<int> _sum(String sql, List<Object?> args) async {
    final row = await _db
        .customSelect(sql, variables: [for (final a in args) Variable(a)])
        .getSingle();
    return row.read<int?>('n') ?? 0;
  }
}
