import 'package:drift/drift.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'users.dart';

/// What was sold and brought back. A cancelled sale takes itself back on the
/// day it is cancelled.
class SalesReport {
  const SalesReport({
    required this.count,
    required this.sold,
    required this.returned,
    required this.profit,
    required this.unknownCost,
  });

  final int count;

  /// What was sold for, before [returned] is taken off.
  final int sold, returned;
  final int profit;

  /// How many pieces were sold with no known cost. They count as no profit.
  final int unknownCost;
}

/// The transfers or services of one wallet or machine.
class AccountReport {
  const AccountReport({
    required this.accountId,
    required this.name,
    required this.kind,
    required this.count,
    required this.moved,
    required this.profit,
  });

  final String accountId, name;
  final AccountKind kind;
  final int count;

  /// What went through it, in and out together.
  final int moved;
  final int profit;
}

/// The profit of one calendar day.
class DayProfit {
  const DayProfit({
    required this.day,
    required this.sales,
    required this.transfers,
    required this.repairs,
  });

  final DateTime day;
  final int sales, transfers, repairs;
  int get total => sales + transfers + repairs;
}

/// What went into the drawer and out of it on one calendar day.
typedef DayCash = ({int cashIn, int cashOut});

class ShopReport {
  const ShopReport({
    required this.from,
    required this.sales,
    required this.accounts,
    required this.repairs,
    required this.cashIn,
    required this.cashOut,
    required this.goodsBought,
    required this.differences,
    required this.days,
  });

  /// Null for everything since the program began.
  final DateTime? from;
  final SalesReport sales;

  /// Those that were used, the wallets first.
  final List<AccountReport> accounts;

  /// What was collected for repairs, less what was given back. Parts are not
  /// followed, so their price is not taken off.
  final int repairs;

  /// Cash that is no profit and no loss of the shop's work.
  final int cashIn, cashOut, goodsBought;

  /// What closings found over (or, below zero, short).
  final int differences;

  /// The days something was earned or lost, newest first.
  final List<DayProfit> days;

  int get transfers => accounts.fold(0, (sum, a) => sum + a.profit);
  int get profit => sales.profit + transfers + repairs;
}

/// The shop's profit, for who may see it.
class ReportBook {
  ReportBook(this._db, {required this.userId}) : _users = UserBook(_db);

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;

  /// From [from] up to, not including, [to]. Without [from], since the last
  /// closing: the open day.
  Future<ShopReport> report({DateTime? from, DateTime? to}) =>
      // One moment for all the figures.
      _db.transaction(() async {
        await _users.require(userId, Permission.profitView);
        final last = from == null ? await _lastClosing() : null;
        final since = from ?? last?.at;
        // The open day goes by order, as closing does: the clock may have been
        // put back since.
        final within = last == null ? _within : _afterLast;
        final range = [
          Variable(last?.row ?? since?.millisecondsSinceEpoch ?? 0),
          Variable(to?.millisecondsSinceEpoch),
        ];
        final days = <DateTime, ({int sales, int transfers, int repairs})>{};
        void add(
          QueryRow row, {
          int sales = 0,
          int transfers = 0,
          int repairs = 0,
        }) {
          final day = DateTime.parse(row.read<String>('day'));
          final now = days[day] ?? (sales: 0, transfers: 0, repairs: 0);
          days[day] = (
            sales: now.sales + sales,
            transfers: now.transfers + transfers,
            repairs: now.repairs + repairs,
          );
        }

        var count = 0, sold = 0, returned = 0, unknown = 0, earned = 0;
        for (final r in await _db.customSelect('''
SELECT $_day AS day,
  sum($_sign * (s.returns IS NULL)) AS count,
  sum($_sign * (s.returns IS NULL) * i.money) AS sold,
  -sum($_sign * (s.returns IS NOT NULL) * i.money) AS returned,
  sum($_sign * i.profit) AS profit, sum($_sign * i.unknown) AS unknown
FROM money_operations o JOIN sales s ON s.id = ifnull(o.cancels, o.id)
JOIN (SELECT sale_id, sum(quantity * price) AS money,
    sum(quantity * (price - ifnull(cost, price))) AS profit,
    sum(CASE WHEN cost IS NULL THEN quantity ELSE 0 END) AS unknown
  FROM sale_items GROUP BY sale_id) i ON i.sale_id = s.id
WHERE $within GROUP BY day''', variables: range).get()) {
          count += r.read<int>('count');
          sold += r.read<int>('sold');
          returned += r.read<int>('returned');
          unknown += r.read<int>('unknown');
          earned += r.read<int>('profit');
          add(r, sales: r.read('profit'));
        }

        // Each of these moves one wallet or machine; the rest of its entries
        // are what the customer paid or took.
        final earning = [
          for (final k in OperationKind.values)
            if (k.earns) "'${k.name}'",
        ].join(',');
        final accounts = <String, AccountReport>{};
        for (final r in await _db.customSelect('''
SELECT $_day AS day, a.id, a.name, a.kind, sum($_sign) AS count,
  sum($_sign * abs(m.amount)) AS moved,
  sum((SELECT sum(x.amount) FROM money_entries x
    WHERE x.operation_id = o.id)) AS profit
FROM money_operations o
LEFT JOIN money_operations c ON c.id = o.cancels
JOIN money_entries m ON m.operation_id = o.id
JOIN accounts a ON a.id = m.account_id
  AND a.kind IN ('line', 'instapay', 'machine')
WHERE ifnull(c.kind, o.kind) IN ($earning) AND $within
GROUP BY day, a.id ORDER BY a.rowid''', variables: range).get()) {
          final id = r.read<String>('id');
          final before = accounts[id];
          accounts[id] = AccountReport(
            accountId: id,
            name: r.read('name'),
            kind: AccountKind.values.byName(r.read('kind')),
            count: (before?.count ?? 0) + r.read<int>('count'),
            moved: (before?.moved ?? 0) + r.read<int>('moved'),
            profit: (before?.profit ?? 0) + r.read<int>('profit'),
          );
          add(r, transfers: r.read('profit'));
        }

        final cash = <OperationKind, int>{};
        for (final r in await _db.customSelect('''
SELECT $_day AS day, ifnull(c.kind, o.kind) AS kind, sum(e.amount) AS n
FROM money_operations o
LEFT JOIN money_operations c ON c.id = o.cancels
JOIN money_entries e ON e.operation_id = o.id
WHERE ifnull(c.kind, o.kind) IN ('repairPayment', 'repairRefund', 'cashIn',
  'cashOut', 'goodsPurchase', 'adjustment') AND $within
GROUP BY day, ifnull(c.kind, o.kind)''', variables: range).get()) {
          final kind = OperationKind.values.byName(r.read('kind'));
          final amount = r.read<int>('n');
          cash[kind] = (cash[kind] ?? 0) + amount;
          if (kind == OperationKind.repairPayment ||
              kind == OperationKind.repairRefund) {
            add(r, repairs: amount);
          }
        }
        int of(OperationKind kind) => cash[kind] ?? 0;

        return ShopReport(
          from: since,
          sales: SalesReport(
            count: count,
            sold: sold,
            returned: returned,
            profit: earned,
            unknownCost: unknown,
          ),
          accounts: [
            for (final kind in AccountKind.values)
              for (final a in accounts.values)
                if (a.kind == kind) a,
          ],
          repairs:
              of(OperationKind.repairPayment) + of(OperationKind.repairRefund),
          cashIn: of(OperationKind.cashIn),
          cashOut: -of(OperationKind.cashOut),
          goodsBought: -of(OperationKind.goodsPurchase),
          differences: of(OperationKind.adjustment),
          days: [
            for (final day
                in days.keys.toList()..sort((a, b) => b.compareTo(a)))
              if (days[day] case final d?)
                DayProfit(
                  day: day,
                  sales: d.sales,
                  transfers: d.transfers,
                  repairs: d.repairs,
                ),
          ],
        );
      });

