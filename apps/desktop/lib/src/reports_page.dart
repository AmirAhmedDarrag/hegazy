import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'charts.dart';
import 'days_choice.dart';
import 'money_page.dart';
import 'words.dart';

String _date(DateTime day) => '${day.day}/${day.month}/${day.year}';

/// What the shop earned over a time, and from what.
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.reports});

  final ReportBook reports;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  var _days = ChosenDays(Period.openDay);
  late var _report = _follow();

  Stream<ShopReport> _follow() =>
      widget.reports.watch(from: _days.from, to: _days.to);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      DaysChoice(
        begins: Period.openDay,
        chosen: _days,
        onChosen: (days) => setState(() {
          _days = days;
          _report = _follow();
        }),
      ),
      const SizedBox(height: 16),
      Expanded(
        child: StreamBuilder(
          stream: _report,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(wordsFor(snapshot.error!));
            if (!snapshot.hasData) return const SizedBox();
            return SingleChildScrollView(
              child: _Report(
                snapshot.requireData,
                from: _days.from,
                to: _days.to,
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _Report extends StatelessWidget {
  const _Report(this.report, {this.from, this.to});

  final ShopReport report;

  /// The days chosen. Null for the open day.
  final DateTime? from, to;

  /// The whole period, or for a very long one the days that earned something.
  List<DateTime> _chartDays() {
    if (from == null) return const [];
    final last = to == null
        ? DateTime.now()
        : DateTime(to!.year, to!.month, to!.day - 1);
    final all = daysBetween(from!, last);
    return all.length <= 62
        ? all
        : [for (final d in report.days.reversed) d.day];
  }

  @override
  Widget build(BuildContext context) {
    final r = report;
    final byDay = {for (final d in r.days) d.day: d};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        PageCard(
          title: 'الأرباح',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (label, amount, size) in [
                  ('الإجمالي', r.profit, 32.0),
                  ('البيع', r.sales.profit, 20.0),
                  ('التحويلات والمكن', r.transfers, 20.0),
                  ('الصيانة', r.repairs, 20.0),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(color: HColors.muted),
                        ),
                        Amount(amount, size: size),
                      ],
                    ),
                  ),
              ],
            ),
            if (r.repairs != 0)
              const Text(
                'الصيانة هي اللي اتحصّل من العملاء، من غير خصم تمن قطع الغيار.',
                style: TextStyle(color: HColors.muted),
              ),
            if (r.sales.unknownCost > 0)
              Text(
                'فيه ${r.sales.unknownCost} قطعة اتباعت من غير سعر شراء، '
                'فمش محسوب لها ربح.',
                style: const TextStyle(color: HColors.muted),
              ),
          ],
        ),
        if (_chartDays() case final days when days.length > 1)
          PageCard(
            title: 'الأرباح يوم بيوم',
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
          ),
        PageCard(
          title: 'اللي عدّى على كل خط ومكنة',
          children: [
            BarList([
              for (final a in r.accounts) (a.name, a.moved),
            ], empty: 'لسه مفيش تحويلات في المدة دي.'),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Expanded(
              child: PageCard(
                title: 'البيع',
                children: [
                  _Line('عدد الفواتير', Text('${r.sales.count}')),
                  _Line('المبيعات', Amount(r.sales.sold)),
                  _Line('المرتجع', Amount(r.sales.returned)),
                  _Line('الربح', Amount(r.sales.profit)),
                ],
              ),
            ),
            Expanded(
              child: PageCard(
                title: 'حركة ما بتتحسبش في الأرباح',
                children: [
                  _Line('نقدية داخل', Amount(r.cashIn)),
                  _Line('نقدية خارج (زي المصاريف)', Amount(r.cashOut)),
                  _Line('بضاعة اتدفعت من الدرج', Amount(r.goodsBought)),
                  _Line('فروق التقفيل', Amount(r.differences)),
                ],
              ),
            ),
          ],
        ),
        PageCard(
          title: 'التحويلات والمكن',
          children: [
            if (r.accounts.isEmpty)
              const Text('مفيش عمليات في المدة دي.')
            else
              _Grid(
                const ['الحساب', 'عدد العمليات', 'المبالغ', 'الربح'],
                [
                  for (final a in r.accounts)
                    [
                      Text(a.name),
                      Text('${a.count}'),
                      Amount(a.moved),
                      Amount(a.profit),
                    ],
                ],
              ),
          ],
        ),
        if (r.days.length > 1)
          PageCard(
            title: 'يوم بيوم',
            children: [
              _Grid(
                const [
                  'اليوم',
                  'البيع',
                  'التحويلات والمكن',
                  'الصيانة',
                  'الإجمالي',
                ],
                [
                  for (final d in r.days)
                    [
                      Text(_date(d.day)),
                      Amount(d.sales),
                      Amount(d.transfers),
                      Amount(d.repairs),
                      Amount(d.total),
                    ],
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      value,
    ],
  );
}

class _Grid extends StatelessWidget {
  const _Grid(this.titles, this.rows);

  final List<String> titles;
  final List<List<Widget>> rows;

  @override
  Widget build(BuildContext context) => Table(
    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
    border: const TableBorder(
      horizontalInside: BorderSide(color: HColors.rule),
    ),
    children: [
      for (final cells in [
        [
          for (final t in titles)
            Text(t, style: const TextStyle(color: HColors.muted)),
        ],
        ...rows,
      ])
        TableRow(
          children: [
            for (final cell in cells)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: cell,
                ),
              ),
          ],
        ),
    ],
  );
}
