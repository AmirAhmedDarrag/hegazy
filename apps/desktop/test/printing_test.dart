import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/barcode_strip.dart';
import 'package:fonkhana_desktop/src/paper_head.dart';
import 'package:fonkhana_desktop/src/printer.dart';
import 'package:fonkhana_desktop/src/scan_catcher.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:fonkhana_desktop/src/shop_look.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart' show Printer;

import 'support.dart';

void main() {
  final jobs = <PrintJob>[];
  final papers = <Uint8List>[];
  final keep = Platform.environment['FONKHANA_PICTURES'];

  int pages(Uint8List pdf) =>
      RegExp(r'/Type\s*/Page\b(?!s)')
          .allMatches(String.fromCharCodes(pdf))
          .length;

  setUp(() {
    jobs.clear();
    papers.clear();
    listPrinters = () async => const [
      Printer(url: 'XP-80C', isDefault: true),
      Printer(url: 'XP-365B'),
    ];
    printDocument = (job) async {
      papers.add(await job.layout(job.page));
      jobs.add(job);
      return Printed.sent;
    };
  });

  Future<void> untilPrinted(WidgetTester tester, int count) async {
    for (var i = 0; i < 20 && jobs.length < count; i++) {
      await settle(tester);
    }
    await settle(tester);
    expect(jobs, hasLength(count));
  }

  void keepPaper(String name) {
    if (keep != null) File('$keep/$name.pdf').writeAsBytesSync(papers.last);
  }

  Future<void> open(WidgetTester tester, {ShopSettings? shop}) async {
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        final stock = StockBook(db, userId: admin);
        await stock.add(
          section: ProductSection.accessory,
          name: 'كابل Type-C',
          barcode: '2000000000015',
          price: 9000,
          first: const Arrival(cost: 5000, quantity: 3, fromDrawer: false),
        );
        await stock.add(
          section: ProductSection.device,
          name: 'iPhone 13 Pro Max 256GB',
          used: true,
          price: 1200000,
          first: const Arrival(
            cost: 1000000,
            serials: ['356938035643809', 'F2LXK9Q8N70M'],
            fromDrawer: false,
          ),
        );
        if (shop != null) await ShopBook(db).save(shop, by: admin);
      },
    );
    await signIn(tester, 'admin', 'secret1');
  }

  /// A shop's logo, larger than is kept.
  Future<Uint8List> logo(WidgetTester tester) => real(tester, () async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawCircle(
        const Offset(500, 500),
        480,
        Paint()..color = const Color(0xFF0B3D91),
      )
      ..drawRect(
        const Rect.fromLTWH(1050, 250, 900, 500),
        Paint()..color = const Color(0xFFB00020),
      );
    final image = await recorder.endRecording().toImage(2000, 1000);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  });

  Future<void> choose(WidgetTester tester, String which, String name) async {
    await press(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('$which-printer'),
      ),
    );
    await press(tester, find.text(name).last);
  }

  testWidgets('the settings, then an invoice straight to its printer', (
    tester,
  ) async {
    await open(tester);
    await press(tester, section(Section.settings));
    await press(tester, find.text('المحل والطابعات'));
    await type(tester, 'اسم المحل', 'النور للموبايلات');
    await type(tester, 'التليفون', '01001234567');
    await type(tester, 'العنوان', 'شارع البحر، طنطا');
    await type(
      tester,
      'كلام آخر الفاتورة (زي مدة الاسترجاع)',
      'الاسترجاع خلال 14 يوم بالفاتورة',
    );
    choosePicture = () async => Uint8List.fromList([1, 2, 3]);
    await press(tester, find.text('اختار لوجو المحل'));
    expect(find.textContaining('مش صورة'), findsOneWidget);
    final file = await logo(tester);
    choosePicture = () async => file;
    await press(tester, find.text('اختار لوجو المحل'));
    await settleUntil(tester, find.text('غيّر اللوجو'));
    await choose(tester, 'invoice', 'XP-80C');
    await choose(tester, 'label', 'XP-365B');
    await type(tester, 'العرض (مم)', '5');
    await press(tester, find.text('حفظ'));
    expect(find.textContaining('من 30 لـ110'), findsOneWidget);
    await type(tester, 'العرض (مم)', '50');
    await picture(tester, '35-printing');

    // A trial uses what is on the screen before it is saved.
    await press(tester, find.text('جرّب ملصق'));
    await press(tester, find.text('طباعة'));
    await untilPrinted(tester, 1);
    expect(jobs.last.printer, 'XP-365B');
    await press(tester, find.text('جرّب فاتورة'));
    await press(tester, find.text('طباعة'));
    await untilPrinted(tester, 2);
    expect(jobs.last.printer, 'XP-80C');
    expect(find.byType(AlertDialog), findsNothing);
    await press(tester, find.text('حفظ'));
    expect(find.text('اتحفظ'), findsOneWidget);

    await press(tester, section(Section.sales));
    await type(
      tester,
      'امسح الباركود، أو اكتب السيريال أو الاسم',
      '2000000000015',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await press(tester, find.text('بيع + طباعة'));
    await untilPrinted(tester, 3);
    keepPaper('36-invoice-80');
    expect(jobs.last.name, 'فاتورة 1');
    expect(jobs.last.page.width, closeTo(80 * PdfPageFormat.mm, .1));
    expect(jobs.last.page.height, greaterThan(jobs.last.page.width));
    final kept = await real(tester, () => ShopBook(db).watch().first);
    expect(kept.logo, isNotNull);
    final small = await real(tester, () => decodeImageFromList(kept.logo!));
    expect((small.width, small.height), (720, 360));
    // Printed, so the next customer is not kept waiting by a dialog.
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('labels for a box and for a used device', (tester) async {
    await open(tester, shop: const ShopSettings(labelPrinter: 'XP-365B'));
    await press(tester, section(Section.products));
    await press(tester, find.text('كابل Type-C'));
    await press(tester, find.text('ملصق باركود'));
    await type(tester, 'عدد الملصقات', '0');
    await press(tester, find.text('طباعة'));
    expect(find.textContaining('من 1 لـ500'), findsOneWidget);
    await type(tester, 'عدد الملصقات', '٣');
    await picture(tester, '37-label');
    await press(tester, find.text('طباعة'));
    await untilPrinted(tester, 1);
    expect(pages(papers.last), 3);
    keepPaper('37-label');

    await press(tester, find.text('iPhone 13 Pro Max 256GB (مستعمل)'));
    for (final (i, serial) in ['356938035643809', 'F2LXK9Q8N70M'].indexed) {
      await press(tester, find.byTooltip('ملصق').at(i));
      expect(find.text(serial), findsNWidgets(2));
      await press(tester, find.text('طباعة'));
      await untilPrinted(tester, i + 2);
      keepPaper('38-serial-$i');
    }
    await picture(tester, '38-device');
  });

  testWidgets('a small label and a narrow roll', (tester) async {
    await open(
      tester,
      shop: const ShopSettings(
        name: 'النور للموبايلات والإكسسوارات',
        footer: 'الاسترجاع خلال 14 يوم بالفاتورة',
        invoicePrinter: 'XP-80C',
        invoiceWidth: 58,
        labelPrinter: 'XP-365B',
        labelWidth: 38,
        labelHeight: 25,
      ),
    );
    await press(tester, section(Section.products));
    await press(tester, find.text('كابل Type-C'));
    await press(tester, find.text('ملصق باركود'));
    await press(tester, find.text('طباعة'));
    await untilPrinted(tester, 1);
    keepPaper('39-small-label');
    // Too long a serial is refused, not printed so fine that nothing reads it.
    await press(tester, find.text('iPhone 13 Pro Max 256GB (مستعمل)'));
    await press(tester, find.byTooltip('ملصق').at(1));
    expect(find.textContaining('ما ينفعش يتطبع'), findsOneWidget);

    await press(tester, section(Section.sales));
    await type(
      tester,
      'امسح الباركود، أو اكتب السيريال أو الاسم',
      '356938035643809',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await press(tester, find.text('بيع + طباعة'));
    await untilPrinted(tester, 2);
    keepPaper('40-invoice-58');

    await press(tester, section(Section.repairs));
    await press(tester, find.text('استلام جهاز'));
    await type(tester, 'اسم العميل', 'محمد عبد الرحمن');
    await type(tester, 'الجهاز', 'Samsung A15');
    await type(tester, 'العطل', 'شاشة مكسورة');
    await press(tester, find.widgetWithText(FilledButton, 'استلام'));
    for (final (i, label) in ['فاتورة', 'استيكر'].indexed) {
      await press(tester, find.widgetWithText(OutlinedButton, label));
      await press(tester, find.text('طباعة'));
      await untilPrinted(tester, 3 + i);
      keepPaper('41-repair-$i');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the logo and the name on labels and stickers', (tester) async {
    final file = await logo(tester);
    await open(
      tester,
      shop: ShopSettings(
        name: 'النور للموبايلات',
        phone: '01001234567',
        logo: file,
        labelPrinter: 'XP-365B',
        invoicePrinter: 'XP-80C',
      ),
    );
    await press(tester, section(Section.products));
    await press(tester, find.text('كابل Type-C'));
    await press(tester, find.text('ملصق باركود'));
    expect(find.byType(ShopLogo), findsOneWidget);
    await press(tester, find.text('طباعة'));
    await untilPrinted(tester, 1);
    keepPaper('42-label-logo');
    await press(tester, section(Section.repairs));
    await press(tester, find.text('استلام جهاز'));
    await type(tester, 'اسم العميل', 'محمد عبد الرحمن');
    await type(tester, 'الجهاز', 'Samsung A15');
    await type(tester, 'العطل', 'شاشة مكسورة');
    await press(tester, find.widgetWithText(FilledButton, 'استلام'));
    for (final (i, label) in ['فاتورة', 'استيكر'].indexed) {
      await press(tester, find.widgetWithText(OutlinedButton, label));
      expect(find.byType(ShopLogo), findsOneWidget);
      await press(tester, find.text('طباعة'));
      await untilPrinted(tester, 2 + i);
      keepPaper('43-repair-logo-$i');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a printer that is gone, and one that is off', (tester) async {
    await open(tester, shop: const ShopSettings(labelPrinter: 'XP-365B'));
    await press(tester, section(Section.products));
    await press(tester, find.text('كابل Type-C'));
    await press(tester, find.text('ملصق باركود'));
    printDocument = (_) async => throw const PrinterMissing('XP-365B');
    await press(tester, find.text('طباعة'));
    await settle(tester);
    expect(find.textContaining('مش موجودة على الكمبيوتر ده'), findsOneWidget);
    printDocument = (_) async => Printed.waiting;
    await press(tester, find.text('طباعة'));
    await settle(tester);
    expect(find.textContaining('مش جاهزة'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('a scan while the cursor is in a price sells the item', (
    tester,
  ) async {
    await open(tester);
    await press(tester, section(Section.sales));
    Future<void> scan(String code) async {
      for (final c in code.split('')) {
        await tester.sendKeyEvent(
          LogicalKeyboardKey(c.codeUnitAt(0)),
          character: c,
        );
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 100));
      await settle(tester);
    }

    // Nothing has the cursor.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await scan('356938035643809');
    final price = find.widgetWithText(TextField, 'السعر').first;
    expect(price, findsOneWidget);
    await tester.tap(price);
    await tester.enterText(price, '11900');
    await tester.pump();
    await scan('2000000000015');
    expect(find.widgetWithText(TextField, 'السعر'), findsNWidgets(2));
    expect(tester.widget<TextField>(price).controller!.text, '11900');
    expect(find.text('11,990'), findsOneWidget);
  });

  test('a scanner is told from a person', () {
    const ms = Duration(milliseconds: 1);
    final burst = ScanBurst();
    for (final (i, c) in '6221'.split('').indexed) {
      burst.add(c, ms * (i * 10));
    }
    expect(burst.end(ms * 40), '6221');
    expect(burst.end(ms * 45), null);
    for (final (i, c) in '6221'.split('').indexed) {
      burst.add(c, ms * (1000 + i * 150));
    }
    expect(burst.end(ms * 1600), null);
    // A digit typed by hand before the scan is no part of it.
    burst.add('9', ms * 2000);
    for (final (i, c) in '6221'.split('').indexed) {
      burst.add(c, ms * (3000 + i * 10));
    }
    expect(burst.end(ms * 3040), '6221');
  });

  test('bars are whole dots, and never too fine', () {
    expect(Bars.of('2000000000015')!.widthOn(200), 95 * 1.5);
    expect(Bars.of('2000000000015')!.widthOn(288), 95 * 2);
    expect(Bars.of('2000000000015')!.widthOn(120), 95 * 1);
    expect(Bars.of('سيريال1'), null);
    expect(BarcodeStrip.fits('356938035643809', 160), isTrue);
  });

  test('what is longer than the page goes on to the next', () async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
    for (var y = 0; y < 4000; y += 40) {
      canvas.drawRect(
        ui.Rect.fromLTWH(0, y.toDouble(), 1152, 25),
        ui.Paint()..color = const ui.Color(0xFF000000),
      );
    }
    final picture = await recorder.endRecording().toImage(1152, 4000);
    Future<int> on(double height, {bool roll = true}) async => pages(
      await layPaper(
        picture,
        width: 72,
        roll: roll,
        page: PdfPageFormat(80, height, marginAll: 0).copyWith(
          width: 80 * PdfPageFormat.mm,
          height: height * PdfPageFormat.mm,
          marginLeft: 4 * PdfPageFormat.mm,
          marginRight: 4 * PdfPageFormat.mm,
        ),
      ),
    );
    // 4000 rows at 16 in a millimetre are 250 mm.
    expect(await on(251), 1);
    expect(await on(250), 1);
    expect(await on(210), 2);
    expect(await on(100), 3);
  });
}
