import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import 'access.dart';
import 'kinds.dart';

part 'database.g.dart';

class Users extends Table {
  TextColumn get id => text()();

  /// Lower case.
  TextColumn get username => text().unique()();
  TextColumn get name => text()();
  TextColumn get passwordHash => text()();
  BoolColumn get isAdmin => boolean().withDefault(const Constant(false))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Out of every list. What was recorded with it keeps its name.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class UserPermissions extends Table {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get permission => textEnum<Permission>()();

  @override
  Set<Column> get primaryKey => {userId, permission};
}

/// Every amount is a whole number of piasters.
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<AccountKind>()();
  TextColumn get name => text().unique()();

  /// The number of a Vodafone Cash line, or of an agent.
  TextColumn get phone => text().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Out of every list. What was recorded with it keeps its name.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();

  /// Out of every list. What was recorded with it keeps its name.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'operations_by_time', columns: {#at})
class MoneyOperations extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<OperationKind>()();

  /// Milliseconds since 1970, UTC.
  IntColumn get at => integer()();

  /// Who recorded it.
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get note => text().nullable()();

  /// The operation this one undoes. Unique, so nothing is undone twice.
  TextColumn get cancels =>
      text().nullable().unique().references(MoneyOperations, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'entries_by_account', columns: {#accountId})
@TableIndex(name: 'entries_sum', columns: {#accountId, #amount})
@TableIndex(name: 'entries_owed', columns: {#customerId, #amount})
@TableIndex(name: 'entries_by_operation', columns: {#operationId})
class MoneyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operationId => text().references(MoneyOperations, #id)();
  TextColumn get accountId => text().references(Accounts, #id)();

  /// Who owes it, on the credit account only.
  TextColumn get customerId => text().nullable().references(Customers, #id)();

  /// Positive when money comes into the account.
  IntColumn get amount => integer()();

  @override
  List<String> get customConstraints => ['CHECK (amount <> 0)'];
}

/// One closing: everything recorded since the one before it.
class DayClosings extends Table {
  TextColumn get id => text()();
  IntColumn get at => integer()();
  TextColumn get userId => text().references(Users, #id)();

  /// The last money entry of the day. Entries are numbered as they are written,
  /// so a wrong clock cannot move an operation to another day.
  IntColumn get throughEntry => integer().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

class DayClosingLines extends Table {
  TextColumn get closingId => text().references(DayClosings, #id)();
  TextColumn get accountId => text().references(Accounts, #id)();
  IntColumn get opened => integer()();
  IntColumn get moneyIn => integer()();
  IntColumn get moneyOut => integer()();

  /// What was really there; null when nobody counted it.
  IntColumn get counted => integer().nullable()();

  @override
  Set<Column> get primaryKey => {closingId, accountId};
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get section => textEnum<ProductSection>()();
  TextColumn get name => text()();

  /// A used device. Each may be an item of its own, at its own price.
  BoolColumn get used => boolean().withDefault(const Constant(false))();
  TextColumn get barcode => text().nullable().unique()();

  /// What one was last bought at; null until it is known.
  IntColumn get cost => integer().nullable()();
  IntColumn get price => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Out of every list. What was recorded with it keeps its name.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One device. Whether it is in stock is the sum of its movements.
@TableIndex(name: 'pieces_by_serial', columns: {#serial})
@TableIndex(name: 'pieces_by_product', columns: {#productId})
class ProductPieces extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();

  /// Not unique: a phone that was sold may be bought back. No two in stock
  /// share one.
  TextColumn get serial => text()();
  IntColumn get cost => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'stock_by_product', columns: {#productId})
@TableIndex(name: 'stock_by_piece', columns: {#pieceId})
@TableIndex(name: 'stock_by_operation', columns: {#operationId})
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get pieceId => text().nullable().references(ProductPieces, #id)();

  /// Positive when goods come in.
  IntColumn get quantity => integer()();
  TextColumn get reason => textEnum<StockReason>()();

  /// The money that moved with it, if any did.
  TextColumn get operationId =>
      text().nullable().references(MoneyOperations, #id)();
  IntColumn get at => integer()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get note => text().nullable()();

  /// What one was bought at when goods came in, and what the item cost before
  /// that, for taking a mistake back.
  IntColumn get cost => integer().nullable()();
  IntColumn get costBefore => integer().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (quantity <> 0)',
    'CHECK (piece_id IS NULL OR abs(quantity) = 1)',
  ];
}

/// One sale, or one return of goods from [returns]. Its id is that of the money
/// operation.
@DataClassName('SaleRow')
class Sales extends Table {
  TextColumn get id => text().references(MoneyOperations, #id)();

  /// The invoice's number, from 1. A return has none.
  IntColumn get number => integer().nullable().unique()();
  TextColumn get returns => text().nullable().references(Sales, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

/// What was sold, as it was then: a later change to the item changes no sale.
@TableIndex(name: 'sale_items_by_sale', columns: {#saleId})
@TableIndex(name: 'sale_items_by_return', columns: {#returnsItem})
class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get pieceId => text().nullable().references(ProductPieces, #id)();
  TextColumn get name => text()();

  /// Below zero in a return.
  IntColumn get quantity => integer()();

  /// Of each one. The cost is null when it was not known.
  IntColumn get price => integer()();
  IntColumn get cost => integer().nullable()();

  /// In a return, the item it takes from.
  IntColumn get returnsItem =>
      integer().nullable().references(SaleItems, #id)();
}

@DataClassName('RepairRow')
class Repairs extends Table {
  TextColumn get id => text()();

  /// From 1. The barcode on the sticker is made from it.
  IntColumn get number => integer().unique()();
  TextColumn get customer => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get device => text()();
  TextColumn get fault => text()();

  /// What was agreed on; null until it is.
  IntColumn get cost => integer().nullable()();
  TextColumn get status => textEnum<RepairStatus>()();

  /// Out of every list. What was recorded with it keeps its name.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Which money operations belong to a repair. What was paid is their sum.
@TableIndex(name: 'repair_payments_by_repair', columns: {#repairId})
class RepairPayments extends Table {
  TextColumn get operationId => text().references(MoneyOperations, #id)();
  TextColumn get repairId => text().references(Repairs, #id)();

  @override
  Set<Column> get primaryKey => {operationId};
}

@TableIndex(name: 'repair_events_by_repair', columns: {#repairId})
@DataClassName('RepairEventRow')
class RepairEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get repairId => text().references(Repairs, #id)();
  TextColumn get event => textEnum<RepairEvent>()();
  IntColumn get at => integer()();
  TextColumn get userId => text().references(Users, #id)();

  /// What was agreed on after it.
  IntColumn get cost => integer().nullable()();
}

/// What each user did beside money and goods, for the report on them.
@TableIndex(name: 'user_actions_by_user', columns: {#userId, #at})
@DataClassName('UserActionRow')
class UserActions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text().references(Users, #id)();
  IntColumn get at => integer()();
  TextColumn get action => textEnum<UserAction>()();

  /// The name of what it was done to, as it was then.
  TextColumn get subject => text()();
}

/// What the admin set, by name.
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// The phones that were paired with this computer. A cancelled one is gone.
@DataClassName('Phone')
class Phones extends Table {
  TextColumn get id => text()();

  /// What it is, as it named itself.
  TextColumn get name => text()();

  /// SHA-256 of what only the phone knows.
  TextColumn get secretHash => text()();

  /// Who is signed in on it.
  TextColumn get userId => text().nullable().references(Users, #id)();

  /// The shop owner's: it sees everything and records nothing.
  BoolColumn get owner => boolean().withDefault(const Constant(false))();
  IntColumn get pairedAt => integer()();
  IntColumn get seenAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What phones asked to record, and the answer each was given. It is written
/// with the operation itself, so a request sent twice is done once.
@TableIndex(name: 'phone_requests_by_time', columns: {#at})
class PhoneRequests extends Table {
  TextColumn get id => text()();

  /// Not a reference: it outlives a cancelled phone.
  TextColumn get phoneId => text()();
  IntColumn get at => integer()();

  /// JSON.
  TextColumn get answer => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Users,
    UserPermissions,
    Accounts,
    Customers,
    MoneyOperations,
    MoneyEntries,
    DayClosings,
    DayClosingLines,
    Products,
    ProductPieces,
    StockMovements,
    Sales,
    SaleItems,
    Repairs,
    RepairPayments,
    RepairEvents,
    UserActions,
    Settings,
    Phones,
    PhoneRequests,
  ],
)
class FonkhanaDatabase extends _$FonkhanaDatabase {
  FonkhanaDatabase(super.executor);

  FonkhanaDatabase.open(File file)
    : super(
        // On its own isolate: a long report must not hold the screen.
        onItsOwn
            ? NativeDatabase.createInBackground(file, setup: _setUp)
            : NativeDatabase(file, setup: _setUp),
      );

  static void _setUp(Database db) => db.execute('PRAGMA journal_mode = WAL');

  /// Widget tests, whose time stands still, keep it on their own isolate.
  static var onItsOwn = true;

  static const version = 10;

  static const drawerId = 'drawer';
  static const instapayId = 'instapay';
  static const creditId = 'credit';

  /// An event now, and after every change to [tables].
  ///
  /// Drift shares one stream between equal queries whatever tables each was
  /// asked to follow, so the query names them.
  Stream<void> changesOf(Set<TableInfo<Table, Object?>> tables) {
    final names = [for (final t in tables) t.actualTableName]..sort();
    return customSelect(
      "SELECT '${names.join(',')}'",
      readsFrom: tables,
    ).watch();
  }

  /// Remembers that [userId] did [action] to [subject]. The same again at once,
  /// as when permissions are ticked one by one, is one.
  Future<void> note(
    String userId,
    UserAction action,
    String subject, {
    DateTime? at,
  }) async {
    final now = (at ?? DateTime.now()).millisecondsSinceEpoch;
    final last =
        await (select(userActions)
              ..where((a) => a.userId.equals(userId))
              ..orderBy([(a) => OrderingTerm.desc(a.id)])
              ..limit(1))
            .getSingleOrNull();
    if (last != null &&
        last.action == action &&
        last.subject == subject &&
        now - last.at < const Duration(minutes: 5).inMilliseconds) {
      return;
    }
    await into(userActions).insert(
      UserActionsCompanion.insert(
        userId: userId,
        at: now,
        action: action,
        subject: subject,
      ),
    );
  }

  var _written = 0;
  late final _writing = tableUpdates(
    TableUpdateQuery.onAllTables([
      for (final t in allTables)
        // Written whenever a phone comes by; nothing of the shop changed.
        if (t != phones && t != phoneRequests) t,
    ]),
  ).listen((_) => _written++);

  /// Grows whenever something of the shop was written, from the first time it
  /// is asked.
  int get changes {
    _writing;
    return _written;
  }

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // How much each table holds, so a year of work is still searched by the
      // right index.
      await customStatement('PRAGMA analysis_limit = 1000');
      await customStatement('ANALYZE');
    },
    onUpgrade: (m, from, _) async {
      if (from < 2) {
        // An agent was tied to one machine.
        await m.alterTable(
          TableMigration(accounts, newColumns: [accounts.deleted]),
        );
        await m.createTable(dayClosings);
        await m.createTable(dayClosingLines);
        await _neverChange(['day_closings', 'day_closing_lines']);
      }
      if (from < 3) {
        await m.createTable(products);
        await m.createTable(productPieces);
        await m.createTable(stockMovements);
        for (final index in [
          piecesBySerial,
          piecesByProduct,
          stockByProduct,
          stockByPiece,
          stockByOperation,
        ]) {
          await m.createIndex(index);
        }
        await _neverChange(['stock_movements']);
      }
      if (from < 4) {
        await m.createTable(sales);
        await m.createTable(saleItems);
        await m.createIndex(saleItemsBySale);
        await m.createIndex(saleItemsByReturn);
        await _neverChange(['sales', 'sale_items']);
      }
      if (from < 5) {
        await m.createTable(repairs);
        await m.createTable(repairPayments);
        await m.createTable(repairEvents);
        await m.createIndex(repairPaymentsByRepair);
        await m.createIndex(repairEventsByRepair);
        await _neverChange(['repair_payments', 'repair_events']);
      }
      if (from < 6) await m.createTable(settings);
      if (from < 7) {
        await m.createTable(phones);
        await m.createTable(phoneRequests);
        await m.createIndex(phoneRequestsByTime);
      }
      // Before 7 the table was just made with it.
      if (from == 7) await m.addColumn(phones, phones.owner);
      if (from < 9) {
        await m.createIndex(entriesSum);
        await m.createIndex(entriesOwed);
        await m.createIndex(operationsByTime);
        // Before 3 the table was just made with them.
        if (from >= 3) {
          await m.addColumn(stockMovements, stockMovements.cost);
          await m.addColumn(stockMovements, stockMovements.costBefore);
        }
      }
      if (from < 10) {
        await m.addColumn(users, users.deleted);
        await m.addColumn(customers, customers.deleted);
        // The others were just made with it.
        if (from >= 2) await m.addColumn(accounts, accounts.deleted);
        if (from >= 3) await m.addColumn(products, products.deleted);
        if (from >= 5) await m.addColumn(repairs, repairs.deleted);
        await m.createTable(userActions);
        await m.createIndex(userActionsByUser);
      }
    },
    onCreate: (m) async {
      await m.createAll();
      // A mistake is undone by another operation, never by changing history.
      await _neverChange(['money_operations', 'money_entries']);
      await _neverChange(['day_closings', 'day_closing_lines']);
      await _neverChange(['stock_movements']);
      await _neverChange(['sales', 'sale_items']);
      await _neverChange(['repair_payments', 'repair_events']);
      await batch(
        (b) => b.insertAll(accounts, [
          AccountsCompanion.insert(
            id: drawerId,
            kind: AccountKind.drawer,
            name: 'الدرج',
          ),
          AccountsCompanion.insert(
            id: instapayId,
            kind: AccountKind.instapay,
            name: 'إنستا باي',
          ),
          AccountsCompanion.insert(
            id: creditId,
            kind: AccountKind.credit,
            name: 'الآجل',
          ),
        ]),
      );
    },
  );

  Future<void> _neverChange(List<String> tables) async {
    for (final table in tables) {
      for (final change in ['UPDATE', 'DELETE']) {
        await customStatement(
          'CREATE TRIGGER ${table}_no_${change.toLowerCase()} '
          'BEFORE $change ON $table '
          "BEGIN SELECT RAISE(ABORT, 'the ledger only grows'); END",
        );
      }
    }
  }
}
