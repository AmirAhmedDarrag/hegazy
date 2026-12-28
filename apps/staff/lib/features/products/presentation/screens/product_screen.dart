import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/product_form.dart';
import '../cubits/product_cubit.dart';

/// One item: what is known of it, its devices, and what happened to it.
class ProductScreen extends ShopScreen<ProductCubit> {
  /// Constructor & Data ########################################################
  const ProductScreen({super.key, required this.product});

  final ProductRef product;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: product.name.isEmpty ? l10n.sectionProducts : product.name,
  );

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ProductCubit cubit) {
    final StockDetails(:item, :pieces, :history) = cubit.details;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppSectionCard(
            title: item.active ? item.name : l10n.stockStoppedName(item.name),
            children: [
              AppLine(
                l10n.stockKind,
                Text(wordsForSection(item.section, used: item.used)),
              ),
              AppLine(l10n.stockQuantity, Text('${item.quantity}')),
              AppLine(l10n.stockPrice, AppAmount(item.price)),
              if (cubit.can(Permission.costsView))
                AppLine(l10n.stockLastCost, switch (item.cost) {
                  final cost? => AppAmount(cost),
                  null => Text(l10n.shopNotWritten),
                }),
              AppLine(
                l10n.stockBarcode,
                Text(
                  item.barcode ?? l10n.shopNotWritten,
                  textDirection: item.barcode == null
                      ? null
                      : TextDirection.ltr,
                ),
              ),
            ],
          ),
          if (cubit.records) _actions(cubit, item),
          if (pieces.isNotEmpty)
            AppSectionCard(
              title: l10n.stockDevices,
              children: [
                for (final p in pieces) _piece(context, cubit, item, p),
              ],
            ),
          AppSectionCard(
            title: l10n.stockHistory,
            children: [
              if (history.isEmpty) Text(l10n.stockNoHistory),
              for (final h in history)
                AppLine(
                  wordsTogether([
                    wordsForReason(h.reason),
                    if (h.reason == StockReason.received && h.paid)
                      l10n.stockPaidFromDrawer,
                    ?h.serial,
                    ?h.note,
                    wordsForTime(h.at),
                    h.by,
                  ]),
                  Text(
                    h.quantity > 0 ? '+${h.quantity}' : '${h.quantity}',
                    textDirection: TextDirection.ltr,
                    style: context.textTheme.titleSmall,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actions(ProductCubit cubit, StockItem item) => Column(
    crossAxisAlignment: .stretch,
    spacing: AppSpacing.sm,
    children: [
      if (item.active) ...[
        AppButton(
          label: l10n.stockReceived,
          onPressed: () => _form(ProductAction.receive, item),
        ),
        AppOutlinedButton(
          label: l10n.shopEdit,
          onPressed: () => _form(ProductAction.edit, item),
        ),
        if (item.section == ProductSection.accessory)
          AppOutlinedButton(
            label: l10n.stockCount,
            onPressed: () => _form(ProductAction.count, item),
          ),
      ],
      if (item.quantity == 0 || !item.active)
        AppOutlinedButton(
          label: item.active ? l10n.stockStop : l10n.stockResume,
          isLoading: cubit.isBusy,
          onPressed: () => cubit.setActive(active: !item.active),
        ),
    ],
  );

  Widget _piece(
    BuildContext context,
    ProductCubit cubit,
    StockItem item,
    StockPiece piece,
  ) => Container(
    padding: AppPaddings.hMdVSm,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(
        color: piece.id == product.piece
            ? context.colorScheme.primary
            : context.colorScheme.outline,
        width: piece.id == product.piece ? 2 : 1,
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(piece.serial, textDirection: TextDirection.ltr),
              if (piece.cost case final cost?)
                Text(
                  l10n.stockBoughtFor(formatPounds(cost)),
                  style: context.textTheme.bodySmall,
                ),
            ],
          ),
        ),
        if (cubit.records) ...[
          IconButton(
            tooltip: l10n.stockSerialEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _form(ProductAction.serial, item, piece),
          ),
          IconButton(
            tooltip: l10n.shopRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _form(ProductAction.removePiece, item, piece),
          ),
        ],
      ],
    ),
  );

  /// Event Handlers & UI Logic #################################################
  void _form(ProductAction action, StockItem item, [StockPiece? piece]) =>
      AppNavigation.push<void>(
        Routes.productForm,
        extra: (action: action, item: item, piece: piece),
      );
}
