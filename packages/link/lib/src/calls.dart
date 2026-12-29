import 'package:fonkhana_data/fonkhana_data.dart';

import 'codec.dart';

/// The shop as one user of a phone works with it. Each book checks what the
/// user may do, exactly as for the screens of the computer.
class Books {
  Books(FonkhanaDatabase db, String userId)
    : ledger = Ledger(db, userId: userId),
      accounts = AccountBook(db, userId: userId),
      sales = SaleBook(db, userId: userId),
      stock = StockBook(db, userId: userId),
      repairs = RepairBook(db, userId: userId),
      days = DayBook(db, userId: userId),
      reports = ReportBook(db, userId: userId),
      activity = ActivityBook(db, userId: userId);

  final Ledger ledger;
  final AccountBook accounts;
  final SaleBook sales;
  final StockBook stock;
  final RepairBook repairs;
  final DayBook days;
  final ReportBook reports;
  final ActivityBook activity;
}

DateTime? _time(Object? at) =>
    at == null ? null : DateTime.fromMillisecondsSinceEpoch(at as int);
String _text(Json a, String key) => a[key] as String? ?? '';

List<Object?> _all<T>(Iterable<T> all, Json Function(T) one) => [
  for (final t in all) one(t),
];

ProductSection? _section(Json a) =>
    ProductSection.values.asNameMap()[a['section']];

/// Runs [record] for the customer who will owe when the phone named one.
Future<String> _maybeCredit(
  Books b,
  Json a,
  Future<String> Function(String? customerId) record,
) => switch (a['owes']) {
  final Json owes => b.ledger.onCredit(
    record,
    customerId: owes['id'] as String?,
    name: _text(owes, 'name'),
    phone: owes['phone'] as String?,
  ),
  _ => record(null),
};

/// What a phone follows: sent at once and again after every change.
final follows = <String, Stream<Object?> Function(Books, Json)>{
  'accounts': (b, _) =>
      b.accounts.watchAll().map((all) => _all(all, accountToJson)),
  'balances': (b, _) => b.ledger.watchBalances(),
  'latest': (b, a) => b.ledger
      .watchLatest(
        a['account']! as String,
        customerId: a['customer'] as String?,
      )
      .map((all) => _all(all, operationToJson)),
  'customers': (b, _) =>
      b.ledger.watchCustomers().map((all) => _all(all, debtToJson)),
  'sales': (b, a) => b.sales
      .watchSales(search: _text(a, 'search'))
      .map((all) => _all(all, saleToJson)),
  'items': (b, a) => b.stock
      .watchItems(
        section: _section(a),
        used: a['used'] as bool?,
        active: a['active'] as bool? ?? true,
        search: _text(a, 'search'),
      )
      .map((all) => _all(all, itemToJson)),
  'item': (b, a) => b.stock.watchDetails(a['id']! as String).map(detailsToJson),
  'repairs': (b, a) => b.repairs
      .watchRepairs(
        statuses: switch (a['statuses']) {
          final List<Object?> names => {
            for (final n in names) RepairStatus.values.byName(n! as String),
          },
          _ => null,
        },
        search: _text(a, 'search'),
      )
      .map((all) => _all(all, repairToJson)),
  'repair': (b, a) =>
      b.repairs.watchRepair(a['id']! as String).map(repairToJson),
  'openDay': (b, _) => b.days.watchOpen().map(openDayToJson),
  'closedDays': (b, _) =>
      b.days.watchClosed().map((all) => _all(all, closedDayToJson)),
  'movements': (b, a) => b.days
      .watchMovements(
        closingId: a['closing'] as String?,
        all: a['all'] as bool? ?? false,
        search: _text(a, 'search'),
        amount: a['amount'] as int?,
      )
      .map((all) => _all(all, operationToJson)),
  'report': (b, a) => b.reports
      .watch(from: _time(a['from']), to: _time(a['to']))
      .map(reportToJson),
};

/// What a phone asks once, changing nothing.
final reads = <String, Future<Object?> Function(Books, Json)>{
  'findItem': (b, a) async => switch (await b.stock.find(_text(a, 'code'))) {
    (:final itemId, :final pieceId) => {'item': itemId, 'piece': pieceId},
    null => null,
  },
  'item': (b, a) async =>
      detailsToJson(await b.stock.details(a['id']! as String)),
  'received': (b, _) async {
    final (:count, :last) = await b.activity.received();
    return {'count': count, 'last': ?last?.millisecondsSinceEpoch};
  },
  'newBarcode': (b, _) => b.stock.newBarcode(),
  'findRepair': (b, a) => b.repairs.find(_text(a, 'code')),
  'dayLines': (b, a) async =>
      _all(await b.days.linesOf(a['closing']! as String), dayLineToJson),
};

