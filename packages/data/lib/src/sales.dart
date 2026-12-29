import 'package:drift/drift.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
import 'money_error.dart';
import 'stock.dart';
import 'users.dart';

/// What is being sold. A device names its piece.
class SaleLine {
  const SaleLine({
    required this.productId,
    required this.price,
    this.pieceId,
    this.quantity = 1,
  });

  final String productId;
  final String? pieceId;
  final int quantity;

  /// Of each one, as agreed with the customer. 0 for what is given free.
  final int price;
}

class SoldItem {
  const SoldItem({
    required this.id,
    required this.name,
    required this.serial,
    required this.quantity,
    required this.returned,
    required this.price,
    this.productId,
    this.pieceId,
  });

  final int id;

  /// What it is in stock. A phone is not told.
  final String? productId, pieceId;
  final String name;
  final String? serial;
  final int quantity, returned, price;

  /// How many the customer still has.
  int get left => quantity - returned;
}

typedef SaleReturn = ({
  String id,
  DateTime at,
  String by,
  int total,
  bool cancelled,
});

class Sale {
  const Sale({
    required this.id,
    required this.number,
    required this.at,
    required this.by,
    required this.accountId,
    required this.account,
    required this.paidBy,
    required this.customer,
    required this.phone,
    required this.cancelled,
    required this.items,
    required this.returns,
  });

  final String id;

  /// The invoice's number.
  final int number;
  final DateTime at;

  /// The name of who sold.
  final String by;

  /// Where the money went.
  final String accountId, account;
  final AccountKind paidBy;

  /// Who owes it, for who may see credit.
  final String? customer, phone;
  final bool cancelled;
  final List<SoldItem> items;
  final List<SaleReturn> returns;

  int get total => items.fold(0, (n, i) => n + i.quantity * i.price);
  int get returned => items.fold(0, (n, i) => n + i.returned * i.price);
}

/// The shop's sales, for one user. A sale moves the goods and the money
/// together, and so does a return.
class SaleBook {
  SaleBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _ledger = Ledger(_db, userId: userId, clock: clock),
      _stock = StockBook(_db, userId: userId, clock: clock);

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final Ledger _ledger;
  final StockBook _stock;

  /// The most sales [sales] returns.
  static const limit = 100;

