import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_desktop/src/printer.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const search = 'باركود، اسم، أو تليفون';
  const drawer = FonkhanaDatabase.drawerId;
  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  Future<void> open(WidgetTester tester, {Set<Permission>? as}) async {
    await start(
      tester,
      before: () async {
        admin = (await users.createAdmin(
          username: 'admin',
          name: 'الحاج سامي',
          password: 'secret1',
        )).id;
        await RepairBook(db, userId: admin).receive(
          const RepairDetails(customer: 'سيد', device: 'Oppo', fault: 'بطارية'),
        );
        if (as != null) {
          await users.add(
            by: admin,
            username: 'ahmed',
            name: 'أحمد',
            password: 'secret2',
            permissions: as,
          );
        }
      },
    );
    await signIn(
      tester,
      as == null ? 'admin' : 'ahmed',
      as == null ? 'secret1' : 'secret2',
    );
    await press(tester, section(Section.repairs));
  }

  Future<void> scan(WidgetTester tester, String code) async {
    await type(tester, search, code);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  testWidgets('500 with 200 paid: in, papers, and out for 300', (tester) async {
    final printed = <String, Uint8List>{};
    printDocument = (job) async {
      printed[job.name] = await job.layout(job.page);
      return Printed.sent;
    };
    await open(tester);
    await press(tester, find.text('استلام جهاز'));
    await press(tester, button('استلام'));
    expect(find.text('اكتب اسم العميل'), findsOneWidget);
    await type(tester, 'اسم العميل', 'محمد عبد الرحمن');
    await type(tester, 'التليفون', '01001234567');
    await type(tester, 'الجهاز', 'Samsung A15');
    await type(tester, 'العطل', 'شاشة مكسورة');
    await type(tester, 'التكلفة المتفق عليها', '500');
    await type(tester, 'المدفوع', '200');
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('المتبقي 300'), findsOneWidget);
    await picture(tester, '22-receive');
    await press(tester, button('استلام'));
    expect(find.byType(AlertDialog), findsNothing);
    expect((await balances(tester))[drawer], 200);
    await press(tester, find.text('بقى جاهز'));
    expect(find.text('صيانة 2 · جاهز'), findsOneWidget);
    await picture(tester, '23-repair');

    for (final (label, name, file) in [
      ('فاتورة', 'فاتورة صيانة 2', '24-repair-invoice'),
      ('استيكر', 'استيكر صيانة 2', '25-sticker'),
    ]) {
      await press(tester, find.widgetWithText(OutlinedButton, label));
      await press(tester, button('طباعة'));
      for (var i = 0; i < 20 && !printed.containsKey(name); i++) {
        await settle(tester);
      }
      expect(printed, contains(name));
      await picture(tester, file);
      final keep = Platform.environment['FONKHANA_PICTURES'];
      if (keep != null) {
        File('$keep/$file.pdf').writeAsBytesSync(printed[name]!);
      }
      await press(tester, find.text('قفل'));
    }

    // Found by its sticker from another one.
    await press(tester, find.textContaining('1 · Oppo'));
    await scan(tester, '2100000000029');
    expect(find.text('صيانة 2 · جاهز'), findsOneWidget);
    await press(tester, button('تسليم'));
    expect(find.text('حصّل من العميل'), findsOneWidget);
    await press(tester, button('تحصيل وتسليم'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('صيانة 2 · اتسلّم'), findsOneWidget);
    expect((await balances(tester))[drawer], 500);
    expect(button('تسليم'), findsNothing);

    await press(tester, section(Section.movements));
    expect(chip('الصيانة (2)'), findsOneWidget);
    // A payment of a delivered device is not undone from here.
    await press(tester, find.widgetWithText(TextButton, 'إلغاء').first);
    await press(tester, button('إلغاء العملية'));
    expect(find.textContaining('افتح الصيانة تاني'), findsOneWidget);
    expect((await balances(tester))[drawer], 500);
  });

  testWidgets('a cost agreed on later, a part paid, and back unrepaired', (
    tester,
  ) async {
    await open(tester);
    await press(tester, find.textContaining('1 · Oppo'));
    await press(tester, button('تسليم'));
    await press(tester, button('تسليم').last);
    expect(find.textContaining('اكتب التكلفة المتفق'), findsOneWidget);
    await press(tester, find.text('رجوع'));
    await press(tester, find.text('تعديل'));
    await type(tester, 'التكلفة المتفق عليها', '400');
    await press(tester, button('حفظ'));
    await press(tester, find.text('دفعة'));
    await type(tester, 'المبلغ', '500');
    await press(tester, button('حفظ'));
    expect(find.textContaining('أكتر من المسموح'), findsOneWidget);
    await type(tester, 'المبلغ', '150');
    await press(tester, button('حفظ'));
    expect((await balances(tester))[drawer], 150);
    await press(tester, find.text('رجوع من غير إصلاح'));
    await type(tester, 'يرجع للعميل', '100');
    await press(tester, button('رجّع الجهاز'));
    expect(find.text('صيانة 1 · رجع من غير إصلاح'), findsOneWidget);
    expect((await balances(tester))[drawer], 50);
    // No longer in the shop, and still found by name.
    expect(find.text('مفيش أجهزة هنا.'), findsOneWidget);
    await scan(tester, 'سيد');
    expect(find.textContaining('1 · Oppo'), findsOneWidget);
    await press(tester, find.textContaining('افتحها تاني'));
    expect(find.text('صيانة 1 · مستلم'), findsOneWidget);
  });

  testWidgets('who may only look', (tester) async {
    await open(tester, as: {Permission.repairsView});
    expect(find.text('استلام جهاز'), findsNothing);
    await press(tester, find.textContaining('1 · Oppo'));
    expect(button('تسليم'), findsNothing);
    expect(find.text('تعديل'), findsNothing);
    expect(find.text('فاتورة'), findsOneWidget);
  });
}
