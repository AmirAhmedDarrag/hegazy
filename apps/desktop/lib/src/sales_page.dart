import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_fields.dart';
import 'day_picker.dart';
import 'form_dialog.dart';
import 'invoice.dart';
import 'money_page.dart';
import 'paper_dialog.dart';
import 'pieces.dart';
import 'scan_catcher.dart';
import 'words.dart';

/// Selling, and the sales made before.
class SalesPage extends StatefulWidget {
  const SalesPage({
    super.key,
    required this.user,
    required this.sales,
    required this.stock,
    required this.book,
    required this.ledger,
    this.shown = true,
  });

  /// False while another section is open, with a sale begun here kept.
  final bool shown;
  final SignedInUser user;
  final SaleBook sales;
  final StockBook stock;
  final AccountBook book;
  final Ledger ledger;

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  var _past = false;
  final _new = GlobalKey<_NewSaleState>();

  Future<void> _correct(Sale sale) async {
    if (await _new.currentState!.correct(sale) && mounted) {
      setState(() => _past = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sells = widget.user.can(Permission.salesRecord);
    final past = _past || !sells;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        if (sells)
          Wrap(
            spacing: 8,
            children: [
              for (final (label, value) in [
                ('بيع جديد', false),
                ('الفواتير والمرتجع', true),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: past == value,
                  onSelected: (_) => setState(() => _past = value),
                ),
            ],
          ),
        const SizedBox(height: 12),
        Expanded(
          // A sale that was begun stays while an invoice is looked up.
          child: IndexedStack(
            index: past ? 1 : 0,
            sizing: StackFit.expand,
            children: [
              if (sells)
                _NewSale(key: _new, page: widget, shown: !past && widget.shown)
              else
                const SizedBox(),
              _PastSales(page: widget, onCorrect: _correct),
            ],
          ),
        ),
      ],
    );
  }
}

/// One line of the sale being made.
class _CartLine {
  _CartLine(this.item, {this.piece, int? price})
    : price = TextEditingController(text: formatPounds(price ?? item.price));

  final StockItem item;
  final StockPiece? piece;
  final TextEditingController price;
  var quantity = 1;

  int? get each => parsePounds(price.text);
  int get total => (each ?? 0) * quantity;
}

enum _Pay {
  cash('كاش', Icons.payments_outlined, [AccountKind.drawer]),
  wallet('محفظة', Icons.phone_android_outlined, [
    AccountKind.line,
    AccountKind.instapay,
  ]),
  card('فيزا', Icons.credit_card, [AccountKind.machine]),
  credit('آجل', Icons.schedule_outlined, [AccountKind.credit]);

  const _Pay(this.label, this.icon, this.kinds);
  final String label;
  final IconData icon;
  final List<AccountKind> kinds;

  /// Cash moves with a sale without being asked about.
  bool isFor(SignedInUser user) =>
      this == cash || kinds.any((k) => user.can(Permission.recordOf(k)));
}

class _NewSale extends StatefulWidget {
  const _NewSale({super.key, required this.page, required this.shown});

  final SalesPage page;
  final bool shown;

  @override
  State<_NewSale> createState() => _NewSaleState();
}

class _NewSaleState extends State<_NewSale> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _customer = CustomerChoice();
  final _lines = <_CartLine>[];
  late final _accounts = widget.page.book.watchAll();
  late final _customers = widget.page.ledger.watchCustomers();
  Stream<List<StockItem>>? _found;
  var _pay = _Pay.cash;
  String? _account;
  String? _problem;
  var _busy = false;

  /// The invoice being corrected, and how many of each item it holds: they are
  /// back on the shelf once it is replaced.
  Sale? _corrects;
  var _held = <String, int>{};

