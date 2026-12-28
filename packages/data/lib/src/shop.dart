import 'dart:convert';
import 'dart:typed_data';

import 'database.dart';
import 'users.dart';

/// The shop as its papers name it, and what they are printed on.
class ShopSettings {
  const ShopSettings({
    this.name = '',
    this.phone = '',
    this.address = '',
    this.footer = '',
    this.logo,
    this.color,
    this.invoicePrinter,
    this.invoiceWidth = 80,
    this.invoiceDriverPaper = false,
    this.labelPrinter,
    this.labelWidth = 50,
    this.labelHeight = 30,
    this.labelDriverPaper = false,
  });

  factory ShopSettings._from(Map<String, String> kept) {
    String text(String key) => kept[key] ?? '';
    String? some(String key) => text(key).isEmpty ? null : text(key);
    int number(String key, int otherwise) =>
        int.tryParse(text(key)) ?? otherwise;
    return ShopSettings(
      name: text('name'),
      phone: text('phone'),
      address: text('address'),
      footer: text('footer'),
      logo: some('logo') == null ? null : base64Decode(text('logo')),
      color: int.tryParse(text('color')),
      invoicePrinter: some('invoicePrinter'),
      invoiceWidth: number('invoiceWidth', 80),
      invoiceDriverPaper: some('invoiceDriverPaper') != null,
      labelPrinter: some('labelPrinter'),
      labelWidth: number('labelWidth', 50),
      labelHeight: number('labelHeight', 30),
      labelDriverPaper: some('labelDriverPaper') != null,
    );
  }

  /// [footer] is the last words of an invoice, such as when goods come back.
  final String name, phone, address, footer;

  /// A picture file, small enough to be kept with the shop's data. Null when
  /// the shop has none.
  final Uint8List? logo;

  /// Of the program, as ARGB. Null until the shop chooses one.
  final int? color;

  /// The system's name of a printer. Null asks each time.
  final String? invoicePrinter, labelPrinter;

  /// In millimetres.
  final int invoiceWidth, labelWidth, labelHeight;

  /// Prints on the paper chosen in the printer's own settings, for a driver
  /// that refuses any other.
  final bool invoiceDriverPaper, labelDriverPaper;

  static const invoiceWidths = [80, 58];
  static const minLabelWidth = 30, maxLabelWidth = 110;
  static const minLabelHeight = 20, maxLabelHeight = 100;

  Map<String, String> get _kept => {
    'name': name.trim(),
    'phone': phone.trim(),
    'address': address.trim(),
    'footer': footer.trim(),
    'logo': logo == null ? '' : base64Encode(logo!),
    'color': color == null ? '' : '$color',
    'invoicePrinter': invoicePrinter ?? '',
    'invoiceWidth': '$invoiceWidth',
    'invoiceDriverPaper': invoiceDriverPaper ? '1' : '',
    'labelPrinter': labelPrinter ?? '',
    'labelWidth': '$labelWidth',
    'labelHeight': '$labelHeight',
    'labelDriverPaper': labelDriverPaper ? '1' : '',
  };
}

class ShopBook {
  ShopBook(this._db) : _users = UserBook(_db);

  final FonkhanaDatabase _db;
  final UserBook _users;

  /// For whoever prints; it holds nothing private.
  Stream<ShopSettings> watch() => _db
      .select(_db.settings)
      .watch()
      .map(
        (rows) => ShopSettings._from({for (final r in rows) r.name: r.value}),
      );

  Future<void> save(ShopSettings settings, {required String by}) =>
      _db.transaction(() async {
        await _users.requireAdmin(by);
        for (final MapEntry(:key, :value) in settings._kept.entries) {
          await _db
              .into(_db.settings)
              .insertOnConflictUpdate(
                SettingsCompanion.insert(name: key, value: value),
              );
        }
      });
}
