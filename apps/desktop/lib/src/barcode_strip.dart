import 'package:barcode/barcode.dart';
import 'package:material_ui/material_ui.dart';

/// Papers are drawn at [pixelsPerMillimetre], which is half the dots of a shop
/// printer (8 in a millimetre), so a bar can be a whole number of dots wide.
const pixelsPerMillimetre = 4.0;

/// The bars of one code, as wide as a scanner likes on the paper there is.
class Bars {
  const Bars._(this._barcode, this.code, this._modules);

  final Barcode _barcode;
  final String code;

  /// The narrowest bars and gaps in it.
  final int _modules;

  /// Null when [code] has letters that no scanner reads.
  static Bars? of(String code) {
    final ean = Barcode.ean13();
    final barcode = code.length == 13 && ean.isValid(code)
        ? ean
        : Barcode.code128();
    if (!RegExp(r'^[\x20-\x7E]+$').hasMatch(code) || !barcode.isValid(code)) {
      return null;
    }
    var narrowest = 1.0;
    for (final e in barcode.make(code, width: 1, height: 1)) {
      if (e is BarcodeBar && e.width < narrowest) narrowest = e.width;
    }
    return Bars._(barcode, code, (1 / narrowest).round());
  }

  /// How wide to draw it on [across] pixels, with the white a scanner needs on
  /// both sides. Null when it would be too fine to print.
  double? widthOn(double across) {
    final dots = (across * 2 / (_modules + 20)).floor();
    return dots < 2 ? null : _modules * (dots > 4 ? 4 : dots) / 2;
  }
}

/// [code] as bars with its digits under them, for a paper [across] pixels wide.
class BarcodeStrip extends StatelessWidget {
  const BarcodeStrip(
    this.code, {
    super.key,
    required this.across,
    this.height = 44,
  });

  final String code;
  final double across, height;

  /// Whether [code] can be read from a paper [across] pixels wide.
  static bool fits(String code, double across) =>
      Bars.of(code)?.widthOn(across) != null;

  @override
  Widget build(BuildContext context) {
    final bars = Bars.of(code);
    final width = bars?.widthOn(across);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (width != null)
          CustomPaint(size: Size(width, height), painter: _Painter(bars!)),
        SizedBox(
          width: width ?? across * .9,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              code,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: Colors.black,
                fontSize: height < 36 ? 9 : 12,
                letterSpacing: 1.5,
                height: 1.25,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Painter extends CustomPainter {
  const _Painter(this.bars);

  final Bars bars;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (final e in bars._barcode.make(
      bars.code,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Painter old) => old.bars.code != bars.code;
}
