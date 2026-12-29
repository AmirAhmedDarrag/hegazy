import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'form_dialog.dart';
import 'money_page.dart';
import 'paper_dialog.dart';
import 'pieces.dart';
import 'repair_papers.dart';
import 'labels.dart';
import 'scan_catcher.dart';
import 'words.dart';

enum _Filter {
  inShop('في المحل', {RepairStatus.received, RepairStatus.ready}),
  ready('جاهز', {RepairStatus.ready}),
  delivered('اتسلّم', {RepairStatus.delivered}),
  unrepaired('رجع من غير إصلاح', {RepairStatus.unrepaired});

  const _Filter(this.label, this.statuses);
  final String label;
  final Set<RepairStatus> statuses;
}

/// Devices left for repair: taking them in, and giving them back.
class RepairsPage extends StatefulWidget {
  const RepairsPage({
    super.key,
    required this.user,
    required this.repairs,
    this.receives = false,
  });

  /// Whether it opens with taking a device in.
  final bool receives;

  final SignedInUser user;
  final RepairBook repairs;

  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  var _filter = _Filter.inShop;
  late Stream<List<Repair>> _all = _follow();
  String? _chosen;
  Stream<Repair>? _repair;
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (!widget.receives) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _receive();
    });
  }

  /// A search looks everywhere: who asks for a device does not know its state.
  Stream<List<Repair>> _follow() => widget.repairs.watchRepairs(
    statuses: _search.text.trim().isEmpty ? _filter.statuses : null,
    search: _search.text,
  );

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _choose(String id) => setState(() {
    if (id != _chosen) _repair = widget.repairs.watchRepair(id);
    _chosen = id;
  });

  /// A scanner types the code and presses Enter.
  Future<void> _scanned(String text) async {
    if (text.trim().isEmpty) return;
    try {
      final id =
          await widget.repairs.find(text) ??
          switch (await widget.repairs.repairs(search: text)) {
            [final only] => only.id,
            _ => null,
          };
      if (!mounted) return;
      if (id != null) {
        _choose(id);
      } else {
        setState(() => _problem = 'اختار من القايمة، أو اكتب اسم أو رقم تاني');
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
    _repair = null;
  });

  Future<void> _receive() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DetailsDialog(repairs: widget.repairs),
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
                        _all = _follow();
                      }),
                      onSubmitted: _scanned,
                      decoration: const InputDecoration(
                        labelText: 'باركود، اسم، أو تليفون',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  if (widget.user.can(Permission.repairsRecord))
                    FilledButton.icon(
                      onPressed: _receive,
                      icon: const Icon(Icons.add),
                      label: const Text('استلام جهاز'),
                    ),
                ],
              ),
              if (_problem case final problem?) ProblemText(problem),
              if (_search.text.trim().isEmpty)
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
                          _all = _follow();
                        }),
                      ),
                  ],
                ),
              Expanded(
                child: StreamBuilder(
                  stream: _all,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(wordsFor(snapshot.error!));
                    }
                    if (!snapshot.hasData) return const SizedBox();
                    final all = snapshot.requireData;
                    if (all.isEmpty) return const Text('مفيش أجهزة هنا.');
                    return ListView(
                      children: [
                        if (all.length == RepairBook.limit)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Text(
                              'دي أحدث ${RepairBook.limit} جهاز. ابحث عشان تلاقي الأقدم.',
                            ),
                          ),
                        for (final r in all)
                          _RepairTile(
                            key: ValueKey(r.id),
                            repair: r,
                            chosen: r.id == _chosen,
                            onTap: () => _choose(r.id),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _repair == null
              ? const EmptyHint(
                  'امسح الاستيكر أو اختار جهاز عشان تشوفه.\n'
                  'عميل سايب جهاز؟ دوس «استلام جهاز».',
                  icon: Icons.build_outlined,
                )
              : StreamBuilder(
                  key: ValueKey(_chosen),
                  stream: _repair,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text(wordsFor(snapshot.error!)));
                    }
                    if (!snapshot.hasData) return const SizedBox();
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 16),
                      child: _Details(
                        repair: snapshot.requireData,
                        user: widget.user,
                        repairs: widget.repairs,
                        onDeleted: _deleted,
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class _RepairTile extends StatelessWidget {
  const _RepairTile({
    super.key,
    required this.repair,
    required this.chosen,
    required this.onTap,
  });

  final Repair repair;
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
        '${repair.number} · ${repair.details.device}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        repair.details.customer,
        style: const TextStyle(color: HColors.muted),
      ),
      trailing: StatusBadge(repair.status),
      onTap: onTap,
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({
    required this.repair,
    required this.user,
    required this.repairs,
    required this.onDeleted,
  });

  final VoidCallback onDeleted;
  final Repair repair;
  final SignedInUser user;
  final RepairBook repairs;

  Future<void> _do(BuildContext context, Future<void> Function() work) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await work();
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(wordsFor(error))));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final sure = await confirm(
      context,
      title: 'مسح صيانة ${repair.number}؟',
      body: [
        if (repair.paid != 0)
          'العميل دفع عليها ${formatPounds(repair.paid)}، وهيتلغوا وينقصوا من '
              'الدرج.',
        'الصيانة مش هتظهر تاني. امسحها لو اتسجلت غلط بس.',
      ].join('\n\n'),
      button: 'مسح الصيانة',
    );
    if (!sure || !context.mounted) return;
    if (await attempt(context, () => repairs.delete(repair.id))) onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final r = repair;
    final records = user.can(Permission.repairsRecord);
    final ready = r.status == RepairStatus.ready;
    void open(Widget dialog) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        PageCard(
          title: 'صيانة ${r.number} · ${wordsForStatus(r.status)}',
          children: [
            for (final (label, value) in [
              ('العميل', [r.details.customer, ?r.details.phone].join(' · ')),
              ('الجهاز', r.details.device),
              ('العطل', r.details.fault),
            ])
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      label,
                      style: const TextStyle(color: HColors.muted),
                    ),
                  ),
                  Expanded(child: Text(value)),
                ],
              ),
            const Divider(height: 1),
            Row(
              spacing: 40,
              children: [
                for (final (label, value) in [
                  ('التكلفة', r.details.cost),
                  ('المدفوع', r.paid),
                  if (r.status != RepairStatus.unrepaired) ('المتبقي', r.left),
                ])
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(color: HColors.muted)),
                      if (value == null)
                        const Text('لسه ما اتحددتش')
                      else
                        Amount(value, size: 20),
                    ],
                  ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (records && !r.status.isClosed) ...[
                  FilledButton(
                    onPressed: () =>
                        open(_DeliverDialog(repair: r, repairs: repairs)),
                    child: const Text('تسليم'),
                  ),
                  OutlinedButton(
                    onPressed: () => _do(
                      context,
                      () => repairs.setReady(r.id, ready: !ready),
                    ),
                    child: Text(ready ? 'لسه مش جاهز' : 'بقى جاهز'),
                  ),
                  if (r.left != 0)
                    OutlinedButton(
                      onPressed: () =>
                          open(_PayDialog(repair: r, repairs: repairs)),
                      child: const Text('دفعة'),
                    ),
                  EditButton(
                    onPressed: () =>
                        open(_DetailsDialog(repair: r, repairs: repairs)),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        open(_UnrepairedDialog(repair: r, repairs: repairs)),
                    child: const Text('رجوع من غير إصلاح'),
                  ),
                ],
                if (records && r.status.isClosed && user.can(Permission.cancel))
                  OutlinedButton(
                    onPressed: () => _do(context, () => repairs.reopen(r.id)),
                    child: const Text('اتسجل غلط؟ افتحها تاني'),
                  ),
                if (records && user.can(Permission.cancel))
                  DeleteButton(
                    onPressed: () => _delete(context),
                    label: 'مسح الصيانة',
                  ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () => open(
                    PaperDialog(
                      title: 'فاتورة صيانة ${r.number}',
                      paper: (shop) => RepairInvoice(r, shop: shop),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_outlined),
                  label: const Text('فاتورة'),
                ),
                OutlinedButton.icon(
                  onPressed: () => open(
                    PaperDialog(
                      title: 'استيكر صيانة ${r.number}',
                      paper: (shop) => RepairSticker(r, shop: shop),
                      label: true,
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_2_outlined),
                  label: const Text('استيكر'),
                ),
              ],
            ),
          ],
        ),
        PageCard(
          title: 'اللي حصل',
          children: [
            for (final s in r.steps.reversed)
              Text(
                [
                  wordsForTime(s.at),
                  wordsForRepair(s.event),
                  if (s.event == RepairEvent.costChanged)
                    s.cost == null ? 'مش متحددة' : formatPounds(s.cost!),
                  s.by,
                ].join(' · '),
              ),
          ],
        ),
      ],
    );
  }
}

