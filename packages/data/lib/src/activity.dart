import 'package:drift/drift.dart';

import 'database.dart';
import 'kinds.dart';
import 'users.dart';

/// One thing a user did.
sealed class Activity {
  const Activity(this.at);
  final DateTime at;
}

/// Money moved, by hand or with a sale, goods or a repair.
class MoneyActivity extends Activity {
  const MoneyActivity(
    super.at, {
    required this.kind,
    required this.amount,
    required this.account,
    this.undoes,
    this.note,
    this.cancelled = false,
  });

  final OperationKind kind;

  /// What a cancellation took back.
  final OperationKind? undoes;

  /// What moved on [account], the first it was about.
  final int amount;
  final String account;
  final String? note;

  /// Whether it was cancelled later, by whoever.
  final bool cancelled;
}

/// Goods that came in, or a count that was corrected, with no money moving.
class GoodsActivity extends Activity {
  const GoodsActivity(
    super.at, {
    required this.reason,
    required this.item,
    required this.quantity,
    this.note,
  });

  final StockReason reason;
  final String item;
  final int quantity;
  final String? note;

  bool goesWith(GoodsActivity before) =>
      reason == before.reason &&
      item == before.item &&
      note == before.note &&
      at.difference(before.at).abs() < const Duration(seconds: 3);

  GoodsActivity and(GoodsActivity before) => GoodsActivity(
    at,
    reason: reason,
    item: item,
    quantity: quantity + before.quantity,
    note: note,
  );
}

class RepairActivity extends Activity {
  const RepairActivity(super.at, {required this.event, required this.repair});

  final RepairEvent event;

  /// Its number, the device and the customer.
  final String repair;
}

class ClosingActivity extends Activity {
  const ClosingActivity(super.at);
}

class OtherActivity extends Activity {
  const OtherActivity(super.at, {required this.action, required this.subject});

  final UserAction action;
  final String subject;
}

/// How often a user did one kind of thing, and for how much. What was
/// cancelled is not counted.
typedef ActivityTotal = ({OperationKind kind, int count, int amount});

class UserReport {
  const UserReport({
    required this.totals,
    required this.cancellations,
    required this.repairsTaken,
    required this.repairsDelivered,
    required this.done,
  });

  final List<ActivityTotal> totals;

  /// How many operations they cancelled.
  final int cancellations;
  final int repairsTaken, repairsDelivered;

  /// Newest first, at most [ActivityBook.limit].
  final List<Activity> done;
}

/// What the computer has of one user's work today.
typedef Received = ({int count, DateTime? last});

/// Who did what in the shop.
class ActivityBook {
  ActivityBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final DateTime Function() _clock;

  /// The most things [of] lists. Its totals are of all.
  static const limit = 1000;

  /// What [who] did from [from] up to, not including, [to]. The admin's alone.
  Future<UserReport> of(String who, {required DateTime from, DateTime? to}) =>
      _db.transaction(() async {
        await _users.requireAdmin(userId);
        final range = _range(who, from, to);
        final totals = await _db.customSelect('''
SELECT o.kind, count(*) AS count, ifnull(sum(abs((SELECT e.amount
  FROM money_entries e WHERE e.operation_id = o.id ORDER BY e.id LIMIT 1))), 0)
  AS amount
FROM money_operations o
WHERE ${_mine('o.')} AND o.kind <> 'cancellation' AND NOT EXISTS
  (SELECT 1 FROM money_operations x WHERE x.cancels = o.id)
GROUP BY o.kind''', variables: range).get();
        final cancelled = await _db
            .customSelect(
              'SELECT count(*) AS n FROM money_operations o '
              "WHERE ${_mine('o.')} AND o.kind = 'cancellation'",
              variables: range,
            )
            .getSingle();
        final repairs = await _db
            .customSelect(
              "SELECT ifnull(sum(event = 'received'), 0) AS taken, "
              "ifnull(sum(event = 'delivered'), 0) AS delivered "
              'FROM repair_events WHERE ${_mine()}',
              variables: range,
            )
            .getSingle();

        final kinds = {
          for (final r in totals)
            r.read<String>('kind'): (
              kind: OperationKind.values.byName(r.read('kind')),
              count: r.read<int>('count'),
              amount: r.read<int>('amount'),
            ),
        };
        return UserReport(
          totals: [for (final k in OperationKind.values) ?kinds[k.name]],
          cancellations: cancelled.read('n'),
          repairsTaken: repairs.read('taken'),
          repairsDelivered: repairs.read('delivered'),
          done: await _done(range),
        );
      });

  static List<Variable> _range(String who, DateTime from, DateTime? to) => [
    Variable(who),
    Variable(from.millisecondsSinceEpoch),
    Variable(to?.millisecondsSinceEpoch ?? 1 << 53),
  ];

