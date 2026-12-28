import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/repair_form.dart';

/// Taking a device in, correcting what was written, and money on it.
@injectable
class RepairFormCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  RepairFormCubit(super.shop, @factoryParam this.about) {
    final repair = about.repair;
    if (repair == null) return;
    final d = repair.details;
    customer.text = d.customer;
    phone.text = d.phone ?? '';
    device.text = d.device;
    fault.text = d.fault;
    if (d.cost case final known?) cost.text = formatPounds(known);
    if (about.action == RepairAction.unrepaired) {
      money.text = formatPounds(repair.paid);
    }
  }

  final RepairForm about;
  late final customer = field();
  late final phone = field();
  late final device = field();
  late final fault = field();
  late final cost = field();

  /// What the customer pays now, or gets back.
  late final money = field();

  /// What will be left; null while the cost is not known.
  int? get left {
    final agreed = parsePounds(cost.text);
    final paid =
        about.repair?.paid ??
        (money.text.trim().isEmpty ? 0 : parsePounds(money.text));
    return agreed == null || paid == null ? null : agreed - paid;
  }

  /// The details as typed; null after saying what is wrong.
  RepairDetails? _details() {
    int? agreed;
    if (cost.text.trim().isNotEmpty) {
      agreed = amount(cost, l10n.repairCost);
      if (agreed == null) return null;
    }
    return RepairDetails(
      customer: customer.text,
      phone: phone.text,
      device: device.text,
      fault: fault.text,
      cost: agreed,
    );
  }

  /// APIs & Requests ###########################################################
  Future<void> save() async {
    final id = about.repair?.id ?? '';
    final name = device.text.trim();
    switch (about.action) {
      case RepairAction.receive:
        final details = _details();
        if (details == null) return;
        final paid = amount(money, l10n.repairPaid, empty: 0);
        if (paid == null) return;
        final what = l10n.repairReceiveOf(name);
        await record(
          what,
          (s) => s.receiveRepair(details, paid: paid, what: what),
        );
      case RepairAction.edit:
        final details = _details();
        if (details == null) return;
        final what = l10n.repairEditOf(name);
        final seen = about.repair?.details;
        await record(
          what,
          (s) => s.editRepair(id, details, seen: seen, what: what),
        );
      case RepairAction.pay:
        final paid = amount(money, l10n.moneyAmount);
        if (paid == null) return;
        final what = l10n.repairPayOf(name, formatPounds(paid));
        await record(what, (s) => s.payRepair(id, paid, what: what));
      case RepairAction.unrepaired:
        final refund = amount(money, l10n.returnRefund, empty: 0);
        if (refund == null) return;
        final what = l10n.repairBackOf(name);
        await record(
          what,
          (s) => s.giveBackUnrepaired(id, refund: refund, what: what),
        );
    }
  }
}