  /// Opens [sale] here with what was sold and how it was paid. False when it
  /// cannot be, and the person was told why.
  Future<bool> correct(Sale sale) async {
    if (_lines.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('فيه بيع مفتوح. خلّصه أو شيل اللي فيه الأول'),
          ),
        );
      return false;
    }
    final lines = <_CartLine>[];
    final ready = await attempt(context, () async {
      for (final i in sale.items) {
        final item = (await widget.page.stock.details(i.productId!)).item;
        lines.add(
          _CartLine(
            item,
            price: i.price,
            piece: i.pieceId == null
                ? null
                : (id: i.pieceId!, serial: i.serial!, cost: null),
          )..quantity = i.quantity,
        );
      }
    });
    if (!ready || !mounted || _lines.isNotEmpty) return false;
    setState(() {
      _corrects = sale;
      _held = {};
      for (final l in lines) {
        _held[l.item.id] = (_held[l.item.id] ?? 0) + l.quantity;
      }
      _lines.addAll(lines);
      _problem = null;
      _pay = _Pay.values.firstWhere((p) => p.kinds.contains(sale.paidBy));
      _account = _pay == _Pay.wallet || _pay == _Pay.card
          ? sale.accountId
          : null;
      _customer.clear();
      if (_pay == _Pay.credit) {
        _customer.name.text = sale.customer ?? '';
        _customer.phone.text = sale.phone ?? '';
      }
    });
    return true;
  }

  /// Leaves the invoice as it was.
  void _leave() {
    final lines = [..._lines];
    setState(() {
      _lines.clear();
      _reset();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final l in lines) {
        l.price.dispose();
      }
    });
  }

  void _reset() {
    _corrects = null;
    _held = {};
    _problem = null;
    _customer.clear();
    _pay = _Pay.cash;
    _account = null;
  }

  @override
  void didUpdateWidget(_NewSale old) {
    super.didUpdateWidget(old);
    if (!widget.shown || old.shown) return;
    // It can take the cursor only once it is on the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _customer.dispose();
    for (final l in _lines) {
      l.price.dispose();
    }
    super.dispose();
  }

  void _searched(String text) => setState(() {
    _problem = null;
    _found = text.trim().isEmpty
        ? null
        : widget.page.stock.watchItems(search: text);
  });

  /// A scanner types the code and presses Enter. A typed name is taken when
  /// only one item has it.
  Future<void> _scanned(String text) async {
    if (text.trim().isEmpty) return;
    final stock = widget.page.stock;
    try {
      final found = await stock.find(text);
      if (found != null) {
        await _take(found.itemId, piece: found.pieceId);
        return;
      }
      final items = await stock.items(search: text);
      if (items.length == 1) {
        await _take(items.single.id);
      } else if (mounted) {
        setState(
          () => _problem = items.isEmpty
              ? 'مفيش صنف بالباركود أو السيريال أو الاسم ده'
              : 'فيه أكتر من صنف. اختار واحد من القايمة',
        );
        _searchFocus.requestFocus();
        // The next scan replaces this one.
        _search.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _search.text.length,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    }
  }

  /// Puts one of an item in the sale. Of several devices the seller chooses
  /// which one leaves the shop.
  Future<void> _take(String itemId, {String? piece}) async {
    // The sale is shown again, and the next scan starts empty, even when this
    // one is refused.
    _search.clear();
    _searched('');
    try {
      final details = await widget.page.stock.details(itemId);
      if (!mounted) return;
      final item = details.item;
      final there = _lines.where((l) => l.item.id == itemId);
      if (item.section == ProductSection.accessory) {
        final taken = there.firstOrNull?.quantity ?? 0;
        if (taken >= item.quantity + (_held[itemId] ?? 0)) {
          throw StockException(StockProblem.notEnough, item: item.name);
        }
        setState(() {
          if (there.firstOrNull case final line?) {
            line.quantity++;
          } else {
            _lines.add(_CartLine(item));
          }
        });
      } else {
        final taken = {for (final l in there) l.piece!.id};
        if (piece != null && taken.contains(piece)) {
          throw const Typo('الجهاز ده موجود في الفاتورة');
        }
        final left = [
          for (final p in details.pieces)
            if (!taken.contains(p.id)) p,
        ];
        if (left.isEmpty) {
          throw StockException(StockProblem.notEnough, item: item.name);
        }
        final chosen = piece != null
            ? left.firstWhere((p) => p.id == piece)
            : left.length == 1
            ? left.single
            : await showDialog<StockPiece>(
                context: context,
                builder: (_) => _PieceDialog(name: item.name, pieces: left),
              );
        if (chosen == null || !mounted) return;
        setState(() => _lines.add(_CartLine(item, piece: chosen)));
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _problem = error is Typo ? error.words : wordsFor(error),
        );
      }
    }
    if (mounted) _searchFocus.requestFocus();
  }

  void _remove(_CartLine line) {
    setState(() {
      _lines.remove(line);
      _problem = null;
    });
    // Its field is still on the screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => line.price.dispose());
  }

  Future<void> _sell(List<Account> accounts, {required bool prints}) async {
    if (_busy) return;
    final wrong = _lines.where((l) => l.each == null).firstOrNull;
    final account = _pay == _Pay.cash
        ? FonkhanaDatabase.drawerId
        : accounts.length == 1
        ? accounts.single.id
        : _account;
    final problem = wrong != null
        ? 'اكتب سعر ${wrong.item.name} بالأرقام'
        : _pay != _Pay.credit && account == null
        ? 'اختار الفلوس دخلت على أنهي ${_pay == _Pay.card ? 'مكنة' : 'محفظة'}'
        : null;
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final page = widget.page;
    final corrects = _corrects;
    Future<String> sell(
      List<SaleLine> lines, {
      String accountId = FonkhanaDatabase.drawerId,
      String? customerId,
    }) => corrects == null
        ? page.sales.sell(lines, accountId: accountId, customerId: customerId)
        : page.sales.replace(
            corrects.id,
            lines,
            accountId: accountId,
            customerId: customerId,
          );
    final sold = [..._lines];
    final lines = [
      for (final l in sold)
        SaleLine(
          productId: l.item.id,
          pieceId: l.piece?.id,
          quantity: l.quantity,
          price: l.each!,
        ),
    ];
    try {
      final id = _pay == _Pay.credit
          ? await page.ledger.onCredit(
              (customer) => sell(lines, customerId: customer),
              customerId: _customer.chosen?.id,
              name: _customer.name.text,
              phone: _customer.phone.text,
            )
          : await sell(lines, accountId: account!);
      final sale = await page.sales.sale(id);
      if (!mounted) return;
      setState(() {
        // What was scanned meanwhile is the next customer's.
        for (final (i, line) in sold.indexed) {
          final more = line.quantity - lines[i].quantity;
          _lines.remove(line);
          if (more > 0) _lines.add(_CartLine(line.item)..quantity = more);
        }
        _reset();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final l in sold) {
          l.price.dispose();
        }
      });
      if (prints) {
        await showDialog<void>(
          context: context,
          builder: (_) => PaperDialog(
            title: 'فاتورة ${sale.number}',
            paper: (shop) => Invoice(sale, shop: shop),
            printNow: true,
          ),
        );
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(
                '${corrects == null ? 'اتباع' : 'اتعدلت'}. فاتورة ${sale.number} بـ${formatPounds(sale.total)}',
              ),
            ),
          );
      }
      if (mounted) _searchFocus.requestFocus();
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScanCatcher(
    search: _searchFocus,
    onScan: _scanned,
    enabled: widget.shown,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const SizedBox(height: 0),
              TextField(
                controller: _search,
                focusNode: _searchFocus,
                autofocus: true,
                onChanged: _searched,
                onSubmitted: _scanned,
                decoration: const InputDecoration(
                  labelText: 'امسح الباركود، أو اكتب السيريال أو الاسم',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              if (_corrects case final sale?)
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        'بتعدّل فاتورة ${sale.number}. لما تحفظ، القديمة هتتلغي '
                        'والجديدة تاخد رقم جديد.',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _busy ? null : _leave,
                      child: const Text('سيبها زي ما هي'),
                    ),
                  ],
                ),
              Expanded(child: _found == null ? _cart() : _results()),
            ],
          ),
        ),
        SizedBox(
          width: 340,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 12),
            child: StreamBuilder(
              stream: _accounts,
              builder: (context, all) => _payment(all.data ?? const []),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _results() => StreamBuilder(
    stream: _found,
    builder: (context, snapshot) {
      if (snapshot.hasError) return Text(wordsFor(snapshot.error!));
      final items = snapshot.data ?? const [];
      if (snapshot.hasData && items.isEmpty) {
        return const Text('مفيش أصناف هنا.');
      }
      return ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            key: ValueKey('found ${items[i].id}'),
            enabled: items[i].quantity > 0,
            tileColor: HColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: HColors.rule),
            ),
            title: Text(
              items[i].used ? '${items[i].name} (مستعمل)' : items[i].name,
            ),
            subtitle: Text(
              items[i].quantity == 0 ? 'خلصان' : 'المتاح ${items[i].quantity}',
            ),
            trailing: Amount(items[i].price, size: 15),
            onTap: () => _take(items[i].id),
          ),
        ),
      );
    },
  );

  Widget _cart() => _lines.isEmpty
      ? const EmptyHint(
          'امسح باركود أول صنف، أو اكتب اسمه فوق واختاره.\n'
          'بعدها اختار الدفع ودوس «بيع».',
          icon: Icons.qr_code_scanner,
        )
      : ListView(
          children: [
            for (final l in _lines)
              Container(
                key: ObjectKey(l),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: HColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: HColors.rule),
                ),
                child: LayoutBuilder(
                  builder: (context, space) => _cartLine(
                    l,
                    // On a small screen the name has its own line.
                    narrow: space.maxWidth < 520,
                  ),
                ),
              ),
          ],
        );

  Widget _cartLine(_CartLine l, {required bool narrow}) {
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (l.piece case final piece?)
          Text(
            piece.serial,
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: HColors.muted),
          ),
      ],
    );
    final row = Row(
      spacing: narrow ? 4 : 10,
      children: [
        narrow ? const Spacer() : Expanded(child: name),
        if (l.piece == null) ...[
          IconButton(
            tooltip: 'قلّل',
            icon: const Icon(Icons.remove),
            onPressed: l.quantity == 1
                ? null
                : () => setState(() => l.quantity--),
          ),
          Text(
            '${l.quantity}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: 'زوّد',
            icon: const Icon(Icons.add),
            onPressed: () => _take(l.item.id),
          ),
        ],
        SizedBox(
          width: narrow ? 90 : 110,
          child: TextField(
            controller: l.price,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            onChanged: (_) => setState(() => _problem = null),
            decoration: const InputDecoration(
              labelText: 'السعر',
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          width: 70,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Amount(l.total),
          ),
        ),
        IconButton(
          tooltip: 'شيل',
          icon: const Icon(Icons.close),
          onPressed: () => _remove(l),
        ),
      ],
    );
    if (!narrow) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [name, row],
    );
  }

  Widget _payment(List<Account> all) {
    final user = widget.page.user;
    final accounts = [
      for (final a in all)
        if (a.active &&
            _pay.kinds.contains(a.kind) &&
            user.can(Permission.recordOf(a.kind)))
          a,
    ];
    return PageCard(
      title: 'الدفع',
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('الإجمالي', style: Theme.of(context).textTheme.titleMedium),
            Amount(_lines.fold(0, (n, l) => n + l.total), size: 36),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in _Pay.values)
              if (p.isFor(user))
                ChoiceChip(
                  avatar: Icon(p.icon),
                  label: Text(p.label),
                  padding: const EdgeInsets.all(10),
                  showCheckmark: false,
                  selected: p == _pay,
                  onSelected: (_) => setState(() {
                    _pay = p;
                    _account = null;
                    _problem = null;
                  }),
                ),
          ],
        ),
        if (_pay == _Pay.credit)
          StreamBuilder(
            stream: _customers,
            builder: (context, customers) => CustomerFields(
              choice: _customer,
              customers: customers.data ?? const [],
            ),
          )
        else if (_pay != _Pay.cash)
          accounts.isEmpty
              ? const Text('ضيف الحساب الأول من الإعدادات.')
              : accounts.length == 1
              ? Text('هتدخل على ${accounts.single.name}')
              : DropdownMenu<String>(
                  key: ValueKey(_pay),
                  expandedInsets: EdgeInsets.zero,
                  menuHeight: 320,
                  initialSelection: _account,
                  label: Text(
                    _pay == _Pay.card ? 'اتسحبت على مكنة' : 'دخلت على',
                  ),
                  onSelected: (id) => setState(() {
                    _account = id;
                    _problem = null;
                  }),
                  dropdownMenuEntries: [
                    for (final a in accounts)
                      DropdownMenuEntry(value: a.id, label: a.name),
                  ],
                ),
        if (_problem case final problem?) ProblemText(problem),
        FilledButton.icon(
          onPressed: _busy || _lines.isEmpty
              ? null
              : () => _sell(accounts, prints: true),
          icon: const Icon(Icons.print_outlined),
          label: Text(
            _corrects == null ? 'بيع + طباعة' : 'حفظ التعديل + طباعة',
          ),
        ),
        OutlinedButton(
          onPressed: _busy || _lines.isEmpty
              ? null
              : () => _sell(accounts, prints: false),
          child: Text(_corrects == null ? 'بيع' : 'حفظ التعديل'),
        ),
      ],
    );
  }
}

