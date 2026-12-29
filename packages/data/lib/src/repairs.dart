import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
import 'money_error.dart';
import 'stock.dart';
import 'users.dart';

/// Why a repair refused something. The screens put it into words.
enum RepairProblem {
  customerMissing,
  deviceMissing,
  faultMissing,
  costMissing,
  notFound,

  /// More than what is left to pay, or more than was paid.
  tooMuch,

  /// What was agreed on is less than what was already paid.
  costBelowPaid,

  /// The device has left the shop.
  closed,

  /// It changed after the person looked at it.
  changed,

  /// Someone else edited it after the person opened it.
  edited,
}

class RepairException implements Exception {
  const RepairException(this.problem);
  final RepairProblem problem;

  @override
  String toString() => 'RepairException: ${problem.name}';
}

/// What is written when a device comes in.
class RepairDetails {
  const RepairDetails({
    required this.customer,
    required this.device,
    required this.fault,
    this.phone,
    this.cost,
  });

  final String customer, device, fault;
  final String? phone;

  /// What was agreed on; null when it is not known yet.
  final int? cost;

  bool isSame(RepairDetails other) =>
      customer == other.customer &&
      device == other.device &&
      fault == other.fault &&
      (phone ?? '') == (other.phone ?? '') &&
      cost == other.cost;
}

typedef RepairStep = ({RepairEvent event, DateTime at, String by, int? cost});

class Repair {
  const Repair({
    required this.id,
    required this.number,
    required this.details,
    required this.status,
    required this.paid,
    required this.steps,
  });

  final String id;
  final int number;
  final RepairDetails details;
  final RepairStatus status;

  /// What the customer paid, less what was given back.
  final int paid;

  /// From the first.
  final List<RepairStep> steps;

  /// Null while the cost is not known.
  int? get left => details.cost == null ? null : details.cost! - paid;

  DateTime get receivedAt => steps.first.at;
  String get receivedBy => steps.first.by;

  /// When it left the shop.
  DateTime? get closedAt => status.isClosed ? steps.last.at : null;

  String get barcode => RepairBook.barcodeOf(number);
}

/// Devices left for repair, for one user. All their money goes through the
/// drawer.
class RepairBook {
  RepairBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _ledger = Ledger(_db, userId: userId, clock: clock),
      _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final Ledger _ledger;
  final DateTime Function() _clock;

  /// The most repairs [repairs] returns.
  static const limit = 100;

  static String barcodeOf(int number) => shopBarcode('21', number);

