import 'dart:math';

import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

/// One kind of money in a chart, always in the same colour.
class Series {
  const Series(this.label, this.color);
  final String label;
  final Color color;

  // Told apart by the colour-blind too. Green and red stay for money in and out.
  static const sales = Series('البيع', HColors.action);
  static const transfers = Series('التحويلات والمكن', Color(0xFFC77700));
  static const repairs = Series('الصيانة', Color(0xFF8A4FC4));
  static const cashIn = Series('داخل', HColors.moneyIn);
  static const cashOut = Series('خارج', HColors.moneyOut);
}

/// Every day from [from] to [to], both counted.
List<DateTime> daysBetween(DateTime from, DateTime to) => [
  for (
    var day = DateTime(from.year, from.month, from.day);
    !day.isAfter(to);
    day = DateTime(day.year, day.month, day.day + 1)
  )
    day,
];

/// One column a day, the oldest first as Arabic is read. What is above zero
/// stands on the line and what is below hangs from it.
class DayChart extends StatefulWidget {
  const DayChart({
    super.key,
    required this.days,
    required this.series,
    required this.valueOf,
    this.empty = 'لسه مفيش حركة في المدة دي.',
  });

  final List<DateTime> days;
  final List<Series> series;

  /// The piasters of each of [series] on a day.
  final List<int> Function(DateTime day) valueOf;
  final String empty;

  @override
  State<DayChart> createState() => _DayChartState();
}

class _DayChartState extends State<DayChart> {
  static const _height = 210.0, _axis = 62.0;
  int? _shown;

  @override
  Widget build(BuildContext context) {
    final values = [for (final d in widget.days) widget.valueOf(d)];
    final isEmpty = values.every((day) => day.every((v) => v == 0));
    final style = DefaultTextStyle.of(context).style
        .copyWith(fontSize: 12, color: HColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (widget.series.length > 1)
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [for (final s in widget.series) _Key(s)],
          ),
        SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, box) {
              final step = (box.maxWidth - _axis) / max(1, values.length);
              int? at(Offset p) {
                final i = ((box.maxWidth - _axis - p.dx) / step).floor();
                return i < 0 || i >= values.length ? null : i;
              }

              final shown = _shown != null && _shown! < values.length
                  ? _shown
                  : null;
              return MouseRegion(
                onHover: (e) => setState(() => _shown = at(e.localPosition)),
                onExit: (_) => setState(() => _shown = null),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Semantics(
                        label: [
                          for (final (i, d) in widget.days.indexed)
                            if (values[i].any((v) => v != 0))
                              '${d.day}/${d.month}: '
                                  '${[for (final (n, s) in widget.series.indexed) '${s.label} ${formatPounds(values[i][n])}'].join('، ')}',
                        ].join('. '),
                        child: CustomPaint(
                          painter: _Columns(
                            days: widget.days,
                            values: values,
                            colors: [for (final s in widget.series) s.color],
                            axis: _axis,
                            shown: shown,
                            hangs: widget.series.any(_Tip._hangs),
                            style: style,
                          ),
                        ),
                      ),
                    ),
                    if (isEmpty)
                      Center(
                        child: Container(
                          color: HColors.surface,
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            widget.empty,
                            style: const TextStyle(color: HColors.muted),
                          ),
                        ),
                      )
                    else if (shown != null)
                      Positioned(
                        top: 0,
                        left: (box.maxWidth - _axis - step * (shown + .5) - 95)
                            .clamp(0, max(0, box.maxWidth - 190)),
                        width: 190,
                        child: IgnorePointer(
                          child: _Tip(
                            widget.days[shown],
                            widget.series,
                            values[shown],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.series);
  final Series series;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: series.color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(series.label, style: const TextStyle(fontSize: 13)),
    ],
  );
}

class _Tip extends StatelessWidget {
  const _Tip(this.day, this.series, this.values);
  final DateTime day;
  final List<Series> series;
  final List<int> values;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 4,
    color: HColors.surface,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(
            '${day.day}/${day.month}/${day.year}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final (i, s) in series.indexed)
            Row(
              children: [
                Expanded(child: _Key(s)),
                Text(
                  formatPounds(
                    values[i].abs() * (_hangs(s) ? 1 : values[i].sign),
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
        ],
      ),
    ),
  );

  /// Below the line because it went out, not because it is a loss.
  static bool _hangs(Series s) => s == Series.cashOut;
}

class _Columns extends CustomPainter {
  _Columns({
    required this.days,
    required this.values,
    required this.colors,
    required this.axis,
    required this.shown,
    required this.hangs,
    required this.style,
  });

