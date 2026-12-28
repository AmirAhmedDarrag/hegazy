import 'package:flutter/material.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_search_field.dart';
import '../cubits/credit_cubit.dart';

class CreditScreen extends ShopScreen<CreditCubit> {
  /// Constructor & Data ########################################################
  const CreditScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionCredit);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, CreditCubit cubit) {
    final shown = cubit.shown;
    return Padding(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          AppLine(l10n.creditAll, AppAmount(cubit.owed, large: true)),
          AppSearchField(
            controller: cubit.search,
            hint: l10n.creditSearch,
            onChanged: (_) {},
          ),
          Expanded(
            child: shown.isEmpty
                ? Text(
                    cubit.search.text.trim().isEmpty
                        ? l10n.creditNobody
                        : l10n.creditNoMatch,
                  )
                : AppListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) => AppRecordTile(
                      key: ValueKey(shown[i].id),
                      title: shown[i].name,
                      subtitle: shown[i].phone,
                      trailing: AppAmount(shown[i].owed),
                      onTap: () => AppNavigation.push<void>(
                        Routes.customer,
                        extra: shown[i],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
