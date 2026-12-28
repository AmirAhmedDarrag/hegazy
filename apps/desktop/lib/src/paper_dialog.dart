import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:hegazy_design/hegazy_design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Opens the system's print window. Tests put their own in its place.
Future<void> Function(Uint8List pdf, String name, PdfPageFormat page)
printDocument = (pdf, name, page) => Printing.layoutPdf(
  onLayout: (_) async => pdf,
  name: name,
  format: page,
  dynamicLayout: false,
);

/// Shows a paper as it will be printed, [millimetres] wide, and prints it; at
/// once when [printNow].
class PaperDialog extends StatefulWidget {
  const PaperDialog({
    super.key,
    required this.title,
    required this.paper,
    this.millimetres = 80,
    this.printNow = false,
  });

  /// Also the name of the printed file.
  final String title;
  final Widget paper;
  final double millimetres;
  final bool printNow;

  @override
  State<PaperDialog> createState() => _PaperDialogState();
}

class _PaperDialogState extends State<PaperDialog> {
  final _paper = GlobalKey();
  var _busy = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (widget.printNow) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _whenShown());
    }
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
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final paper =
          _paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final picture = await paper.toImage(pixelRatio: 3);
      final png = (await picture.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
      final width = widget.millimetres * PdfPageFormat.mm;
      final page = PdfPageFormat(width, width * picture.height / picture.width);
      picture.dispose();
      final document = pw.Document()
        ..addPage(
          pw.Page(
            pageFormat: page,
            build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill),
          ),
        );
      await printDocument(await document.save(), widget.title, page);
    } catch (error, stack) {
      debugPrint('Printing failed: $error\n$stack');
      if (mounted) {
        setState(
          () => _problem = 'الطباعة ما اشتغلتش، بس كل حاجة متسجلة. اتأكد من الطابعة وجرّب تاني',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(color: HColors.rule),
                ),
                child: RepaintBoundary(key: _paper, child: widget.paper),
              ),
            ),
          ),
          if (_problem case final problem?)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: const TextStyle(color: HColors.moneyOut),
              ),
            ),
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
