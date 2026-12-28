import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_latest_operations.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../cubits/customer_cubit.dart';

class CustomerScreen extends ShopScreen<CustomerCubit> {
  /// Constructor & Data ########################################################
  const CustomerScreen({super.key, required this.customer});

  final CustomerDebt customer;

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: customer.name);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, CustomerCubit cubit) {
    final owed = cubit.customer.owed;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppLine(l10n.creditOwes, AppAmount(owed, large: true)),
          if (owed <= 0) Text(l10n.creditNothing),
          AppLatestOperations(cubit.latest),
        ],
      ),
    );
  }
}