/// What a phone records. The server runs each once for every request, in one
/// transaction with the answer it keeps.
final writes = <String, Future<Object?> Function(Books, Json)>{
  'walletIn': (b, a) => b.ledger.walletIn(
    a['account']! as String,
    received: a['first']! as int,
    paidOut: a['second']! as int,
    note: a['note'] as String?,
  ),
  'walletOut': (b, a) => _maybeCredit(
    b,
    a,
    (customer) => b.ledger.walletOut(
      a['account']! as String,
      sent: a['first']! as int,
      charged: a['second']! as int,
      customerId: customer,
      note: a['note'] as String?,
    ),
  ),
  'machineService': (b, a) => _maybeCredit(
    b,
    a,
    (customer) => b.ledger.machineService(
      a['account']! as String,
      amount: a['first']! as int,
      charged: a['second']! as int,
      customerId: customer,
      note: a['note'] as String?,
    ),
  ),
  'cardWithdrawal': (b, a) => b.ledger.cardWithdrawal(
    a['account']! as String,
    drawn: a['first']! as int,
    paidOut: a['second']! as int,
    note: a['note'] as String?,
  ),
  'machineTopUp': (b, a) => b.ledger.machineTopUp(
    a['account']! as String,
    a['first']! as int,
    note: a['note'] as String?,
  ),
  'agentTopUp': (b, a) => b.ledger.agentTopUp(
    a['account']! as String,
    a['machine']! as String,
    a['first']! as int,
    note: a['note'] as String?,
  ),
  'agentPayment': (b, a) => b.ledger.agentPayment(
    a['account']! as String,
    a['first']! as int,
    note: a['note'] as String?,
  ),
  'cashIn': (b, a) =>
      b.ledger.cashIn(a['first']! as int, note: _text(a, 'note')),
  'cashOut': (b, a) =>
      b.ledger.cashOut(a['first']! as int, note: _text(a, 'note')),
  'creditCollection': (b, a) => b.ledger.creditCollection(
    a['customer']! as String,
    a['first']! as int,
    note: a['note'] as String?,
  ),
  'cancel': (b, a) => b.ledger.cancel(a['id']! as String),
  'sell': (b, a) async {
    final lines = listFrom(a['lines'], lineFromJson);
    final id = await _maybeCredit(
      b,
      a,
      (customer) => customer == null
          ? b.sales.sell(
              lines,
              accountId: a['account'] as String? ?? FonkhanaDatabase.drawerId,
            )
          : b.sales.sell(lines, customerId: customer),
    );
    return saleToJson(await b.sales.sale(id));
  },
  'giveBack': (b, a) => b.sales.giveBack(a['sale']! as String, {
    for (final q in a['quantities']! as List)
      (q as List)[0] as int: q[1] as int,
  }, toSameAccount: a['toSameAccount'] as bool? ?? false),
  'addItem': (b, a) => b.stock.add(
    section: _section(a)!,
    name: _text(a, 'name'),
    price: a['price']! as int,
    used: a['used'] as bool? ?? false,
    barcode: a['barcode'] as String?,
    cost: a['cost'] as int?,
    first: switch (a['first']) {
      final Json goods => arrivalFromJson(goods),
      _ => null,
    },
  ),
  'editItem': (b, a) => b.stock.edit(
    a['id']! as String,
    name: _text(a, 'name'),
    price: a['price']! as int,
    barcode: a['barcode'] as String?,
    cost: a['cost'] as int?,
    seen: switch (a['seen']) {
      final Json seen => (
        name: seen['name']! as String,
        price: seen['price']! as int,
        barcode: seen['barcode'] as String?,
        cost: seen['cost'] as int?,
      ),
      _ => null,
    },
  ),
  'stopItem': (b, a) =>
      b.stock.setActive(a['id']! as String, active: a['active']! as bool),
  'receiveGoods': (b, a) =>
      b.stock.receive(a['id']! as String, arrivalFromJson(a['goods']! as Json)),
  'correctItem': (b, a) => b.stock.correct(
    a['id']! as String,
    seen: a['seen']! as int,
    counted: a['counted']! as int,
    reason: _text(a, 'reason'),
  ),
  'removePiece': (b, a) =>
      b.stock.removePiece(a['id']! as String, reason: _text(a, 'reason')),
  'setSerial': (b, a) =>
      b.stock.setSerial(a['id']! as String, _text(a, 'serial')),
  'receiveRepair': (b, a) => b.repairs.receive(
    repairDetailsFromJson(a['details']! as Json),
    paid: a['paid']! as int,
  ),
  'editRepair': (b, a) => b.repairs.edit(
    a['id']! as String,
    repairDetailsFromJson(a['details']! as Json),
    seen: switch (a['seen']) {
      final Json seen => repairDetailsFromJson(seen),
      _ => null,
    },
  ),
  'repairReady': (b, a) =>
      b.repairs.setReady(a['id']! as String, ready: a['ready']! as bool),
  'payRepair': (b, a) => b.repairs.pay(a['id']! as String, a['first']! as int),
  'deliverRepair': (b, a) =>
      b.repairs.deliver(a['id']! as String, collected: a['collected']! as int),
  'unrepaired': (b, a) => b.repairs.giveBackUnrepaired(
    a['id']! as String,
    refund: a['refund']! as int,
  ),
  'reopenRepair': (b, a) => b.repairs.reopen(a['id']! as String),
  'closeDay': (b, a) => b.days.close(
    throughEntry: a['through']! as int,
    counted: (a['counted']! as Json).cast<String, int>(),
  ),
};
