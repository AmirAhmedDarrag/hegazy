import 'dart:async';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_fields.dart';
import 'form_dialog.dart';
import 'pieces.dart';
import 'words.dart';

/// Records money on the accounts of [kinds]: choose the account, then the
/// operation, then type what moved.
class MoneyPage extends StatefulWidget {
  const MoneyPage({
    super.key,
    required this.kinds,
    this.start,
    this.onAdd,
    required this.user,
    required this.ledger,
    required this.book,
  });

  final Set<AccountKind> kinds;

  /// The operation to begin with; the first of the account without one.
  final OperationKind? start;

  /// Opens where accounts are added, for who may.
  final VoidCallback? onAdd;
  final SignedInUser user;
  final Ledger ledger;
  final AccountBook book;

  @override
  State<MoneyPage> createState() => _MoneyPageState();
}

class _MoneyPageState extends State<MoneyPage> {
  late final _accounts = widget.book.watchAll();
  late final _balances = widget.ledger.watchBalances();
  String? _chosen;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _accounts,
    builder: (context, accounts) => StreamBuilder(
      stream: _balances,
      builder: (context, balances) {
        if (accounts.error ?? balances.error case final error?) {
          return Center(child: Text(wordsFor(error)));
        }
        if (!accounts.hasData || !balances.hasData) return const SizedBox();
        final held = balances.requireData;
        final shown = [
          for (final a in accounts.requireData)
            // A closed account stays in sight while it holds money.
            if (widget.kinds.contains(a.kind) &&
                (a.active || held[a.id] != 0) &&
                held.containsKey(a.id))
              a,
        ]..sort((a, b) => a.kind.index.compareTo(b.kind.index));
        if (shown.isEmpty) {
          final add = widget.onAdd;
          return EmptyHint(
            add == null
                ? 'مفيش حسابات هنا لسه. الأدمن يضيفها من الإعدادات.'
                : 'مفيش حسابات هنا لسه. ضيفها واكتب رصيدها وابدأ سجّل عليها.',
            icon: Icons.account_balance_wallet_outlined,
            action: add == null
                ? null
                : FilledButton.icon(
                    onPressed: add,
                    icon: const Icon(Icons.add),
                    label: const Text('ضيف حساب'),
                  ),
          );
        }
        final chosen =
            shown.where((a) => a.id == _chosen).firstOrNull ?? shown.first;
        final lines = [
          for (final a in shown)
            if (a.kind == AccountKind.line || a.kind == AccountKind.agent)
              _shownBalance(a, held[a.id]!),
        ];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            if (shown.length > 1)
              SizedBox(
                width: 270,
                child: ListView(
                  padding: const EdgeInsets.only(top: 16),
                  children: [
                    if (lines.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              shown.last.kind == AccountKind.agent
                                  ? 'الباقي لكل المناديب'
                                  : 'كل خطوط فودافون كاش',
                            ),
                            Amount(lines.reduce((a, b) => a + b)),
                          ],
                        ),
                      ),
                    for (final a in shown)
                      _AccountTile(
                        account: a,
                        balance: held[a.id]!,
                        chosen: a.id == chosen.id,
                        onTap: () => setState(() => _chosen = a.id),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    if (!chosen.active)
                      const Text('الحساب ده مقفول، وما بيتسجلش عليه.')
                    else if (!widget.user.can(Permission.recordOf(chosen.kind)))
                      const Text('مسموح لك بالمشاهدة بس.')
                    else
                      _RecordForm(
                        user: widget.user,
                        book: widget.book,
                        // The fields start empty for another account, so an
                        // amount is never saved on the wrong one.
                        key: ValueKey('record ${chosen.id}'),
                        account: chosen,
                        start: widget.start,
                        balances: held,
                        ledger: widget.ledger,
                      ),
                    LatestOperations(
                      key: ValueKey('latest ${chosen.id}'),
                      accountId: chosen.id,
                      user: widget.user,
                      ledger: widget.ledger,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// An agent's balance is below zero while the shop owes them; people read it as
/// what is left for the agent.
int _shownBalance(Account account, int balance) =>
    account.kind == AccountKind.agent ? -balance : balance;

/// An amount in pounds. [signed] colours it as money in or out.
class Amount extends StatelessWidget {
  const Amount(this.piasters, {super.key, this.signed = false, this.size});

  final int piasters;
  final bool signed;
  final double? size;

  @override
  Widget build(BuildContext context) => Text(
    signed && piasters > 0
        ? '+${formatPounds(piasters)}'
        : formatPounds(piasters),
    textDirection: TextDirection.ltr,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: piasters < 0
          ? HColors.moneyOut
          : signed && piasters > 0
          ? HColors.moneyIn
          : null,
    ),
  );
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.account,
    required this.balance,
    required this.chosen,
    required this.onTap,
  });

  final Account account;
  final int balance;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      key: ValueKey(account.id),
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
      title: Text(account.name),
      subtitle: !account.active
          ? const Text('مقفول')
          : (account.phone ?? '').isEmpty
          ? null
          : Text(
              account.phone!,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
      trailing: Amount(_shownBalance(account, balance), size: 15),
      onTap: onTap,
    ),
  );
}

/// What can be recorded, by the kind of account it starts from.
enum _Form {
  walletIn(
    'استقبال تحويل',
    'العميل حوّل لك وعايز كاش',
    'وصل المحفظة',
    'العميل استلم',
    1,
    -1,
    earns: true,
  ),
  walletOut(
    'إرسال تحويل',
    'العميل دفع كاش وانت بتحوّل له',
    'خرج من المحفظة',
    'العميل دفع',
    -1,
    1,
    earns: true,
  ),
  service(
    'خدمة',
    'شحن أو فاتورة للعميل من المكنة',
    'خرج من المكنة',
    'العميل دفع',
    -1,
    1,
    earns: true,
  ),
  card(
    'سحب فيزا',
    'العميل سحب بالفيزا وعايز كاش',
    'اتسحب من الفيزا',
    'العميل استلم',
    1,
    -1,
    earns: true,
  ),
  topUp('شحن من الدرج', 'حطيت فلوس من الدرج على المكنة', 'المبلغ', null, 1, -1),
  cashIn('داخل', 'فلوس دخلت الدرج', 'المبلغ', null, 1, 0),
  cashOut('خارج', 'مصروف أو فلوس خرجت من الدرج', 'المبلغ', null, -1, 0),
  agentTopUp('شحن من المندوب', 'المندوب شحن لك مكنة', 'المبلغ', null, -1, 0),
  agentPayment('دفع للمندوب', 'دفعت له من الدرج', 'المبلغ', null, 1, -1);

