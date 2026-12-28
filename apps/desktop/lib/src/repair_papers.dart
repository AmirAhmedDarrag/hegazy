import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:material_ui/material_ui.dart';

import 'barcode_strip.dart';
import 'day_picker.dart';
import 'paper_dialog.dart';
import 'paper_head.dart';
import 'words.dart';

/// The customer's paper: when the device is left, and again at delivery.
class RepairInvoice extends StatelessWidget {
  const RepairInvoice(this.repair, {super.key, required this.shop});

  final Repair repair;
  final ShopSettings shop;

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
            Center(
              child: BarcodeStrip(repair.barcode, across: invoiceAcross(shop)),
            ),
            if (!repair.status.isClosed)
              const Text(
                'هات الورقة دي معاك وانت جاي تستلم',
                textAlign: TextAlign.center,
              ),
            PaperFoot(shop),
          ],
        ),
      ),
    );
  }
}