/// Takes a device in, or corrects what was written about one.
class _DetailsDialog extends StatefulWidget {
  const _DetailsDialog({required this.repairs, this.repair});

  final RepairBook repairs;
  final Repair? repair;

  @override
  State<_DetailsDialog> createState() => _DetailsDialogState();
}

class _DetailsDialogState extends State<_DetailsDialog> {
  late final RepairDetails? _old = widget.repair?.details;
  late final _customer = TextEditingController(text: _old?.customer);
  late final _phone = TextEditingController(text: _old?.phone);
  late final _device = TextEditingController(text: _old?.device);
  late final _fault = TextEditingController(text: _old?.fault);
  late final _cost = TextEditingController(
    text: switch (_old?.cost) {
      final cost? => formatPounds(cost),
      null => '',
    },
  );
  final _paid = TextEditingController();

  @override
  void dispose() {
    for (final c in [_customer, _phone, _device, _fault, _cost, _paid]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final details = RepairDetails(
      customer: _customer.text,
      phone: _phone.text,
      device: _device.text,
      fault: _fault.text,
      cost: amountIn(_cost, 'التكلفة'),
    );
    if (widget.repair case final repair?) {
      await widget.repairs.edit(repair.id, details, seen: _old);
      return repair.id;
    }
    return widget.repairs.receive(
      details,
      paid: amountIn(_paid, 'المدفوع') ?? 0,
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool first = false,
  }) => TextField(
    controller: controller,
    autofocus: first,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) => FormDialog<String>(
    title: widget.repair == null
        ? 'استلام جهاز'
        : 'تعديل صيانة ${widget.repair!.number}',
    button: widget.repair == null ? 'استلام' : 'حفظ',
    onSave: _save,
    children: [
      Row(
        spacing: 12,
        children: [
          Expanded(child: _text(_customer, 'اسم العميل', first: true)),
          Expanded(
            child: TextField(
              controller: _phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'التليفون'),
            ),
          ),
        ],
      ),
      _text(_device, 'الجهاز'),
      _text(_fault, 'العطل'),
      Row(
        spacing: 12,
        children: [
          Expanded(child: poundsField(_cost, 'التكلفة المتفق عليها')),
          if (widget.repair == null)
            Expanded(child: poundsField(_paid, 'المدفوع')),
        ],
      ),
      ListenableBuilder(
        listenable: Listenable.merge([_cost, _paid]),
        builder: (context, _) {
          final cost = parsePounds(_cost.text);
          final paid =
              widget.repair?.paid ??
              (_paid.text.trim().isEmpty ? 0 : parsePounds(_paid.text));
          return Text(
            cost == null || paid == null
                ? 'لو التكلفة لسه ما اتحددتش، سيبها فاضية.'
                : 'المتبقي ${formatPounds(cost - paid)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          );
        },
      ),
    ],
  );
}

class _DeliverDialog extends StatelessWidget {
  const _DeliverDialog({required this.repair, required this.repairs});

