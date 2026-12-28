import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
import 'money_error.dart';
import 'users.dart';

/// One account over one day.
class DayLine {
  const DayLine({
    required this.accountId,
    required this.name,
    required this.kind,
    required this.opened,
    required this.moneyIn,
    required this.moneyOut,
    this.counted,
  });

  final String accountId, name;
  final AccountKind kind;
  final int opened, moneyIn, moneyOut;

  /// What was really there; null when nobody counted it.
  final int? counted;

  /// What should be there.
  int get expected => opened + moneyIn - moneyOut;
  int get difference => counted == null ? 0 : counted! - expected;
}

/// What was recorded since the last closing.
class OpenDay {
  const OpenDay({
    required this.since,
    required this.throughEntry,
    required this.lines,
  });

  /// When the last day was closed; null before the first closing.
  final DateTime? since;

  /// The last entry these figures hold; closing needs it.
  final int throughEntry;
  final List<DayLine> lines;
}

class ClosedDay {
  const ClosedDay({
    required this.id,
    required this.since,
    required this.at,
    required this.by,
  });

  final String id;

  /// When the day before it was closed; null for the first.
  final DateTime? since;
  final DateTime at;

  /// The name of who closed it.
  final String by;
}

/// The shop's days, for one user. A day runs from one closing to the next, so
/// a night that passes twelve stays one day.
class DayBook {
  DayBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _ledger = Ledger(_db, userId: userId, clock: clock),
      _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final Ledger _ledger;
  final DateTime Function() _clock;

  /// The most operations [movements] returns.
  static const movementsLimit = 500;

  static const _counted = [
    AccountKind.drawer,
    AccountKind.line,
    AccountKind.instapay,
    AccountKind.machine,
  ];

  /// Closing ------------------------------------------------------------------

  Future<OpenDay> open() async {
    await _users.require(userId, Permission.closingView);
    final last =
        await (_db.select(_db.dayClosings)
              ..orderBy([(c) => OrderingTerm.desc(c.throughEntry)])
              ..limit(1))
            .getSingleOrNull();
    final from = last?.throughEntry ?? 0;
    // An operation cancelled in the same day is as if it had not been: it is
    // left out with its cancellation. One cancelled on a later day counts in
    // its own day, and its cancellation in the later one.
    final rows = await _db
        .customSelect(
          '''
SELECT a.id, a.name, a.kind, a.active,
  ifnull((SELECT sum(amount) FROM money_entries
    WHERE account_id = a.id AND id <= ?1), 0) AS before,
  ifnull(sum(CASE WHEN d.opening THEN d.amount END), 0) AS openings,
  ifnull(sum(CASE WHEN NOT d.opening AND d.amount > 0
    THEN d.amount END), 0) AS money_in,
  ifnull(-sum(CASE WHEN NOT d.opening AND d.amount < 0
    THEN d.amount END), 0) AS money_out
FROM accounts a LEFT JOIN (
  SELECT e.account_id, e.amount, ifnull(c.kind, o.kind) = 'opening' AS opening
  FROM money_entries e
  JOIN money_operations o ON o.id = e.operation_id
  LEFT JOIN money_operations c ON c.id = o.cancels
  WHERE e.id > ?1
    AND NOT EXISTS (SELECT 1 FROM money_operations x WHERE x.cancels = o.id)
    AND NOT EXISTS (SELECT 1 FROM money_entries x
      WHERE x.operation_id = o.cancels AND x.id > ?1)
) d ON d.account_id = a.id
GROUP BY a.id ORDER BY a.rowid''',
          variables: [Variable(from)],
        )
        .get();
    final lines = <DayLine>[];
    for (final r in rows) {
      final line = DayLine(
        accountId: r.read('id'),
        name: r.read('name'),
        kind: AccountKind.values.byName(r.read('kind')),
        opened: r.read<int>('before') + r.read<int>('openings'),
        moneyIn: r.read('money_in'),
        moneyOut: r.read('money_out'),
      );
      final used = line.opened != 0 || line.moneyIn != 0 || line.moneyOut != 0;
      if (_counted.contains(line.kind) && (r.read<bool>('active') || used)) {
        lines.add(line);
      }
    }
    return OpenDay(
      since: last == null ? null : _time(last.at),
      throughEntry: await _lastEntry(),
      lines: _sorted(lines),
    );
  }

  Stream<OpenDay> watchOpen() => _changes.asyncMap((_) => open());