class _PieceDialog extends StatelessWidget {
  const _PieceDialog({required this.name, required this.pieces});

  final String name;
  final List<StockPiece> pieces;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: DialogTitle('أنهي $name؟'),
    children: [
      for (final p in pieces)
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, p),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(p.serial, textDirection: TextDirection.ltr),
          ),
        ),
    ],
  );
}

class _PastSales extends StatefulWidget {
  const _PastSales({required this.page, required this.onCorrect});

  final void Function(Sale sale) onCorrect;
  final SalesPage page;

  @override
  State<_PastSales> createState() => _PastSalesState();
}

class _PastSalesState extends State<_PastSales> {
  late var _sales = widget.page.sales.watchSales();
  String? _chosen;

  Future<void> _cancel(Sale sale) async {
    final sure = await confirm(
      context,
      title: 'إلغاء فاتورة ${sale.number}؟',
      body:
          'البضاعة هترجع للمخزون، والفلوس هتترد من نفس المكان اللي دخلته. '
          'الفاتورة هتفضل في القايمة مكتوب عليها «ملغية».',
      button: 'إلغاء الفاتورة',
    );
    if (sure && mounted) {
      await attempt(context, () => widget.page.sales.cancel(sale.id));
    }
  }

  /// The ledger decides again when they do.
  bool _undoes(Sale sale) {
    final user = widget.page.user;
    return user.can(Permission.cancel) &&
        user.can(Permission.salesRecord) &&
        (sale.paidBy == AccountKind.drawer ||
            user.can(Permission.recordOf(sale.paidBy)));
  }

