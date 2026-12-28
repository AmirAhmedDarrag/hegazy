import 'dart:async';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// A day as it was closed; it never changes.
@injectable
class ClosedDayCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ClosedDayCubit(super.shop, @factoryParam ClosedDay day) {
    follow(
      'lines',
      (s) => Stream.fromFuture(s.dayLines(day.id)),
      (all) => lines = all,
    );
  }

  List<DayLine> lines = const [];
}
