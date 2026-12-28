import 'package:flutter/widgets.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_state.dart';
import '../../../../core/domain/failure.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Of several devices the seller chooses which one leaves the shop.
final class PiecesState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  PiecesState(this.item, this.pieces);
  final StockItem item;
  final List<StockPiece> pieces;
}

/// One line of the sale being made.
class CartLine {
  CartLine(this.item, this.price, {this.piece});

  final StockItem item;
  final StockPiece? piece;
  final TextEditingController price;
  int quantity = 1;

  int? get each => parsePounds(price.text);
  int get total => (each ?? 0) * quantity;
}

enum PayBy {
  cash({AccountKind.drawer}),
  wallet({AccountKind.line, AccountKind.instapay}),
  card({AccountKind.machine}),
  credit({AccountKind.credit});

  const PayBy(this.kinds);
  final Set<AccountKind> kinds;

  String get label => switch (this) {
    cash => l10n.payCash,
    wallet => l10n.payWallet,
    card => l10n.payCard,
    credit => l10n.payCredit,
  };
}

@injectable
class SellCubit extends ShopCubit with CustomerChoice {
  /// Constructor & Data ########################################################
  SellCubit(super.shop) {
    follow('accounts', (s) => s.watchAccounts(), (all) => _accounts = all);
    if (can(Permission.creditRecord)) followCustomers();
  }

  late final search = field();
  final lines = <CartLine>[];
  List<Account> _accounts = const [];

  /// What the search found; null while nothing is searched for.
  List<StockItem>? found;
  PayBy payBy = PayBy.cash;
  String? _account;

  int get total => lines.fold(0, (sum, l) => sum + l.total);

  /// Cash moves with a sale without being asked about.
  List<PayBy> get ways => [
    for (final p in PayBy.values)
      if (p == PayBy.cash || p.kinds.any((k) => can(Permission.recordOf(k)))) p,
  ];

  /// Where the money may go.
  List<Account> get accounts => [
    for (final a in _accounts)
      if (a.active &&
          payBy.kinds.contains(a.kind) &&
          can(Permission.recordOf(a.kind)))
        a,
  ];

  String? get account => payBy == PayBy.cash
      ? FonkhanaDatabase.drawerId
      : accounts.length == 1
      ? accounts.single.id
      : _account;

  /// Event Handlers ############################################################
  void searched(String text) {
    if (text.trim().isEmpty) {
      found = null;
      follow('found', (_) => const Stream<void>.empty(), (_) {}, needed: false);
      return changed();
    }
    follow('found', (s) => s.watchItems(search: text), (items) {
      if (search.text == text) found = items;
    }, needed: false);
  }

  void _endSearch() {
    search.clear();
    searched('');
  }

  void pay(PayBy way) {
    payBy = way;
    _account = null;
    changed();
  }

  void chooseAccount(String id) {
    _account = id;
    changed();
  }

  void fewer(CartLine line) {
    line.quantity--;
    changed();
  }

  void remove(CartLine line) {
    lines.remove(line);
    changed();
  }

  /// Puts [item] in the sale, or one more of it.
  void add(StockItem item, {StockPiece? piece}) {
    final there = lines.where((l) => l.item.id == item.id).firstOrNull;
    if (piece == null && there != null) {
      there.quantity++;
    } else {
      lines.add(CartLine(item, field(formatPounds(item.price)), piece: piece));
    }
    changed();
  }

  void clear() {
    lines.clear();
    clearCustomer();
    pay(PayBy.cash);
  }

  /// APIs & Requests ###########################################################
  Future<void> scanned(String code) async {
    final hit = await ask((s) async => (hit: await s.findItem(code)));
    if (hit == null) return;
    if (hit.hit case final hit?) return take(hit.itemId, piece: hit.pieceId);
    refuse(l10n.stockNoCode);
  }

  /// Takes one of an item, once the computer said what is left of it.
  Future<void> take(String itemId, {String? piece}) async {
    _endSearch();
    final details = await ask((s) => s.item(itemId));
    if (details == null) return;
    final item = details.item;
    final there = lines.where((l) => l.item.id == itemId);
    if (item.section == ProductSection.accessory) {
      return (there.firstOrNull?.quantity ?? 0) >= item.quantity
          ? _notEnough(item)
          : add(item);
    }
    final taken = {for (final l in there) l.piece!.id};
    if (taken.contains(piece)) return refuse(l10n.saleAlreadyIn);
    final left = [
      for (final p in details.pieces)
        if (!taken.contains(p.id)) p,
    ];
    final scanned = left.where((p) => p.id == piece).firstOrNull;
    if (left.isEmpty) return _notEnough(item);
    if (scanned != null || left.length == 1) {
      return add(item, piece: scanned ?? left.single);
    }
    emit(PiecesState(item, left));
  }

  void _notEnough(StockItem item) => emit(
    ErrorState(
      failure: ShopFailure(
        StockException(StockProblem.notEnough, item: item.name),
      ),
    ),
  );

  Future<void> sell() async {
    if (lines.where((l) => l.each == null).firstOrNull case final wrong?) {
      return refuse(l10n.shopBadAmount(wrong.item.name));
    }
    if (payBy != PayBy.credit && account == null) {
      return refuse(l10n.salePickAccount);
    }
    final what = l10n.saleOf(formatPounds(total));
    await record(
      what,
      (s) => s.sell(
        [
          for (final l in lines)
            SaleLine(
              productId: l.item.id,
              pieceId: l.piece?.id,
              quantity: l.quantity,
              price: l.each!,
            ),
        ],
        account: payBy == PayBy.credit ? null : account,
        owes: payBy == PayBy.credit ? owes : null,
        what: what,
      ),
      done: (sale) => sale is Sale
          ? l10n.saleDone('${sale.number}', formatPounds(sale.total))
          : l10n.shopDone(what),
    );
  }
}