  void _open(Widget dialog) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => dialog,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _sales,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      final all = snapshot.data ?? const <Sale>[];
      final chosen = all.where((s) => s.id == _chosen).firstOrNull;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          SizedBox(
            width: 340,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const SizedBox(height: 0),
                TextField(
                  onChanged: (text) => setState(
                    () => _sales = widget.page.sales.watchSales(search: text),
                  ),
                  decoration: const InputDecoration(
                    labelText: 'رقم الفاتورة، صنف، سيريال، أو عميل',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                if (all.length == SaleBook.limit)
                  const Text(
                    'دي أحدث ${SaleBook.limit} فاتورة. ابحث عشان تلاقي الأقدم.',
                  ),
                Expanded(
                  child: snapshot.hasData && all.isEmpty
                      ? const Text('مفيش فواتير هنا.')
                      : ListView.builder(
                          itemCount: all.length,
                          itemBuilder: (_, i) => _SaleTile(
                            key: ValueKey(all[i].id),
                            sale: all[i],
                            chosen: all[i].id == _chosen,
                            onTap: () => setState(() => _chosen = all[i].id),
                          ),
                        ),
                ),
              ],
            ),
          ),
          Expanded(
            child: chosen == null
                ? const EmptyHint(
                    'اختار فاتورة عشان تشوفها، أو تطبعها، أو ترجّع منها.',
                    icon: Icons.receipt_long_outlined,
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 12),
                    child: _details(chosen),
                  ),
          ),
        ],
      );
    },
  );

  Widget _details(Sale sale) => PageCard(
    title: 'فاتورة ${sale.number}${sale.cancelled ? ' (ملغية)' : ''}',
    children: [
      Text(
        [
          wordsForTime(sale.at),
          sale.by,
          wordsForPayment(sale),
          if (sale.paidBy == AccountKind.line ||
              sale.paidBy == AccountKind.machine)
            sale.account,
          ?sale.customer,
          ?sale.phone,
        ].join(' · '),
        style: const TextStyle(color: HColors.muted),
      ),
      for (final i in sale.items)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                [
                  i.name,
                  ?i.serial,
                  if (i.returned > 0) 'رجع ${i.returned}',
                ].join(' · '),
              ),
            ),
            Text('${i.quantity} × ${formatPounds(i.price)}'),
            SizedBox(
              width: 80,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Amount(i.quantity * i.price),
              ),
            ),
          ],
        ),
      const Divider(height: 1),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [const Text('الإجمالي'), Amount(sale.total, size: 20)],
      ),
      for (final r in sale.returns)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                [
                  r.cancelled ? 'مرتجع (ملغي)' : 'مرتجع',
                  wordsForTime(r.at),
                  r.by,
                ].join(' · '),
                style: const TextStyle(color: HColors.muted),
              ),
            ),
            Amount(-r.total),
          ],
        ),
      if (!sale.cancelled)
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (sale.items.any((i) => i.left > 0))
              FilledButton.icon(
                onPressed: () => _open(
                  PaperDialog(
                    title: 'فاتورة ${sale.number}',
                    paper: (shop) => Invoice(sale, shop: shop),
                  ),
                ),
                icon: const Icon(Icons.receipt_outlined),
                label: const Text('الفاتورة'),
              ),
            if (widget.page.user.can(Permission.salesRecord) &&
                sale.items.any((i) => i.left > 0))
              OutlinedButton(
                onPressed: () => _open(
                  _ReturnDialog(
                    sale: sale,
                    sales: widget.page.sales,
                    user: widget.page.user,
                  ),
                ),
                child: const Text('مرتجع'),
              ),
            if (_undoes(sale)) ...[
              if (sale.returns.every((r) => r.cancelled))
                EditButton(onPressed: () => widget.onCorrect(sale)),
              DeleteButton(
                onPressed: () => _cancel(sale),
                label: 'إلغاء الفاتورة',
                icon: Icons.undo,
              ),
            ],
          ],
        ),
    ],
  );
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({
    super.key,
    required this.sale,
    required this.chosen,
    required this.onTap,
  });

  final Sale sale;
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
      title: Text(
        '${sale.number} · ${sale.items.map((i) => i.name).join('، ')}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          wordsForTime(sale.at),
          if (sale.cancelled) 'ملغية' else if (sale.returned > 0) 'فيها مرتجع',
        ].join(' · '),
        style: const TextStyle(color: HColors.muted),
      ),
      trailing: Amount(sale.total - sale.returned, size: 15),
      onTap: onTap,
    ),
  );
}

