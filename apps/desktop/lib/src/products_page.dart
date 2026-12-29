import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'form_dialog.dart';
import 'barcode_strip.dart';
import 'labels.dart';
import 'money_page.dart';
import 'pieces.dart';
import 'paper_dialog.dart';
import 'shop_scope.dart';
import 'product_dialogs.dart';
import 'scan_catcher.dart';
import 'words.dart';

enum _Filter {
  all('الكل'),
  newDevices('أجهزة جديدة', section: ProductSection.device, used: false),
  usedDevices('أجهزة مستعملة', section: ProductSection.device, used: true),
  accessories('إكسسوارات', section: ProductSection.accessory),
  stopped('الموقوف', active: false);

  const _Filter(this.label, {this.section, this.used, this.active = true});
  final String label;
  final ProductSection? section;
  final bool? used;
  final bool active;
}

/// The shop's devices and accessories: finding, adding, receiving, correcting.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.user, required this.stock});

  final SignedInUser user;
  final StockBook stock;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  var _filter = _Filter.all;
  late Stream<List<StockItem>> _items = _follow();
  String? _chosen;
  Stream<StockDetails>? _details;

  /// The device whose serial was scanned.
  String? _piece;
  String? _problem;

  bool get _records => widget.user.can(Permission.productsRecord);

  Stream<List<StockItem>> _follow() => widget.stock.watchItems(
    section: _filter.section,
    used: _filter.used,
    active: _filter.active,
    search: _search.text,
  );

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _choose(String id, {String? piece}) => setState(() {
    if (id != _chosen) _details = widget.stock.watchDetails(id);
    _chosen = id;
    _piece = piece;
  });

  /// A scanner types the code and presses Enter.
  Future<void> _scanned(String code) async {
    if (code.trim().isEmpty) return;
    try {
      final found = await widget.stock.find(code);
      if (!mounted) return;
      if (found == null) {
        setState(() => _problem = 'مفيش صنف بالباركود أو السيريال ده');
      } else {
        _choose(found.itemId, piece: found.pieceId);
      }
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    }
    // The next scan replaces this one.
    _searchFocus.requestFocus();
    _search.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _search.text.length,
    );
  }

  void _deleted() => setState(() {
    _chosen = null;
    _details = null;
  });

  Future<void> _add() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddProductDialog(stock: widget.stock),
    );
    if (id != null && mounted) _choose(id);
  }

  @override
  Widget build(BuildContext context) => ScanCatcher(
    search: _searchFocus,
    onScan: (code) {
      _search.text = code;
      _scanned(code);
    },
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        SizedBox(
          width: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const SizedBox(height: 4),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      focusNode: _searchFocus,
                      autofocus: true,
                      onChanged: (_) => setState(() {
                        _problem = null;
                        _items = _follow();
                      }),
                      onSubmitted: _scanned,
                      decoration: const InputDecoration(
                        labelText: 'باركود، سيريال، أو اسم',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  if (_records)
                    FilledButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: const Text('صنف جديد'),
                    ),
                ],
              ),
              if (_problem case final problem?) ProblemText(problem),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in _Filter.values)
                    ChoiceChip(
                      label: Text(f.label),
                      showCheckmark: false,
                      selected: f == _filter,
                      onSelected: (_) => setState(() {
                        _filter = f;
                        _items = _follow();
                      }),
                    ),
                ],
              ),
              Expanded(
                child: StreamBuilder(
                  stream: _items,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(wordsFor(snapshot.error!));
                    }
                    if (!snapshot.hasData) return const SizedBox();
                    final items = snapshot.requireData;
                    if (items.isEmpty) return const Text('مفيش أصناف هنا.');
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) => _ItemTile(
                        key: ValueKey(items[i].id),
                        item: items[i],
                        chosen: items[i].id == _chosen,
                        onTap: () => _choose(items[i].id),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _details == null
              ? const EmptyHint(
                  'امسح الباركود أو اختار صنف عشان تشوف تفاصيله.',
                  icon: Icons.qr_code_scanner,
                )
              : StreamBuilder(
                  key: ValueKey(_chosen),
                  stream: _details,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text(wordsFor(snapshot.error!)));
                    }
                    if (!snapshot.hasData) return const SizedBox();
                    return _Details(
                      details: snapshot.requireData,
                      piece: _piece,
                      user: widget.user,
                      stock: widget.stock,
                      onDeleted: _deleted,
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    super.key,
    required this.item,
    required this.chosen,
    required this.onTap,
  });

  final StockItem item;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      selected: chosen,
      tileColor: HColors.surface,
      selectedTileColor: HColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: chosen ? Theme.of(context).colorScheme.primary : HColors.rule,
          width: chosen ? 2 : 1,
        ),
      ),
      title: Text(item.used ? '${item.name} (مستعمل)' : item.name),
      subtitle: Text(
        item.quantity == 0 ? 'خلصان' : 'المتاح ${item.quantity}',
        style: const TextStyle(color: HColors.muted),
      ),
      trailing: Amount(item.price, size: 15),
      onTap: onTap,
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({
    required this.details,
    required this.piece,
    required this.user,
    required this.stock,
    required this.onDeleted,
  });

  final VoidCallback onDeleted;
  final StockDetails details;
  final String? piece;
  final SignedInUser user;
  final StockBook stock;

  Future<void> _setActive(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await stock.setActive(details.item.id, active: !details.item.active);
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(wordsFor(error))));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final item = details.item;
    final sure = await confirm(
      context,
      title: 'مسح ${item.name}؟',
      body: [
        if (item.quantity > 0)
          'فيه ${item.quantity} منه في المخزون، وهيتشالوا معاه. فلوس الشرا مش '
              'هترجع للدرج؛ لو الشرا نفسه اتسجل غلط، الغيه من الحركات الأول.',
        'الفواتير القديمة هتفضل زي ما هي.',
      ].join('\n\n'),
      button: 'مسح الصنف',
    );
    if (!sure || !context.mounted) return;
    if (await attempt(context, () => stock.delete(item.id))) onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final item = details.item;
    final records = user.can(Permission.productsRecord);
    void open(Widget dialog) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );
    void label({String? serial}) {
      if (!BarcodeStrip.fits(
        serial ?? item.barcode!,
        labelAcross(ShopScope.of(context)),
      )) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'الكود ده ما ينفعش يتطبع على مقاس الملصق اللي في الإعدادات',
              ),
            ),
          );
        return;
      }
      open(
        PaperDialog(
          title: 'ملصق ${item.name}',
          label: true,
          asksCopies: true,
          paper: (shop) => ProductLabel(item, shop: shop, serial: serial),
        ),
      );
    }

    final labels = item.active && item.barcode != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          PageCard(
            title: item.active ? item.name : '${item.name} (موقوف)',
            children: [
              Wrap(
                spacing: 36,
                runSpacing: 14,
                children: [
                  _Fact('النوع', Text(sectionWords(item.section, item.used))),
                  _Fact('المتاح', Text('${item.quantity}')),
                  _Fact('سعر البيع', Amount(item.price)),
                  if (user.can(Permission.costsView))
                    _Fact('آخر سعر شراء', switch (item.cost) {
                      final cost? => Amount(cost),
                      null => const Text('مش مكتوب'),
                    }),
                  _Fact(
                    'الباركود',
                    item.barcode == null
                        ? const Text('مفيش')
                        : SelectableText(
                            item.barcode!,
                            textDirection: TextDirection.ltr,
                          ),
                  ),
                ],
              ),
              if (records || labels)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (records && item.active) ...[
                      FilledButton.icon(
                        onPressed: () =>
                            open(ReceiveDialog(stock: stock, item: item)),
                        icon: const Icon(Icons.add),
                        label: const Text('بضاعة وصلت'),
                      ),
                      EditButton(
                        onPressed: () => open(
                          EditProductDialog(
                            stock: stock,
                            item: item,
                            seesCost: user.can(Permission.costsView),
                          ),
                        ),
                      ),
                      if (item.section == ProductSection.accessory)
                        OutlinedButton(
                          onPressed: () =>
                              open(CountDialog(stock: stock, item: item)),
                          child: const Text('تصحيح الكمية'),
                        ),
                    ],
                    if (labels)
                      OutlinedButton.icon(
                        onPressed: label,
                        icon: const Icon(Icons.qr_code_2_outlined),
                        label: const Text('ملصق باركود'),
                      ),
                    if (records && (item.quantity == 0 || !item.active))
                      OutlinedButton(
                        onPressed: () => _setActive(context),
                        child: Text(item.active ? 'وقف الصنف' : 'رجّع الصنف'),
                      ),
                    if (records && user.can(Permission.cancel))
                      DeleteButton(
                        onPressed: () => _delete(context),
                        label: 'مسح الصنف',
                      ),
                  ],
                ),
            ],
          ),
          if (details.pieces.isNotEmpty)
            PageCard(
              title: 'الأجهزة المتاحة',
              children: [
                for (final p in details.pieces)
                  Container(
                    key: ValueKey(p.id),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: p.id == piece
                            ? Theme.of(context).colorScheme.primary
                            : HColors.rule,
                        width: p.id == piece ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SelectableText(
                                p.serial,
                                textDirection: TextDirection.ltr,
                              ),
                              if (p.cost case final cost?)
                                Text(
                                  'اتشرى بـ ${formatPounds(cost)}',
                                  style: const TextStyle(color: HColors.muted),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'ملصق',
                          onPressed: () => label(serial: p.serial),
                          icon: const Icon(Icons.qr_code_2_outlined),
                        ),
                        if (records) ...[
                          EditButton(
                            onPressed: () =>
                                open(SerialDialog(stock: stock, piece: p)),
                            label: 'تعديل السيريال',
                          ),
                          DeleteButton(
                            onPressed: () =>
                                open(RemovePieceDialog(stock: stock, piece: p)),
                            label: 'شيل',
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          PageCard(
            title: 'حركة الصنف',
            children: [
              if (details.history.isEmpty) const Text('لسه ما دخلش منه بضاعة.'),
              for (final h in details.history)
                Row(
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        wordsForTime(h.at),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: HColors.muted),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        h.quantity > 0 ? '+${h.quantity}' : '${h.quantity}',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        [
                          wordsForReason(h.reason),
                          if (h.reason == StockReason.received && h.paid)
                            'من الدرج',
                          ?h.serial,
                          ?h.note,
                          h.by,
                        ].join(' · '),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: HColors.muted)),
      DefaultTextStyle.merge(
        style: const TextStyle(fontWeight: FontWeight.w600),
        child: value,
      ),
    ],
  );
}
