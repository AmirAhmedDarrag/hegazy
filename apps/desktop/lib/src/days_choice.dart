import 'package:material_ui/material_ui.dart';

enum Period {
  openDay('اليوم المفتوح'),
  today('النهاردة'),
  week('آخر 7 أيام'),
  month('الشهر ده'),
  lastMonth('الشهر اللي فات'),
  chosen('من يوم ليوم');

  const Period(this.label);
  final String label;
}

/// The days a report is about, from [from] up to but not including [to].
class ChosenDays {
  const ChosenDays._(this.period, this.from, this.to);

  factory ChosenDays(Period period) {
    final now = DateTime.now();
    final (from, to) = switch (period) {
      Period.openDay => (null, null),
      Period.today => (DateTime(now.year, now.month, now.day), null),
      Period.week => (DateTime(now.year, now.month, now.day - 6), null),
      Period.month => (DateTime(now.year, now.month), null),
      Period.lastMonth => (
        DateTime(now.year, now.month - 1),
        DateTime(now.year, now.month),
      ),
      Period.chosen => throw ArgumentError.value(period),
    };
    return ChosenDays._(period, from, to);
  }

  /// Both days are counted.
  ChosenDays.between(DateTime first, DateTime last)
    : this._(
        Period.chosen,
        DateTime(first.year, first.month, first.day),
        DateTime(last.year, last.month, last.day + 1),
      );

  final Period period;

  /// Null for what is recorded since the last closing.
  final DateTime? from;

  /// Null for up to now.
  final DateTime? to;

  DateTime? get last =>
      to == null ? null : DateTime(to!.year, to!.month, to!.day - 1);
}

/// The periods in a row; the last of them asks for the days.
class DaysChoice extends StatelessWidget {
  const DaysChoice({
    super.key,
    required this.chosen,
    required this.onChosen,
    this.begins = Period.today,
  });

  final ChosenDays chosen;
  final ValueChanged<ChosenDays> onChosen;

  /// [Period.today], or [Period.openDay] in its place.
  final Period begins;

  Future<void> _choose(BuildContext context, Period period) async {
    if (period != Period.chosen) return onChosen(ChosenDays(period));
    final days = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: chosen.period == Period.chosen
          ? DateTimeRange(start: chosen.from!, end: chosen.last!)
          : null,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'اختار أول يوم وآخر يوم',
      saveText: 'اعرض',
      builder: (context, picker) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: picker,
          ),
        ),
      ),
    );
    if (days != null) onChosen(ChosenDays.between(days.start, days.end));
  }

  static String _date(DateTime day) => '${day.day}/${day.month}/${day.year}';

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final p in Period.values)
        if (p == begins || p.index > Period.today.index)
          ChoiceChip(
            label: Text(
              p == Period.chosen && chosen.period == p
                  ? 'من ${_date(chosen.from!)} لـ ${_date(chosen.last!)}'
                  : p.label,
            ),
            showCheckmark: false,
            selected: p == chosen.period,
            onSelected: (_) => _choose(context, p),
          ),
    ],
  );
}