  final Repair repair;
  final RepairBook repairs;

  @override
  Widget build(BuildContext context) {
    final left = repair.left;
    return FormDialog<void>(
      title: 'تسليم ${repair.details.device}؟',
      button: left == null || left <= 0 ? 'تسليم' : 'تحصيل وتسليم',
      onSave: () => repairs.deliver(repair.id, collected: left ?? 0),
      children: [
        Text('العميل: ${repair.details.customer}'),
        if (left == null)
          const Text('التكلفة لسه ما اتحددتش. اكتبها من «تعديل» الأول.')
        else if (left > 0)
          Row(
            spacing: 8,
            children: [
              const Text('حصّل من العميل'),
              Amount(left, size: 24),
              const Text('هتدخل الدرج'),
            ],
          )
        else
          const Text('مدفوع بالكامل.'),
      ],
    );
  }
}

class _PayDialog extends StatefulWidget {
  const _PayDialog({required this.repair, required this.repairs});

  final Repair repair;
  final RepairBook repairs;

  @override
  State<_PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends State<_PayDialog> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    title: 'دفعة من ${widget.repair.details.customer}',
    onSave: () async =>
        widget.repairs.pay(widget.repair.id, amountIn(_amount, 'المبلغ') ?? 0),
    children: [
      if (widget.repair.left case final left?)
        Text('المتبقي ${formatPounds(left)}'),
      poundsField(_amount, 'المبلغ'),
    ],
  );
}

class _UnrepairedDialog extends StatefulWidget {
  const _UnrepairedDialog({required this.repair, required this.repairs});

  final Repair repair;
  final RepairBook repairs;

  @override
  State<_UnrepairedDialog> createState() => _UnrepairedDialogState();
}

class _UnrepairedDialogState extends State<_UnrepairedDialog> {
  late final _refund = TextEditingController(
    text: formatPounds(widget.repair.paid),
  );

  @override
  void dispose() {
    _refund.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormDialog<void>(
    title: 'الجهاز راجع من غير إصلاح؟',
    button: 'رجّع الجهاز',
    onSave: () async => widget.repairs.giveBackUnrepaired(
      widget.repair.id,
      refund: amountIn(_refund, 'المبلغ') ?? 0,
    ),
    children: [
      if (widget.repair.paid == 0)
        const Text('العميل ما دفعش حاجة.')
      else ...[
        Text(
          'العميل دافع ${formatPounds(widget.repair.paid)}. '
          'اللي هيرجع له هيخرج من الدرج. قلّله لو هتاخد تمن كشف.',
        ),
        poundsField(_refund, 'يرجع للعميل'),
      ],
    ],
  );
}
