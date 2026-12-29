import 'package:fonkhana_data/fonkhana_data.dart';

import 'client.dart';
import 'codec.dart';

/// Who will owe: a customer the phone chose, or one named by hand.
typedef Owes = ({String? id, String name, String? phone});

/// The shop's books, as a phone works with them. What `watch…` returns is kept
/// up to date by the computer. [ShopLink.record] says how the rest may fail.
class RemoteShop {
  RemoteShop(this._link);

  final ShopSource _link;

  Stream<List<T>> _list<T>(
    String name,
    T Function(Json) one, [
    Json args = const {},
  ]) => _link.follow(name, args).map((all) => listFrom(all, one));

  Stream<T> _one<T>(
    String name,
    T Function(Json) from, [
    Json args = const {},
  ]) => _link.follow(name, args).map((j) => from(j! as Json));

  /// Money --------------------------------------------------------------------

  Stream<List<Account>> watchAccounts() => _list('accounts', accountFromJson);

  Stream<Map<String, int>> watchBalances() =>
      _link.follow('balances').map((all) => (all! as Json).cast<String, int>());

  Stream<List<RecordedOperation>> watchLatest(
    String account, {
    String? customer,
  }) => _list('latest', operationFromJson, {
    'account': account,
    'customer': ?customer,
  });

  Stream<List<CustomerDebt>> watchCustomers() =>
      _list('customers', debtFromJson);

  /// Records [kind] on [account]. [first] is its own side and [second] the
  /// customer's; [owes] is who pays later instead of now.
  Future<void> recordMoney(
    OperationKind kind,
    String account, {
    required int first,
    int? second,
    String? note,
    String? machine,
    Owes? owes,
    required String what,
  }) => _link.record(kind.name, {
    'account': account,
    'first': first,
    'second': ?second,
    'note': ?note,
    'machine': ?machine,
    'owes': ?_owes(owes),
  }, what: what);

  static Json? _owes(Owes? o) =>
      o == null ? null : {'id': o.id, 'name': o.name, 'phone': o.phone};

  Future<void> collect(
    String customer,
    int amount, {
    String? note,
    required String what,
  }) => _link.record('creditCollection', {
    'customer': customer,
    'first': amount,
    'note': ?note,
  }, what: what);

  Future<void> cancel(String operation, {required String what}) =>
      _link.record('cancel', {'id': operation}, what: what);

  /// Sales --------------------------------------------------------------------

  Stream<List<Sale>> watchSales({String search = ''}) =>
      _list('sales', saleFromJson, {'search': search});

  Future<Sale> sell(
    List<SaleLine> lines, {
    String? account,
    Owes? owes,
    required String what,
  }) async => saleFromJson(
    await _link.record('sell', {
      'lines': [for (final l in lines) lineToJson(l)],
      'account': ?account,
      'owes': ?_owes(owes),
    }, what: what) as Json,
  );

  Future<void> giveBack(
    String sale,
    Map<int, int> quantities, {
    bool toSameAccount = false,
    required String what,
  }) => _link.record('giveBack', {
    'sale': sale,
    'quantities': [
      for (final MapEntry(:key, :value) in quantities.entries) [key, value],
    ],
    'toSameAccount': toSameAccount,
  }, what: what);

  /// Stock --------------------------------------------------------------------

  Stream<List<StockItem>> watchItems({
    ProductSection? section,
    bool? used,
    bool active = true,
    String search = '',
  }) => _list('items', itemFromJson, {
    'section': ?section?.name,
    'used': ?used,
    'active': active,
    'search': search,
  });

  Stream<StockDetails> watchItem(String id) =>
      _one('item', detailsFromJson, {'id': id});

  Future<StockDetails> item(String id) async =>
      detailsFromJson(await _link.read('item', {'id': id}) as Json);

  Future<({String itemId, String? pieceId})?> findItem(String code) async =>
      switch (await _link.read('findItem', {'code': code})) {
        final Json found => (
          itemId: found['item']! as String,
          pieceId: found['piece'] as String?,
        ),
        _ => null,
      };

  Future<String> newBarcode() async => await _link.read('newBarcode') as String;

  Future<void> addItem({
    required ProductSection section,
    required String name,
    required int price,
    bool used = false,
    String? barcode,
    int? cost,
    Arrival? first,
    required String what,
  }) => _link.record('addItem', {
    'section': section.name,
    'name': name,
    'price': price,
    'used': used,
    'barcode': ?barcode,
    'cost': ?cost,
    if (first != null) 'first': arrivalToJson(first),
  }, what: what);