  const _Form(
    this.label,
    this.about,
    this.first,
    this.second,
    this.accountSign,
    this.drawerSign, {
    this.earns = false,
  });

  /// What happened, as the person at the counter would say it.
  final String label, about, first;

  /// The customer's side; null when the same amount moves on both.
  final String? second;
  final int accountSign, drawerSign;
  final bool earns;

  OperationKind get kind => switch (this) {
    walletIn => OperationKind.walletIn,
    walletOut => OperationKind.walletOut,
    service => OperationKind.machineService,
    card => OperationKind.cardWithdrawal,
    topUp => OperationKind.machineTopUp,
    cashIn => OperationKind.cashIn,
    cashOut => OperationKind.cashOut,
    agentTopUp => OperationKind.agentTopUp,
    agentPayment => OperationKind.agentPayment,
  };

  bool get needsNote => this == cashIn || this == cashOut;

  /// Whether the customer pays, and so may pay later.
  bool get canBeCredit => this == walletOut || this == service;

  static List<_Form> of(AccountKind kind) => switch (kind) {
    AccountKind.line || AccountKind.instapay => [walletIn, walletOut],
    AccountKind.machine => [service, card, topUp],
    AccountKind.drawer => [cashIn, cashOut],
    AccountKind.agent => [agentTopUp, agentPayment],
    AccountKind.credit => const [],
  };

  /// The form an operation was recorded with, for those corrected in place.
  static _Form? recording(OperationKind kind) =>
      values.where((f) => f.kind == kind).firstOrNull;