  /// Closes the day that was seen as [throughEntry]. [counted] is what was
  /// really in each account, by account id; a difference is recorded as an
  /// adjustment, so the next day opens with what was counted.
  Future<String> close({
    required int throughEntry,
    required Map<String, int> counted,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.closingRecord);
    if (await _lastEntry() != throughEntry) {
      throw const MoneyException(MoneyProblem.dayChanged);
    }
    if (counted.values.any((c) => c < 0)) {
      throw const MoneyException(MoneyProblem.notPositive);
    }
    final day = await open();
    if (counted.keys.any((id) => day.lines.every((l) => l.accountId != id))) {
      throw const MoneyException(MoneyProblem.wrongAccount);
    }
    for (final line in day.lines) {
      final difference =
          (counted[line.accountId] ?? line.expected) - line.expected;
      if (difference != 0) {
        await _ledger.adjustment(line.accountId, difference);
      }
    }
    final through = await _lastEntry();
    final last = await _db
        .customSelect('SELECT max(through_entry) AS n FROM day_closings')
        .getSingle();
    if (through == (last.read<int?>('n') ?? 0)) {
      throw const MoneyException(MoneyProblem.nothingToClose);
    }
    final id = const Uuid().v4();
    await _db
        .into(_db.dayClosings)
        .insert(
          DayClosingsCompanion.insert(
            id: id,
            at: _clock().millisecondsSinceEpoch,
            userId: userId,
            throughEntry: through,
          ),
        );
    await _db.batch(
      (b) => b.insertAll(_db.dayClosingLines, [
        for (final line in day.lines)
          DayClosingLinesCompanion.insert(
            closingId: id,
            accountId: line.accountId,
            opened: line.opened,
            moneyIn: line.moneyIn,
            moneyOut: line.moneyOut,
            counted: Value(counted[line.accountId]),
          ),
      ]),
    );
    return id;
  });

  /// The closed days, newest first. For who may see the closing or the
  /// movements.
  Future<List<ClosedDay>> closed() async {
    final user = await _users.current(userId);
    if (!user.can(Permission.movementsView)) {
      await _users.require(userId, Permission.closingView);
    }
    final rows = await _db
        .customSelect(
          'SELECT c.id, c.at, u.name, '
          'lag(c.at) OVER (ORDER BY c.through_entry) AS since '
          'FROM day_closings c JOIN users u ON u.id = c.user_id '
          'ORDER BY c.through_entry DESC',
        )
        .get();
    return [
      for (final r in rows)
        ClosedDay(
          id: r.read('id'),
          since: switch (r.read<int?>('since')) {
            null => null,
            final at => _time(at),
          },
          at: _time(r.read('at')),
          by: r.read('name'),
        ),
    ];
  }

  Stream<List<ClosedDay>> watchClosed() => _changes.asyncMap((_) => closed());

  Future<List<DayLine>> linesOf(String closingId) async {
    await _users.require(userId, Permission.closingView);
    final rows =
        await (_db.select(_db.dayClosingLines).join([
                innerJoin(
                  _db.accounts,
                  _db.accounts.id.equalsExp(_db.dayClosingLines.accountId),
                ),
              ])
              ..where(_db.dayClosingLines.closingId.equals(closingId))
              ..orderBy([OrderingTerm.asc(_db.accounts.rowId)]))
            .get();
    return _sorted([
      for (final r in rows)
        if ((r.readTable(_db.dayClosingLines), r.readTable(_db.accounts)) case (
          final line,
          final account,
        ))
          DayLine(
            accountId: account.id,
            name: account.name,
            kind: account.kind,
            opened: line.opened,
            moneyIn: line.moneyIn,
            moneyOut: line.moneyOut,
            counted: line.counted,
          ),
    ]);
  }

  /// Movements ----------------------------------------------------------------

  /// The operations of one closed day, of the open day when [closingId] is
  /// null, or of [all] days; newest first, at most [movementsLimit].
  ///
  /// [search] is looked for in the note and in the names of accounts,
  /// customers and users; [amount] matches a whole amount. Operations of
  /// sections the user may not see are left out.
  Future<List<RecordedOperation>> movements({
    String? closingId,
    bool all = false,
    String search = '',
    int? amount,
  }) async {
    await _users.require(userId, Permission.movementsView);
    final user = await _users.current(userId);
    final sees = user.can(Permission.creditView);
    final (from, to) = all ? (0, null) : await _range(closingId);
    final allowed = [
      for (final k in AccountKind.values)
        if (user.can(Permission.viewOf(k))) "'${k.name}'",
    ].join(',');
    final rows = await _db
        .customSelect(
          '''
WITH found AS (
  SELECT e.operation_id AS id, max(e.id) AS last
  FROM money_entries e
  JOIN money_operations o ON o.id = e.operation_id
  JOIN accounts a ON a.id = e.account_id
  JOIN users u ON u.id = o.user_id
  LEFT JOIN customers c ON c.id = e.customer_id
  LEFT JOIN money_operations b ON b.id = o.cancels
  WHERE e.id > ?1 AND (?2 IS NULL OR e.id <= ?2)
  GROUP BY e.operation_id
  HAVING (?3 = '' OR max(
      (?9 OR ifnull(b.kind, o.kind) <> 'goodsPurchase')
        * ifnull(instr(o.note, ?3), 0) + instr(a.name, ?3) + instr(u.name, ?3)
      + (?4 AND ifnull(instr(c.name, ?3), 0) + ifnull(instr(c.phone, ?3), 0))
      + (abs(e.amount) = ifnull(?5, -1))) > 0)
    -- The drawer only counts when nothing else moved.
    AND max((?7 AND ifnull(b.kind, o.kind) IN ('sale', 'saleReturn'))
      OR (?8 AND ifnull(b.kind, o.kind)
        IN ('repairPayment', 'repairRefund')) OR a.kind IN ($allowed)
      AND (a.kind <> 'drawer' OR o.kind IN
        ('cashIn', 'cashOut', 'opening', 'adjustment')
        OR (SELECT count(*) FROM money_entries x
          WHERE x.operation_id = o.id) = 1))
  ORDER BY last DESC LIMIT ?6
)
SELECT o.id, o.kind, o.at, u.name AS by_name, e.amount,
  b.kind AS undoes,
  CASE WHEN ?9 OR ifnull(b.kind, o.kind) <> 'goodsPurchase'
    THEN o.note END AS note,
  a.name AS account, a.kind AS account_kind, c.name AS customer,
  EXISTS (SELECT 1 FROM money_operations x WHERE x.cancels = o.id) AS cancelled
FROM found f
JOIN money_operations o ON o.id = f.id
LEFT JOIN money_operations b ON b.id = o.cancels
JOIN users u ON u.id = o.user_id
JOIN money_entries e ON e.operation_id = o.id
JOIN accounts a ON a.id = e.account_id
LEFT JOIN customers c ON c.id = e.customer_id
ORDER BY f.last DESC, e.id''',
          variables: [
            Variable(from),
            Variable(to),
            Variable(search.trim()),
            Variable(sees),
            Variable(amount),
            const Variable(movementsLimit),
            Variable(user.can(Permission.salesView)),
            Variable(user.can(Permission.repairsView)),
            // Beside the amount, the item's name says what it was bought at.
            Variable(user.can(Permission.costsView)),
          ],
        )
        .get();
    final found = <String, RecordedOperation>{};
    for (final r in rows) {
      final customer = r.read<String?>('customer');
      (found[r.read<String>('id')] ??= RecordedOperation(
        id: r.read('id'),
        kind: OperationKind.values.byName(r.read('kind')),
        undoes: OperationKind.values.asNameMap()[r.read<String?>('undoes')],
        at: _time(r.read('at')),
        by: r.read('by_name'),
        note: r.read('note'),
        cancelled: r.read('cancelled'),
        entries: [],
      )).entries.add((
        account: customer != null && sees
            ? 'آجل على $customer'
            : r.read<String>('account'),
        kind: AccountKind.values.byName(r.read('account_kind')),
        amount: r.read('amount'),
      ));
    }
    return found.values.toList();
  }

  Stream<List<RecordedOperation>> watchMovements({
    String? closingId,
    bool all = false,
    String search = '',
    int? amount,
  }) => _changes.asyncMap(
    (_) => movements(
      closingId: closingId,
      all: all,
      search: search,
      amount: amount,
    ),
  );

  /// The entries of a day: after the first number, through the second.
  Future<(int, int?)> _range(String? closingId) async {
    final closings = await (_db.select(
      _db.dayClosings,
    )..orderBy([(c) => OrderingTerm.asc(c.throughEntry)])).get();
    if (closingId == null) {
      return (closings.lastOrNull?.throughEntry ?? 0, null);
    }
    final i = closings.indexWhere((c) => c.id == closingId);
    if (i < 0) throw const MoneyException(MoneyProblem.notFound);
    return (
      i == 0 ? 0 : closings[i - 1].throughEntry,
      closings[i].throughEntry,
    );
  }

  Future<int> _lastEntry() async =>
      (await _db
              .customSelect('SELECT max(id) AS n FROM money_entries')
              .getSingle())
          .read<int?>('n') ??
      0;

  Stream<void> get _changes => _db.changesOf({
    _db.accounts,
    _db.customers,
    _db.moneyOperations,
    _db.moneyEntries,
    _db.dayClosings,
    _db.users,
    _db.userPermissions,
  });

  static DateTime _time(int at) => DateTime.fromMillisecondsSinceEpoch(at);

  static List<DayLine> _sorted(List<DayLine> lines) => [
    for (final kind in _counted)
      for (final l in lines)
        if (l.kind == kind) l,
  ];
}
