import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

import 'form_dialog.dart';
import 'words.dart';

String sectionWords(ProductSection section, bool used) => switch (section) {
  ProductSection.accessory => 'إكسسوار',
  ProductSection.device => used ? 'جهاز مستعمل' : 'جهاز جديد',
};

int? _count(String typed) {
  final text = latinDigits(typed.trim());
  return RegExp(r'^\d{1,5}$').hasMatch(text) ? int.parse(text) : null;
}

class _BarcodeField extends StatelessWidget {
  const _BarcodeField({required this.controller, required this.stock});

  final TextEditingController controller;
  final StockBook stock;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: TextField(
          controller: controller,
          textDirection: TextDirection.ltr,
          // A scanner's Enter goes on to the next field.
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الباركود (لو فيه)'),
        ),
      ),
      TextButton(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            controller.text = await stock.newBarcode();
          } catch (error) {
            messenger.showSnackBar(SnackBar(content: Text(wordsFor(error))));
          }
        },
        child: const Text('اعمل باركود'),
      ),
    ],
  );
}

/// What is typed about goods coming in.
class _Goods {
  _Goods({int? cost})
    : cost = TextEditingController(
        text: cost == null ? '' : formatPounds(cost),
      );

  final TextEditingController cost;
  final quantity = TextEditingController();

  /// The serial being typed; those before it are in [serials].
  final serial = TextEditingController();
  final serials = ValueNotifier<List<String>>(const []);

  /// Null until it is answered.
  final fromDrawer = ValueNotifier<bool?>(null);

  void addSerial() {
    final code = cleanCode(serial.text);
    if (code.isEmpty) return;
    if (!serials.value.contains(code)) serials.value = [...serials.value, code];
    serial.clear();
  }

  int countFor(ProductSection section) => section == ProductSection.device
      ? {
          ...serials.value,
          if (cleanCode(serial.text) case final s when s.isNotEmpty) s,
        }.length
      : _count(quantity.text) ?? 0;

  /// Null when no goods were typed.
  Arrival? read(ProductSection section) {
    final typed = quantity.text.trim();
    if (section == ProductSection.device) {
      addSerial();
      if (serials.value.isEmpty) return null;
    } else {
      if (typed.isEmpty) return null;
      final count = _count(typed);
      if (count == null) throw const Typo('اكتب الكمية بالأرقام');
      if (count == 0) return null;
    }
    return Arrival(
      cost:
          amountIn(cost, 'سعر الشراء') ?? (throw const Typo('اكتب سعر الشراء')),
      quantity: _count(typed) ?? 0,
      serials: serials.value,
      fromDrawer:
          fromDrawer.value ??
          (throw const Typo('اختار: التمن خرج من الدرج ولا لأ؟')),
    );
  }

  void dispose() {
    cost.dispose();
    quantity.dispose();
    serial.dispose();
    serials.dispose();
    fromDrawer.dispose();
  }
}

class _GoodsFields extends StatelessWidget {
  const _GoodsFields({required this.goods, required this.section});

  final _Goods goods;
  final ProductSection section;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      goods.cost,
      goods.quantity,
      goods.serial,
      goods.serials,
      goods.fromDrawer,
    ]),
    builder: (context, _) {
      final count = goods.countFor(section);
      final cost = parsePounds(goods.cost.text);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          if (section == ProductSection.device) ...[
            TextField(
              controller: goods.serial,
              textDirection: TextDirection.ltr,
              // Stays here, ready for the next scan.
              onEditingComplete: goods.addSerial,
              decoration: InputDecoration(
                labelText: 'السيريال',
                helperText: 'امسح أو اكتب كل جهاز واضغط Enter',
                suffixIcon: IconButton(
                  tooltip: 'ضيف السيريال',
                  icon: const Icon(Icons.add),
                  onPressed: goods.addSerial,
                ),
              ),
            ),
            if (goods.serials.value.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in goods.serials.value)
                    InputChip(
                      label: Text(s, textDirection: TextDirection.ltr),
                      deleteButtonTooltipMessage: 'شيل $s',
                      onDeleted: () => goods.serials.value = [
                        for (final x in goods.serials.value)
                          if (x != s) x,
                      ],
                    ),
                ],
              ),
          ] else
            TextField(
              controller: goods.quantity,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'الكمية'),
            ),
          if (count > 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('التمن خرج من الدرج؟'),
                for (final (label, value) in [
                  ('خرج من الدرج', true),
                  ('لأ', false),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: goods.fromDrawer.value == value,
                    onSelected: (_) => goods.fromDrawer.value = value,
                  ),
              ],
            ),
            Text(
              [
                'العدد $count',
                if (cost != null && goods.fromDrawer.value == true)
                  'هيخرج من الدرج ${formatPounds(cost * count)}',
              ].join(' · '),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      );
    },
  );
}

