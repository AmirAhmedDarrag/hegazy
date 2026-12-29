import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/excel/shop_sheet.dart';
import 'package:fonkhana_desktop/src/excel/xlsx.dart';
import 'package:fonkhana_desktop/src/import_page.dart';
import 'package:fonkhana_desktop/src/shell.dart';

import 'support.dart';

/// The program's own sheet, filled and saved by another program.
final _filled = File('test/files/filled.xlsx').readAsBytesSync();

void main() {
  test('the sheet as it is given brings nothing in', () {
    final sheet = shopSheet();
    if (Platform.environment['FONKHANA_PICTURES'] case final folder?) {
      File('$folder/template.xlsx').writeAsBytesSync(sheet);
    }
    final read = readShopSheet(sheet);
    expect(read.lines, isEmpty);
    expect(read.problems, isEmpty);
  });

  test('a filled sheet is understood, and what is wrong is named', () {
    final read = readShopSheet(_filled);
    expect(read.problems, hasLength(2));
    expect(read.problems.first, contains('صف 6'));
    final items = read.lines
        .map((l) => l.line)
        .whereType<ImportItem>()
        .toList();
    expect(items.first.serials, ['356111111111111', '356111111111112']);
    expect(items.first.cost, 2350000);
    expect(items.last.quantity, 20);
    expect(items.last.price, 9050);
    final accounts = read.lines.map((l) => l.line).whereType<ImportAccount>();
    expect(accounts.map((a) => (a.kind, a.balance)), [
      (AccountKind.line, 500000),
      (AccountKind.machine, 300050),
      (AccountKind.agent, 100000),
      (AccountKind.drawer, 1000000),
    ]);
    expect(accounts.first.phone, '01012345678');
  });

  test('another file is refused', () {
    expect(
      () => readShopSheet(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<NotExcel>()),
    );
    expect(
      () => readShopSheet(
        writeXlsx(const [
          SheetToWrite(
            name: 'Sheet1',
            rows: [
              ['a'],
            ],
            widths: [10],
          ),
        ]),
      ),
      throwsA(isA<NotExcel>()),
    );
  });

  testWidgets('the admin brings a whole shop in from the settings', (
    tester,
  ) async {
    await start(tester);
    await makeAdmin(tester);
    await picture(tester, 'new_home');
    await press(tester, find.text('دخّل بياناتك من إكسل'));
    Uint8List? given;
    saveSheet = (sheet) async {
      given = sheet;
      return true;
    };
    await press(tester, find.text('نزّل شيت الإكسل'));
    expect(given, isNotNull);

    // With mistakes in it, nothing can be brought in.
    chooseSheet = () async => _filled;
    await press(tester, find.text('اختار الشيت'));
    expect(find.textContaining('فيه 2 صفوف'), findsOneWidget);
    expect(find.text('دخّل الداتا'), findsNothing);
    await picture(tester, 'excel_problems');

    chooseSheet = () async => File('test/files/right.xlsx').readAsBytesSync();
    await press(tester, find.text('اختار الشيت'));
    await picture(tester, 'excel_ready');
    await press(tester, find.text('دخّل الداتا'));
    await settleUntil(tester, find.textContaining('تمام، دخلوا كلهم'));
    await picture(tester, 'excel_done');
    await press(tester, section(Section.products));
    expect(find.text('iPhone 13 128'), findsOneWidget);
    await press(tester, section(Section.home));
    expect(find.text('ابدأ من هنا'), findsNothing);
    expect(find.text('10,000'), findsWidgets);
    await press(tester, section(Section.credit));
    expect(find.text('سمير'), findsOneWidget);
  });
}
