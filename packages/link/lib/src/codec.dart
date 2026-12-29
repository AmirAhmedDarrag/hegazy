import 'package:fonkhana_data/fonkhana_data.dart';

/// The shop's records as JSON. Amounts stay whole piasters and times are
/// milliseconds since 1970.
typedef Json = Map<String, Object?>;

int _at(DateTime at) => at.millisecondsSinceEpoch;
DateTime _time(Object? at) => DateTime.fromMillisecondsSinceEpoch(at! as int);
DateTime? _maybeTime(Object? at) => at == null ? null : _time(at);

/// A calendar day, whatever the time zone of either side.
String _day(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

List<T> listFrom<T>(Object? json, T Function(Json) one) => [
  for (final j in json! as List) one(j as Json),
];

Json userToJson(SignedInUser u) => {
  'id': u.id,
  'username': u.username,
  'name': u.name,
  'admin': u.isAdmin,
  'may': [for (final p in u.permissions) p.name],
};

SignedInUser userFromJson(Json j) => SignedInUser(
  id: j['id']! as String,
  username: j['username']! as String,
  name: j['name']! as String,
  isAdmin: j['admin']! as bool,
  permissions: {
    for (final p in j['may']! as List) ?Permission.values.asNameMap()[p],
  },
);

Json accountToJson(Account a) => {
  'id': a.id,
  'kind': a.kind.name,
  'name': a.name,
  'phone': a.phone,
  'active': a.active,
};

Account accountFromJson(Json j) => Account(
  // A phone is sent only what was not.
  deleted: false,
  id: j['id']! as String,
  kind: AccountKind.values.byName(j['kind']! as String),
  name: j['name']! as String,
  phone: j['phone'] as String?,
  active: j['active']! as bool,
);

Json operationToJson(RecordedOperation o) => {
  'id': o.id,
  'kind': o.kind.name,
  'undoes': ?o.undoes?.name,
  'at': _at(o.at),
  'by': o.by,
  'note': o.note,
  'cancelled': o.cancelled,
  'entries': [
    for (final e in o.entries) [e.account, e.kind.name, e.amount],
  ],
};

RecordedOperation operationFromJson(Json j) => RecordedOperation(
  id: j['id']! as String,
  kind: OperationKind.values.byName(j['kind']! as String),
  undoes: OperationKind.values.asNameMap()[j['undoes']],
  at: _time(j['at']),
  by: j['by']! as String,
  note: j['note'] as String?,
  cancelled: j['cancelled']! as bool,
  entries: [
    for (final e in j['entries']! as List)
      (
        account: (e as List)[0] as String,
        kind: AccountKind.values.byName(e[1] as String),
        amount: e[2] as int,
      ),
  ],
);

Json debtToJson(CustomerDebt c) => {
  'id': c.id,
  'name': c.name,
  'phone': c.phone,
  'owed': c.owed,
};

CustomerDebt debtFromJson(Json j) => CustomerDebt(
  id: j['id']! as String,
  name: j['name']! as String,
  phone: j['phone'] as String?,
  owed: j['owed']! as int,
);

Json lineToJson(SaleLine l) => {
  'product': l.productId,
  'piece': l.pieceId,
  'quantity': l.quantity,
  'price': l.price,
};

SaleLine lineFromJson(Json j) => SaleLine(
  productId: j['product']! as String,
  pieceId: j['piece'] as String?,
  quantity: j['quantity']! as int,
  price: j['price']! as int,
);

Json saleToJson(Sale s) => {
  'id': s.id,
  'number': s.number,
  'at': _at(s.at),
  'by': s.by,
  'accountId': s.accountId,
  'account': s.account,
  'paidBy': s.paidBy.name,
  'customer': s.customer,
  'phone': s.phone,
  'cancelled': s.cancelled,
  'items': [
    for (final i in s.items)
      {
        'id': i.id,
        'name': i.name,
        'serial': i.serial,
        'quantity': i.quantity,
        'returned': i.returned,
        'price': i.price,
      },
  ],
  'returns': [
    for (final r in s.returns)
      {
        'id': r.id,
        'at': _at(r.at),
        'by': r.by,
        'total': r.total,
        'cancelled': r.cancelled,
      },
  ],
};

Sale saleFromJson(Json j) => Sale(
  id: j['id']! as String,
  number: j['number']! as int,
  at: _time(j['at']),
  by: j['by']! as String,
  accountId: j['accountId']! as String,
  account: j['account']! as String,
  paidBy: AccountKind.values.byName(j['paidBy']! as String),
  customer: j['customer'] as String?,
  phone: j['phone'] as String?,
  cancelled: j['cancelled']! as bool,
  items: listFrom(
    j['items'],
    (i) => SoldItem(
      id: i['id']! as int,
      name: i['name']! as String,
      serial: i['serial'] as String?,
      quantity: i['quantity']! as int,
      returned: i['returned']! as int,
      price: i['price']! as int,
    ),
  ),
  returns: listFrom(
    j['returns'],
    (r) => (
      id: r['id']! as String,
      at: _time(r['at']),
      by: r['by']! as String,
      total: r['total']! as int,
      cancelled: r['cancelled']! as bool,
    ),
  ),
);

Json itemToJson(StockItem i) => {
  'id': i.id,
  'section': i.section.name,
  'name': i.name,
  'used': i.used,
  'barcode': i.barcode,
  'price': i.price,
  'cost': i.cost,
  'active': i.active,
  'quantity': i.quantity,
};

StockItem itemFromJson(Json j) => StockItem(
  id: j['id']! as String,
  section: ProductSection.values.byName(j['section']! as String),
  name: j['name']! as String,
  used: j['used']! as bool,
  barcode: j['barcode'] as String?,
  price: j['price']! as int,
  cost: j['cost'] as int?,
  active: j['active']! as bool,
  quantity: j['quantity']! as int,
);

Json detailsToJson(StockDetails d) => {
  'item': itemToJson(d.item),
  'pieces': [
    for (final p in d.pieces) {'id': p.id, 'serial': p.serial, 'cost': p.cost},
  ],
  'history': [
    for (final h in d.history)
      {
        'reason': h.reason.name,
        'quantity': h.quantity,
        'at': _at(h.at),
        'by': h.by,
        'serial': h.serial,
        'note': h.note,
        'paid': h.paid,
      },
  ],
};

StockDetails detailsFromJson(Json j) => StockDetails(
  itemFromJson(j['item']! as Json),
  listFrom(
    j['pieces'],
    (p) => (
      id: p['id']! as String,
      serial: p['serial']! as String,
      cost: p['cost'] as int?,
    ),
  ),
  listFrom(
    j['history'],
    (h) => (
      reason: StockReason.values.byName(h['reason']! as String),
      quantity: h['quantity']! as int,
      at: _time(h['at']),
      by: h['by']! as String,
      serial: h['serial'] as String?,
      note: h['note'] as String?,
      paid: h['paid']! as bool,
    ),
  ),
);

Json arrivalToJson(Arrival a) => {
  'cost': a.cost,
  'fromDrawer': a.fromDrawer,
  'quantity': a.quantity,
  'serials': a.serials,
};

Arrival arrivalFromJson(Json j) => Arrival(
  cost: j['cost']! as int,
  fromDrawer: j['fromDrawer']! as bool,
  quantity: j['quantity']! as int,
  serials: (j['serials']! as List).cast<String>(),
);

Json repairDetailsToJson(RepairDetails d) => {
  'customer': d.customer,
  'device': d.device,
  'fault': d.fault,
  'phone': d.phone,
  'cost': d.cost,
};

RepairDetails repairDetailsFromJson(Json j) => RepairDetails(
  customer: j['customer']! as String,
  device: j['device']! as String,
  fault: j['fault']! as String,
  phone: j['phone'] as String?,
  cost: j['cost'] as int?,
);

Json repairToJson(Repair r) => {
  'id': r.id,
  'number': r.number,
  'details': repairDetailsToJson(r.details),
  'status': r.status.name,
  'paid': r.paid,
  'steps': [
    for (final s in r.steps)
      {'event': s.event.name, 'at': _at(s.at), 'by': s.by, 'cost': s.cost},
  ],
};

Repair repairFromJson(Json j) => Repair(
  id: j['id']! as String,
  number: j['number']! as int,
  details: repairDetailsFromJson(j['details']! as Json),
  status: RepairStatus.values.byName(j['status']! as String),
  paid: j['paid']! as int,
  steps: listFrom(
    j['steps'],
    (s) => (
      event: RepairEvent.values.byName(s['event']! as String),
      at: _time(s['at']),
      by: s['by']! as String,
      cost: s['cost'] as int?,
    ),
  ),
);

Json dayLineToJson(DayLine l) => {
  'id': l.accountId,
  'name': l.name,
  'kind': l.kind.name,
  'opened': l.opened,
  'in': l.moneyIn,
  'out': l.moneyOut,
  'counted': l.counted,
};

DayLine dayLineFromJson(Json j) => DayLine(
  accountId: j['id']! as String,
  name: j['name']! as String,
  kind: AccountKind.values.byName(j['kind']! as String),
  opened: j['opened']! as int,
  moneyIn: j['in']! as int,
  moneyOut: j['out']! as int,
  counted: j['counted'] as int?,
);

Json openDayToJson(OpenDay d) => {
  'since': d.since == null ? null : _at(d.since!),
  'through': d.throughEntry,
  'lines': [for (final l in d.lines) dayLineToJson(l)],
};

OpenDay openDayFromJson(Json j) => OpenDay(
  since: _maybeTime(j['since']),
  throughEntry: j['through']! as int,
  lines: listFrom(j['lines'], dayLineFromJson),
);

Json closedDayToJson(ClosedDay d) => {
  'id': d.id,
  'since': d.since == null ? null : _at(d.since!),
  'at': _at(d.at),
  'by': d.by,
};

ClosedDay closedDayFromJson(Json j) => ClosedDay(
  id: j['id']! as String,
  since: _maybeTime(j['since']),
  at: _time(j['at']),
  by: j['by']! as String,
);

Json reportToJson(ShopReport r) => {
  'from': r.from == null ? null : _at(r.from!),
  'sales': {
    'count': r.sales.count,
    'sold': r.sales.sold,
    'returned': r.sales.returned,
    'profit': r.sales.profit,
    'unknownCost': r.sales.unknownCost,
  },
  'accounts': [
    for (final a in r.accounts)
      {
        'id': a.accountId,
        'name': a.name,
        'kind': a.kind.name,
        'count': a.count,
        'moved': a.moved,
        'profit': a.profit,
      },
  ],
  'repairs': r.repairs,
  'cashIn': r.cashIn,
  'cashOut': r.cashOut,
  'goodsBought': r.goodsBought,
  'differences': r.differences,
  'days': [
    for (final d in r.days)
      {
        'day': _day(d.day),
        'sales': d.sales,
        'transfers': d.transfers,
        'repairs': d.repairs,
      },
  ],
};

ShopReport reportFromJson(Json j) {
  final sales = j['sales']! as Json;
  return ShopReport(
    from: _maybeTime(j['from']),
    sales: SalesReport(
      count: sales['count']! as int,
      sold: sales['sold']! as int,
      returned: sales['returned']! as int,
      profit: sales['profit']! as int,
      unknownCost: sales['unknownCost']! as int,
    ),
    accounts: listFrom(
      j['accounts'],
      (a) => AccountReport(
        accountId: a['id']! as String,
        name: a['name']! as String,
        kind: AccountKind.values.byName(a['kind']! as String),
        count: a['count']! as int,
        moved: a['moved']! as int,
        profit: a['profit']! as int,
      ),
    ),
    repairs: j['repairs']! as int,
    cashIn: j['cashIn']! as int,
    cashOut: j['cashOut']! as int,
    goodsBought: j['goodsBought']! as int,
    differences: j['differences']! as int,
    days: listFrom(
      j['days'],
      (d) => DayProfit(
        day: DateTime.parse(d['day']! as String),
        sales: d['sales']! as int,
        transfers: d['transfers']! as int,
        repairs: d['repairs']! as int,
      ),
    ),
  );
}
