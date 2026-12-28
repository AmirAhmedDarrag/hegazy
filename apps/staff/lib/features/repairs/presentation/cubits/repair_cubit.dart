import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/repair_form.dart';

@injectable
class RepairCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  RepairCubit(super.shop, @factoryParam this._ref) {
    follow('repair', (s) => s.watchRepair(_ref.id), (now) => repair = now);
  }

  final RepairRef _ref;
  late Repair repair;

  bool get records => can(Permission.repairsRecord);
  String get _device => repair.details.device;

  /// APIs & Requests ###########################################################
  Future<void> setReady({required bool ready}) {
    final what = l10n.repairStateOf(
      _device,
      ready ? l10n.repairBecameReady : l10n.repairNotReady,
    );
    return record(
      what,
      (s) => s.setRepairReady(_ref.id, ready: ready, what: what),
    );
  }

  Future<void> deliver(int collected) {
    final what = l10n.repairDeliverOf(_device);
    return record(
      what,
      (s) => s.deliverRepair(_ref.id, collected: collected, what: what),
    );
  }

  Future<void> reopen() {
    final what = l10n.repairReopenOf(_device);
    return record(what, (s) => s.reopenRepair(_ref.id, what: what));
  }
}
