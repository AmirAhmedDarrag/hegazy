import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/product_form.dart';
import '../cubits/product_form_cubit.dart';

class ProductFormScreen extends ShopScreen<ProductFormCubit> {
  /// Constructor & Data ########################################################
  const ProductFormScreen({super.key, required this.form});

  final ProductForm form;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: switch (form.action) {
      ProductAction.add => l10n.stockAdd,
      ProductAction.edit => l10n.shopEdit,
      ProductAction.receive => l10n.stockReceived,
      ProductAction.count => l10n.stockCount,
      ProductAction.serial => l10n.stockSerialEdit,
      ProductAction.removePiece => l10n.stockRemovePiece,
    },
    resizeToAvoidBottomInset: true,
  );

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ProductFormCubit cubit) =>
      SingleChildScrollView(
        padding: AppPaddings.allLg,
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.lg,
          children: [
            if (form.item case final item?)
              Text(item.name, style: context.textTheme.titleMedium),
            ...switch (form.action) {
              ProductAction.add => [
                AppChoices(
                  options: [
                    for (final kind in const [
                      (ProductSection.device, false),
                      (ProductSection.device, true),
                      (ProductSection.accessory, false),
                    ])
                      (wordsForSection(kind.$1, used: kind.$2), kind),
                  ],
                  chosen: (cubit.section, cubit.used),
                  onChosen: (kind) => cubit.setSection(kind.$1, used: kind.$2),
                ),
                ..._about(cubit),
                AppPoundsField(cubit.cost, l10n.stockCost),
                ..._goods(context, cubit),
              ],
              ProductAction.edit => [
                ..._about(cubit),
                if (cubit.can(Permission.costsView))
                  AppPoundsField(cubit.cost, l10n.stockCost),
              ],
              ProductAction.receive => [
                AppPoundsField(cubit.cost, l10n.stockCost),
                ..._goods(context, cubit),
              ],
              ProductAction.count => [
                Text(l10n.stockCountNote('${form.item!.quantity}')),
                _quantity(cubit, l10n.stockCounted),
                _reason(cubit),
              ],
              ProductAction.serial => [
                AppTextField(
                  controller: cubit.serial,
                  hintText: l10n.stockSerial,
                  labelText: l10n.stockSerial,
                ),
              ],
              ProductAction.removePiece => [
                Text(l10n.stockRemoveNote(form.piece!.serial)),
                _reason(cubit),
              ],
            },
            AppButton(
              label: form.action == ProductAction.removePiece
                  ? l10n.shopRemove
                  : l10n.shopSave,
              isLoading: cubit.isBusy,
              onPressed: cubit.save,
            ),
          ],
        ),
      );

  List<Widget> _about(ProductFormCubit cubit) => [
    AppTextField(
      controller: cubit.name,
      hintText: l10n.stockName,
      labelText: l10n.stockName,
    ),
    Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: AppTextField(
            controller: cubit.barcode,
            hintText: l10n.stockBarcodeIfAny,
            labelText: l10n.stockBarcodeIfAny,
          ),
        ),
        _scan((code) => cubit.barcode.text = code),
      ],
    ),
    AppTextButton(label: l10n.stockMakeBarcode, onPressed: cubit.makeBarcode),
    AppPoundsField(cubit.price, l10n.stockPrice),
  ];

  List<Widget> _goods(BuildContext context, ProductFormCubit cubit) => [
    if (cubit.isDevice) ...[
      Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: AppTextField(
              controller: cubit.serial,
              hintText: l10n.stockSerial,
              labelText: l10n.stockSerial,
            ),
          ),
          IconButton(
            tooltip: l10n.stockSerialAdd,
            icon: const Icon(Icons.add),
            onPressed: cubit.addSerial,
          ),
          _scan(cubit.addSerial),
        ],
      ),
      Text(l10n.stockSerialHint, style: context.textTheme.bodySmall),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final s in cubit.serials)
            InputChip(
              label: Text(s, textDirection: TextDirection.ltr),
              onDeleted: () => cubit.removeSerial(s),
            ),
        ],
      ),
    ] else
      _quantity(cubit, l10n.stockQuantityCame),
    if (cubit.goods > 0) ...[
      Text(l10n.stockPaidAsk),
      AppChoices(
        options: [(l10n.stockPaidYes, true), (l10n.shopNo, false)],
        chosen: cubit.fromDrawer,
        onChosen: (from) => cubit.setFromDrawer(from: from),
      ),
      Text(
        wordsTogether([
          l10n.stockGoodsCount('${cubit.goods}'),
          if (cubit.paid case final paid?)
            l10n.stockGoodsPaid(formatPounds(paid)),
        ]),
        style: context.textTheme.titleSmall,
      ),
    ],
  ];

  Widget _quantity(ProductFormCubit cubit, String label) => AppTextField(
    controller: cubit.quantity,
    hintText: '0',
    labelText: label,
    keyboardType: TextInputType.number,
  );

  Widget _reason(ProductFormCubit cubit) =>
      AppTextField(controller: cubit.reason, hintText: l10n.stockReason);

  Widget _scan(ValueChanged<String> onScanned) => IconButton.filled(
    tooltip: l10n.scanTitle,
    icon: const Icon(Icons.qr_code_scanner),
    onPressed: () async {
      final code = await AppNavigation.push<String>(Routes.scan);
      if (code != null) onScanned(code);
    },
  );

  /// Event Handlers & UI Logic #################################################
  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      AppNavigation.pop();
}
