import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

import 'barcode_strip.dart';
import 'paper_head.dart';

double labelAcross(ShopSettings shop) => shop.labelWidth * pixelsPerMillimetre;

/// A label of the size in the settings: lines of words, then the bars.
class _Label extends StatelessWidget {
  const _Label({required this.shop, required this.code, required this.lines});

  final ShopSettings shop;
  final String code;
  final List<Widget> lines;

  /// A shorter label has no room for the shop's name over three lines.
  bool get _named =>
      shop.name.isNotEmpty && (lines.length < 3 || shop.labelHeight >= 25);

  @override
  Widget build(BuildContext context) {
    final height = shop.labelHeight * pixelsPerMillimetre;
    final across = labelAcross(shop);
    return Container(
      width: across,
      height: height,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: Colors.black,
          fontSize: (height / 10.5).clamp(8, 14),
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_named)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  if (shop.logo case final logo?) ShopLogo(logo, height: 12),
                  Flexible(child: Text(shop.name)),
                ],
              ),
            ...lines,
            const Spacer(),
            Center(
              child: BarcodeStrip(
                code,
                across: across,
                height: (height * .3).clamp(22, 60),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What is stuck on a box, or on a used device by its [serial].
class ProductLabel extends StatelessWidget {
  const ProductLabel(this.item, {super.key, required this.shop, this.serial});

  final StockItem item;
  final ShopSettings shop;
  final String? serial;

  @override
  Widget build(BuildContext context) => _Label(
    shop: shop,
    code: serial ?? item.barcode!,
    lines: [
      Text(item.name, textAlign: TextAlign.center),
      Text(
        '${item.used ? 'مستعمل · ' : ''}${formatPounds(item.price)} جنيه',
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ],
  );
}

/// What is stuck on a device left for repair.
class RepairSticker extends StatelessWidget {
  const RepairSticker(this.repair, {super.key, required this.shop});

  final Repair repair;
  final ShopSettings shop;

  @override
  Widget build(BuildContext context) => _Label(
    shop: shop,
    code: repair.barcode,
    lines: [
      Row(
        spacing: 6,
        children: [
          Text(
            '${repair.number}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Expanded(child: Text(repair.details.customer)),
        ],
      ),
      Text(repair.details.device),
      Text(repair.details.fault),
    ],
  );
}
