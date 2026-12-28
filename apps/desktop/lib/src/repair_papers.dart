import 'package:barcode/barcode.dart';
import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'words.dart';

/// An EAN-13 with its digits. Every bar is a whole number of pixels wide.
class BarcodeStrip extends StatelessWidget {
  const BarcodeStrip(this.code, {super.key, this.height = 44});

  /// The 95 bars and gaps of an EAN-13, two pixels each.
  static const width = 190.0;

  final String code;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(size: Size(width, height), painter: _Bars(code)),
      Text(
        code,
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          letterSpacing: 2,
          height: 1.3,
        ),
      ),
    ],
  );
}

class _Bars extends CustomPainter {
  const _Bars(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (final e in Barcode.ean13().make(
      code,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.code != code;
}

/// The customer's paper: when the device is left, and again at delivery.
class RepairInvoice extends StatelessWidget {
  const RepairInvoice(this.repair, {super.key});

  final Repair repair;

  @override
  Widget build(BuildContext context) {
    final details = repair.details;
    Widget row(String label, String value, {bool strong = false}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(label),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: strong
                ? const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)
                : null,
          ),
        ),
      ],
    );
    const line = Divider(color: Colors.black, height: 18);
    return Container(
      width: 290,
      color: Colors.white,
      padding: const EdgeInsets.all(10),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.black, fontSize: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(child: HegazyMark(size: 56)),
            const Center(
              child: Text(
                'حجازي',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            row('فاتورة صيانة رقم', '${repair.number}'),
            row('الاستلام', wordsForTime(repair.receivedAt)),
            if (repair.closedAt case final at?)
              row(wordsForStatus(repair.status), wordsForTime(at)),
            row('استلمه', repair.receivedBy),
            line,
            row('العميل', details.customer),
            if (details.phone case final phone?) row('التليفون', phone),
            row('الجهاز', details.device),
            row('العطل', details.fault),
            line,
            row('التكلفة', switch (details.cost) {
              final cost? => '${formatPounds(cost)} جنيه',
              null => 'لسه ما اتحددتش',
            }),
            row('المدفوع', '${formatPounds(repair.paid)} جنيه'),
            if (repair.left case final left?
                when repair.status != RepairStatus.unrepaired)
              row('المتبقي', '${formatPounds(left)} جنيه', strong: true),
            const SizedBox(height: 12),
            Center(child: BarcodeStrip(repair.barcode)),
            if (!repair.status.isClosed)
              const Center(child: Text('هات الورقة دي معاك وانت جاي تستلم')),
          ],
        ),
      ),
    );
  }
}

/// What is stuck on the device: 50 by 30 mm.
class RepairSticker extends StatelessWidget {
  const RepairSticker(this.repair, {super.key});

  static const millimetres = 50.0;

  final Repair repair;

  @override
  Widget build(BuildContext context) => Container(
    width: 240,
    height: 144,
    color: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.black, fontSize: 13, height: 1.35),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 6,
            children: [
              const HegazyMark(size: 22),
              Text(
                '${repair.number}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(child: Text(repair.details.customer)),
            ],
          ),
          Text(repair.details.device),
          Text(repair.details.fault),
          const Spacer(),
          Center(child: BarcodeStrip(repair.barcode, height: 38)),
        ],
      ),
    ),
  );
}
