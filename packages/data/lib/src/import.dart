import 'package:drift/drift.dart';

import 'accounts.dart';
import 'database.dart';
import 'kinds.dart';
import 'ledger.dart';
import 'money_error.dart';
import 'repairs.dart';
import 'stock.dart';
import 'users.dart';

/// Something the shop already has, to be brought in all at once.
sealed class ImportLine {
  const ImportLine();
}

class ImportItem extends ImportLine {
  const ImportItem({
    required this.section,
    required this.name,
    required this.price,
    this.used = false,
    this.cost,
    this.quantity = 0,
    this.barcode,
    this.serials = const [],
  });

  final ProductSection section;
  final String name;
  final bool used;
  final int price;
  final int? cost;

  /// Of an accessory. A device is counted by its [serials].
  final int quantity;
  final String? barcode;
  final List<String> serials;
}

/// A line, a machine or an agent; or what the drawer or InstaPay holds, which
/// are always there.
class ImportAccount extends ImportLine {
  const ImportAccount({
    required this.kind,
    this.name = '',
    this.phone,
    this.balance = 0,
  });

  final AccountKind kind;
  final String name;
  final String? phone;

  /// What it holds now; what the shop owes, for an agent.
  final int balance;
}

class ImportCustomer extends ImportLine {
  const ImportCustomer({required this.name, this.phone, this.owes = 0});

  final String name;
  final String? phone;
  final int owes;
}

/// A device in the shop. Its cost is what is still to be paid.
class ImportRepair extends ImportLine {
  const ImportRepair(this.details);

  final RepairDetails details;
}

/// What became of the lines, each by its place in the list.
class ImportResult {
  const ImportResult({
    required this.added,
    required this.skipped,
    required this.problems,
  });

  final List<int> added;

  /// Already in the program, and left as they are.
  final List<int> skipped;

  /// Refused, and why. Nothing is kept while there is one.
  final Map<int, Object> problems;
}

/// Brings in what the shop has. The admin's alone.
class ImportBook {
  ImportBook(this._db, {required this.userId, DateTime Function()? clock})
    : _users = UserBook(_db),
      _accounts = AccountBook(_db, userId: userId),
      _ledger = Ledger(_db, userId: userId, clock: clock),
      _stock = StockBook(_db, userId: userId, clock: clock),
      _repairs = RepairBook(_db, userId: userId, clock: clock);

  final FonkhanaDatabase _db;
  final String userId;
  final UserBook _users;
  final AccountBook _accounts;
  final Ledger _ledger;
  final StockBook _stock;
  final RepairBook _repairs;

  /// What [run] would do. Keeps nothing.
  Future<ImportResult> check(List<ImportLine> lines) =>
      _run(lines, keep: false);

  /// Brings in all of [lines], or none when one is refused.
  Future<ImportResult> run(List<ImportLine> lines) => _run(lines, keep: true);

  Future<ImportResult> _run(
    List<ImportLine> lines, {
    required bool keep,
  }) async {
    try {
      return await _db.transaction(() async {
        await _users.requireAdmin(userId);
        final added = <int>[], skipped = <int>[];
        final problems = <int, Object>{};
        final items = <(ProductSection, bool, String), String>{};
        for (final (i, line) in lines.indexed) {
          try {
            // Undone alone when it is refused, so that the rest can be checked.
            final isNew = await _db.transaction(
              () => switch (line) {
                ImportItem() => _item(line, items),
                ImportAccount() => _account(line),
                ImportCustomer() => _customer(line),
                ImportRepair() => _repair(line),
              },
            );
            (isNew ? added : skipped).add(i);
          } on MoneyException catch (e) {
            problems[i] = e;
          } on StockException catch (e) {
            problems[i] = e;
          } on RepairException catch (e) {
            problems[i] = e;
          }
        }
        final result = ImportResult(
          added: added,
          skipped: skipped,
          problems: problems,
        );
        if (!keep || problems.isNotEmpty) throw _Undo(result);
        return result;
      });
    } on _Undo catch (undo) {
      return undo.result;
    }
  }

