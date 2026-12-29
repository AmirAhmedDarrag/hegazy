import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'access.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
import 'money.dart';
import 'users.dart';

/// Why the stock refused something. The screens put it into words.
enum StockProblem {
  nameMissing,
  duplicateName,
  priceMissing,
  costMissing,
  quantityMissing,
  serialMissing,

  /// The same serial was given twice.
  serialRepeated,

  /// Another item in the shop has this barcode or serial.
  codeTaken,
  reasonMissing,
  notFound,
  stopped,

  /// An item with stock left cannot be stopped.
  stockLeft,

  /// The quantity changed after the person looked at it.
  quantityChanged,

  /// Someone else edited the item after the person opened it.
  edited,

  /// The goods are no longer in stock, so they cannot be taken back.
  goodsGone,

  /// Less of it is in stock than was asked for.
  notEnough,
}

class StockException implements Exception {
  const StockException(this.problem, {this.code, this.item});

  final StockProblem problem;

  /// The barcode or serial it is about, and the name of the item that has it.
  final String? code, item;

  @override
  String toString() => 'StockException: ${problem.name} $code $item';
}

/// Goods coming in: [serials] for devices, [quantity] for accessories.
class Arrival {
  const Arrival({
    required this.cost,
    required this.fromDrawer,
    this.quantity = 0,
    this.serials = const [],
  });

  /// What each one was bought at.
  final int cost;

  /// Whether they were paid for from the drawer now.
  final bool fromDrawer;
  final int quantity;
  final List<String> serials;
}

class StockItem {
  const StockItem({
    required this.id,
    required this.section,
    required this.name,
    required this.used,
    required this.barcode,
    required this.price,
    required this.cost,
    required this.active,
    required this.quantity,
  });

  final String id, name;
  final ProductSection section;
  final bool used, active;
  final String? barcode;
  final int price, quantity;

  /// What one was last bought at. Null when unknown, or not for this user.
  final int? cost;
}

/// A device in stock. [cost] is null when it is not for this user.
/// An item as someone saw it when they began to edit it.
typedef SeenItem = ({String name, int price, String? barcode, int? cost});

typedef StockPiece = ({String id, String serial, int? cost});

typedef StockChange = ({
  StockReason reason,
  int quantity,
  DateTime at,
  String by,
  String? serial,
  String? note,

  /// Whether money moved with it.
  bool paid,
});

class StockDetails {
  const StockDetails(this.item, this.pieces, this.history);

  final StockItem item;

  /// The devices in stock.
  final List<StockPiece> pieces;

  /// The newest changes first.
  final List<StockChange> history;
}

/// A barcode or serial as it is stored and compared, however it was typed.
String cleanCode(String typed) =>
    _englishKeys(latinDigits(typed).replaceAll(RegExp(r'\s'), ''))
        .toUpperCase();

/// A scanner presses keys, so while Windows types Arabic the letters of a code
/// come out as the Arabic ones on the same keys. No real code has them: a word
/// is left alone unless it is long and has a digit.
String _englishKeys(String code) {
  if (code.length < 6 ||
      !code.contains(RegExp('[0-9]')) ||
      !code.contains(RegExp(r'[\u0600-\u06FF\[\]{}~]'))) {
    return code;
  }
  final out = StringBuffer();
  for (var i = 0; i < code.length; i++) {
    final two = i + 1 < code.length
        ? _arabicKeys[code.substring(i, i + 2)]
        : null;
    if (two != null) i++;
    out.write(two ?? _arabicKeys[code[i]] ?? code[i]);
  }
  return out.toString();
}

/// The Arabic (101) keyboard of Windows, alone and with Shift.
const _arabicKeys = {
  'ض': 'q', 'ص': 'w', 'ث': 'e', 'ق': 'r', 'ف': 't', 'غ': 'y', 'ع': 'u', //
  'ه': 'i', 'خ': 'o', 'ح': 'p', 'ش': 'a', 'س': 's', 'ي': 'd', 'ب': 'f',
  'ل': 'g', 'ا': 'h', 'ت': 'j', 'ن': 'k', 'م': 'l', 'ئ': 'z', 'ء': 'x',
  'ؤ': 'c', 'ر': 'v', 'لا': 'b', 'ى': 'n', 'ة': 'm', 'و': ',', 'ز': '.',
  'ظ': '/', '\u064E': 'Q', '\u064B': 'W', '\u064F': 'E', '\u064C': 'R',
  'لإ': 'T', 'إ': 'Y', '‘': 'U', '÷': 'I', '×': 'O', '؛': 'P',
  '\u0650': 'A', '\u064D': 'S', ']': 'D', '[': 'F', 'لأ': 'G', 'أ': 'H',
  'ـ': 'J', '،': 'K', '/': 'L', '~': 'Z', '\u0652': 'X', '{': 'C', '}': 'V',
  'لآ': 'B', 'آ': 'N', '’': 'M',
};

