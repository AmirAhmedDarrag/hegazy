import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

import 'day_picker.dart';
import 'paper_dialog.dart';
import 'paper_head.dart';

/// How the sale was paid, in the customer's words.
String wordsForPayment(Sale sale) => switch (sale.paidBy) {
  AccountKind.drawer => 'كاش',
  AccountKind.line => 'فودافون كاش',
  AccountKind.instapay => 'إنستا باي',
  AccountKind.machine => 'فيزا',
  AccountKind.credit => 'آجل',
  AccountKind.agent => sale.account,
};

/// The invoice on the shop's roll, black on white.
class Invoice extends StatelessWidget {
  const Invoice(this.sale, {super.key, required this.shop});

  final Sale sale;
  final ShopSettings shop;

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
      width: invoiceAcross(shop),
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.black, fontSize: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PaperHead(shop),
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
            PaperFoot(shop),
          ],
        ),
      ),
    );
  }
}
