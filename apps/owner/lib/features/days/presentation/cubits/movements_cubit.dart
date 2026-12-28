import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Everything that was recorded, by day, by section and by search.
@injectable
class MovementsCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  MovementsCubit(super.shop) {
    // Who may not see the closed days still sees the open one.
    follow(
      'days',
      (s) => s.watchClosedDays(),
      (all) => days = all,
      needed: false,
    );
    look();
  }

  /// The choices that are not a closed day.
  static const openDay = 'open';
  static const everyDay = 'all';

  late final search = field();
  List<ClosedDay> days = const [];
  List<RecordedOperation> all = const [];
  String day = openDay;
  String? _group;

  /// The sections an operation belongs to, with their place among the filters.
  /// One may be in several: a service on credit is under its machine and under
  /// credit.
  static Map<String, int> _groupsOf(RecordedOperation o) => {
    if (o.about == OperationKind.cardWithdrawal) l10n.groupCard: 4,
    if (o.about == OperationKind.cashIn || o.about == OperationKind.cashOut)
      l10n.sectionCash: 7,
    if (o.about == OperationKind.sale ||
        o.about == OperationKind.saleReturn) ...{
      l10n.sectionSales: 8,
      if (o.entries.any((e) => e.kind == AccountKind.machine))
        l10n.groupCard: 4,
    },
    if (o.about == OperationKind.repairPayment ||
        o.about == OperationKind.repairRefund)
      l10n.sectionRepairs: 9,
    if (o.about == OperationKind.goodsPurchase) l10n.groupGoods: 10,
    for (final e in o.entries)
      ...switch (e.kind) {
        AccountKind.drawer => {l10n.groupDrawer: 0},
        AccountKind.line => {l10n.groupVodafone: 1},
        AccountKind.instapay => {l10n.groupInstapay: 2},
        AccountKind.machine => {e.account: 3},
        AccountKind.agent => {l10n.sectionAgents: 5},
        AccountKind.credit => {l10n.sectionCredit: 6},
      },
  };

  /// Each section with how many operations it has. They keep their places while
  /// operations come in.
  List<(String, int)> get groups {
    final counts = <String, int>{};
    final places = <String, int>{};
    for (final o in all) {
      for (final MapEntry(:key, :value) in _groupsOf(o).entries) {
        counts[key] = (counts[key] ?? 0) + 1;
        places[key] = value;
      }
    }
    final names = counts.keys.toList()
      ..sort((a, b) {
        final by = places[a]!.compareTo(places[b]!);
        return by != 0 ? by : a.compareTo(b);
      });
    return [for (final n in names) (n, counts[n]!)];
  }

  /// The chosen section, while it has operations. Empty for all of them.
  String get group =>
      all.any((o) => _groupsOf(o).containsKey(_group)) ? _group! : '';

  List<RecordedOperation> get shown {
    final group = this.group;
    return group.isEmpty
        ? all
        : [
            for (final o in all)
              if (_groupsOf(o).containsKey(group)) o,
          ];
  }

  /// Event Handlers ############################################################
  void chooseGroup(String group) {
    _group = group;
    changed();
  }

  void chooseDay(String day) {
    this.day = day;
    look();
    changed();
  }

  /// APIs & Requests ###########################################################
  void look() => follow(
    'movements',
    (s) => s.watchMovements(
      closing: day == openDay || day == everyDay ? null : day,
      all: day == everyDay,
      search: search.text,
      amount: parsePounds(search.text),
    ),
    (now) => all = now,
  );
}