/// Adds an item, with its first goods when there are any. Gives back its id.
class AddProductDialog extends StatefulWidget {
  const AddProductDialog({super.key, required this.stock});

  final StockBook stock;

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final _name = TextEditingController();
  final _barcode = TextEditingController();
  final _price = TextEditingController();
  final _goods = _Goods();
  var _section = ProductSection.device;
  var _used = false;

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _price.dispose();
    _goods.dispose();
    super.dispose();
  }

  Future<String> _save() async => widget.stock.add(
    section: _section,
    used: _used,
    name: _name.text,
    barcode: _barcode.text,
    price: amountIn(_price, 'سعر البيع') ?? 0,
    cost: amountIn(_goods.cost, 'سعر الشراء'),
    first: _goods.read(_section),
  );

  @override
  Widget build(BuildContext context) => FormDialog<String>(
    title: 'صنف جديد',
    onSave: _save,
    children: [
      Wrap(
        spacing: 8,
        children: [
          for (final (section, used) in [
            (ProductSection.device, false),
            (ProductSection.device, true),
            (ProductSection.accessory, false),
          ])
            ChoiceChip(
              label: Text(sectionWords(section, used)),
              selected: section == _section && used == _used,
              onSelected: (_) => setState(() {
                _section = section;
                _used = used;
              }),
            ),
        ],
      ),
      TextField(
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'اسم الصنف'),
      ),
      _BarcodeField(controller: _barcode, stock: widget.stock),
      Row(
        spacing: 12,
        children: [
          Expanded(child: poundsField(_goods.cost, 'سعر الشراء')),
          Expanded(child: poundsField(_price, 'سعر البيع')),
        ],
      ),
      _GoodsFields(goods: _goods, section: _section),
    ],
  );
}

/// More of an item that is already there.
class ReceiveDialog extends StatefulWidget {
  const ReceiveDialog({super.key, required this.stock, required this.item});

  final StockBook stock;
  final StockItem item;

  @override
  State<ReceiveDialog> createState() => _ReceiveDialogState();
}

class _ReceiveDialogState extends State<ReceiveDialog> {
  late final _goods = _Goods(cost: widget.item.cost);

  @override
  void dispose() {
    _goods.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    title: 'بضاعة وصلت: ${widget.item.name}',
    onSave: () async => widget.stock.receive(
      widget.item.id,
      _goods.read(widget.item.section) ??
          (throw StockException(
            widget.item.section == ProductSection.device
                ? StockProblem.serialMissing
                : StockProblem.quantityMissing,
          )),
    ),
    children: [
      poundsField(_goods.cost, 'سعر الشراء'),
      _GoodsFields(goods: _goods, section: widget.item.section),
    ],
  );
}

class EditProductDialog extends StatefulWidget {
  const EditProductDialog({
    super.key,
    required this.stock,
    required this.item,
    required this.seesCost,
  });