class _ReturnDialog extends StatefulWidget {
  const _ReturnDialog({
    required this.sale,
    required this.sales,
    required this.user,
  });

  final Sale sale;
  final SaleBook sales;
  final SignedInUser user;

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  final _back = <int, int>{};
  var _toSameAccount = false;

  @override
  Widget build(BuildContext context) {
    final sale = widget.sale;
    final refund = sale.items.fold(
      0,
      (n, i) => n + (_back[i.id] ?? 0) * i.price,
    );
    final elsewhere =
        sale.paidBy != AccountKind.drawer &&
        sale.paidBy != AccountKind.credit &&
        widget.user.can(Permission.recordOf(sale.paidBy));
    return FormDialog<void>(
      title: 'مرتجع من فاتورة ${sale.number}',
      button: 'رجّع',
      onSave: () async {
        if (_back.values.every((n) => n == 0)) {
          throw const Typo('اختار اللي رجع');
        }
        await widget.sales.giveBack(
          sale.id,
          _back,
          toSameAccount: _toSameAccount,
        );
      },
      children: [
        for (final i in sale.items)
          if (i.left > 0)
            i.left == 1
                ? CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _back[i.id] == 1,
                    onChanged: (on) =>
                        setState(() => _back[i.id] = on ?? false ? 1 : 0),
                    title: Text([i.name, ?i.serial].join(' · ')),
                    secondary: Amount(i.price),
                  )
                : Row(
                    children: [
                      Expanded(child: Text('${i.name} (معاه ${i.left})')),
                      IconButton(
                        tooltip: 'قلّل ${i.name}',
                        icon: const Icon(Icons.remove),
                        onPressed: (_back[i.id] ?? 0) == 0
                            ? null
                            : () => setState(
                                () => _back[i.id] = _back[i.id]! - 1,
                              ),
                      ),
                      Text(
                        '${_back[i.id] ?? 0}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        tooltip: 'زوّد ${i.name}',
                        icon: const Icon(Icons.add),
                        onPressed: (_back[i.id] ?? 0) == i.left
                            ? null
                            : () => setState(
                                () => _back[i.id] = (_back[i.id] ?? 0) + 1,
                              ),
                      ),
                    ],
                  ),
        const Divider(height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [const Text('يرجع للعميل'), Amount(refund, size: 20)],
        ),
        if (elsewhere)
          Wrap(
            spacing: 8,
            children: [
              for (final (label, value) in [
                ('كاش من الدرج', false),
                ('من ${sale.account}', true),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _toSameAccount == value,
                  onSelected: (_) => setState(() => _toSameAccount = value),
                ),
            ],
          )
        else
          Text(
            sale.paidBy == AccountKind.credit
                ? 'هينقص من اللي عليه. لو المرتجع أكتر من اللي عليه، الفرق يخرج من الدرج.'
                : 'هيخرج كاش من الدرج.',
            style: const TextStyle(color: HColors.muted),
          ),
      ],
    );
  }
}
