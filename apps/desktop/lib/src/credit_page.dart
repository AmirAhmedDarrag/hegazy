import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_fields.dart';
import 'form_dialog.dart';
import 'pieces.dart';
import 'money_page.dart';
import 'words.dart';

/// What each customer owes and from which operations, and collecting it.
class CreditPage extends StatefulWidget {
  const CreditPage({
    super.key,
    required this.user,
    required this.ledger,
    required this.book,
  });

  final SignedInUser user;
  final Ledger ledger;
  final AccountBook book;

  @override
  State<CreditPage> createState() => _CreditPageState();
}

class _CreditPageState extends State<CreditPage> {
  late final _customers = widget.ledger.watchCustomers();
  var _search = '';
  var _everyone = false;
  String? _chosen;

  Future<void> _edit(CustomerDebt c) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => EditDialog(
      title: 'تعديل ${c.name}',
      fields: [
        (label: 'اسم العميل', value: c.name, isLatin: false),
        (label: 'تليفون العميل', value: c.phone ?? '', isLatin: true),
      ],
      onSave: (typed) =>
          widget.book.editCustomer(c.id, name: typed[0], phone: typed[1]),
    ),
  );

  Future<void> _delete(CustomerDebt c) async {
    final sure = await confirm(
      context,
      title: 'مسح ${c.name}؟',
      body:
          'مش هيظهر تاني في قايمة العملا. الفواتير والعمليات القديمة هتفضل '
          'باسمه.',
      button: 'مسح العميل',
    );
    if (sure && mounted) {
      await attempt(context, () => widget.book.deleteCustomer(c.id));
    }
  }

  Future<void> _oldDebt(List<CustomerDebt> customers) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OldDebtDialog(ledger: widget.ledger, customers: customers),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _customers,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      if (!snapshot.hasData) return const SizedBox();
      final all = snapshot.requireData;
      // Without a search only who owes; a search finds the others too.
      final shown = _search.trim().isEmpty
          ? [
              for (final c in all)
                if (_everyone || c.owed != 0 || c.id == _chosen) c,
            ]
          : CustomerFields.matching(all, _search).toList();
      final chosen = all.where((c) => c.id == _chosen).firstOrNull;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الباقي على كل العملا'),
                    Amount(all.fold(0, (sum, c) => sum + c.owed)),
                  ],
                ),
                TextField(
                  onChanged: (text) => setState(() => _search = text),
                  decoration: const InputDecoration(
                    labelText: 'بحث بالاسم أو التليفون',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilterChip(
                    label: const Text('كل العملا'),
                    selected: _everyone,
                    onSelected: (on) => setState(() => _everyone = on),
                  ),
                ),
                if (widget.user.isAdmin)
                  OutlinedButton(
                    onPressed: () => _oldDebt(all),
                    child: const Text('دين من قبل البرنامج'),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? Text(
                          _search.trim().isEmpty
                              ? 'مفيش حد عليه فلوس.'
                              : 'مفيش عميل بالاسم أو الرقم ده.',
                        )
                      : ListView(
                          children: [
                            for (final c in shown)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  key: ValueKey(c.id),
                                  selected: c.id == _chosen,
                                  tileColor: HColors.surface,
                                  selectedTileColor: HColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: c.id == _chosen
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : HColors.rule,
                                      width: c.id == _chosen ? 2 : 1,
                                    ),
                                  ),
                                  title: Text(c.name),
                                  subtitle: CustomerFields.phoneText(c.phone),
                                  trailing: Amount(c.owed, size: 15),
                                  onTap: () => setState(() => _chosen = c.id),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          Expanded(
            child: chosen == null
                ? const EmptyHint(
                    'اختار عميل عشان تشوف اللي عليه، وتحصّل منه.',
                    icon: Icons.person_search_outlined,
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 20,
                      children: [
                        if (widget.user.can(Permission.creditRecord))
                          Wrap(
                            spacing: 10,
                            children: [
                              EditButton(
                                onPressed: () => _edit(chosen),
                                label: 'تعديل العميل',
                              ),
                              if (widget.user.can(Permission.cancel))
                                DeleteButton(
                                  onPressed: () => _delete(chosen),
                                  label: 'مسح العميل',
                                ),
                            ],
                          ),
                        if (chosen.owed <= 0)
                          Text('${chosen.name} مفيش عليه حاجة.')
                        else if (widget.user.can(Permission.creditRecord))
                          _CollectForm(
                            key: ValueKey('collect ${chosen.id}'),
                            customer: chosen,
                            ledger: widget.ledger,
                          )
                        else
                          const Text('مسموح لك بالمشاهدة بس.'),
                        LatestOperations(
                          key: ValueKey('latest ${chosen.id}'),
                          accountId: FonkhanaDatabase.creditId,
                          customerId: chosen.id,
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
  );
}

class _CollectForm extends StatefulWidget {
  const _CollectForm({super.key, required this.customer, required this.ledger});

  final CustomerDebt customer;
  final Ledger ledger;

  @override
  State<_CollectForm> createState() => _CollectFormState();
}

class _CollectFormState extends State<_CollectForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  var _busy = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _amount.addListener(() {
      if (_problem != null) setState(() => _problem = null);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final amount = parsePounds(_amount.text);
    if (amount == null || amount == 0) {
      setState(() => _problem = 'اكتب المبلغ بالأرقام، أكبر من صفر');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.ledger.creditCollection(
        widget.customer.id,
        amount,
        note: _note.text,
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text('اتحصّل ${formatPounds(amount)}'),
          ),
        );
      if (!mounted) return;
      _amount.clear();
      _note.clear();
    } catch (error) {
      if (mounted) setState(() => _problem = wordsFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageCard(
    title: 'تحصيل من ${widget.customer.name}',
    children: [
      Row(
        spacing: 12,
        children: [
          Expanded(
            child: TextField(
              controller: _amount,
              autofocus: true,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                suffixText: 'جنيه',
              ),
            ),
          ),
          TextButton(
            onPressed: () => _amount.text = formatPounds(widget.customer.owed),
            child: Text('الباقي كله: ${formatPounds(widget.customer.owed)}'),
          ),
        ],
      ),
      TextField(
        controller: _note,
        onSubmitted: (_) => _save(),
        decoration: const InputDecoration(labelText: 'ملاحظة (لو فيه)'),
      ),
      ListenableBuilder(
        listenable: _amount,
        builder: (context, _) => switch (parsePounds(_amount.text)) {
          final amount? when amount <= widget.customer.owed => Row(
            spacing: 8,
            children: [
              const Text('الباقي عليه بعد التحصيل'),
              Amount(widget.customer.owed - amount),
            ],
          ),
          _ => const SizedBox(),
        },
      ),
      if (_problem case final problem?)
        Semantics(
          liveRegion: true,
          child: Text(problem, style: const TextStyle(color: HColors.moneyOut)),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton(
          onPressed: _busy ? null : _save,
          child: const Text('تحصيل'),
        ),
      ),
    ],
  );
}

/// What a customer owed before the shop used the program. The admin's alone.
class _OldDebtDialog extends StatefulWidget {
  const _OldDebtDialog({required this.ledger, required this.customers});

  final Ledger ledger;
  final List<CustomerDebt> customers;

  @override
  State<_OldDebtDialog> createState() => _OldDebtDialogState();
}

class _OldDebtDialogState extends State<_OldDebtDialog> {
  final _customer = CustomerChoice();
  final _amount = TextEditingController();
  var _busy = false;
  String? _problem;

  @override
  void dispose() {
    _customer.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final amount = parsePounds(_amount.text);
    if (amount == null || amount == 0) {
      setState(() => _problem = 'اكتب المبلغ بالأرقام، أكبر من صفر');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.ledger.onCredit(
        (id) => widget.ledger.opening(
          FonkhanaDatabase.creditId,
          amount,
          customerId: id,
        ),
        customerId: _customer.chosen?.id,
        name: _customer.name.text,
        phone: _customer.phone.text,
      );
      if (mounted) closeDialog<void>(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          _problem = wordsFor(error);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const DialogTitle('دين من قبل البرنامج'),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          CustomerFields(choice: _customer, customers: widget.customers),
          TextField(
            controller: _amount,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'عليه كام',
              suffixText: 'جنيه',
            ),
          ),
          if (_problem case final problem?)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: const TextStyle(color: HColors.moneyOut),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('رجوع'),
      ),
      FilledButton(onPressed: _busy ? null : _save, child: const Text('حفظ')),
    ],
  );
}
