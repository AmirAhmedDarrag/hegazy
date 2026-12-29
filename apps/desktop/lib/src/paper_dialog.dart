import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:material_ui/material_ui.dart';

import 'barcode_strip.dart';
import 'form_dialog.dart';
import 'printer.dart';
import 'shop_scope.dart';

/// How much of a roll a shop printer reaches, in millimetres.
double rollReach(int width) => width >= 80 ? 72 : width - 10;

/// How wide an invoice is drawn, in pixels.
double invoiceAcross(ShopSettings shop) =>
    rollReach(shop.invoiceWidth) * pixelsPerMillimetre;

/// Shows a paper as it will be printed, and prints it on the printer chosen
/// for it in the settings; at once when [printNow].
class PaperDialog extends StatefulWidget {
  const PaperDialog({
    super.key,
    required this.title,
    required this.paper,
    this.label = false,
    this.asksCopies = false,
    this.printNow = false,
    this.shop,
  });

  /// Also the name of the printed file.
  final String title;
  final Widget Function(ShopSettings shop) paper;

  /// A label, and not a paper of the roll.
  final bool label;
  final bool asksCopies, printNow;

  /// Settings to try before they are saved.
  final ShopSettings? shop;

  @override
  State<PaperDialog> createState() => _PaperDialogState();
}

class _PaperDialogState extends State<PaperDialog> {
  static const _mostCopies = 500;

  final _paper = GlobalKey();
  final _copies = TextEditingController(text: '1');
  var _busy = false;
  String? _problem;

  ShopSettings get _shop => widget.shop ?? ShopScope.of(context);

  @override
  void initState() {
    super.initState();
    if (widget.printNow) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _whenShown());
    }
  }

  @override
  void dispose() {
    _copies.dispose();
    super.dispose();
  }

  /// Until the dialog has faded in, the paper is not drawn.
  void _whenShown() {
    if (!mounted) return;
    final animation = ModalRoute.of(context)!.animation!;
    void shown(AnimationStatus status) {
      if (status != AnimationStatus.completed) return;
      animation.removeStatusListener(shown);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _print();
      });
    }

    animation.addStatusListener(shown);
    shown(animation.status);
  }

  /// The paper is printed as the picture on the screen, so Arabic comes out
  /// joined and in order whatever the printer knows of it.
  Future<void> _print() async {
    if (_busy) return;
    final copies = int.tryParse(latinDigits(_copies.text.trim())) ?? 0;
    if (copies < 1 || copies > _mostCopies) {
      return setState(() => _problem = 'اكتب العدد من 1 لـ$_mostCopies');
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final shop = _shop;
    final printer = widget.label ? shop.labelPrinter : shop.invoicePrinter;
    ui.Image? picture;
    String? problem;
    try {
      if (shop.logo case final logo?) {
        // A picture is read a moment after the paper is drawn.
        await precacheImage(MemoryImage(logo), context);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
      }
      final paper =
          _paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      // Four dots for each pixel: twice what a shop printer has.
      final drawn = picture = await paper.toImage(pixelRatio: 4);
      final tall = drawn.height / 4 / pixelsPerMillimetre;
      final result = await printDocument(
        PrintJob(
          name: widget.title,
          printer: printer,
          driverPaper: widget.label
              ? shop.labelDriverPaper
              : shop.invoiceDriverPaper,
          page: widget.label
              ? pageFor(
                  shop.labelWidth.toDouble(),
                  shop.labelHeight.toDouble(),
                  roll: false,
                )
              : pageFor(shop.invoiceWidth.toDouble(), tall, roll: true),
          layout: (page) => layPaper(
            drawn,
            width: widget.label
                ? shop.labelWidth.toDouble()
                : rollReach(shop.invoiceWidth),
            page: page,
            roll: !widget.label,
            copies: copies,
          ),
        ),
      );
      if (result == Printed.waiting) {
        problem =
            'الورقة اتبعتت، بس الطابعة «$printer» مش جاهزة. شوف الورق '
            'والتوصيل، وهتطبع لوحدها من غير ما تدوس طباعة تاني';
      } else if (result == Printed.sent && printer != null && mounted) {
        // Nothing was asked, so nothing is left to answer.
        if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
      }
    } on PrinterMissing catch (error) {
      problem =
          'الطابعة «${error.name}» مش موجودة على الكمبيوتر ده. وصّلها، أو '
          'الأدمن يختار غيرها من الإعدادات. كل حاجة متسجلة';
    } catch (error, stack) {
      debugPrint('Printing failed: $error\n$stack');
      problem =
          'الطباعة ما اشتغلتش، بس كل حاجة متسجلة. اتأكد من الطابعة وجرّب تاني';
    } finally {
      picture?.dispose();
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = problem;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: DialogTitle(widget.title),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: HColors.rule),
                  ),
                  child: RepaintBoundary(
                    key: _paper,
                    child: widget.paper(_shop),
                  ),
                ),
              ),
            ),
          ),
          if (widget.asksCopies)
            TextField(
              controller: _copies,
              autofocus: true,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              inputFormatters: [LengthLimitingTextInputFormatter(3)],
              onSubmitted: (_) => _print(),
              decoration: const InputDecoration(labelText: 'عدد الملصقات'),
            ),
          if (_problem case final problem?) ProblemText(problem),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('قفل'),
      ),
      FilledButton.icon(
        onPressed: _busy ? null : _print,
        icon: const Icon(Icons.print_outlined),
        label: const Text('طباعة'),
      ),
    ],
  );
}