  /// The drawer's days since [from], those with any movement. A cancelled
  /// operation takes itself off its own side on the day it is cancelled.
  Future<Map<DateTime, DayCash>> cash({required DateTime from}) async {
    await _users.require(userId, Permission.cashView);
    final rows = await _db
        .customSelect(
          '''
SELECT $_day AS day,
  sum(CASE WHEN e.amount * $_sign > 0 THEN e.amount ELSE 0 END) AS came,
  sum(CASE WHEN e.amount * $_sign < 0 THEN -e.amount ELSE 0 END) AS went
FROM money_operations o
LEFT JOIN money_operations c ON c.id = o.cancels
JOIN money_entries e ON e.operation_id = o.id
WHERE e.account_id = ?2 AND o.at >= ?1
  AND ifnull(c.kind, o.kind) <> 'opening'
GROUP BY day''',
          variables: [
            Variable(from.millisecondsSinceEpoch),
            Variable(FonkhanaDatabase.drawerId),
          ],
        )
        .get();
    return {
      for (final r in rows)
        DateTime.parse(r.read<String>('day')): (
          cashIn: r.read<int>('came'),
          cashOut: r.read<int>('went'),
        ),
    };
  }

  /// [cash], again after every change.
  Stream<Map<DateTime, DayCash>> watchCash({required DateTime from}) => _db
      .changesOf({
        _db.moneyOperations,
        _db.moneyEntries,
        _db.users,
        _db.userPermissions,
      })
      .asyncMap((_) => cash(from: from));

  /// When the last operation of the shop was recorded, whoever asks.
  static Future<DateTime?> lastRecorded(FonkhanaDatabase db) async {
    final at =
        (await db
                .customSelect('SELECT max(at) AS at FROM money_operations')
                .getSingle())
            .read<int?>('at');
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// [report], again after every change.
  Stream<ShopReport> watch({DateTime? from, DateTime? to}) => _db
      .changesOf({
        _db.accounts,
        _db.moneyOperations,
        _db.moneyEntries,
        _db.sales,
        _db.saleItems,
        _db.dayClosings,
        _db.users,
        _db.userPermissions,
      })
      .asyncMap((_) => report(from: from, to: to));

  static const _day = "date(o.at / 1000, 'unixepoch', 'localtime')";
  static const _within = 'o.at >= ?1 AND (?2 IS NULL OR o.at < ?2)';
  static const _afterLast = 'o.rowid > ?1 AND ?2 IS NULL';
  static const _sign = '(CASE WHEN o.cancels IS NULL THEN 1 ELSE -1 END)';

  /// Just after it, and the last operation it closed: the differences it found
  /// belong to the day it closed.
  Future<({DateTime at, int row})?> _lastClosing() async {
    final last = await _db
        .customSelect(
          'SELECT d.at, o.rowid AS row FROM day_closings d '
          'JOIN money_entries e ON e.id = d.through_entry '
          'JOIN money_operations o ON o.id = e.operation_id '
          'ORDER BY d.through_entry DESC LIMIT 1',
        )
        .getSingleOrNull();
    return last == null
        ? null
        : (
            at: DateTime.fromMillisecondsSinceEpoch(last.read<int>('at') + 1),
            row: last.read<int>('row'),
          );
  }
}