  Future<void> editItem(
    String id, {
    required String name,
    required int price,
    String? barcode,
    int? cost,
    SeenItem? seen,
    required String what,
  }) => _link.record('editItem', {
    'id': id,
    'name': name,
    'price': price,
    'barcode': ?barcode,
    'cost': ?cost,
    if (seen != null)
      'seen': {
        'name': seen.name,
        'price': seen.price,
        'barcode': ?seen.barcode,
        'cost': ?seen.cost,
      },
  }, what: what);

  Future<void> setItemActive(
    String id, {
    required bool active,
    required String what,
  }) => _link.record('stopItem', {'id': id, 'active': active}, what: what);

  Future<void> receiveGoods(String id, Arrival goods, {required String what}) =>
      _link.record('receiveGoods', {
        'id': id,
        'goods': arrivalToJson(goods),
      }, what: what);

  Future<void> correctItem(
    String id, {
    required int seen,
    required int counted,
    required String reason,
    required String what,
  }) => _link.record('correctItem', {
    'id': id,
    'seen': seen,
    'counted': counted,
    'reason': reason,
  }, what: what);

  Future<void> removePiece(
    String piece, {
    required String reason,
    required String what,
  }) =>
      _link.record('removePiece', {'id': piece, 'reason': reason}, what: what);

  Future<void> setSerial(String piece, String serial, {required String what}) =>
      _link.record('setSerial', {'id': piece, 'serial': serial}, what: what);

  /// Repairs ------------------------------------------------------------------

  Stream<List<Repair>> watchRepairs({
    Set<RepairStatus>? statuses,
    String search = '',
  }) => _list('repairs', repairFromJson, {
    if (statuses != null) 'statuses': [for (final s in statuses) s.name],
    'search': search,
  });

  Stream<Repair> watchRepair(String id) =>
      _one('repair', repairFromJson, {'id': id});

  Future<String?> findRepair(String code) async =>
      await _link.read('findRepair', {'code': code}) as String?;

  Future<String> receiveRepair(
    RepairDetails details, {
    int paid = 0,
    required String what,
  }) async => await _link.record('receiveRepair', {
    'details': repairDetailsToJson(details),
    'paid': paid,
  }, what: what) as String;

  Future<void> editRepair(
    String id,
    RepairDetails details, {
    RepairDetails? seen,
    required String what,
  }) => _link.record('editRepair', {
    'id': id,
    'details': repairDetailsToJson(details),
    if (seen != null) 'seen': repairDetailsToJson(seen),
  }, what: what);

  Future<void> setRepairReady(
    String id, {
    required bool ready,
    required String what,
  }) => _link.record('repairReady', {'id': id, 'ready': ready}, what: what);

  Future<void> payRepair(String id, int amount, {required String what}) =>
      _link.record('payRepair', {'id': id, 'first': amount}, what: what);

  Future<void> deliverRepair(
    String id, {
    required int collected,
    required String what,
  }) => _link.record('deliverRepair', {
    'id': id,
    'collected': collected,
  }, what: what);

  Future<void> giveBackUnrepaired(
    String id, {
    required int refund,
    required String what,
  }) => _link.record('unrepaired', {'id': id, 'refund': refund}, what: what);

  Future<void> reopenRepair(String id, {required String what}) =>
      _link.record('reopenRepair', {'id': id}, what: what);

  /// Being sure ---------------------------------------------------------------

  /// How much of this user's work of today the computer has. Asking also makes
  /// the computer send what is new on to the shop's owner.
  Future<Received> received() async {
    final json = await _link.read('received') as Json;
    return (
      count: json['count']! as int,
      last: switch (json['last']) {
        final int at => DateTime.fromMillisecondsSinceEpoch(at),
        _ => null,
      },
    );
  }

  /// Days ---------------------------------------------------------------------

  Stream<OpenDay> watchOpenDay() => _one('openDay', openDayFromJson);

  Stream<List<ClosedDay>> watchClosedDays() =>
      _list('closedDays', closedDayFromJson);

  Future<List<DayLine>> dayLines(String closing) async => listFrom(
    await _link.read('dayLines', {'closing': closing}),
    dayLineFromJson,
  );

  Future<String> closeDay({
    required int throughEntry,
    required Map<String, int> counted,
    required String what,
  }) async => await _link.record('closeDay', {
    'through': throughEntry,
    'counted': counted,
  }, what: what) as String;

  Stream<List<RecordedOperation>> watchMovements({
    String? closing,
    bool all = false,
    String search = '',
    int? amount,
  }) => _list('movements', operationFromJson, {
    'closing': ?closing,
    'all': all,
    'search': search,
    'amount': ?amount,
  });

  Stream<ShopReport> watchReport({DateTime? from, DateTime? to}) => _one(
    'report',
    reportFromJson,
    {'from': ?from?.millisecondsSinceEpoch, 'to': ?to?.millisecondsSinceEpoch},
  );
}
