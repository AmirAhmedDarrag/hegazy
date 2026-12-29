import 'dart:async';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'form_dialog.dart';
import 'money_page.dart';
import 'words.dart';

/// The admin's page: the shop's lines and machines, and what every account held
/// when the shop began using the program.
class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key, required this.ledger, required this.book});

  final Ledger ledger;
  final AccountBook book;

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  late final _rows = widget.ledger.watchBalances().asyncMap(
    (_) async => (await widget.book.all(), await widget.ledger.openings()),
  );

  Future<void> _edit(AccountKind kind, {Account? account, int opening = 0}) =>
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _AccountDialog(
          kind: kind,
          account: account,
          opening: opening,
          ledger: widget.ledger,
          book: widget.book,
        ),
      );

  Future<void> _setActive(Account a) async {
    try {
      await widget.book.setActive(a.id, active: !a.active);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(wordsFor(error))));
    }
  }

  Future<void> _delete(Account a) async {
    final sure = await confirm(
      context,
      title: 'مسح ${a.name}؟',
      body:
          'مش هيظهر تاني في البرنامج. العمليات القديمة هتفضل في الحركات '
          'والتقارير باسمه.',
      button: 'مسح الحساب',
    );
    if (sure && mounted) {
      await attempt(context, () => widget.book.delete(a.id));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _rows,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      if (!snapshot.hasData) return const SizedBox();
      final (all, openings) = snapshot.requireData;
      final shown = [
        for (final a in all)
          // What customers owed is entered in its own section.
          if (a.kind != AccountKind.credit) a,
      ]..sort((a, b) => a.kind.index.compareTo(b.kind.index));
      return ListView(
        padding: const EdgeInsets.only(top: 16),
        children: [
          Row(
            spacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => _edit(AccountKind.line),
                icon: const Icon(Icons.add),
                label: const Text('خط فودافون كاش'),
              ),
              FilledButton.icon(
                onPressed: () => _edit(AccountKind.machine),
                icon: const Icon(Icons.add),
                label: const Text('مكنة'),
              ),
              FilledButton.icon(
                onPressed: () => _edit(AccountKind.agent),
                icon: const Icon(Icons.add),
                label: const Text('مندوب'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final a in shown)
            Container(
              key: ValueKey(a.id),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: HColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: HColors.rule),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.active ? a.name : '${a.name} (مقفول)',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if ((a.phone ?? '').isNotEmpty)
                          Text(a.phone!, textDirection: TextDirection.ltr),
                      ],
                    ),
                  ),
                  Text(_openingLabel(a.kind)),
                  SizedBox(
                    width: 110,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Amount((openings[a.id] ?? 0).abs()),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _edit(
                      a.kind,
                      account: a, // Stored below zero for an agent.
                      opening: (openings[a.id] ?? 0).abs(),
                    ),
                    child: const Text('تعديل'),
                  ),
                  SizedBox(
                    width: 80,
                    child: _isNamed(a.kind)
                        ? TextButton(
                            onPressed: () => _setActive(a),
                            child: Text(a.active ? 'قفل' : 'فتح'),
                          )
                        : null,
                  ),
                  SizedBox(
                    width: 80,
                    child: _isNamed(a.kind)
                        ? TextButton(
                            onPressed: () => _delete(a),
                            child: const Text('مسح'),
                          )
                        : null,
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Those the admin adds. The drawer and InstaPay are always there.
bool _isNamed(AccountKind kind) =>
    kind == AccountKind.line ||
    kind == AccountKind.machine ||
    kind == AccountKind.agent;

String _openingLabel(AccountKind kind) =>
    kind == AccountKind.agent ? 'الباقي له أول المدة' : 'رصيد أول المدة';

/// Adds or corrects one account. The drawer and InstaPay have
/// only an opening.
class _AccountDialog extends StatefulWidget {
  const _AccountDialog({
    required this.kind,
    required this.account,
    required this.opening,
    required this.ledger,
    required this.book,
  });

  final AccountKind kind;
  final Account? account;
  final int opening;
  final Ledger ledger;
  final AccountBook book;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  late final _name = TextEditingController(text: widget.account?.name);
  late final _phone = TextEditingController(text: widget.account?.phone);
  late final _opening = TextEditingController(
    text: widget.opening == 0 ? '' : formatPounds(widget.opening),
  );
  late String? _id = widget.account?.id;
  var _busy = false;
  String? _problem;

  bool get _hasPhone =>
      widget.kind == AccountKind.line || widget.kind == AccountKind.agent;
  bool get _hasName => _isNamed(widget.kind);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final typed = _opening.text.trim();
    final opening = typed.isEmpty ? 0 : parsePounds(typed);
    if (opening == null) {
      setState(() => _problem = 'اكتب الرصيد بالأرقام');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final phone = _hasPhone ? _phone.text : null;
      if (_id case final id?) {
        if (_hasName) {
          await widget.book.edit(id, name: _name.text, phone: phone);
        }
      } else {
        // Kept, so that trying again after a failure does not add it twice.
        _id = await switch (widget.kind) {
          AccountKind.line => widget.book.addLine(
            name: _name.text,
            phone: phone,
          ),
          AccountKind.agent => widget.book.addAgent(
            name: _name.text,
            phone: phone,
          ),
          _ => widget.book.addMachine(_name.text),
        };
      }
      if (opening != widget.opening) {
        await widget.ledger.setOpening(_id!, opening);
      }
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
    title: DialogTitle(switch (widget.account) {
      final account? => 'تعديل ${account.name}',
      null => switch (widget.kind) {
        AccountKind.line => 'خط فودافون كاش جديد',
        AccountKind.agent => 'مندوب جديد',
        _ => 'مكنة جديدة',
      },
    }),
    content: SizedBox(
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          if (_hasName)
            TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: switch (widget.kind) {
                  AccountKind.line => 'اسم الخط',
                  AccountKind.agent => 'اسم المندوب',
                  _ => 'اسم المكنة',
                },
              ),
            ),
          if (_hasPhone)
            TextField(
              controller: _phone,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: widget.kind == AccountKind.agent
                    ? 'تليفون المندوب'
                    : 'رقم الخط',
              ),
            ),
          TextField(
            controller: _opening,
            autofocus: !_hasName,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: _openingLabel(widget.kind),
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