/// An EAN-13 for [number] in a [range] kept for use inside a shop: 20 to 29.
/// Digits alone, since a scanner types letters by the keyboard's language.
String shopBarcode(String range, int number) {
  final body = '$range${'$number'.padLeft(10, '0')}';
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += int.parse(body[i]) * (i.isEven ? 1 : 3);
  }
  return '$body${(10 - sum % 10) % 10}';
}

/// The shop's goods, for one user. Quantities are sums of movements, which are
/// never changed, as money is.
class StockBook {
  StockBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _ledger = Ledger(_db, userId: userId, clock: clock),
      _clock = clock ?? DateTime.now;

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final Ledger _ledger;
  final DateTime Function() _clock;

  /// Items --------------------------------------------------------------------

  /// Adds an item, with the [first] goods of it when there are any.
  Future<String> add({
    required ProductSection section,
    required String name,
    required int price,
    bool used = false,
    String? barcode,
    int? cost,
    Arrival? first,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.productsRecord);
    final id = const Uuid().v4();
    final second = used && section == ProductSection.device;
    await _db
        .into(_db.products)
        .insert(
          ProductsCompanion.insert(
            id: id,
            section: section,
            name: await _name(name, section, used: second),
            used: Value(second),
            barcode: Value(await _barcode(barcode)),
            price: _price(price),
            cost: Value(_cost(cost)),
          ),
        );
    await _db.note(userId, UserAction.itemAdded, name.trim(), at: _clock());
    if (first != null) await _receive(id, first);
    return id;
  });

  /// Corrects an item. A null [cost] leaves the stored one. A change made
  /// since [seen] is not undone.
  Future<void> edit(
    String id, {
    required String name,
    required int price,
    String? barcode,
    int? cost,
    SeenItem? seen,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.productsRecord);
    if (cost != null) await _users.require(userId, Permission.costsView);
    final product = await _product(id);
    if (seen != null &&
        (seen.name != product.name ||
            seen.price != product.price ||
            seen.barcode != product.barcode ||
            cost != null && seen.cost != product.cost)) {
      throw const StockException(StockProblem.edited);
    }
    await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
      ProductsCompanion(
        name: Value(
          await _name(name, product.section, used: product.used, except: id),
        ),
        price: Value(_price(price)),
        barcode: Value(await _barcode(barcode, except: id)),
        cost: cost == null ? const Value.absent() : Value(_cost(cost)),
      ),
    );
    await _db.note(userId, UserAction.itemEdited, name.trim(), at: _clock());
  });

  /// A stopped item keeps its history and leaves the lists.
  Future<void> setActive(String id, {required bool active}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.productsRecord);
        final product = await _product(id);
        if (!active && await _quantity(_db, productId: id) != 0) {
          throw const StockException(StockProblem.stockLeft);
        }
        await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
          ProductsCompanion(active: Value(active)),
        );
        await _db.note(
          userId,
          active ? UserAction.itemResumed : UserAction.itemStopped,
          product.name,
          at: _clock(),
        );
      });

  /// Takes an item away, with what is left of it. Sales of it keep its name,
  /// and its barcode is free for another. Money paid for the goods stays paid.
  Future<void> delete(String id) => _db.transaction(() async {
    await _users.require(userId, Permission.productsRecord);
    await _users.require(userId, Permission.cancel);
    final product = await _product(id);
    await _db.note(userId, UserAction.itemDeleted, product.name, at: _clock());
    final moved =
        await (_db.select(_db.stockMovements)
              ..where((m) => m.productId.equals(id))
              ..limit(1))
            .get();
    if (moved.isEmpty) {
      await (_db.delete(_db.products)..where((p) => p.id.equals(id))).go();
      return;
    }
    const why = 'الصنف اتمسح';
    if (product.section == ProductSection.device) {
      for (final piece in (await details(id)).pieces) {
        await _move(id, -1, StockReason.correction, piece: piece.id, note: why);
      }
    } else if (await _quantity(_db, productId: id) case final left
        when left != 0) {
      await _move(id, -left, StockReason.correction, note: why);
    }
    await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
      const ProductsCompanion(
        active: Value(false),
        deleted: Value(true),
        barcode: Value(null),
      ),
    );
  });

  /// A barcode nothing has, for goods that came without one: an EAN-13 in the
  /// range kept for use inside a shop.
  Future<String> newBarcode() async {
    await _users.require(userId, Permission.productsRecord);
    final last = await _db
        .customSelect(
          'SELECT max(substr(barcode, 3, 10)) AS n FROM products '
          "WHERE length(barcode) = 13 AND barcode GLOB '20*' "
          "AND barcode NOT GLOB '*[^0-9]*'",
        )
        .getSingle();
    var next = int.parse(last.read<String?>('n') ?? '0');
    while (true) {
      next = (next + 1) % 10000000000;
      final code = shopBarcode('20', next);
      if (await _holder(_db, code) == null) return code;
    }
  }

  /// Goods --------------------------------------------------------------------

  Future<void> receive(String id, Arrival goods) => _db.transaction(() async {
    await _users.require(userId, Permission.productsRecord);
    await _receive(id, goods);
  });

  Future<void> _receive(String id, Arrival goods) async {
    final product = await _product(id);
    if (!product.active) throw const StockException(StockProblem.stopped);
    final cost = _cost(goods.cost)!;
    final serials = [
      if (product.section == ProductSection.device)
        for (final s in goods.serials)
          if (cleanCode(s) case final clean when clean.isNotEmpty) clean,
    ];
    if (product.section == ProductSection.device) {
      if (serials.isEmpty) {
        throw const StockException(StockProblem.serialMissing);
      }
      final seen = <String>{};
      for (final s in serials) {
        if (!seen.add(s)) {
          throw StockException(StockProblem.serialRepeated, code: s);
        }
        await _free(_db, s);
      }
    } else if (goods.quantity <= 0) {
      throw const StockException(StockProblem.quantityMissing);
    }
    final count = serials.isEmpty ? goods.quantity : serials.length;
    String? operation;
    if (goods.fromDrawer) {
      if (cost == 0) throw const StockException(StockProblem.costMissing);
      operation = await _ledger.goodsPurchase(
        cost * count,
        note: '${product.name} × $count',
      );
    }
    if (serials.isEmpty) {
      await _move(
        id,
        count,
        StockReason.received,
        operation: operation,
        cost: (cost, product.cost),
      );
    }
    for (final serial in serials) {
      final piece = const Uuid().v4();
      await _db
          .into(_db.productPieces)
          .insert(
            ProductPiecesCompanion.insert(
              id: piece,
              productId: id,
              serial: serial,
              cost: cost,
            ),
          );
      await _move(
        id,
        1,
        StockReason.received,
        piece: piece,
        operation: operation,
        cost: (cost, product.cost),
      );
    }
    await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
      ProductsCompanion(cost: Value(cost)),
    );
  }

  /// Brings an accessory to what is really on the shelf. [seen] is the quantity
  /// the person was looking at.
  Future<void> correct(
    String id, {
    required int seen,
    required int counted,
    required String reason,
  }) => _db.transaction(() async {
    await _users.require(userId, Permission.productsRecord);
    final product = await _product(id);
    if (product.section != ProductSection.accessory || counted < 0) {
      throw const StockException(StockProblem.quantityMissing);
    }
    final now = await _quantity(_db, productId: id);
    if (now != seen) throw const StockException(StockProblem.quantityChanged);
    if (counted == now) return;
    await _move(id, counted - now, StockReason.correction, note: _why(reason));
  });

  /// Takes out a device that is not really there.
  Future<void> removePiece(String pieceId, {required String reason}) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.productsRecord);
        final piece = await _pieceInStock(pieceId);
        await _move(
          piece.productId,
          -1,
          StockReason.correction,
          piece: pieceId,
          note: _why(reason),
        );
      });

  Future<void> setSerial(String pieceId, String serial) =>
      _db.transaction(() async {
        await _users.require(userId, Permission.productsRecord);
        final piece = await _pieceInStock(pieceId);
        final clean = cleanCode(serial);
        if (clean.isEmpty) {
          throw const StockException(StockProblem.serialMissing);
        }
        if (clean == piece.serial) return;
        await _free(_db, clean);
        await (_db.update(_db.productPieces)
              ..where((p) => p.id.equals(pieceId)))
            .write(ProductPiecesCompanion(serial: Value(clean)));
        await _db.note(
          userId,
          UserAction.itemEdited,
          '${(await _product(piece.productId)).name} ($clean)',
          at: _clock(),
        );
      });

  /// Takes goods out for a sale, and gives what they are called and what one
  /// cost. [SaleBook] calls it in its own transaction.
  Future<({String name, int? cost})> take(
    String id, {
    required int quantity,
    required String operation,
    required String note,
    String? pieceId,
  }) async {
    await _users.require(userId, Permission.salesRecord);
    final product = await _product(id);
    if (!product.active) throw const StockException(StockProblem.stopped);
    var cost = product.cost;
    if (product.section == ProductSection.device) {
      if (pieceId == null) {
        throw const StockException(StockProblem.serialMissing);
      }
      final piece = await _pieceInStock(pieceId);
      if (piece.productId != id || quantity != 1) {
        throw const StockException(StockProblem.notFound);
      }
      cost = piece.cost;
    } else if (pieceId != null || quantity <= 0) {
      throw const StockException(StockProblem.quantityMissing);
    }
    if (await _quantity(_db, productId: id) < quantity) {
      throw StockException(StockProblem.notEnough, item: product.name);
    }
    await _move(
      id,
      -quantity,
      StockReason.sold,
      piece: pieceId,
      operation: operation,
      note: note,
    );
    return (name: product.name, cost: cost);
  }

  /// Puts sold goods back on the shelf. [SaleBook] calls it in its own
  /// transaction.
  Future<void> putBack(
    String id, {
    required int quantity,
    required String operation,
    required String note,
    String? pieceId,
  }) async {
    await _users.require(userId, Permission.salesRecord);
    await _comeBack(_db, id, pieceId);
    await _move(
      id,
      quantity,
      StockReason.returned,
      piece: pieceId,
      operation: operation,
      note: note,
    );
  }

  /// Before sold goods come in again. A phone may have been bought back since,
  /// and be in stock already; and the item may have been stopped.
  static Future<void> _comeBack(
    FonkhanaDatabase db,
    String productId,
    String? pieceId,
  ) async {
    if (pieceId != null) {
      final piece = await (db.select(
        db.productPieces,
      )..where((p) => p.id.equals(pieceId))).getSingle();
      await _free(db, piece.serial);
    }
    await (db.update(db.products)..where((p) => p.id.equals(productId))).write(
      const ProductsCompanion(active: Value(true), deleted: Value(false)),
    );
  }

  /// Takes back what moved with [operationId], for the cancellation [by].
  /// [Ledger.cancel] calls it in its own transaction.
  static Future<void> undo(
    FonkhanaDatabase db,
    String operationId, {
    required String by,
  }) async {
    final moved = await (db.select(
      db.stockMovements,
    )..where((m) => m.operationId.equals(operationId))).get();
    if (moved.isEmpty) return;
    final cancellation = await (db.select(
      db.moneyOperations,
    )..where((o) => o.id.equals(by))).getSingle();
    for (final m in moved) {
      if (m.quantity < 0) {
        await _comeBack(db, m.productId, m.pieceId);
      } else {
        final left = await _quantity(
          db,
          productId: m.productId,
          pieceId: m.pieceId,
        );
        if (left < m.quantity) {
          throw const StockException(StockProblem.goodsGone);
        }
      }
      await db
          .into(db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              productId: m.productId,
              pieceId: Value(m.pieceId),
              quantity: -m.quantity,
              reason: StockReason.cancellation,
              operationId: Value(by),
              at: cancellation.at,
              userId: cancellation.userId,
            ),
          );
    }
    // A purchase recorded by mistake leaves no cost behind, unless another one
    // or a correction came after it.
    final came = moved.first;
    if (came.cost != null) {
      await (db.update(db.products)..where(
            (p) =>
                p.id.equals(came.productId) & p.cost.equalsNullable(came.cost),
          ))
          .write(ProductsCompanion(cost: Value(came.costBefore)));
    }
  }

  /// Looking ------------------------------------------------------------------

  /// The items whose name, barcode or serial in stock holds [search], by name.
  Future<List<StockItem>> items({
    ProductSection? section,
    bool? used,
    bool active = true,
    String search = '',
  }) async {
    await _mayLook();
    return _items(
      '''
NOT p.deleted AND p.active = ?1 AND (?2 IS NULL OR p.section = ?2) AND (?3 IS NULL OR p.used = ?3)
AND (?4 = '' OR instr(lower(p.name), ?4) OR (?5 <> '' AND (
  instr(ifnull(p.barcode, ''), ?5) OR EXISTS (
    SELECT 1 FROM product_pieces x WHERE x.product_id = p.id
    AND instr(x.serial, ?5) AND $_inStock))))''',
      [
        Variable(active),
        Variable(section?.name),
        Variable(used),
        Variable(search.trim().toLowerCase()),
        Variable(cleanCode(search)),
      ],
    );
  }

  Stream<List<StockItem>> watchItems({
    ProductSection? section,
    bool? used,
    bool active = true,
    String search = '',
  }) => _changes.asyncMap(
    (_) => items(section: section, used: used, active: active, search: search),
  );

  /// What a scanner read: the item with this barcode, or the device in stock
  /// with this serial. Null when nothing has it.
  Future<({String itemId, String? pieceId})?> find(String code) async {
    await _mayLook();
    final holder = await _holder(_db, cleanCode(code));
    return holder == null
        ? null
        : (itemId: holder.productId, pieceId: holder.pieceId);
  }

  Future<StockDetails> details(String id) async {
    await _mayLook();
    final item = (await _items('NOT p.deleted AND p.id = ?1', [
      Variable(id),
    ])).firstOrNull;
    if (item == null) throw const StockException(StockProblem.notFound);
    final sees = (await _users.current(userId)).can(Permission.costsView);
    final pieces = await _db
        .customSelect(
          'SELECT x.id, x.serial, x.cost FROM product_pieces x '
          'WHERE x.product_id = ?1 AND $_inStock ORDER BY x.rowid',
          variables: [Variable(id)],
        )
        .get();
    final history = await _db
        .customSelect(
          'SELECT m.*, u.name AS by_name, x.serial FROM stock_movements m '
          'JOIN users u ON u.id = m.user_id '
          'LEFT JOIN product_pieces x ON x.id = m.piece_id '
          'WHERE m.product_id = ?1 ORDER BY m.id DESC LIMIT 50',
          variables: [Variable(id)],
        )
        .get();
    return StockDetails(
      item,
      [
        for (final r in pieces)
          (
            id: r.read<String>('id'),
            serial: r.read<String>('serial'),
            cost: sees ? r.read<int>('cost') : null,
          ),
      ],
      [
        for (final r in history)
          (
            reason: StockReason.values.byName(r.read('reason')),
            quantity: r.read<int>('quantity'),
            at: DateTime.fromMillisecondsSinceEpoch(r.read('at')),
            by: r.read<String>('by_name'),
            serial: r.read<String?>('serial'),
            note: r.read<String?>('note'),
            paid: r.read<String?>('operation_id') != null,
          ),
      ],
    );
  }

  Stream<StockDetails> watchDetails(String id) =>
      _changes.asyncMap((_) => details(id));

  /// Parts --------------------------------------------------------------------

  /// Who sells has to find what to sell, whether or not the section is theirs.
  Future<void> _mayLook() async {
    if ((await _users.current(userId)).can(Permission.salesRecord)) return;
    await _users.require(userId, Permission.productsView);
  }

  /// Whether the piece `x` is in stock.
  static const _inStock =
      '(SELECT ifnull(sum(s.quantity), 0) FROM stock_movements s '
      'WHERE s.piece_id = x.id) > 0';

  Future<List<StockItem>> _items(String where, List<Variable> values) async {
    final sees = (await _users.current(userId)).can(Permission.costsView);
    final rows = await _db
        .customSelect(
          'SELECT p.*, (SELECT ifnull(sum(m.quantity), 0) '
          'FROM stock_movements m WHERE m.product_id = p.id) AS quantity '
          'FROM products p WHERE $where ORDER BY p.name, p.rowid',
          variables: values,
        )
        .get();
    return [
      for (final r in rows)
        StockItem(
          id: r.read('id'),
          section: ProductSection.values.byName(r.read('section')),
          name: r.read('name'),
          used: r.read('used'),
          barcode: r.read('barcode'),
          price: r.read('price'),
          cost: sees ? r.read('cost') : null,
          active: r.read('active'),
          quantity: r.read('quantity'),
        ),
    ];
  }

  static Future<int> _quantity(
    FonkhanaDatabase db, {
    required String productId,
    String? pieceId,
  }) async =>
      (await db
              .customSelect(
                'SELECT ifnull(sum(quantity), 0) AS n FROM stock_movements '
                'WHERE product_id = ?1 AND (?2 IS NULL OR piece_id = ?2)',
                variables: [Variable(productId), Variable(pieceId)],
              )
              .getSingle())
          .read('n');

  Future<void> _move(
    String product,
    int quantity,
    StockReason reason, {
    String? piece,
    String? operation,
    String? note,
    // What it came at, and what the item cost before.
    (int, int?)? cost,
  }) => _db
      .into(_db.stockMovements)
      .insert(
        StockMovementsCompanion.insert(
          productId: product,
          pieceId: Value(piece),
          quantity: quantity,
          reason: reason,
          operationId: Value(operation),
          at: _clock().millisecondsSinceEpoch,
          userId: userId,
          note: Value(note),
          cost: Value(cost?.$1),
          costBefore: Value(cost?.$2),
        ),
      );

  Future<Product> _product(String id) async =>
      await (_db.select(
        _db.products,
      )..where((p) => p.id.equals(id) & p.deleted.not())).getSingleOrNull() ??
      (throw const StockException(StockProblem.notFound));

  Future<ProductPiece> _pieceInStock(String id) async {
    final piece = await (_db.select(
      _db.productPieces,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (piece == null ||
        await _quantity(_db, productId: piece.productId, pieceId: id) <= 0) {
      throw const StockException(StockProblem.goodsGone);
    }
    return piece;
  }

  /// Who has [code], as a barcode or as the serial of a device in stock.
  static Future<({String productId, String? pieceId, String name})?> _holder(
    FonkhanaDatabase db,
    String code,
  ) async {
    if (code.isEmpty) return null;
    final row = await db
        .customSelect(
          'SELECT p.id, p.name, NULL AS piece FROM products p '
          'WHERE p.barcode = ?1 UNION ALL '
          'SELECT p.id, p.name, x.id FROM product_pieces x '
          'JOIN products p ON p.id = x.product_id '
          'WHERE x.serial = ?1 AND $_inStock LIMIT 1',
          variables: [Variable(code)],
        )
        .getSingleOrNull();
    return row == null
        ? null
        : (
            productId: row.read<String>('id'),
            pieceId: row.read<String?>('piece'),
            name: row.read<String>('name'),
          );
  }

  /// One scan must never mean two things, so barcodes and serials share one
  /// space.
  static Future<void> _free(FonkhanaDatabase db, String code) async {
    if (await _holder(db, code) case final holder?) {
      throw StockException(
        StockProblem.codeTaken,
        code: code,
        item: holder.name,
      );
    }
  }

  Future<String?> _barcode(String? typed, {String? except}) async {
    final code = cleanCode(typed ?? '');
    if (code.isEmpty) return null;
    if (except != null && (await _product(except)).barcode == code) return code;
    await _free(_db, code);
    return code;
  }

  /// Used devices may share a name: each is sold at its own price.
  Future<String> _name(
    String typed,
    ProductSection section, {
    required bool used,
    String? except,
  }) async {
    final name = typed.trim();
    if (name.isEmpty) throw const StockException(StockProblem.nameMissing);
    if (used) return name;
    final same = await _db
        .customSelect(
          'SELECT 1 FROM products WHERE lower(name) = lower(?1) '
          'AND section = ?2 AND NOT used AND NOT deleted AND id <> ?3',
          variables: [
            Variable(name),
            Variable(section.name),
            Variable(except ?? ''),
          ],
        )
        .get();
    if (same.isNotEmpty) {
      throw const StockException(StockProblem.duplicateName);
    }
    return name;
  }

  int _price(int price) =>
      price > 0 ? price : throw const StockException(StockProblem.priceMissing);

  int? _cost(int? cost) => cost == null || cost >= 0
      ? cost
      : throw const StockException(StockProblem.costMissing);

  String _why(String reason) => reason.trim().isEmpty
      ? throw const StockException(StockProblem.reasonMissing)
      : reason.trim();

  Stream<void> get _changes => _db.changesOf({
    _db.products,
    _db.productPieces,
    _db.stockMovements,
    _db.users,
    _db.userPermissions,
  });
}
