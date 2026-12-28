import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

/// `28/12/2026 23:05`.
String wordsForTime(DateTime at) {
  String two(int n) => '$n'.padLeft(2, '0');
  return '${at.day}/${at.month}/${at.year} ${two(at.hour)}:${two(at.minute)}';
}

/// Chooses the open day or a closed one. Typing in it searches the dates.
class DayPicker extends StatelessWidget {
  const DayPicker({
    super.key,
    required this.closed,
    required this.chosen,
    required this.onChosen,
    this.hasAll = false,
  });

  /// The choice that means every day.
  static const all = 'all';

  final List<ClosedDay> closed;

  /// A closed day's id, [all], or null for the open day.
  final String? chosen;
  final ValueChanged<String?> onChosen;
  final bool hasAll;

  @override
  Widget build(BuildContext context) => DropdownMenu<String?>(
    width: 420,
    menuHeight: 360,
    enableFilter: true,
    requestFocusOnTap: true,
    initialSelection: chosen,
    label: const Text('اليوم'),
    onSelected: onChosen,
    dropdownMenuEntries: [
      const DropdownMenuEntry(value: null, label: 'اليوم المفتوح'),
      if (hasAll) const DropdownMenuEntry(value: all, label: 'كل الأيام'),
      for (final d in closed)
        DropdownMenuEntry(
          value: d.id,
          label: 'اتقفل ${wordsForTime(d.at)} · ${d.by}',
        ),
    ],
  );
}
