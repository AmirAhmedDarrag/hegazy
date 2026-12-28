import 'package:flutter/material.dart';

import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/widgets/pick_sheet.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/sell_cubit.dart';
import '../widgets/cart_item_widget.dart';

/// Making a sale.
class SellScreen extends ShopScreen<SellCubit> {
  /// Constructor & Data ########################################################
  const SellScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.saleNew, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, SellCubit cubit) => PopScope(
    canPop: cubit.lines.isEmpty,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _leave(cubit);
    },
    child: SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          AppSearchField(
            controller: cubit.search,
            hint: l10n.saleFind,
            onChanged: cubit.searched,
            onScanned: cubit.scanned,
          ),
          if (cubit.found case final found?) ...[
            if (found.isEmpty) Text(l10n.stockNoItems),
            for (final item in found.take(20))
              AppRecordTile(
                key: ValueKey('found ${item.id}'),
                title: wordsForItem(item),
                subtitle: wordsForStock(item),
                trailing: AppAmount(item.price),
                onTap: item.quantity > 0 ? () => cubit.take(item.id) : null,
              ),
          ] else if (cubit.lines.isEmpty)
            Padding(
              padding: AppPaddings.allXl,
              child: Text(l10n.saleStart, textAlign: .center),
            )
          else ...[
            for (final line in cubit.lines)
              CartItemWidget(key: ObjectKey(line), line: line, cubit: cubit),
            _payment(cubit),
          ],
        ],
      ),
    ),
  );

  Widget _payment(SellCubit cubit) => AppSectionCard(
    title: l10n.salePayment,
    children: [
      AppLine(l10n.saleTotal, AppAmount(cubit.total, large: true)),
      AppChoices(
        options: [for (final p in cubit.ways) (p.label, p)],
        chosen: cubit.payBy,
        onChosen: cubit.pay,
      ),
      if (cubit.payBy == PayBy.credit)
        AppCustomerFields(cubit)
      else if (cubit.payBy != PayBy.cash)
        if (cubit.accounts.isEmpty)
          Text(l10n.moneyNoAccounts)
        else
          AppChoices(
            options: [for (final a in cubit.accounts) (a.name, a.id)],
            chosen: cubit.account,
            onChosen: cubit.chooseAccount,
          ),
      AppButton(
        label: l10n.saleSell,
        isLoading: cubit.isBusy,
        onPressed: cubit.sell,
      ),
    ],
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _leave(SellCubit cubit) async {
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.saleLeave,
      message: l10n.saleLeaveBody,
      confirmText: l10n.saleLeaveYes,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && !cubit.isClosed) AppNavigation.pop();
  }

  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    super.onBlocStateChanged(context, state);
    if (state is PiecesState) _choosePiece(cubitOf(context), state);
  }

  Future<void> _choosePiece(SellCubit cubit, PiecesState state) async {
    final piece = await pickOne(l10n.saleWhich(state.item.name), [
      for (final p in state.pieces) (p.serial, p),
    ]);
    if (piece != null && !cubit.isClosed) cubit.add(state.item, piece: piece);
  }

  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      cubitOf(context).clear();
}
