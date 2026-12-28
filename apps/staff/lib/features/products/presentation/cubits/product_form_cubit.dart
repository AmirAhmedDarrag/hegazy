import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/product_form.dart';

/// Adding an item, receiving goods, and correcting what is recorded.
@injectable
class ProductFormCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ProductFormCubit(super.shop, @factoryParam this.about) {
    final item = about.item;
    if (item == null) return;
    section = item.section;
    name.text = item.name;
    barcode.text = item.barcode ?? '';
    price.text = formatPounds(item.price);
    if (item.cost case final known?) cost.text = formatPounds(known);
    if (about.action == ProductAction.serial) {
      serial.text = about.piece!.serial;
    }
  }

  final ProductForm about;
  ProductSection section = ProductSection.device;
  bool used = false;
  late final name = field();
  late final barcode = field();
  late final price = field();
  late final cost = field();
  late final quantity = field();
  late final reason = field();

  /// The serial being typed; those before it are in [serials].
  late final serial = field();
  final serials = <String>[];

  /// Whether the goods were paid from the drawer. Null until it is answered.
  bool? fromDrawer;

  bool get isDevice => section == ProductSection.device;

  /// How many goods were typed.
  int get goods => isDevice
      ? {
          ...serials,
          if (cleanCode(serial.text) case final s when s.isNotEmpty) s,
        }.length
      : _count(quantity.text) ?? 0;

  /// What the goods take from the drawer.
  int? get paid => switch (parsePounds(cost.text)) {
    final each? when fromDrawer ?? false => each * goods,
    _ => null,
  };

  static int? _count(String typed) {
    final text = latinDigits(typed.trim());
    return RegExp(r'^\d{1,5}$').hasMatch(text) ? int.parse(text) : null;
  }

  /// Event Handlers ############################################################
  void setSection(ProductSection section, {required bool used}) {
    this.section = section;
    this.used = used;
    changed();
  }

  void setFromDrawer({required bool from}) {
    fromDrawer = from;
    changed();
  }

  void addSerial([String? scanned]) {
    final code = cleanCode(scanned ?? serial.text);
    if (code.isEmpty) return;
    if (!serials.contains(code)) serials.add(code);
    if (scanned == null) serial.clear();
    changed();
  }

  void removeSerial(String code) {
    serials.remove(code);
    changed();
  }

  /// The goods as typed: null when there are none, and not [ok] after saying
  /// what is missing.
  ({bool ok, Arrival? goods}) _arrival() {
    const wrong = (ok: false, goods: null);
    if (isDevice) {
      addSerial();
    } else if (quantity.text.trim().isNotEmpty &&
        _count(quantity.text) == null) {
      refuse(l10n.stockQuantityMissing);
      return wrong;
    }
    if (goods == 0) return (ok: true, goods: null);
    final each = amount(cost, l10n.stockCost);
    if (each == null) return wrong;
    final from = fromDrawer;
    if (from == null) {
      refuse(l10n.stockSayPaid);
      return wrong;
    }
    return (
      ok: true,
      goods: Arrival(
        cost: each,
        quantity: isDevice ? 0 : goods,
        serials: isDevice ? [...serials] : const [],
        fromDrawer: from,
      ),
    );
  }

  /// APIs & Requests ###########################################################
  Future<void> makeBarcode() async {
    final made = await ask((s) => s.newBarcode());
    if (made != null) barcode.text = made;
  }

  Future<void> save() async {
    final item = about.item;
    switch (about.action) {
      case ProductAction.add:
        final asked = amount(price, l10n.stockPrice, empty: 0);
        if (asked == null) return;
        final first = _arrival();
        if (!first.ok) return;
        int? bought;
        if (cost.text.trim().isNotEmpty) {
          bought = amount(cost, l10n.stockCost);
          if (bought == null) return;
        }
        final what = l10n.stockAddOf(name.text.trim());
        await record(
          what,
          (s) => s.addItem(
            section: section,
            used: used,
            name: name.text,
            barcode: barcode.text,
            price: asked,
            cost: bought,
            first: first.goods,
            what: what,
          ),
        );
      case ProductAction.edit:
        final asked = amount(price, l10n.stockPrice, empty: 0);
        if (asked == null) return;
        int? bought;
        if (can(Permission.costsView) && cost.text.trim().isNotEmpty) {
          bought = amount(cost, l10n.stockCost);
          if (bought == null) return;
        }
        final what = l10n.stockEditOf(item!.name);
        await record(
          what,
          (s) => s.editItem(
            item.id,
            name: name.text,
            barcode: barcode.text,
            price: asked,
            cost: bought,
            seen: (
              name: item.name,
              price: item.price,
              barcode: item.barcode,
              cost: item.cost,
            ),
            what: what,
          ),
        );
      case ProductAction.receive:
        final came = _arrival();
        if (!came.ok) return;
        final goods = came.goods;
        if (goods == null) {
          return refuse(
            isDevice ? l10n.stockSerialMissing : l10n.stockQuantityMissing,
          );
        }
        final what = l10n.stockReceiveOf(item!.name);
        await record(what, (s) => s.receiveGoods(item.id, goods, what: what));
      case ProductAction.count:
        final counted = _count(quantity.text);
        if (counted == null) return refuse(l10n.stockQuantityMissing);
        final what = l10n.stockCountOf(item!.name);
        await record(
          what,
          (s) => s.correctItem(
            item.id,
            seen: item.quantity,
            counted: counted,
            reason: reason.text,
            what: what,
          ),
        );
      case ProductAction.serial:
        await record(
          l10n.stockSerialEdit,
          (s) => s.setSerial(
            about.piece!.id,
            serial.text,
            what: l10n.stockSerialEdit,
          ),
        );
      case ProductAction.removePiece:
        final what = l10n.stockRemoveOf(about.piece!.serial);
        await record(
          what,
          (s) =>
              s.removePiece(about.piece!.id, reason: reason.text, what: what),
        );
    }
  }
}