  static String _mine([String of = '']) =>
      '${of}user_id = ?1 AND ${of}at >= ?2 AND ${of}at < ?3';

  /// All of it in one list, newest first.
  Future<List<Activity>> _done(List<Variable> range) async {
    final done = <(int, Activity)>[];
    var order = 0;
    void add(Activity a) => done.add((order++, a));
    for (final r in await _db.customSelect(
      '''
SELECT o.at, o.kind, o.note, b.kind AS undoes, e.amount,
  ifnull(c.name, a.name) AS account,
  EXISTS (SELECT 1 FROM money_operations x WHERE x.cancels = o.id) AS cancelled
FROM money_operations o
LEFT JOIN money_operations b ON b.id = o.cancels
JOIN money_entries e ON e.id = (SELECT min(x.id) FROM money_entries x
  WHERE x.operation_id = o.id)
JOIN accounts a ON a.id = e.account_id
LEFT JOIN customers c ON c.id = e.customer_id
WHERE ${_mine('o.')} ORDER BY o.at DESC, o.rowid DESC LIMIT $limit''',
      variables: range,
    ).get()) {
      add(
        MoneyActivity(
          _time(r),
          kind: OperationKind.values.byName(r.read('kind')),
          undoes: OperationKind.values.asNameMap()[r.read<String?>('undoes')],
          amount: r.read('amount'),
          account: r.read('account'),
          note: r.read('note'),
          cancelled: r.read('cancelled'),
        ),
      );
    }
    // Devices of one arrival are one thing done, whatever moment each was
    // written at.
    GoodsActivity? last;
    for (final r in await _db.customSelect('''
SELECT s.at, s.reason, s.note, p.name AS item, s.quantity
FROM stock_movements s JOIN products p ON p.id = s.product_id
WHERE ${_mine('s.')} AND s.operation_id IS NULL
ORDER BY s.at DESC, s.id DESC LIMIT $limit''', variables: range).get()) {
      final one = GoodsActivity(
        _time(r),
        reason: StockReason.values.byName(r.read('reason')),
        item: r.read('item'),
        quantity: r.read('quantity'),
        note: r.read('note'),
      );
      if (last != null && last.goesWith(one)) {
        last = last.and(one);
        continue;
      }
      if (last != null) add(last);
      last = one;
    }
    if (last != null) add(last);
    for (final r in await _db.customSelect(
      '''
SELECT v.at, v.event, r.number, r.device, r.customer
FROM repair_events v JOIN repairs r ON r.id = v.repair_id
WHERE ${_mine('v.')} ORDER BY v.at DESC, v.id DESC LIMIT $limit''',
      variables: range,
    ).get()) {
      add(
        RepairActivity(
          _time(r),
          event: RepairEvent.values.byName(r.read('event')),
          repair:
              '${r.read<int>('number')}: ${r.read<String>('device')} · '
              '${r.read<String>('customer')}',
        ),
      );
    }
    for (final r
        in await _db
            .customSelect(
              'SELECT at FROM day_closings WHERE ${_mine()} ORDER BY at DESC '
              'LIMIT $limit',
              variables: range,
            )
            .get()) {
      add(ClosingActivity(_time(r)));
    }
    for (final r
        in await _db
            .customSelect(
              'SELECT at, action, subject FROM user_actions WHERE ${_mine()} '
              'ORDER BY at DESC, id DESC LIMIT $limit',
              variables: range,
            )
            .get()) {
      add(
        OtherActivity(
          _time(r),
          action: UserAction.values.byName(r.read('action')),
          subject: r.read('subject'),
        ),
      );
    }
    done.sort((a, b) {
      final byTime = b.$2.at.compareTo(a.$2.at);
      return byTime != 0 ? byTime : a.$1 - b.$1;
    });
    return [for (final (_, a) in done.take(limit)) a];
  }

  /// [of], again after every change.
  Stream<UserReport> watch(
    String who, {
    required DateTime from,
    DateTime? to,
  }) => _db
      .changesOf({
        _db.moneyOperations,
        _db.stockMovements,
        _db.repairEvents,
        _db.dayClosings,
        _db.userActions,
        _db.users,
      })
      .asyncMap((_) => of(who, from: from, to: to));

  /// How much of this user's own work of today is written here, for a phone
  /// that wants to be sure.
  Future<Received> received() async {
    await _users.current(userId);
    final now = _clock();
    final done = [
      for (final a in await _done(
        _range(userId, DateTime(now.year, now.month, now.day), null),
      ))
        if (a is! OtherActivity || a.action != UserAction.signedIn) a,
    ];
    return (count: done.length, last: done.firstOrNull?.at);
  }

  static DateTime _time(QueryRow r) =>
      DateTime.fromMillisecondsSinceEpoch(r.read('at'));
}
