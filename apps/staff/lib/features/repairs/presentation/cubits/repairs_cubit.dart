import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

enum RepairFilter {
  inShop({RepairStatus.received, RepairStatus.ready}),
  ready({RepairStatus.ready}),
  delivered({RepairStatus.delivered}),
  unrepaired({RepairStatus.unrepaired});

  const RepairFilter(this.statuses);
  final Set<RepairStatus> statuses;

  String get label => switch (this) {
    inShop => l10n.repairInShop,
    ready => l10n.repairReady,
    delivered => l10n.repairDelivered,
    unrepaired => l10n.repairUnrepaired,
  };
}

@injectable
class RepairsCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  RepairsCubit(super.shop) {
    look();
  }

  late final search = field();
  RepairFilter filter = RepairFilter.inShop;
  List<Repair> all = const [];

  bool get searches => search.text.trim().isNotEmpty;

  /// Event Handlers ############################################################
  void choose(RepairFilter filter) {
    this.filter = filter;
    look();
    changed();
  }

  /// APIs & Requests ###########################################################
  /// A search looks everywhere: who asks for a device does not know its state.
  void look() => follow(
    'repairs',
    (s) => s.watchRepairs(
      statuses: searches ? null : filter.statuses,
      search: search.text,
    ),
    (now) => all = now,
  );

  Future<String?> find(String code) async {
    final hit = await ask((s) async => (id: await s.findRepair(code)));
    if (hit != null && hit.id == null) refuse(l10n.repairNoCode);
    return hit?.id;
  }
}