  Future<String> record(
    Ledger ledger,
    String account,
    int first,
    int second,
    String note, {
    String? customerId,
    String? machineId,
  }) => switch (this) {
    walletIn => ledger.walletIn(
      account,
      received: first,
      paidOut: second,
      note: note,
    ),
    walletOut => ledger.walletOut(
      account,
      sent: first,
      charged: second,
      customerId: customerId,
      note: note,
    ),
    service => ledger.machineService(
      account,
      amount: first,
      charged: second,
      customerId: customerId,
      note: note,
    ),
    card => ledger.cardWithdrawal(
      account,
      drawn: first,
      paidOut: second,
      note: note,
    ),
    topUp => ledger.machineTopUp(account, first, note: note),
    cashIn => ledger.cashIn(first, note: note),
    cashOut => ledger.cashOut(first, note: note),
    agentTopUp => ledger.agentTopUp(account, machineId!, first, note: note),
    agentPayment => ledger.agentPayment(account, first, note: note),
  };
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({
    super.key,
    required this.user,
    required this.account,
    this.start,
    required this.balances,
    required this.ledger,
    required this.book,
  });

  final SignedInUser user;
  final Account account;
  final OperationKind? start;
  final Map<String, int> balances;
  final Ledger ledger;
  final AccountBook book;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  late _Form _form = () {
    final all = _Form.of(widget.account.kind);
    final start = widget.start == null ? null : _Form.recording(widget.start!);
    return all.contains(start) ? start! : all.first;
  }();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _note = TextEditingController();
  final _start = FocusNode();
  final _customer = CustomerChoice();
  late final _mayCredit = widget.user.can(Permission.creditRecord);
  late final _customers = _mayCredit
      ? widget.ledger.watchCustomers()
      : const Stream<List<CustomerDebt>>.empty();

  /// What an agent can fill, and which one was chosen.
  late final _machines = widget.book.machines();
  String? _machine;
  var _credit = false;
  var _busy = false;
  String? _problem;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _note.dispose();
    _start.dispose();
    _customer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Listenable.merge([_first, _second, _note, _customer, _customer.name])
        .addListener(_forget);
  }

  /// A problem is about what was typed, so it goes when that changes.
  void _forget() {
    if (_problem != null) setState(() => _problem = null);
  }

  void _clear() {
    _problem = null;
    _first.clear();
    _second.clear();
    _note.clear();
    _customer.clear();
    // Off again: the next customer pays unless told otherwise.
    _credit = false;
  }