  final StockBook stock;
  final StockItem item;
  final bool seesCost;

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  late final _name = TextEditingController(text: widget.item.name);
  late final _barcode = TextEditingController(text: widget.item.barcode);
  late final _price = TextEditingController(
    text: formatPounds(widget.item.price),
  );
  late final _cost = TextEditingController(
    text: switch (widget.item.cost) {
      final cost? => formatPounds(cost),
      null => '',
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _price.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    title: 'تعديل ${widget.item.name}',
    onSave: () async => widget.stock.edit(
      widget.item.id,
      name: _name.text,
      barcode: _barcode.text,
      price: amountIn(_price, 'سعر البيع') ?? 0,
      cost: widget.seesCost ? amountIn(_cost, 'سعر الشراء') : null,
      seen: (
        name: widget.item.name,
        price: widget.item.price,
        barcode: widget.item.barcode,
        cost: widget.item.cost,
      ),
    ),
    children: [
      TextField(
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'اسم الصنف'),
      ),
      _BarcodeField(controller: _barcode, stock: widget.stock),
      if (widget.seesCost) poundsField(_cost, 'سعر الشراء'),
      poundsField(_price, 'سعر البيع'),
    ],
  );
}

/// One field to change and why, or only why.
class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.button,
    required this.onSave,
    this.about,
    this.label,
    this.asksWhy = true,
    this.initial = '',
  });

  final String title, button, initial;
  final String? about, label;
  final bool asksWhy;
  final Future<void> Function(String value, String why) onSave;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  late final _value = TextEditingController(text: widget.initial);
  final _why = TextEditingController();
  final _form = GlobalKey<FormDialogState<void>>();

  @override
  void dispose() {
    _value.dispose();
    _why.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    key: _form,
    title: widget.title,
    button: widget.button,
    onSave: () => widget.onSave(_value.text, _why.text),
    children: [
      if (widget.about case final about?) Text(about),
      if (widget.label case final label?)
        TextField(
          controller: _value,
          autofocus: true,
          textDirection: TextDirection.ltr,
          onSubmitted: widget.asksWhy
              ? null
              : (_) => _form.currentState?.save(),
          textInputAction: widget.asksWhy
              ? TextInputAction.next
              : TextInputAction.done,
          decoration: InputDecoration(labelText: label),
        ),
      if (widget.asksWhy)
        TextField(
          controller: _why,
          autofocus: widget.label == null,
          onSubmitted: (_) => _form.currentState?.save(),
          decoration: const InputDecoration(labelText: 'السبب'),
        ),
    ],
  );
}

class CountDialog extends StatelessWidget {
  const CountDialog({super.key, required this.stock, required this.item});

  final StockBook stock;
  final StockItem item;

  @override
  Widget build(BuildContext context) => _ReasonDialog(
    title: 'تصحيح كمية ${item.name}',
    button: 'حفظ',
    about: 'المتسجل ${item.quantity}. الفلوس ما بتتحركش مع التصحيح.',
    label: 'الموجود فعلًا',
    onSave: (value, why) async => stock.correct(
      item.id,
      seen: item.quantity,
      counted:
          _count(value) ??
          (throw const StockException(StockProblem.quantityMissing)),
      reason: why,
    ),
  );
}

class SerialDialog extends StatelessWidget {
  const SerialDialog({super.key, required this.stock, required this.piece});

  final StockBook stock;
  final StockPiece piece;

  @override
  Widget build(BuildContext context) => _ReasonDialog(
    title: 'تعديل السيريال',
    button: 'حفظ',
    label: 'السيريال',
    initial: piece.serial,
    asksWhy: false,
    onSave: (value, _) => stock.setSerial(piece.id, value),
  );
}

class RemovePieceDialog extends StatelessWidget {
  const RemovePieceDialog({
    super.key,
    required this.stock,
    required this.piece,
  });

  final StockBook stock;
  final StockPiece piece;

  @override
  Widget build(BuildContext context) => _ReasonDialog(
    title: 'شيل الجهاز من المخزون؟',
    button: 'شيل',
    about:
        'السيريال ${piece.serial}. لو اتشرى غلط ودفعت تمنه من الدرج، '
        'الغي عملية الشراء من الحركات عشان الفلوس ترجع.',
    onSave: (_, why) => stock.removePiece(piece.id, reason: why),
  );
}
