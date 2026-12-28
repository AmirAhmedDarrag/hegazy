import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'money_page.dart';
import 'words.dart';

/// Everything that was recorded, by day, by section and by search.
class MovementsPage extends StatefulWidget {
  const MovementsPage({
    super.key,
    required this.user,
    required this.ledger,
    required this.days,
  });

  final SignedInUser user;
  final Ledger ledger;
  final DayBook days;

  @override
  State<MovementsPage> createState() => _MovementsPageState();
}

class _MovementsPageState extends State<MovementsPage> {
  late final _closed = widget.days.watchClosed();
  late Stream<List<RecordedOperation>> _movements = _follow();
  String? _day;
  var _search = '';
  String? _group;

  Stream<List<RecordedOperation>> _follow() => widget.days.watchMovements(
    closingId: _day == DayPicker.all ? null : _day,
    all: _day == DayPicker.all,
    search: _search,
    amount: parsePounds(_search),
  );

  /// The sections an operation belongs to. One may be in several: a service on
  /// credit is under its machine and under credit.
  static Set<String> _groupsOf(RecordedOperation o) => {
    if (o.about == OperationKind.cardWithdrawal) 'الفيزا',
    if (o.about == OperationKind.cashIn || o.about == OperationKind.cashOut)
      'النقدية',
    if (o.about == OperationKind.sale ||
        o.about == OperationKind.saleReturn) ...{
      'البيع',
      if (o.entries.any((e) => e.kind == AccountKind.machine)) 'الفيزا',
    },
    if (o.about == OperationKind.repairPayment ||
        o.about == OperationKind.repairRefund)
      'الصيانة',
    if (o.about == OperationKind.goodsPurchase) 'البضاعة',
    for (final e in o.entries)
      ...switch (e.kind) {
        AccountKind.line => const ['فودافون كاش'],
        AccountKind.instapay => const ['إنستا باي'],
        AccountKind.machine => [e.account],
        AccountKind.credit => const ['الآجل'],
        AccountKind.agent => const ['المناديب'],
        AccountKind.drawer => const ['الكاش'],
      },
  };

  /// The filters keep their places while operations come in: the machines, by
  /// name, stand between the wallets and the rest.
  static int _place(String group) => switch (group) {
    'الكاش' => 0,
    'فودافون كاش' => 1,
    'إنستا باي' => 2,
    'الفيزا' => 4,
    'المناديب' => 5,
    'الآجل' => 6,
    'النقدية' => 7,
    'البيع' => 8,
    'الصيانة' => 9,
    'البضاعة' => 10,
    _ => 3,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      Row(
        spacing: 12,
        children: [
          StreamBuilder(
            stream: _closed,
            builder: (context, closed) => DayPicker(
              closed: closed.data ?? const [],
              chosen: _day,
              hasAll: true,
              onChosen: (day) => setState(() {
                _day = day;
                _movements = _follow();
              }),
            ),
          ),
          Expanded(
            child: TextField(
              onChanged: (text) => setState(() {
                _search = text;
                _movements = _follow();
              }),
              decoration: const InputDecoration(
                labelText: 'بحث: اسم، بيان، أو مبلغ',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Expanded(
        child: StreamBuilder(
          stream: _movements,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text(wordsFor(snapshot.error!)));
            }
            if (!snapshot.hasData) return const SizedBox();
            final all = snapshot.requireData;
            final counts = <String, int>{};
            for (final o in all) {
              for (final g in _groupsOf(o)) {
                counts[g] = (counts[g] ?? 0) + 1;
              }
            }
            final groups = counts.keys.toList()
              ..sort((a, b) {
                final by = _place(a).compareTo(_place(b));
                return by != 0 ? by : a.compareTo(b);
              });
            final group = counts.containsKey(_group) ? _group : null;
            final shown = [
              for (final o in all)
                if (group == null || _groupsOf(o).contains(group)) o,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (label, value, count) in [
                      ('الكل', null, all.length),
                      for (final g in groups) (g, g, counts[g]!),
                    ])
                      ChoiceChip(
                        label: Text('$label ($count)'),
                        selected: value == group,
                        onSelected: (_) => setState(() => _group = value),
                      ),
                  ],
                ),
                if (all.length == DayBook.movementsLimit)
                  const Text(
                    'دي أحدث ${DayBook.movementsLimit} عملية. اختار يوم أو ابحث عشان تشوف الأقدم.',
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? const Center(child: Text('مفيش عمليات هنا.'))
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: HColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: HColors.rule),
                          ),
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            itemCount: shown.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, i) => OperationRow(
                              key: ValueKey(shown[i].id),
                              operation: shown[i],
                              user: widget.user,
                              ledger: widget.ledger,
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    ],
  );
}
