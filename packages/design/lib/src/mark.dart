import 'package:flutter/widgets.dart';

import 'colors.dart';

/// The mark as each application wears it. Colours and badge both differ, so
/// that they can be told apart on one phone and in the stores.
enum MarkStyle {
  /// The shop's program on the computer: the plain mark.
  shop(HColors.navy, HColors.surface, HColors.accent),

  /// Money in and out.
  staff(HColors.navy, HColors.surface, HColors.accent),

  /// A chart to look at.
  owner(HColors.surface, HColors.navy, HColors.moneyIn),

  /// A key.
  license(HColors.moneyIn, HColors.surface, HColors.surface);

  const MarkStyle(this.ground, this.phone, this.letter);
  final Color ground, phone, letter;
}

/// The mark: the letter ح inside a phone. The same drawing as brand/1-haa.svg.
class HegazyMark extends StatelessWidget {
  const HegazyMark({super.key, this.size = 48, this.style = MarkStyle.shop});

  final double size;
  final MarkStyle style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'حجازي',
    child: CustomPaint(
      size: Size.square(size),
      painter: HegazyMarkPainter(style),
    ),
  );
}

class HegazyMarkPainter extends CustomPainter {
  const HegazyMarkPainter(this.style, {this.corner = 116, this.ground = true});

  final MarkStyle style;

  /// Radius of the ground's corners, on a drawing 512 wide. Systems that cut
  /// icons themselves need 0.
  final double corner;
  final bool ground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 512);
    if (ground) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, 512, 512, Radius.circular(corner)),
        Paint()..color = style.ground,
      );
    }
    final line = Paint()
      ..color = style.phone
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 24;
    canvas.drawRRect(
      RRect.fromLTRBR(126, 64, 386, 448, const Radius.circular(52)),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(190, 190)
        ..cubicTo(226, 158, 276, 164, 330, 188)
        ..cubicTo(246, 198, 188, 244, 188, 302)
        ..cubicTo(188, 362, 254, 382, 330, 352),
      line
        ..color = style.letter
        ..strokeWidth = 34,
    );
    if (style != MarkStyle.shop) _badge(canvas);
  }

  /// A disc over the phone's lower corner, set apart by a ring of the ground.
  void _badge(Canvas canvas) {
    const centre = Offset(376, 382);
    canvas
      ..drawCircle(
        centre,
        98,
        Paint()
          ..color = style.ground
          ..blendMode = ground ? BlendMode.srcOver : BlendMode.clear,
      )
      ..drawCircle(
        centre,
        82,
        Paint()
          ..color = style == MarkStyle.owner
              ? HColors.moneyIn
              : HColors.surface,
      )
      ..save()
      ..translate(centre.dx, centre.dy);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 16;
    switch (style) {
      case MarkStyle.shop:
        break;
      case MarkStyle.staff:
        canvas
          ..drawPath(
            Path()
              ..moveTo(-40, -22)
              ..lineTo(40, -22)
              ..moveTo(18, -44)
              ..lineTo(40, -22)
              ..lineTo(18, 0),
            line..color = HColors.moneyIn,
          )
          ..drawPath(
            Path()
              ..moveTo(40, 26)
              ..lineTo(-40, 26)
              ..moveTo(-18, 4)
              ..lineTo(-40, 26)
              ..lineTo(-18, 48),
            line..color = HColors.moneyOut,
          );
      case MarkStyle.owner:
        canvas.drawPath(
          Path()
            ..moveTo(-34, 36)
            ..lineTo(-34, 8)
            ..moveTo(0, 36)
            ..lineTo(0, -14)
            ..moveTo(34, 36)
            ..lineTo(34, -38),
          line
            ..color = HColors.surface
            ..strokeWidth = 20,
        );
      case MarkStyle.license:
        line.color = HColors.moneyIn;
        canvas
          ..rotate(-.785)
          ..drawCircle(const Offset(-28, 0), 22, line)
          ..drawPath(
            Path()
              ..moveTo(-4, 0)
              ..lineTo(52, 0)
              ..lineTo(52, 22)
              ..moveTo(26, 0)
              ..lineTo(26, 18),
            line,
          );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HegazyMarkPainter old) =>
      style != old.style || corner != old.corner || ground != old.ground;
}