  /// Below the line is what went out, not a loss.
  final bool hangs;
  final List<DateTime> days;
  final List<List<int>> values;
  final List<Color> colors;
  final double axis;
  final int? shown;
  final TextStyle style;

  static const _top = 8.0, _bottom = 24.0;

  /// 1, 2 or 5 and zeros, for about four lines.
  static double _stepOf(double range) {
    final rough = max(range, 40000) / 4;
    final ten = pow(10, (log(rough) / ln10).floor()).toDouble();
    return ten * [1, 2, 5, 10].firstWhere((n) => ten * n >= rough * .999);
  }

  void _text(Canvas canvas, String text, Offset at, {bool centred = false}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      at.translate(centred ? -painter.width / 2 : 0, -painter.height / 2),
    );
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    double high = 0, low = 0;
    for (final day in values) {
      high = max(high, day.fold(0, (sum, v) => sum + max(v, 0)));
      low = min(low, day.fold(0, (sum, v) => sum + min(v, 0)));
    }
    final step = _stepOf(high - low);
    high = max((high / step).ceil(), low < 0 ? 0 : 1) * step;
    low = (low / step).floor() * step;
    final plot = size.width - axis;
    final tall = size.height - _top - _bottom;
    double y(num v) => _top + (high - v) / (high - low) * tall;

    for (var v = low; v <= high + 1; v += step) {
      canvas.drawLine(
        Offset(0, y(v)),
        Offset(plot, y(v)),
        Paint()..color = v.abs() < 1 ? HColors.muted : HColors.rule,
      );
      final shown = hangs ? v.abs() : v;
      _text(canvas, formatPounds(shown.round()), Offset(plot + 8, y(v)));
    }

    final wide = plot / max(1, values.length);
    final bar = min(26.0, wide * .62);
    // As many dates as fit.
    final every = max(1, (44 / wide).ceil());
    for (final (i, day) in values.indexed) {
      final x = plot - wide * (i + .5);
      if (i == shown) {
        canvas.drawRect(
          Rect.fromLTWH(x - wide / 2, _top, wide, tall),
          Paint()..color = HColors.navy.withValues(alpha: .06),
        );
      }
      // Today is always named.
      if ((values.length - 1 - i) % every == 0) {
        _text(
          canvas,
          '${days[i].day}/${days[i].month}',
          Offset(x, size.height - 8),
          centred: true,
        );
      }
      for (final up in [true, false]) {
        final parts = [
          for (final (n, v) in day.indexed)
            if (up ? v > 0 : v < 0) (n, v),
        ];
        var from = 0;
        for (final (k, (n, v)) in parts.indexed) {
          final a = y(from), b = y(from + v);
          // The gap that keeps two colours apart.
          final gap = k == 0 || (a - b).abs() < 4 ? 0.0 : 2.0;
          final end = Radius.circular(
            k == parts.length - 1 ? min(4, (a - b).abs()) : 0,
          );
          canvas.drawRRect(
            RRect.fromLTRBAndCorners(
              x - bar / 2,
              up ? b : a + gap,
              x + bar / 2,
              up ? a - gap : b,
              topLeft: up ? end : Radius.zero,
              topRight: up ? end : Radius.zero,
              bottomLeft: up ? Radius.zero : end,
              bottomRight: up ? Radius.zero : end,
            ),
            Paint()..color = colors[n],
          );
          from += v;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Columns old) => true;
}

/// Amounts side by side, each with its name and number.
class BarList extends StatelessWidget {
  const BarList(this.rows, {super.key, required this.empty});

  final List<(String, int)> rows;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final most = rows.fold(0, (m, r) => max(m, r.$2.abs()));
    if (most == 0) {
      return Text(empty, style: const TextStyle(color: HColors.muted));
    }
    return Column(
      spacing: 10,
      children: [
        for (final (label, value) in rows)
          Row(
            spacing: 12,
            children: [
              SizedBox(
                width: 110,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: max(.004, value.abs() / most),
                    child: Container(
                      height: 14,
                      decoration: const BoxDecoration(
                        color: HColors.action,
                        borderRadius: BorderRadiusDirectional.horizontal(
                          end: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 90,
                child: Text(
                  formatPounds(value),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
