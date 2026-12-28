import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/repair_ref.dart';

@injectable
class RepairCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  RepairCubit(super.shop, @factoryParam this._ref) {
    follow('repair', (s) => s.watchRepair(_ref.id), (now) => repair = now);
  }

  final RepairRef _ref;
  late Repair repair;
}
