import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';

/// How the sale was paid, in the customer's words.
String wordsForPayment(Sale sale) => switch (sale.paidBy) {
  AccountKind.drawer => 'كاش',
  AccountKind.line => 'فودافون كاش',
  AccountKind.instapay => 'إنستا باي',
  AccountKind.machine => 'فيزا',
  AccountKind.credit => 'آجل',
  AccountKind.agent => sale.account,
};

/// The invoice on an 80 mm roll, black on white.
class Invoice extends StatelessWidget {
  const Invoice(this.sale, {super.key});

  static const width = 290.0;

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {bool strong = false}) => Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: strong
              ? const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)
              : null,
        ),
      ],
    );
    const line = Divider(color: Colors.black, height: 18);
    final items = [
      for (final i in sale.items)
        if (i.left > 0) i,
    ];
    return Container(
      width: width,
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
            row('فاتورة رقم', '${sale.number}'),
            row('التاريخ', wordsForTime(sale.at)),
            row('البائع', sale.by),
            if (sale.customer case final customer?) row('العميل', customer),
            line,
            for (final i in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      i.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (i.serial case final serial?) Text('سيريال: $serial'),
                    row(
                      '${i.left} × ${formatPounds(i.price)}',
                      formatPounds(i.left * i.price),
                    ),
                  ],
                ),
              ),
            line,
            if (sale.returned > 0) ...[
              row('قبل المرتجع', formatPounds(sale.total)),
              row('مرتجع', formatPounds(sale.returned)),
            ],
            row(
              'الإجمالي',
              '${formatPounds(sale.total - sale.returned)} جنيه',
              strong: true,
            ),
            row('الدفع', wordsForPayment(sale)),
            const SizedBox(height: 10),
            const Center(child: Text('شكرًا لزيارتك')),
          ],
        ),
      ),
    );
  }
}
