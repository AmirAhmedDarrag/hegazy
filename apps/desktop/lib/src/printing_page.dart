import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:hegazy_data/hegazy_data.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart' show Printer;

import 'form_dialog.dart';
import 'labels.dart';
import 'money_page.dart';
import 'paper_dialog.dart';
import 'paper_head.dart';
import 'printer.dart';
import 'shop_scope.dart';
import 'words.dart';

/// Asks for a picture file. Tests put their own in its place.
Future<Uint8List?> Function() choosePicture = () async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'صور',
        extensions: ['png', 'jpg', 'jpeg'],
        uniformTypeIdentifiers: ['public.png', 'public.jpeg'],
      ),
    ],
  );
  return file?.readAsBytes();
};

/// [file] no larger than paper needs, on white.
Future<Uint8List> _smallPicture(Uint8List file) async {
  const most = 720.0;
  final codec = await ui.instantiateImageCodec(file);
  final whole = (await codec.getNextFrame()).image;
  codec.dispose();
  final scale = [
    1.0,
    most / whole.width,
    most / whole.height,
  ].reduce((a, b) => a < b ? a : b);
  final width = (whole.width * scale).ceil();
  final height = (whole.height * scale).ceil();
  final area = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(area, Paint()..color = Colors.white)
    ..drawImageRect(
      whole,
      Rect.fromLTWH(0, 0, whole.width.toDouble(), whole.height.toDouble()),
      area,
      Paint()..filterQuality = FilterQuality.high,
    );
  final small = await recorder.endRecording().toImage(width, height);
  final png = await small.toByteData(format: ui.ImageByteFormat.png);
  whole.dispose();
  small.dispose();
  return png!.buffer.asUint8List();
}

/// The admin's page: what the shop's papers say, and which printers print them.
class PrintingPage extends StatefulWidget {
  const PrintingPage({super.key, required this.shop, required this.admin});

  final ShopBook shop;
  final SignedInUser admin;

  @override
  State<PrintingPage> createState() => _PrintingPageState();
}

class _PrintingPageState extends State<PrintingPage> {
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _address = TextEditingController(),
      _footer = TextEditingController(),
      _labelWidth = TextEditingController(),
      _labelHeight = TextEditingController();
  late Future<List<Printer>> _printers = _look();
  String? _invoicePrinter, _labelPrinter, _problem;
  Uint8List? _logo;
  var _invoiceWidth = 80;
  var _invoiceDriver = false, _labelDriver = false;
  var _filled = false, _busy = false;