  Future<void> _save() async {
    if (_busy) return;
    final first = parsePounds(_first.text);
    final second = _form.second == null ? first : parsePounds(_second.text);
    if (first == null || second == null || first == 0 || second == 0) {
      setState(() => _problem = 'اكتب المبلغ بالأرقام، أكبر من صفر');
      return;
    }
    if (_form == _Form.agentTopUp && _machine == null) {
      setState(() => _problem = 'اختار المكنة اللي اتشحنت');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      Future<String> record([String? customerId]) => _form.record(
        widget.ledger,
        widget.account.id,
        first,
        second,
        _note.text,
        customerId: customerId,
        machineId: _machine,
      );
      await (_credit
          ? widget.ledger.onCredit(
              record,
              customerId: _customer.chosen?.id,
              name: _customer.name.text,
              phone: _customer.phone.text,
            )
          : record());
      if (!mounted) return;
      setState(_clear);
      _start.requestFocus();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text('${_form.label}: اتسجلت'),
          ),
        );
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageCard(
    title: 'عملية على ${widget.account.name}',
    children: [
      EvenGrid(
        least: 210,
        children: [
          for (final f in _Form.of(widget.account.kind))
            BigChoice(
              icon: iconForKind(f.kind),
              label: f.label,
              about: f.about,
              selected: f == _form,
              onTap: () => setState(() {
                _form = f;
                _clear();
              }),
            ),
        ],
      ),
      if (_form == _Form.agentTopUp)
        FutureBuilder(
          future: _machines,
          builder: (context, machines) => Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('شحن أنهي مكنة؟'),
              for (final m in machines.data ?? const <Account>[])
                ChoiceChip(
                  label: Text(m.name),
                  selected: m.id == _machine,
                  onSelected: (_) => setState(() {
                    _machine = m.id;
                    _problem = null;
                  }),
                ),
            ],
          ),
        ),
      Row(
        spacing: 12,
        children: [
          Expanded(child: _amount(_form.first, _first, focus: _start)),
          if (_form.second case final label?)
            Expanded(child: _amount(label, _second)),
        ],
      ),
      if (_form == _Form.agentPayment && _owedToAgent > 0)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => _first.text = formatPounds(_owedToAgent),
            child: Text('الباقي كله: ${formatPounds(_owedToAgent)}'),
          ),
        ),
      if (_form.canBeCredit && _mayCredit) ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilterChip(
            label: const Text('آجل: العميل هيدفع بعدين'),
            selected: _credit,
            onSelected: (on) => setState(() => _credit = on),
          ),
        ),
        if (_credit)
          StreamBuilder(
            stream: _customers,
            builder: (context, all) => CustomerFields(
              choice: _customer,
              customers: all.data ?? const [],
            ),
          ),
      ],
      TextField(
        controller: _note,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: _form.needsNote ? 'البيان' : 'ملاحظة (لو فيه)',
        ),
      ),
      ListenableBuilder(
        listenable: Listenable.merge([_first, _second, _customer]),
        builder: (context, _) => _preview(),
      ),
      if (_problem case final problem?)
        Semantics(
          liveRegion: true,
          child: Text(problem, style: const TextStyle(color: HColors.moneyOut)),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.icon(
          onPressed: _busy ? null : _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size(200, 54),
            textStyle: Theme.of(context).textTheme.titleMedium,
          ),
          icon: const Icon(Icons.check),
          label: const Text('تسجيل'),
        ),
      ),
    ],
  );

  int get _owedToAgent => -widget.balances[widget.account.id]!;

  Widget _amount(
    String label,
    TextEditingController text, {
    FocusNode? focus,
  }) => TextField(
    controller: text,
    focusNode: focus,
    autofocus: focus != null,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.end,
    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label, suffixText: 'جنيه'),
  );

  /// The balances as they will be, and the profit.
  Widget _preview() {
    final first = parsePounds(_first.text);
    final second = _form.second == null ? first : parsePounds(_second.text);
    if (first == null || second == null) return const SizedBox();
    final drawer = widget.balances[FonkhanaDatabase.drawerId];
    final own = widget.balances[widget.account.id]! + _form.accountSign * first;
    final isAgent = widget.account.kind == AccountKind.agent;
    final machine = _form == _Form.agentTopUp
        ? widget.balances[_machine]
        : null;
    final after = [
      (
        isAgent ? 'الباقي للمندوب' : widget.account.name,
        _shownBalance(widget.account, own),
      ),
      if (machine != null) ('المكنة', machine + first),
      // Hidden from who may not see the drawer.
      if (_form.drawerSign != 0 && drawer != null && !_credit)
        ('الدرج', drawer + _form.drawerSign * second),
      if (_credit) ('على العميل', (_customer.chosen?.owed ?? 0) + second),
    ];
    final profit = _form.accountSign * first + _form.drawerSign * second;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HColors.page,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            spacing: 28,
            runSpacing: 8,
            children: [
              for (final (name, balance) in after)
                _figure('$name بعد العملية', Amount(balance)),
              if (_form.earns)
                _figure(
                  profit < 0 ? 'خسارة' : 'الربح',
                  Amount(profit, signed: true),
                ),
            ],
          ),
          if (after.any((a) => a.$2 < 0))
            const Text(
              'خد بالك: فيه رصيد هيبقى تحت الصفر.',
              style: TextStyle(color: HColors.moneyOut),
            ),
        ],
      ),
    );
  }

  Widget _figure(String label, Widget amount) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [Text(label), amount],
  );
}

/// The newest operations of an account, or of one customer's debt, with a way
/// to cancel for who may.
class LatestOperations extends StatefulWidget {
  const LatestOperations({
    super.key,
    required this.accountId,
    this.customerId,
    required this.user,
    required this.ledger,
  });

  final String accountId;
  final String? customerId;

  final SignedInUser user;
  final Ledger ledger;

  @override
  State<LatestOperations> createState() => _LatestState();
}

class _LatestState extends State<LatestOperations> {
  late final _operations = widget.ledger.watchLatest(
    widget.accountId,
    customerId: widget.customerId,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _operations,
    builder: (context, snapshot) {
      if (snapshot.hasError) return Text(wordsFor(snapshot.error!));
      final all = snapshot.data ?? const <RecordedOperation>[];
      return PageCard(
        title: 'آخر العمليات',
        children: [
          if (snapshot.hasData && all.isEmpty)
            const Text('لسه مفيش عمليات على الحساب ده.'),
          for (final o in all)
            OperationRow(
              key: ValueKey(o.id),
              operation: o,
              user: widget.user,
              ledger: widget.ledger,
            ),
        ],
      );
    },
  );
}

