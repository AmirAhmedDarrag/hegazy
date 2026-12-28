import 'package:barcode/barcode.dart';
import 'package:material_ui/material_ui.dart';

/// [data] as a QR on white, for a phone to scan from the screen.
class QrBox extends StatelessWidget {
  const QrBox(this.data, {super.key, required this.size});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(20),
    child: CustomPaint(size: Size.square(size), painter: _Qr(data)),
  );
}

class _Qr extends CustomPainter {
  _Qr(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (final e in Barcode.qrCode().make(
      data,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Qr old) => old.data != data;
}
