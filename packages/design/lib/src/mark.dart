import 'package:flutter/widgets.dart';

import 'colors.dart';

/// The mark as each application wears it. Colours and badge both differ, so
/// that they can be told apart on one phone and in the stores.
enum MarkStyle {
  /// The shop's program on the computer: the plain mark.
  shop(HColors.navy, HColors.accent, HColors.surface),

  /// Money in and out.
  staff(HColors.navy, HColors.accent, HColors.surface),

  /// A chart to look at.
  owner(HColors.accent, HColors.navy, HColors.navy),

  /// A key.
  license(Color(0xFF7A3B12), HColors.accent, HColors.surface);

  const MarkStyle(this.ground, this.door, this.phone);
  final Color ground, door, phone;
}

/// The mark: the door of a house with a phone in it. The same drawing as
/// brand/fonkhana.svg.
class FonkhanaMark extends StatelessWidget {
  const FonkhanaMark({
    super.key,
    this.size = 48,
    this.style = MarkStyle.shop,
    this.color,
  });

  final double size;
  final MarkStyle style;

  /// The ground, when it is not the style's own: the colour the shop chose.
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'فون خانة',
    child: CustomPaint(
      size: Size.square(size),
      painter: FonkhanaMarkPainter(style, color: color),
    ),
  );
}

class FonkhanaMarkPainter extends CustomPainter {
  const FonkhanaMarkPainter(
    this.style, {
    this.corner = 116,
    this.ground = true,
    this.color,
  });

  final MarkStyle style;

  /// Radius of the ground's corners, on a drawing 512 wide. Systems that cut
  /// icons themselves need 0.
  final double corner;
  final bool ground;
  final Color? color;

  Color get _ground => color ?? style.ground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 512);
    if (ground) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, 512, 512, Radius.circular(corner)),
        Paint()..color = _ground,
      );
    }
    final line = Paint()
      ..color = style.door
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 32;
    canvas
      ..drawPath(
        Path()
          ..moveTo(92, 424)
          ..lineTo(92, 250)
          ..cubicTo(92, 150, 176, 118, 256, 72)
          ..cubicTo(336, 118, 420, 150, 420, 250)
          ..lineTo(420, 424),
        line,
      )
      ..drawRRect(
        RRect.fromLTRBR(176, 218, 336, 440, const Radius.circular(30)),
        Paint()..color = style.phone,
      )
      // The phone's button is a hole, for icons without a ground too.
      ..drawLine(
        const Offset(232, 400),
        const Offset(280, 400),
        line
          ..color = _ground
          ..strokeWidth = 18,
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
          ..color = _ground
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
        line.color = style.ground;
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
  bool shouldRepaint(FonkhanaMarkPainter old) =>
      style != old.style ||
      color != old.color ||
      corner != old.corner ||
      ground != old.ground;
}
