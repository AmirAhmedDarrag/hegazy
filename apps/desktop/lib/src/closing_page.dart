import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'form_dialog.dart';
import 'money_page.dart';
import 'words.dart';

/// Counting the money and closing the day; and the days closed before.
class ClosingPage extends StatefulWidget {
  const ClosingPage({super.key, required this.user, required this.days});

  final SignedInUser user;
  final DayBook days;

  @override
  State<ClosingPage> createState() => _ClosingPageState();
}

class _ClosingPageState extends State<ClosingPage> {
  late final _open = widget.days.watchOpen();
  late final _closed = widget.days.watchClosed();

  /// What was typed as counted, by account id.
  final _counted = <String, TextEditingController>{};
  String? _chosen;
  Future<List<DayLine>>? _lines;
  var _busy = false;

  @override
  void dispose() {
    for (final c in _counted.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _choose(String? day) => setState(() {
    _chosen = day;
    _lines = day == null ? null : widget.days.linesOf(day);
  });

  void _tell(String words) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(words)));

  Future<void> _close(OpenDay day) async {
    final counted = <String, int>{};
    for (final line in day.lines) {
      final typed = _counted[line.accountId]?.text.trim() ?? '';
      if (typed.isEmpty) continue;
      final amount = parsePounds(typed);
      if (amount == null) {
        _tell('الفعلي في ${line.name} مش رقم صحيح');
        return;
      }
      counted[line.accountId] = amount;
    }
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => _Confirm(day: day, counted: counted),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final id = await widget.days.close(
        throughEntry: day.throughEntry,
        counted: counted,
      );
      if (!mounted) return;
      for (final c in _counted.values) {
        c.clear();
      }
      _choose(id);
      _tell('اليوم اتقفل');
    } catch (error) {
      if (mounted) _tell(wordsFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _closed,
    builder: (context, closed) {
      final days = closed.data ?? const <ClosedDay>[];
      final chosen = days.where((d) => d.id == _chosen).firstOrNull;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          DayPicker(
            // Built again when the choice changes from here.
            key: ValueKey((_chosen, days.length)),
            closed: days,
            chosen: chosen?.id,
            onChosen: _choose,
          ),
          const SizedBox(height: 14),
          Expanded(child: chosen == null ? _openDay() : _closedDay(chosen)),
        ],
      );
    },
  );

  Widget _openDay() => StreamBuilder(
    stream: _open,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      if (!snapshot.hasData) return const SizedBox();
      final day = snapshot.requireData;
      final mayClose = widget.user.can(Permission.closingRecord);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            day.since == null
                ? 'من أول ما البرنامج اشتغل'
                : 'من آخر تقفيل: ${wordsForTime(day.since!)}',
          ),
          Expanded(
            child: SingleChildScrollView(
              child: _DayTable(
                lines: day.lines,
                counted: mayClose
                    ? (line) =>
                          _counted[line.accountId] ??= TextEditingController()
                    : null,
              ),
            ),
          ),
          // Always in sight, however many accounts there are.
          if (mayClose)
            Row(
              spacing: 16,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _close(day),
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('قفل اليوم'),
                ),
                const Expanded(
                  child: Text(
                    'عدّ الفلوس واكتب الفعلي. اللي تسيبه فاضي هيتسجل إنه ما '
                    'اتعدّش، ورصيده يكمّل زي ما هو.',
                    style: TextStyle(color: HColors.muted),
                  ),
                ),
              ],
            ),
        ],
      );
    },
  );

  Widget _closedDay(ClosedDay day) => FutureBuilder(
    future: _lines,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(wordsFor(snapshot.error!)));
      }
      if (!snapshot.hasData) return const SizedBox();
      return ListView(
        children: [
          Text(
            [
              if (day.since case final since?) 'من ${wordsForTime(since)}',
              'لحد ${wordsForTime(day.at)}',
              'قفله ${day.by}',
            ].join(' · '),
          ),
          const SizedBox(height: 10),
          _DayTable(lines: snapshot.requireData),
        ],
      );
    },
  );
}

class _DayTable extends StatelessWidget {
  const _DayTable({required this.lines, this.counted});

  final List<DayLine> lines;

  /// The field of a line's count; null when the day is only shown.
  final TextEditingController Function(DayLine)? counted;

  @override
  Widget build(BuildContext context) {
    int sum(int Function(DayLine) of) => lines.fold(0, (n, l) => n + of(l));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: HColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HColors.rule),
      ),
      child: Column(
        children: [
          _row(const Text('الحساب'), [
            for (final title in [
              'بدأ',
              'داخل',
              'خارج',
              'ناهي',
              'فعلي',
              'الفرق',
            ])
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: HColors.muted,
                ),
              ),
          ]),
          for (final l in lines) ...[const Divider(height: 1), _line(l)],
          const Divider(height: 1, thickness: 2),
          _row(
            const Text(
              'المجموع',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            [
              Amount(sum((l) => l.opened)),
              Amount(sum((l) => l.moneyIn)),
              Amount(sum((l) => l.moneyOut)),
              Amount(sum((l) => l.expected)),
              if (counted == null) ...[
                Amount(sum((l) => l.counted ?? l.expected)),
                Amount(sum((l) => l.difference), signed: true),
              ] else ...[
                const SizedBox(),
                const SizedBox(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(DayLine l) {
    final field = counted?.call(l);
    return _row(
      Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      [
        Amount(l.opened),
        Amount(l.moneyIn),
        Amount(l.moneyOut),
        Amount(l.expected),
        if (field != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: Semantics(
              label: 'الفعلي في ${l.name}',
              child: TextField(
                key: ValueKey('counted ${l.accountId}'),
                controller: field,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.all(10),
                ),
              ),
            ),
          )
        else if (l.counted case final c?)
          Amount(c)
        else
          const Text('ما اتعدّش', style: TextStyle(color: HColors.muted)),
        if (field != null)
          ListenableBuilder(
            listenable: field,
            builder: (_, _) => switch (parsePounds(field.text)) {
              final c? => Amount(c - l.expected, signed: true),
              null => const SizedBox(),
            },
          )
        else
          Amount(l.difference, signed: true),
      ],
    );
  }

  Widget _row(Widget name, List<Widget> cells) => SizedBox(
    height: 52,
    child: Row(
      children: [
        Expanded(flex: 4, child: name),
        for (final cell in cells)
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: cell,
            ),
          ),
      ],
    ),
  );
}

class _Confirm extends StatelessWidget {
  const _Confirm({required this.day, required this.counted});

  final OpenDay day;
  final Map<String, int> counted;

  @override
  Widget build(BuildContext context) {
    final off = [
      for (final l in day.lines)
        if (counted[l.accountId] case final c? when c != l.expected)
          (l.name, c - l.expected),
    ];
    final missed = [
      for (final l in day.lines)
        if (!counted.containsKey(l.accountId)) l.name,
    ];
    return AlertDialog(
      title: const DialogTitle('قفل اليوم؟'),
      scrollable: true,
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (off.isEmpty)
              const Text('مفيش فروق.')
            else ...[
              const Text('الفروق دي هتتسجل باسمك:'),
              for (final (name, difference) in off)
                Row(
                  spacing: 8,
                  children: [Text(name), Amount(difference, signed: true)],
                ),
            ],
            if (missed.isNotEmpty) Text('ما اتعدّش: ${missed.join('، ')}'),
            const Text('اليوم بعد ما يتقفل ما بيتعدلش.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('رجوع'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('قفل'),
        ),
      ],
    );
  }
}
