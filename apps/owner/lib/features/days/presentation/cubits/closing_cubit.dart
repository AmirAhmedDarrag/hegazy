import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// The open day so far, and the days that were closed.
@injectable
class ClosingCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ClosingCubit(super.shop) {
    follow('open', (s) => s.watchOpenDay(), (now) => day = now);
    follow('closed', (s) => s.watchClosedDays(), (all) => closed = all);
  }

  late OpenDay day;
  List<ClosedDay> closed = const [];
}