  /// Takes a device in, with what was [paid] in advance. Sending the same [id]
  /// again changes nothing.
  Future<String> receive(RepairDetails details, {int paid = 0, String? id}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        if (id != null) {
          final sent = await (_db.select(
            _db.repairs,
          )..where((r) => r.id.equals(id))).getSingleOrNull();
          if (sent != null) return id;
        }
        final clean = _clean(details);
        final last = await _db
            .customSelect('SELECT max(number) AS n FROM repairs')
            .getSingle();
        final repairId = id ?? const Uuid().v4();
        await _db
            .into(_db.repairs)
            .insert(
              RepairsCompanion.insert(
                id: repairId,
                number: (last.read<int?>('n') ?? 0) + 1,
                customer: clean.customer,
                phone: Value(clean.phone),
                device: clean.device,
                fault: clean.fault,
                cost: Value(clean.cost),
                status: RepairStatus.received,
              ),
            );
        await _step(repairId, RepairEvent.received, clean.cost);
        if (paid != 0) await _pay(await _open(repairId), paid);
        return repairId;
      });

  /// Corrects what was written, while the device is in the shop. [seen] is what
  /// the person was correcting: a change made meanwhile is not undone.
  Future<void> edit(String id, RepairDetails details, {RepairDetails? seen}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        final repair = await _open(id);
        if (seen != null && !seen.isSame(repair.details)) {
          throw const RepairException(RepairProblem.edited);
        }
        final clean = _clean(details);
        if (clean.cost case final cost? when cost < repair.paid) {
          throw const RepairException(RepairProblem.costBelowPaid);
        }
        await (_db.update(_db.repairs)..where((r) => r.id.equals(id))).write(
          RepairsCompanion(
            customer: Value(clean.customer),
            phone: Value(clean.phone),
            device: Value(clean.device),
            fault: Value(clean.fault),
            cost: Value(clean.cost),
          ),
        );
        if (clean.cost != repair.details.cost) {
          await _step(id, RepairEvent.costChanged, clean.cost);
        }
        await _db.note(
          userId,
          UserAction.repairEdited,
          '${repair.number}: ${clean.device} · ${clean.customer}',
          at: _clock(),
        );
      });

  Future<void> setReady(String id, {required bool ready}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        final repair = await _open(id);
        final status = ready ? RepairStatus.ready : RepairStatus.received;
        if (repair.status == status) return;
        await _become(
          repair,
          status,
          ready ? RepairEvent.ready : RepairEvent.notReady,
        );
      });

  /// Another part of the cost, before delivery.
  Future<void> pay(String id, int amount, {String? operationId}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        if (operationId != null) {
          final sent = await (_db.select(
            _db.repairPayments,
          )..where((p) => p.operationId.equals(operationId))).getSingleOrNull();
          if (sent != null) return;
        }
        await _pay(await _open(id), amount, operationId: operationId);
      });

  /// Collects what is left and gives the device back. [collected] is what the
  /// person saw was left.
  Future<void> deliver(String id, {required int collected}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        final repair = await _open(id);
        final left = repair.left;
        if (left == null) {
          throw const RepairException(RepairProblem.costMissing);
        }
        if (left < 0) {
          throw const RepairException(RepairProblem.costBelowPaid);
        }
        if (left != collected) {
          throw const RepairException(RepairProblem.changed);
        }
        if (left > 0) await _pay(repair, left);
        await _become(repair, RepairStatus.delivered, RepairEvent.delivered);
      });

  /// Gives the device back as it came, and [refund] of what was paid.
  Future<void> giveBackUnrepaired(String id, {required int refund}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.repairsRecord);
        final repair = await _open(id);
        if (refund < 0 || refund > repair.paid) {
          throw const RepairException(RepairProblem.tooMuch);
        }
        if (refund > 0) {
          await _ledger.repairRefund(
            refund,
            note: _words(repair),
            after: (operation) => _tie(operation, id),
          );
        }
        await _become(repair, RepairStatus.unrepaired, RepairEvent.unrepaired);
      });

  /// Undoes a delivery that was recorded by mistake. The money stays; each
  /// payment may then be cancelled in the ledger.
  Future<void> reopen(String id) => _db.transaction(() async {
    await _users.require(userId, Permission.repairsRecord);
    await _users.require(userId, Permission.cancel);
    final repair = await _one(id);
    if (!repair.status.isClosed) return;
    await _become(repair, RepairStatus.received, RepairEvent.reopened);
  });

  /// Takes a repair away, with every payment and refund of it that still
  /// stands, as if the device had never come. Its number is not used again.
  Future<void> delete(String id) => _db.transaction(() async {
    await _users.require(userId, Permission.repairsRecord);
    await _users.require(userId, Permission.cancel);
    await reopen(id);
    final gone = await _one(id);
    await _db.note(
      userId,
      UserAction.repairDeleted,
      '${gone.number}: ${gone.details.device} · ${gone.details.customer}',
      at: _clock(),
    );
    final standing = await _db
        .customSelect(
          'SELECT p.operation_id AS id FROM repair_payments p '
          'JOIN money_operations o ON o.id = p.operation_id '
          'WHERE p.repair_id = ?1 AND NOT EXISTS (SELECT 1 '
          'FROM money_operations c WHERE c.cancels = o.id) '
          // What was given back goes first: it came out of what was paid.
          "ORDER BY o.kind = 'repairRefund' DESC, o.rowid DESC",
          variables: [Variable(id)],
        )
        .get();
    for (final r in standing) {
      await _ledger.cancel(r.read('id'));
    }
    await (_db.update(_db.repairs)..where((r) => r.id.equals(id))).write(
      const RepairsCompanion(deleted: Value(true)),
    );
  });

  /// Refuses undoing a payment of a finished repair, or one that was given
  /// back since. [Ledger.cancel] calls it in its own transaction.
  static Future<void> mayUndo(FonkhanaDatabase db, String operationId) async {
    final row = await db
        .customSelect(
          'SELECT r.status, $_paid AS paid, (SELECT sum(amount) '
          'FROM money_entries WHERE operation_id = ?1) AS amount '
          'FROM repair_payments q JOIN repairs r ON r.id = q.repair_id '
          'WHERE q.operation_id = ?1',
          variables: [Variable(operationId)],
        )
        .getSingleOrNull();
    if (row == null) return;
    if (RepairStatus.values.byName(row.read('status')).isClosed) {
      throw const MoneyException(MoneyProblem.repairClosed);
    }
    if (row.read<int>('paid') < row.read<int>('amount')) {
      throw const MoneyException(MoneyProblem.cannotCancel);
    }
  }

  /// Looking ------------------------------------------------------------------

  /// The newest repairs, at most [limit], in one of [statuses] when given.
  /// [search] is a number, a barcode, or part of a name, a phone or a device.
  Future<List<Repair>> repairs({
    Set<RepairStatus>? statuses,
    String search = '',
  }) async {
    await _users.require(userId, Permission.repairsView);
    final code = cleanCode(search);
    final among = statuses?.map((s) => "'${s.name}'").join(',');
    return _load(
      '''
${among == null ? '1' : 'r.status IN ($among)'} AND (?1 = ''
OR (?1 NOT GLOB '*[^0-9]*' AND r.number = CAST(?1 AS INTEGER)) OR r.number = ?3
OR instr(ifnull(r.phone, ''), ?1) OR instr(lower(r.customer), ?2)
OR instr(lower(r.device), ?2))''',
      [
        Variable(code),
        Variable(search.trim().toLowerCase()),
        Variable(_numberIn(code) ?? -1),
      ],
      first: int.tryParse(code),
    );
  }

  Stream<List<Repair>> watchRepairs({
    Set<RepairStatus>? statuses,
    String search = '',
  }) => _changes.asyncMap((_) => repairs(statuses: statuses, search: search));

  /// The repair whose sticker was scanned; null when it is not one.
  Future<String?> find(String code) async {
    await _users.require(userId, Permission.repairsView);
    final number = _numberIn(cleanCode(code));
    if (number == null) return null;
    final found =
        await (_db.select(_db.repairs)
              ..where((r) => r.number.equals(number) & r.deleted.not()))
            .getSingleOrNull();
    return found?.id;
  }

  Future<Repair> repair(String id) async {
    await _users.require(userId, Permission.repairsView);
    return _one(id);
  }

  Stream<Repair> watchRepair(String id) => _changes.asyncMap((_) => repair(id));

  /// Parts --------------------------------------------------------------------

  /// What was paid for the repair `r`: a cancelled operation counts with
  /// neither itself nor its cancellation.
  static const _paid =
      '(SELECT ifnull(sum(e.amount), 0) FROM repair_payments p '
      'JOIN money_entries e ON e.operation_id = p.operation_id '
      'WHERE p.repair_id = r.id AND NOT EXISTS (SELECT 1 '
      'FROM money_operations c WHERE c.cancels = p.operation_id))';

  static int? _numberIn(String code) {
    if (!RegExp(r'^21\d{11}$').hasMatch(code)) return null;
    final number = int.parse(code.substring(2, 12));
    return barcodeOf(number) == code ? number : null;
  }

  RepairDetails _clean(RepairDetails details) {
    String need(String text, RepairProblem problem) =>
        text.trim().isEmpty ? throw RepairException(problem) : text.trim();
    if (details.cost case final cost? when cost < 0) {
      throw const RepairException(RepairProblem.costMissing);
    }
    final phone = cleanCode(details.phone ?? '');
    return RepairDetails(
      customer: need(details.customer, RepairProblem.customerMissing),
      device: need(details.device, RepairProblem.deviceMissing),
      fault: need(details.fault, RepairProblem.faultMissing),
      phone: phone.isEmpty ? null : phone,
      cost: details.cost,
    );
  }

  static String _words(Repair r) =>
      'صيانة ${r.number}: ${r.details.device} · ${r.details.customer}';

  Future<void> _pay(Repair repair, int amount, {String? operationId}) async {
    if (repair.left case final left? when amount > left) {
      throw const RepairException(RepairProblem.tooMuch);
    }
    await _ledger.repairPayment(
      amount,
      id: operationId,
      note: _words(repair),
      after: (operation) => _tie(operation, repair.id),
    );
  }

  Future<void> _tie(String operation, String repair) => _db
      .into(_db.repairPayments)
      .insert(
        RepairPaymentsCompanion.insert(
          operationId: operation,
          repairId: repair,
        ),
      );

  Future<void> _become(
    Repair repair,
    RepairStatus status,
    RepairEvent event,
  ) async {
    await (_db.update(_db.repairs)..where((r) => r.id.equals(repair.id))).write(
      RepairsCompanion(status: Value(status)),
    );
    await _step(repair.id, event, repair.details.cost);
  }

  Future<void> _step(String repair, RepairEvent event, int? cost) => _db
      .into(_db.repairEvents)
      .insert(
        RepairEventsCompanion.insert(
          repairId: repair,
          event: event,
          at: _clock().millisecondsSinceEpoch,
          userId: userId,
          cost: Value(cost),
        ),
      );

  /// A repair whose device is still in the shop.
  Future<Repair> _open(String id) async {
    final repair = await _one(id);
    if (repair.status.isClosed) {
      throw const RepairException(RepairProblem.closed);
    }
    return repair;
  }

  Future<Repair> _one(String id) async =>
      (await _load('r.id = ?1', [Variable(id)])).firstOrNull ??
      (throw const RepairException(RepairProblem.notFound));

  /// The one numbered [first] comes before the rest.
  Future<List<Repair>> _load(
    String where,
    List<Variable> values, {
    int? first,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT r.*, $_paid AS paid FROM repairs r '
          'WHERE NOT r.deleted AND ($where) '
          'ORDER BY ${first == null ? '' : 'r.number = $first DESC, '}'
          'r.number DESC LIMIT $limit',
          variables: values,
        )
        .get();
    final ids = [for (final r in rows) r.read<String>('id')];
    final steps = <String, List<RepairStep>>{};
    for (final e
        in await _db
            .customSelect(
              'SELECT e.*, u.name AS by_name FROM repair_events e '
              'JOIN users u ON u.id = e.user_id WHERE e.repair_id IN '
              '(${List.filled(ids.length, '?').join(',')}) ORDER BY e.id',
              variables: [for (final id in ids) Variable(id)],
            )
            .get()) {
      (steps[e.read<String>('repair_id')] ??= []).add((
        event: RepairEvent.values.byName(e.read('event')),
        at: DateTime.fromMillisecondsSinceEpoch(e.read('at')),
        by: e.read<String>('by_name'),
        cost: e.read<int?>('cost'),
      ));
    }
    return [
      for (final r in rows)
        Repair(
          id: r.read('id'),
          number: r.read('number'),
          details: RepairDetails(
            customer: r.read('customer'),
            phone: r.read('phone'),
            device: r.read('device'),
            fault: r.read('fault'),
            cost: r.read('cost'),
          ),
          status: RepairStatus.values.byName(r.read('status')),
          paid: r.read('paid'),
          steps: steps[r.read<String>('id')]!,
        ),
    ];
  }

  Stream<void> get _changes => _db.changesOf({
    _db.repairs,
    _db.repairPayments,
    _db.repairEvents,
    _db.moneyOperations,
    _db.users,
    _db.userPermissions,
  });
}