  /// Several rows of one item are one item, with the goods of all of them.
  Future<bool> _item(
    ImportItem line,
    Map<(ProductSection, bool, String), String> seen,
  ) async {
    final hasGoods = line.quantity > 0 || line.serials.isNotEmpty;
    if (hasGoods && line.cost == null) {
      throw const StockException(StockProblem.costMissing);
    }
    // A count alone does not say which devices they are.
    if (line.section == ProductSection.device &&
        line.quantity > line.serials.length) {
      throw const StockException(StockProblem.serialMissing);
    }
    final goods = hasGoods
        ? Arrival(
            cost: line.cost!,
            quantity: line.quantity,
            serials: line.serials,
            fromDrawer: false,
          )
        : null;
    final key = (line.section, line.used, line.name.trim());
    if (seen[key] case final id?) {
      if (goods == null) return false;
      await _stock.receive(id, goods);
      return true;
    }
    try {
      seen[key] = await _stock.add(
        section: line.section,
        name: line.name,
        used: line.used,
        price: line.price,
        cost: line.cost,
        barcode: line.barcode,
        first: goods,
      );
      return true;
    } on StockException catch (e) {
      if (e.problem == StockProblem.duplicateName) return false;
      rethrow;
    }
  }

  Future<bool> _account(ImportAccount line) async {
    final fixed = switch (line.kind) {
      AccountKind.drawer => FonkhanaDatabase.drawerId,
      AccountKind.instapay => FonkhanaDatabase.instapayId,
      _ => null,
    };
    if (fixed != null) {
      if (line.balance == 0) return false;
      return _opens(fixed, line.balance);
    }
    final String id;
    try {
      id = await switch (line.kind) {
        AccountKind.line => _accounts.addLine(
          name: line.name,
          phone: line.phone,
        ),
        AccountKind.machine => _accounts.addMachine(line.name),
        AccountKind.agent => _accounts.addAgent(
          name: line.name,
          phone: line.phone,
        ),
        _ => throw const MoneyException(MoneyProblem.wrongAccount),
      };
    } on MoneyException catch (e) {
      if (e.problem == MoneyProblem.duplicateName) return false;
      rethrow;
    }
    if (line.balance != 0) await _ledger.opening(id, line.balance);
    return true;
  }

  Future<bool> _customer(ImportCustomer line) async {
    if (line.owes == 0) {
      final before = await _ledger.customers();
      final phone = cleanCode(line.phone ?? '');
      if (before.any(
        (c) =>
            c.name == line.name.trim() &&
            (phone.isEmpty || cleanCode(c.phone ?? '') == phone),
      )) {
        return false;
      }
      await _accounts.addCustomer(name: line.name, phone: line.phone);
      return true;
    }
    return _once(
      () => _ledger.onCredit(
        (id) => _ledger.opening(
          FonkhanaDatabase.creditId,
          line.owes,
          customerId: id,
        ),
        name: line.name,
        phone: line.phone,
      ),
    );
  }

  Future<bool> _opens(String account, int amount) =>
      _once(() => _ledger.opening(account, amount));

  Future<bool> _once(Future<String> Function() opening) async {
    try {
      await opening();
      return true;
    } on MoneyException catch (e) {
      if (e.problem == MoneyProblem.openingExists) return false;
      rethrow;
    }
  }

  Future<bool> _repair(ImportRepair line) async {
    final d = line.details;
    final same =
        await (_db.select(_db.repairs)..where(
              (r) =>
                  r.deleted.not() &
                  r.customer.equals(d.customer.trim()) &
                  r.device.equals(d.device.trim()) &
                  r.fault.equals(d.fault.trim()) &
                  r.status.isInValues([
                    RepairStatus.received,
                    RepairStatus.ready,
                  ]),
            ))
            .get();
    if (same.isNotEmpty) return false;
    await _repairs.receive(d);
    return true;
  }
}

class _Undo implements Exception {
  const _Undo(this.result);
  final ImportResult result;
}