  /// Sells [lines], paid into [accountId], or owed by [customerId]. Sending the
  /// same [id] again changes nothing.
  Future<String> sell(
    List<SaleLine> lines, {
    String accountId = FonkhanaDatabase.drawerId,
    String? customerId,
    String? id,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.salesRecord);
    if (lines.isEmpty || lines.any((l) => l.price < 0 || l.quantity <= 0)) {
      throw const MoneyException(MoneyProblem.notPositive);
    }
    return _ledger.sale(
      lines.fold(0, (n, l) => n + l.quantity * l.price),
      accountId: accountId,
      customerId: customerId,
      note: await _words([
        for (final l in lines) (l.productId, l.pieceId, l.quantity),
      ]),
      id: id,
      after: (sale) async {
        final last = await _db
            .customSelect('SELECT max(number) AS n FROM sales')
            .getSingle();
        final number = (last.read<int?>('n') ?? 0) + 1;
        await _db
            .into(_db.sales)
            .insert(SalesCompanion.insert(id: sale, number: Value(number)));
        for (final l in lines) {
          final taken = await _stock.take(
            l.productId,
            pieceId: l.pieceId,
            quantity: l.quantity,
            operation: sale,
            note: 'فاتورة $number',
          );
          await _db
              .into(_db.saleItems)
              .insert(
                SaleItemsCompanion.insert(
                  saleId: sale,
                  productId: l.productId,
                  pieceId: Value(l.pieceId),
                  name: taken.name,
                  quantity: l.quantity,
                  price: l.price,
                  cost: Value(taken.cost),
                ),
              );
        }
      },
    );
  });

  /// Undoes a sale with every return of it: the goods and the money go back as
  /// they were. The invoice stays in the list as cancelled.
  Future<void> cancel(String saleId) => _db.transaction(() async {
    final sale = (await _load('s.id = ?1', [Variable(saleId)])).firstOrNull;
    if (sale == null) throw const MoneyException(MoneyProblem.notFound);
    for (final r in sale.returns.reversed) {
      if (!r.cancelled) await _ledger.cancel(r.id);
    }
    await _ledger.cancel(saleId);
  });

  /// Corrects a sale: cancels it and sells [lines] in its place, under a new
  /// number. Refused while goods of it are returned, and then nothing changes.
  Future<String> replace(
    String saleId,
    List<SaleLine> lines, {
    String accountId = FonkhanaDatabase.drawerId,
    String? customerId,
  }) => _db.transaction(() async {
    await _ledger.cancel(saleId);
    return sell(lines, accountId: accountId, customerId: customerId);
  });

  /// Takes goods of a sale back at the price they were sold for: [quantities]
  /// by item id. What was sold on credit comes off the debt, and in cash what
  /// is more than the debt. Anything else is paid back from the drawer, or from
  /// where the money went when [toSameAccount].
  Future<String> giveBack(
    String saleId,
    Map<int, int> quantities, {
    bool toSameAccount = false,
    String? id,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.salesRecord);
    if (id != null) {
      final sent = await (_db.select(
        _db.sales,
      )..where((s) => s.id.equals(id))).getSingleOrNull();
      if (sent != null) return id;
    }
    final sale = (await _load('s.id = ?1', [Variable(saleId)])).firstOrNull;
    if (sale == null) throw const MoneyException(MoneyProblem.notFound);
    if (sale.cancelled) {
      throw const MoneyException(MoneyProblem.alreadyCancelled);
    }
    final back = {
      for (final MapEntry(:key, :value) in quantities.entries)
        if (value != 0) key: value,
    };
    if (back.isEmpty) {
      throw const StockException(StockProblem.quantityMissing);
    }
    for (final MapEntry(:key, :value) in back.entries) {
      final item = sale.items.where((i) => i.id == key).firstOrNull;
      if (item == null) throw const StockException(StockProblem.notFound);
      if (value < 0 || value > item.left) {
        throw StockException(StockProblem.notEnough, item: item.name);
      }
    }
    final items = await (_db.select(
      _db.saleItems,
    )..where((i) => i.id.isIn(back.keys))).get();
    final debtor = await _db
        .customSelect(
          'SELECT customer_id FROM money_entries WHERE operation_id = ?1',
          variables: [Variable(saleId)],
        )
        .getSingleOrNull();
    final words = await _words([
      for (final i in items) (i.productId, i.pieceId, back[i.id]!),
    ]);
    return _ledger.saleReturn(
      items.fold(0, (n, i) => n + back[i.id]! * i.price),
      accountId: toSameAccount ? sale.accountId : FonkhanaDatabase.drawerId,
      customerId: debtor?.read('customer_id'),
      note: 'فاتورة ${sale.number}: $words',
      id: id,
      after: (operation) async {
        await _db
            .into(_db.sales)
            .insert(
              SalesCompanion.insert(id: operation, returns: Value(saleId)),
            );
        for (final i in items) {
          await _stock.putBack(
            i.productId,
            pieceId: i.pieceId,
            quantity: back[i.id]!,
            operation: operation,
            note: 'فاتورة ${sale.number}',
          );
          await _db
              .into(_db.saleItems)
              .insert(
                SaleItemsCompanion.insert(
                  saleId: operation,
                  productId: i.productId,
                  pieceId: Value(i.pieceId),
                  name: i.name,
                  quantity: -back[i.id]!,
                  price: i.price,
                  cost: Value(i.cost),
                  returnsItem: Value(i.id),
                ),
              );
        }
      },
    );
  });

  /// The newest sales, at most [limit]. [search] is an invoice's number, or part
  /// of an item's name, a serial, or a customer's name or number.
  Future<List<Sale>> sales({String search = ''}) async {
    await _users.require(userId, Permission.salesView);
    final sees = (await _users.current(userId)).can(Permission.creditView);
    return _load(
      '''
?1 = '' OR s.number = CAST(?1 AS INTEGER) AND ?1 NOT GLOB '*[^0-9]*'
OR EXISTS (SELECT 1 FROM sale_items i
  LEFT JOIN product_pieces x ON x.id = i.piece_id WHERE i.sale_id = s.id
  AND (instr(lower(i.name), ?2) OR instr(ifnull(x.serial, ''), ?1)))
OR ?3 AND (instr(ifnull(c.name, ''), ?4) OR instr(ifnull(c.phone, ''), ?1))''',
      [
        Variable(cleanCode(search)),
        Variable(search.trim().toLowerCase()),
        Variable(sees),
        Variable(search.trim()),
      ],
      first: int.tryParse(cleanCode(search)),
    );
  }

  Stream<List<Sale>> watchSales({String search = ''}) => _db
      .changesOf({
        _db.sales,
        _db.saleItems,
        _db.moneyOperations,
        _db.customers,
        _db.users,
        _db.userPermissions,
      })
      .asyncMap((_) => sales(search: search));

  Future<Sale> sale(String id) async {
    await _users.require(userId, Permission.salesView);
    return (await _load('s.id = ?1', [Variable(id)])).firstOrNull ??
        (throw const MoneyException(MoneyProblem.notFound));
  }

  /// Price less cost of what was sold from [from] up to, not including, [to]. A
  /// return, or a cancellation, takes it back on the day it is made. An item
  /// whose cost was not known counts as no profit.
  Future<int> profit({required DateTime from, required DateTime to}) async {
    await _users.require(userId, Permission.profitView);
    final row = await _db
        .customSelect(
          'SELECT ifnull(sum(i.quantity * (i.price - ifnull(i.cost, i.price)) '
          '* CASE WHEN o.cancels IS NULL THEN 1 ELSE -1 END), 0) AS n '
          'FROM money_operations o '
          'JOIN sale_items i ON i.sale_id = ifnull(o.cancels, o.id) '
          'WHERE o.at >= ?1 AND o.at < ?2',
          variables: [
            Variable(from.millisecondsSinceEpoch),
            Variable(to.millisecondsSinceEpoch),
          ],
        )
        .getSingle();
    return row.read('n');
  }

  /// The one numbered [first] comes before the rest.
  Future<List<Sale>> _load(
    String where,
    List<Variable> values, {
    int? first,
  }) async {
    final sees = (await _users.current(userId)).can(Permission.creditView);
    final rows = await _db
        .customSelect(
          'SELECT s.id, s.number, o.at, u.name AS by_name, '
          'a.id AS account_id, a.name AS account, a.kind, c.name AS customer, '
          'c.phone, EXISTS (SELECT 1 FROM money_operations x '
          'WHERE x.cancels = s.id) AS cancelled FROM sales s '
          'JOIN money_operations o ON o.id = s.id '
          'JOIN users u ON u.id = o.user_id '
          // Gifts alone moved no money; they are shown as cash.
          'LEFT JOIN money_entries e ON e.operation_id = s.id '
          'JOIN accounts a ON a.id = '
          "ifnull(e.account_id, '${FonkhanaDatabase.drawerId}') "
          'LEFT JOIN customers c ON c.id = e.customer_id '
          'WHERE s.number IS NOT NULL AND ($where) '
          'ORDER BY ${first == null ? '' : 's.number = $first DESC, '}'
          's.number DESC LIMIT $limit',
          variables: values,
        )
        .get();
    final ids = [for (final r in rows) r.read<String>('id')];
    final marks = List.filled(ids.length, '?').join(',');
    final items = await _db
        .customSelect(
          'SELECT i.*, x.serial, (SELECT -ifnull(sum(b.quantity), 0) '
          'FROM sale_items b WHERE b.returns_item = i.id AND NOT EXISTS '
          '(SELECT 1 FROM money_operations y WHERE y.cancels = b.sale_id)) '
          'AS returned FROM sale_items i '
          'LEFT JOIN product_pieces x ON x.id = i.piece_id '
          'WHERE i.sale_id IN ($marks) ORDER BY i.id',
          variables: [for (final id in ids) Variable(id)],
        )
        .get();
    final returns = await _db
        .customSelect(
          'SELECT s.id, s.returns, o.at, u.name AS by_name, '
          '(SELECT -sum(i.quantity * i.price) FROM sale_items i '
          'WHERE i.sale_id = s.id) AS total, EXISTS (SELECT 1 '
          'FROM money_operations x WHERE x.cancels = s.id) AS cancelled '
          'FROM sales s JOIN money_operations o ON o.id = s.id '
          'JOIN users u ON u.id = o.user_id '
          'WHERE s.returns IN ($marks) ORDER BY o.rowid',
          variables: [for (final id in ids) Variable(id)],
        )
        .get();
    return [
      for (final r in rows)
        Sale(
          id: r.read('id'),
          number: r.read('number'),
          at: DateTime.fromMillisecondsSinceEpoch(r.read('at')),
          by: r.read('by_name'),
          accountId: r.read('account_id'),
          account: r.read('account'),
          paidBy: AccountKind.values.byName(r.read('kind')),
          customer: sees ? r.read('customer') : null,
          phone: sees ? r.read('phone') : null,
          cancelled: r.read('cancelled'),
          items: [
            for (final i in items)
              if (i.read<String>('sale_id') == r.read<String>('id'))
                SoldItem(
                  id: i.read('id'),
                  name: i.read('name'),
                  serial: i.read('serial'),
                  quantity: i.read('quantity'),
                  returned: i.read('returned'),
                  price: i.read('price'),
                  productId: i.read('product_id'),
                  pieceId: i.read('piece_id'),
                ),
          ],
          returns: [
            for (final b in returns)
              if (b.read<String>('returns') == r.read<String>('id'))
                (
                  id: b.read<String>('id'),
                  at: DateTime.fromMillisecondsSinceEpoch(b.read('at')),
                  by: b.read<String>('by_name'),
                  total: b.read<int>('total'),
                  cancelled: b.read<bool>('cancelled'),
                ),
          ],
        ),
    ];
  }

  /// `iPhone 13 (356001)، كابل × 2`: how the movements name it.
  Future<String> _words(List<(String, String?, int)> goods) async {
    final words = <String>[];
    for (final (productId, pieceId, quantity) in goods) {
      final row = await _db
          .customSelect(
            'SELECT p.name, (SELECT serial FROM product_pieces WHERE id = ?2) '
            'AS serial FROM products p WHERE p.id = ?1',
            variables: [Variable(productId), Variable(pieceId)],
          )
          .getSingleOrNull();
      if (row == null) throw const StockException(StockProblem.notFound);
      final serial = row.read<String?>('serial');
      words.add(
        '${row.read<String>('name')}'
        '${serial == null ? '' : ' ($serial)'}'
        '${quantity == 1 ? '' : ' × $quantity'}',
      );
    }
    return words.join('، ');
  }
}
