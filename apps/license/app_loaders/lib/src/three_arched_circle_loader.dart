// Animation logic adapted from loading_animation_widget (BSD-3-Clause).
// https://pub.dev/packages/loading_animation_widget — three_arched_circle + Arc helper.

import 'dart:math' as math;

import 'package:flutter/material.dart';

extension _LoaderAnimEval on AnimationController {
  T eval<T>(Tween<T> tween, {Curve curve = Curves.linear}) =>
      tween.transform(curve.transform(value));
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(
    this._color,
    this._strokeWidth,
    this._startAngle,
    this._sweepAngle,
  );

  final Color _color;
  final double _strokeWidth;
  final double _startAngle;
  final double _sweepAngle;

  static Widget draw({
    required Color color,
    required double size,
    required double strokeWidth,
    required double startAngle,
    required double endAngle,
  }) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _ArcPainter(color, strokeWidth, startAngle, endAngle),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.height / 2,
    );
    final paint = Paint()
      ..color = _color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _strokeWidth;
    canvas.drawArc(rect, _startAngle, _sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

const double _kGapAngle = math.pi / 12;
const double _kMinAngle = math.pi / 36;

/// Three arcs that shrink/expand while rotating (same visual as the pub package default).
class ThreeArchedCircleLoader extends StatefulWidget {
  const ThreeArchedCircleLoader({
    super.key,
    required this.color,
    required this.size,
  });

  final double size;
  final Color color;

  @override
  State<ThreeArchedCircleLoader> createState() =>
      _ThreeArchedCircleLoaderState();
}

class _ThreeArchedCircleLoaderState extends State<ThreeArchedCircleLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final size = widget.size;
    final ringWidth = size * 0.08;

    const firstRotationInterval = Interval(0.0, 0.5, curve: Curves.easeInOut);
    const firstArchInterval = Interval(0.0, 0.4, curve: Curves.easeInOut);
    const secondRotationInterval = Interval(0.5, 1.0, curve: Curves.easeInOut);
    const secondArchInterval = Interval(0.5, 0.9, curve: Curves.easeInOut);

    return Container(
      padding: EdgeInsets.all(size * 0.04),
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (_, __) {
          return _animationController.value <= 0.5
              ? Transform.rotate(
                  angle: _animationController.eval(
                    Tween<double>(begin: 0, end: 4 * math.pi / 3),
                    curve: firstRotationInterval,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: 7 * math.pi / 6,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: 2 * math.pi / 3 - _kGapAngle,
                            end: _kMinAngle,
                          ),
                          curve: firstArchInterval,
                        ),
                      ),
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: math.pi / 2,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: 2 * math.pi / 3 - _kGapAngle,
                            end: _kMinAngle,
                          ),
                          curve: firstArchInterval,
                        ),
                      ),
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: -math.pi / 6,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: 2 * math.pi / 3 - _kGapAngle,
                            end: _kMinAngle,
                          ),
                          curve: firstArchInterval,
                        ),
                      ),
                    ],
                  ),
                )
              : Transform.rotate(
                  angle: _animationController.eval(
                    Tween<double>(
                      begin: 4 * math.pi / 3,
                      end: (4 * math.pi / 3) + (2 * math.pi / 3),
                    ),
                    curve: secondRotationInterval,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: 7 * math.pi / 6,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: _kMinAngle,
                            end: 2 * math.pi / 3 - _kGapAngle,
                          ),
                          curve: secondArchInterval,
                        ),
                      ),
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: math.pi / 2,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: _kMinAngle,
                            end: 2 * math.pi / 3 - _kGapAngle,
                          ),
                          curve: secondArchInterval,
                        ),
                      ),
                      _ArcPainter.draw(
                        color: color,
                        size: size,
                        strokeWidth: ringWidth,
                        startAngle: -math.pi / 6,
                        endAngle: _animationController.eval(
                          Tween<double>(
                            begin: _kMinAngle,
                            end: 2 * math.pi / 3 - _kGapAngle,
                          ),
                          curve: secondArchInterval,
                        ),
                      ),
                    ],
                  ),
                );
        },
      ),
    );
  }
}