  Future<List<Printer>> _look() async {
    try {
      return await listPrinters();
    } catch (error) {
      debugPrint('The printers were not listed: $error');
      return const [];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final kept = ShopScope.of(context);
    if (_filled) return;
    _filled = true;
    _name.text = kept.name;
    _phone.text = kept.phone;
    _address.text = kept.address;
    _footer.text = kept.footer;
    _logo = kept.logo;
    _invoicePrinter = kept.invoicePrinter;
    _invoiceWidth = kept.invoiceWidth;
    _invoiceDriver = kept.invoiceDriverPaper;
    _labelPrinter = kept.labelPrinter;
    _labelWidth.text = '${kept.labelWidth}';
    _labelHeight.text = '${kept.labelHeight}';
    _labelDriver = kept.labelDriverPaper;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _address,
      _footer,
      _labelWidth,
      _labelHeight,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ShopSettings _typed() {
    int size(TextEditingController field, String what, int least, int most) {
      final n = int.tryParse(latinDigits(field.text.trim()));
      if (n == null || n < least || n > most) {
        throw Typo('اكتب $what من $least لـ$most مم');
      }
      return n;
    }

    return ShopSettings(
      name: _name.text,
      phone: _phone.text,
      address: _address.text,
      footer: _footer.text,
      logo: _logo,
      invoicePrinter: _invoicePrinter,
      invoiceWidth: _invoiceWidth,
      invoiceDriverPaper: _invoiceDriver,
      labelPrinter: _labelPrinter,
      labelWidth: size(
        _labelWidth,
        'عرض الملصق',
        ShopSettings.minLabelWidth,
        ShopSettings.maxLabelWidth,
      ),
      labelHeight: size(
        _labelHeight,
        'طول الملصق',
        ShopSettings.minLabelHeight,
        ShopSettings.maxLabelHeight,
      ),
      labelDriverPaper: _labelDriver,
    );
  }

  Future<void> _chooseLogo() async {
    String? problem;
    try {
      final file = await choosePicture();
      if (file == null) return;
      _logo = await _smallPicture(file);
    } catch (error) {
      debugPrint('The logo was not read: $error');
      problem = 'الملف ده مش صورة. اختار صورة PNG أو JPG';
    }
    if (mounted) setState(() => _problem = problem);
  }

  Future<void> _save() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _problem = null;
    });
    String? problem;
    try {
      await widget.shop.save(_typed(), by: widget.admin.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('اتحفظ')));
    } catch (error) {
      problem = error is Typo ? error.words : wordsFor(error);
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _problem = problem;
      });
    }
  }

  /// Tries what is on the screen, saved or not.
  void _try({required bool label}) {
    final ShopSettings shop;
    try {
      shop = _typed();
    } on Typo catch (error) {
      return setState(() => _problem = error.words);
    }
    setState(() => _problem = null);
    showDialog<void>(
      context: context,
      builder: (_) => PaperDialog(
        title: label ? 'تجربة ملصق' : 'تجربة فاتورة',
        label: label,
        shop: shop,
        paper: (shop) =>
            label ? ProductLabel(_sample, shop: shop) : _SampleInvoice(shop),
      ),
    );
  }

  static const _sample = StockItem(
    id: '',
    section: ProductSection.accessory,
    name: 'تجربة ملصق',
    used: false,
    barcode: '2000000000015',
    price: 10000,
    cost: null,
    active: true,
    quantity: 1,
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        PageCard(
          title: 'بيانات المحل على الفواتير والملصقات',
          children: [
            Row(
              spacing: 12,
              children: [
                if (_logo case final logo?)
                  ShopLogo(logo, height: 56, width: 120),
                OutlinedButton.icon(
                  onPressed: _chooseLogo,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    _logo == null ? 'اختار لوجو المحل' : 'غيّر اللوجو',
                  ),
                ),
                if (_logo != null)
                  TextButton(
                    onPressed: () => setState(() => _logo = null),
                    child: const Text('شيل اللوجو'),
                  )
                else
                  const Expanded(
                    child: Text(
                      'صورة PNG أو JPG. اللوجو الغامق على خلفية بيضا بيطلع أوضح',
                      style: TextStyle(color: HColors.muted),
                    ),
                  ),
              ],
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(child: _text(_name, 'اسم المحل')),
                Expanded(child: _text(_phone, 'التليفون')),
              ],
            ),
            _text(_address, 'العنوان'),
            _text(_footer, 'كلام آخر الفاتورة (زي مدة الاسترجاع)', lines: 2),
          ],
        ),
        FutureBuilder(
          future: _printers,
          builder: (context, snapshot) {
            final printers = snapshot.data ?? const <Printer>[];
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(
                  child: PageCard(
                    title: 'طابعة الفواتير',
                    children: [
                      _choice(
                        'invoice',
                        printers,
                        _invoicePrinter,
                        (p) => _invoicePrinter = p,
                      ),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('عرض الورق'),
                          for (final w in ShopSettings.invoiceWidths)
                            ChoiceChip(
                              label: Text('$w مم'),
                              selected: _invoiceWidth == w,
                              onSelected: (_) =>
                                  setState(() => _invoiceWidth = w),
                            ),
                        ],
                      ),
                      _driver(_invoiceDriver, (v) => _invoiceDriver = v),
                      OutlinedButton.icon(
                        onPressed: () => _try(label: false),
                        icon: const Icon(Icons.receipt_outlined),
                        label: const Text('جرّب فاتورة'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageCard(
                    title: 'طابعة الملصقات',
                    children: [
                      _choice(
                        'label',
                        printers,
                        _labelPrinter,
                        (p) => _labelPrinter = p,
                      ),
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(child: _text(_labelWidth, 'العرض (مم)')),
                          Expanded(child: _text(_labelHeight, 'الطول (مم)')),
                        ],
                      ),
                      _driver(_labelDriver, (v) => _labelDriver = v),
                      OutlinedButton.icon(
                        onPressed: () => _try(label: true),
                        icon: const Icon(Icons.qr_code_2_outlined),
                        label: const Text('جرّب ملصق'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        if (_problem case final problem?) ProblemText(problem),
        Row(
          spacing: 12,
          children: [
            FilledButton(
              onPressed: _busy ? null : _save,
              child: const Text('حفظ'),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _printers = _look()),
              icon: const Icon(Icons.refresh),
              label: const Text('دوّر على الطابعات تاني'),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    ),
  );

  Widget _text(
    TextEditingController controller,
    String label, {
    int lines = 1,
  }) => TextField(
    controller: controller,
    minLines: lines,
    maxLines: lines,
    decoration: InputDecoration(labelText: label),
  );

  Widget _choice(
    String key,
    List<Printer> printers,
    String? chosen,
    ValueChanged<String?> choose,
  ) => DropdownButtonFormField<String?>(
    key: ValueKey('$key-printer-${printers.length}'),
    initialValue: chosen,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'الطابعة'),
    items: [
      const DropdownMenuItem(child: Text('اسألني كل مرة')),
      for (final p in printers)
        DropdownMenuItem(
          value: p.name,
          child: Text(p.name, overflow: TextOverflow.ellipsis),
        ),
      // Chosen before, and not connected now.
      if (chosen != null && !printers.any((p) => p.name == chosen))
        DropdownMenuItem(
          value: chosen,
          child: Text(
            '$chosen (مش موجودة دلوقتي)',
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: (p) => setState(() => choose(p)),
  );

  Widget _driver(bool value, ValueChanged<bool> set) => Material(
    type: MaterialType.transparency,
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: value,
      onChanged: (v) => setState(() => set(v!)),
      title: const Text('امشي على مقاس الورق المتظبط في Windows'),
      subtitle: const Text(
        'علّم عليها لو الورقة بتطلع بمقاس غلط',
        style: TextStyle(color: HColors.muted),
      ),
    ),
  );
}

class _SampleInvoice extends StatelessWidget {
  const _SampleInvoice(this.shop);

  final ShopSettings shop;

  @override
  Widget build(BuildContext context) => Container(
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
          const Divider(color: Colors.black, height: 18),
          const Text(
            'لو الخطين اللي فوق وتحت كاملين من الناحيتين، المقاس مظبوط.',
            textAlign: TextAlign.center,
          ),
          const Divider(color: Colors.black, height: 18),
          PaperFoot(shop),
        ],
      ),
    ),
  );
}
