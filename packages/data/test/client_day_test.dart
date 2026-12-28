import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'client_day.dart';
import 'support.dart';

void main() {
  test('28 December ends as the sheet does, and closes', () async {
    final db = FonkhanaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final admin = await addAdmin(db);
    DateTime clock() => DateTime(2026, 12, 28, 23);
    final id = await recordClientDay(db, admin, clock: clock);
    final days = DayBook(db, userId: admin, clock: clock);

    final day = await days.open();
    // Opened, in, out, and what should be there, in pounds.
    final expected = {
      // The sheet says 15546: its totals add the line numbers to the money.
      'الدرج': (28230, 17865, 30550, 15545),
      'خط 1': (12133, 0, 200, 11933),
      'خط 2': (23280, 15565, 12515, 26330),
      'إنستا باي': (940, 0, 635, 305),
      'فوري 1': (13914, 5384, 3730, 15568),
      'فوري 2': (6797, 0, 0, 6797),
      'أوباي': (4109, 5000, 612, 8497),
      'أمان': (3040, 0, 0, 3040),
    };
    expect({
      for (final l in day.lines)
        l.name: (
          l.opened ~/ 100,
          l.moneyIn ~/ 100,
          l.moneyOut ~/ 100,
          l.expected ~/ 100,
        ),
    }, expected);
    final ledger = Ledger(db, userId: admin);
    expect(await ledger.owedToAgent(id['لاشين']!), 0);
    expect(
      await ledger.profit(
        from: DateTime(2026, 12, 28),
        to: DateTime(2026, 12, 29),
      ),
      p(707),
    );

    // The drawer is counted as the sheet has it: one pound over.
    await days.close(
      throughEntry: day.throughEntry,
      counted: {id['الدرج']!: p(15546)},
    );
    final closed = await days.linesOf((await days.closed()).single.id);
    expect(closed.map((l) => l.name), expected.keys);
    final next = await days.open();
    expect(next.lines.first.opened, p(15546));
    expect(next.lines.every((l) => l.moneyIn == 0 && l.moneyOut == 0), isTrue);
  });
}
