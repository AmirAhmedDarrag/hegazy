import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'charts.dart';
import 'money_page.dart';
import 'shell.dart';
import 'words.dart';

/// Where the shop stands now, as far as the user may see.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.user,
    required this.ledger,
    required this.book,
    required this.repairs,
    required this.days,
    required this.reports,
    required this.onOpen,
  });

  final SignedInUser user;
  final Ledger ledger;
  final AccountBook book;
  final RepairBook repairs;
  final DayBook days;
  final ReportBook reports;
  final ValueChanged<Section> onOpen;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _operationsShown = 8, _repairsShown = 6;

  late final _accounts = widget.book.watchAll();
  late final _balances = widget.ledger.watchBalances();
  late final _inShop = widget.repairs.watchRepairs(
    statuses: {RepairStatus.received, RepairStatus.ready},
  );
  late final _today = widget.days.watchMovements();
  late final _report = widget.reports.watch();

  static const _daysShown = 14;
  late final _firstDay = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - _daysShown + 1);
  }();
  late final _recent = widget.reports.watch(from: _firstDay);
  late final _cash = widget.reports.watchCash(from: _firstDay);

  /// The last two weeks, as far as the user may see.
  List<Widget> _charts() {
    final days = daysBetween(_firstDay, DateTime.now());
    return [
      if (_can(Permission.profitView))
        _follow(_recent, (r) {
          final byDay = {for (final d in r.days) d.day: d};
          return PageCard(
            title: 'الأرباح في آخر $_daysShown يوم',
            children: [
              DayChart(
                days: days,
                series: const [Series.sales, Series.transfers, Series.repairs],
                valueOf: (day) => switch (byDay[day]) {
                  null => const [0, 0, 0],
                  final d => [d.sales, d.transfers, d.repairs],
                },
              ),
            ],
          );
        }),
      if (_can(Permission.cashView))
        _follow(
          _cash,
          (cash) => PageCard(
            title: 'حركة الدرج في آخر $_daysShown يوم',
            children: [
              DayChart(
                days: days,
                series: const [Series.cashIn, Series.cashOut],
                valueOf: (day) => switch (cash[day]) {
                  null => const [0, 0],
                  final c => [c.cashIn, -c.cashOut],
                },
              ),
            ],
          ),
        ),
    ];
  }

  bool _can(Permission p) => widget.user.can(p);

  Widget _follow<T>(Stream<T> stream, Widget Function(T now) build) =>
      StreamBuilder(
        stream: stream,
        builder: (context, now) => now.hasError
            ? Text(wordsFor(now.error!))
            : now.hasData
            ? build(now.requireData)
            : const SizedBox(),
      );

  Widget _money(List<Account> accounts, Map<String, int> balances) {
    Iterable<Account> of(AccountKind kind) => accounts.where(
      (a) =>
          a.kind == kind &&
          balances.containsKey(a.id) &&
          (a.active || balances[a.id] != 0),
    );
    int sum(Iterable<Account> all) =>
        all.fold(0, (sum, a) => sum + balances[a.id]!);
    final agents = of(AccountKind.agent);
    final tiles = [
      for (final (kind, section) in [
        (AccountKind.drawer, Section.cash),
        (AccountKind.line, Section.wallets),
        (AccountKind.instapay, Section.wallets),
        (AccountKind.machine, Section.machines),
      ])
        for (final a in of(kind)) (a.name, balances[a.id]!, section),
      for (final a in of(AccountKind.credit))
        ('ليك عند العملاء (آجل)', balances[a.id]!, Section.credit),
      if (agents.isNotEmpty)
        ('باقي عليك للمناديب', -sum(agents), Section.agents),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (label, amount, section) in tiles)
          SizedBox(
            width: 180,
            child: Material(
              color: HColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: HColors.rule),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => widget.onOpen(section),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: HColors.muted),
                      ),
                      Amount(amount, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _card(String title, Section section, List<Widget> children) =>
      PageCard(
        title: title,
        children: [
          ...children,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => widget.onOpen(section),
              child: const Text('افتح القسم'),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final movements = _can(Permission.movementsView);
    final charts = _charts();
    final beside = [
      if (_can(Permission.profitView))
        _follow(
          _report,
          (r) => _card('أرباح اليوم المفتوح', Section.reports, [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Amount(r.profit, size: 28),
            ),
          ]),
        ),
      if (_can(Permission.repairsView))
        _follow(_inShop, (all) {
          final ready = all.where((r) => r.status == RepairStatus.ready);
          final count = all.length == RepairBook.limit
              ? 'أكتر من ${all.length - 1}'
              : '${all.length}';
          return _card('أجهزة في الصيانة: $count', Section.repairs, [
            if (all.isEmpty) const Text('مفيش أجهزة في المحل.'),
            // Those waiting for their owners first.
            for (final r in [
              ...ready,
              ...all.where((r) => r.status != RepairStatus.ready),
            ].take(_repairsShown))
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r.number} · ${r.details.device} · '
                      '${r.details.customer}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    wordsForStatus(r.status),
                    style: const TextStyle(color: HColors.muted),
                  ),
                ],
              ),
          ]);
        }),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          _follow(
            _accounts,
            (accounts) =>
                _follow(_balances, (balances) => _money(accounts, balances)),
          ),
          if (charts.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [for (final c in charts) Expanded(child: c)],
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              if (movements)
                Expanded(
                  flex: 3,
                  child: _follow(_today, (all) {
                    final count = all.length == DayBook.movementsLimit
                        ? 'أكتر من ${all.length - 1}'
                        : '${all.length}';
                    return _card('حركات اليوم: $count', Section.movements, [
                      if (all.isEmpty) const Text('مفيش عمليات من آخر تقفيل.'),
                      for (final o in all.take(_operationsShown))
                        OperationRow(
                          key: ValueKey(o.id),
                          operation: o,
                          user: widget.user,
                          ledger: widget.ledger,
                        ),
                    ]);
                  }),
                ),
              if (beside.isNotEmpty)
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: beside,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