/// One operation: when, what, on which accounts, by whom; and cancelling it.
class OperationRow extends StatelessWidget {
  const OperationRow({
    super.key,
    required this.operation,
    required this.user,
    required this.ledger,
  });

  final RecordedOperation operation;
  final SignedInUser user;
  final Ledger ledger;

  Future<void> _edit(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      final o = operation;
      final form = _Form.recording(o.kind);
      final second = form?.second;
      int amount(String text) => switch (parsePounds(text)) {
        final n? when n > 0 => n,
        _ => throw const Typo('اكتب المبلغ بالأرقام، أكبر من صفر'),
      };
      return EditDialog(
        title: 'تعديل ${wordsForKind(o.kind)}',
        about:
            'العملية القديمة هتتلغي، وتتسجل تاني دلوقتي بالأرقام الجديدة على '
            'نفس الحسابات.',
        fields: [
          (
            label: form?.first ?? 'المبلغ',
            value: formatPounds(o.entries.first.amount.abs()),
            isLatin: true,
          ),
          if (second != null)
            (
              label: second,
              value: formatPounds(o.entries.last.amount.abs()),
              isLatin: true,
            ),
          (
            label: form?.needsNote ?? false ? 'البيان' : 'ملاحظة (لو فيه)',
            value: o.note ?? '',
            isLatin: false,
          ),
        ],
        onSave: (typed) => ledger.correct(
          o.id,
          first: amount(typed.first),
          second: second == null ? null : amount(typed[1]),
          note: typed.last,
        ),
      );
    },
  );

  Future<void> _cancel(BuildContext context) async {
    final o = operation;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const DialogTitle('إلغاء العملية؟'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(wordsForKind(o.kind)),
            _Moves(o),
            const Text('الأرصدة هترجع زي ما كانت، والعملية هتفضل في السجل.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('إلغاء العملية'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await ledger.cancel(o.id);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(wordsFor(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = operation;
    return Row(
      spacing: 12,
      children: [
        IconGround(iconForKind(o.about), size: 34),
        SizedBox(width: 82, child: Text(_when(o.at))),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  wordsForKind(o.kind),
                  ?o.note,
                  if (o.cancelled) '(ملغية)',
                ].join(' · '),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: o.cancelled ? HColors.muted : null,
                ),
              ),
              _Moves(o),
              Text(
                o.by,
                style: const TextStyle(fontSize: 12, color: HColors.muted),
              ),
            ],
          ),
        ),
        if (o.isPlain && o.canBeCancelledBy(user))
          EditButton(onPressed: () => _edit(context)),
        if (o.canBeCancelledBy(user))
          DeleteButton(
            onPressed: () => _cancel(context),
            label: 'إلغاء',
            icon: Icons.undo,
          ),
      ],
    );
  }

  static String _when(DateTime at) {
    String two(int n) => '$n'.padLeft(2, '0');
    final now = DateTime.now();
    final time = '${two(at.hour)}:${two(at.minute)}';
    final today =
        at.year == now.year && at.month == now.month && at.day == now.day;
    return today ? time : '${at.day}/${at.month}  $time';
  }
}

/// Each account an operation moved, and by how much.
class _Moves extends StatelessWidget {
  const _Moves(this.operation);

  final RecordedOperation operation;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 18,
    children: [
      for (final e in operation.entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            // As elsewhere, an agent's side is what is left for them. It is a
            // debt, not money moving, so it has no colour.
            if (e.kind == AccountKind.agent) ...[
              Text('الباقي ل${e.account}'),
              Text(
                '${e.amount < 0 ? '+' : ''}${formatPounds(-e.amount)}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ] else ...[
              Text(e.account),
              Amount(e.amount, signed: true),
            ],
          ],
        ),
    ],
  );
}

class PageCard extends StatelessWidget {
  const PageCard({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: HColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: HColors.rule),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        ...children,
      ],
    ),
  );
}
