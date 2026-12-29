import 'dart:typed_data';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

/// The shop's logo in the greys a shop printer makes of it.
class ShopLogo extends StatelessWidget {
  const ShopLogo(this.logo, {super.key, required this.height, this.width});

  final Uint8List logo;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: const ColorFilter.matrix([
      .2126, .7152, .0722, 0, 0, //
      .2126, .7152, .0722, 0, 0,
      .2126, .7152, .0722, 0, 0,
      0, 0, 0, 1, 0,
    ]),
    child: Image.memory(
      logo,
      height: height,
      width: width,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// The shop's name and how to reach it, at the top of an invoice.
class PaperHead extends StatelessWidget {
  const PaperHead(this.shop, {super.key});

  final ShopSettings shop;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (shop.logo case final logo?)
        ShopLogo(logo, height: 72, width: 180)
      else if (shop.name.isEmpty)
        const FonkhanaMark(size: 52),
      Text(
        shop.name.isEmpty ? 'فون خانة' : shop.name,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      if (shop.address.isNotEmpty)
        Text(shop.address, textAlign: TextAlign.center),
      if (shop.phone.isNotEmpty)
        Text(shop.phone, textDirection: TextDirection.ltr),
      const SizedBox(height: 8),
    ],
  );
}

/// The shop's own last words, when there are any.
class PaperFoot extends StatelessWidget {
  const PaperFoot(this.shop, {super.key});

  final ShopSettings shop;

  @override
  Widget build(BuildContext context) => shop.footer.isEmpty
      ? const SizedBox()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(shop.footer, textAlign: TextAlign.center),
        );
}
