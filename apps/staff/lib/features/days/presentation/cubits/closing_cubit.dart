import 'package:flutter/widgets.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Counting the money and closing the day.
@injectable
class ClosingCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ClosingCubit(super.shop) {
    follow('open', (s) => s.watchOpenDay(), (now) => day = now);
    follow('closed', (s) => s.watchClosedDays(), (all) => closed = all);
  }

  late OpenDay day;
  List<ClosedDay> closed = const [];
  final _counted = <String, TextEditingController>{};

  bool get mayClose => can(Permission.closingRecord);

  /// Where what was counted in [line] is typed.
  TextEditingController fieldOf(DayLine line) =>
      _counted[line.accountId] ??= field();

  /// Counted less what is expected; null until it is typed.
  int? differenceOf(DayLine line) => switch (parsePounds(fieldOf(line).text)) {
    final counted? => counted - line.expected,
    null => null,
  };

  /// What was counted, by account. Null after saying which is not a number.
  Map<String, int>? get counted {
    final all = <String, int>{};
    for (final line in day.lines) {
      final typed = fieldOf(line);
      if (typed.text.trim().isEmpty) continue;
      final counted = amount(typed, line.name);
      if (counted == null) return null;
      all[line.accountId] = counted;
    }
    return all;
  }

  /// Event Handlers ############################################################
  void clear() {
    for (final typed in _counted.values) {
      typed.clear();
    }
  }

  /// APIs & Requests ###########################################################
  /// Closes [day] as the person saw it: the computer refuses when something was
  /// recorded since.
  Future<void> closeDay(OpenDay day, Map<String, int> counted) => record(
    l10n.closeDo,
    (s) => s.closeDay(
      throughEntry: day.throughEntry,
      counted: counted,
      what: l10n.closeDo,
    ),
    done: (_) => l10n.closeDone,
  );
}
