import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// What the chosen printer did with a paper.
enum Printed {
  sent,

  /// Windows took it, and says the printer is off or out of paper.
  waiting,
  cancelled,
}

/// The saved printer is not on this computer.
class PrinterMissing implements Exception {
  const PrinterMissing(this.name);
  final String name;
}

/// One thing to print. [layout] is asked with the page as the printer has it.
class PrintJob {
  const PrintJob({
    required this.name,
    required this.page,
    required this.layout,
    this.printer,
    this.driverPaper = false,
  });

  final String name;

  /// The page wanted.
  final PdfPageFormat page;
  final Future<Uint8List> Function(PdfPageFormat page) layout;

  /// Null opens the system's print window.
  final String? printer;
  final bool driverPaper;
}

/// The printers this computer knows. Tests put their own in its place.
Future<List<Printer>> Function() listPrinters = Printing.listPrinters;

/// Sends a paper to a printer. Tests put their own in its place.
Future<Printed> Function(PrintJob job) printDocument = _print;

Future<Printed> _print(PrintJob job) async {
  if (job.printer == null) {
    final sent = await Printing.layoutPdf(
      name: job.name,
      format: job.page,
      onLayout: job.layout,
      // Elsewhere the window would lay a roll out on A4.
      dynamicLayout: Platform.isWindows,
    );
    return sent ? Printed.sent : Printed.cancelled;
  }
  final printer = (await listPrinters())
      .where((p) => p.name == job.printer)
      .firstOrNull;
  if (printer == null) throw PrinterMissing(job.printer!);
  final sent = await Printing.directPrintPdf(
    printer: printer,
    name: job.name,
    format: job.page,
    onLayout: job.layout,
    dynamicLayout: Platform.isWindows,
    usePrinterSettings: job.driverPaper,
  );
  if (!sent) return Printed.cancelled;
  return printer.isAvailable ? Printed.sent : Printed.waiting;
}

/// The page to ask for. A roll's page is never wider than it is long, or the
/// driver would turn it on its side.
PdfPageFormat pageFor(double width, double height, {required bool roll}) =>
    PdfPageFormat(
      width * PdfPageFormat.mm,
      (roll ? max(height, width + 1) : height) * PdfPageFormat.mm,
    );

/// Puts [picture], [width] millimetres wide, where the printer can reach on
/// [page], [copies] times. What is longer than the page goes on to another, cut
/// between two lines, so nothing is lost when a driver has a fixed length.
Future<Uint8List> layPaper(
  ui.Image picture, {
  required double width,
  required PdfPageFormat page,
  required bool roll,
  int copies = 1,
}) async {
  final wide = min(width * PdfPageFormat.mm, page.width);
  final scale = wide / picture.width;
  final reach = page.width - page.marginLeft - page.marginRight;
  final left = min(
    max(page.marginLeft + (reach - wide) / 2, 0.0),
    page.width - wide,
  );
  final reachDown = page.height - page.marginTop - page.marginBottom;
  final tall = picture.height * scale;
  final slices = roll
      ? await _slices(picture, (reachDown / scale).floor())
      : [picture];
  // A label sits in the middle of its own; on a longer paper, at its start.
  final top = !roll && page.height < tall * 1.5
      ? max((page.height - tall) / 2, 0.0)
      : page.marginTop;
  final document = pw.Document();
  final images = <pw.MemoryImage>[];
  for (final s in slices) {
    final png = await s.toByteData(format: ui.ImageByteFormat.png);
    images.add(pw.MemoryImage(png!.buffer.asUint8List()));
  }
  for (var copy = 0; copy < copies; copy++) {
    for (final (i, s) in slices.indexed) {
      document.addPage(
        pw.Page(
          pageFormat: page.copyWith(
            marginLeft: 0,
            marginTop: 0,
            marginRight: 0,
            marginBottom: 0,
          ),
          build: (_) => pw.Stack(
            children: [
              pw.Positioned(
                left: left,
                top: top,
                child: pw.Image(
                  images[i],
                  width: wide,
                  height: s.height * scale,
                  fit: pw.BoxFit.fill,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
  for (final s in slices) {
    if (!identical(s, picture)) s.dispose();
  }
  return document.save();
}

Future<List<ui.Image>> _slices(ui.Image picture, int most) async {
  // Rounding must not send one last empty line to a page of its own.
  if (most < 100 || picture.height <= most + 4) return [picture];
  final pixels = (await picture.toByteData())!.buffer.asUint32List();
  bool blank(int y) {
    final from = y * picture.width;
    for (var i = from; i < from + picture.width; i++) {
      if (pixels[i] != 0xFFFFFFFF) return false;
    }
    return true;
  }

  final slices = <ui.Image>[];
  for (var from = 0; from < picture.height;) {
    var to = min(from + most, picture.height);
    if (to < picture.height) {
      for (var y = to; y > from + most ~/ 2; y--) {
        if (blank(y)) {
          to = y;
          break;
        }
      }
    }
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      picture,
      ui.Rect.fromLTRB(0, 1.0 * from, 1.0 * picture.width, 1.0 * to),
      ui.Rect.fromLTWH(0, 0, 1.0 * picture.width, 1.0 * (to - from)),
      ui.Paint(),
    );
    final drawn = recorder.endRecording();
    slices.add(await drawn.toImage(picture.width, to - from));
    drawn.dispose();
    from = to;
  }
  return slices;
}
