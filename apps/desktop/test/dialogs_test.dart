import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_desktop/src/form_dialog.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  test('every dialog has the title with the close button', () {
    final dialog = RegExp(r'\b(AlertDialog|SimpleDialog|Dialog)\(\s*(.{0,30})');
    var seen = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final m in dialog.allMatches(file.readAsStringSync())) {
        seen++;
        expect(
          m[2],
          matches(r'^title: (const )?DialogTitle\('),
          reason: file.path,
        );
      }
    }
    expect(seen, greaterThan(10));
  });

  testWidgets('a dialog opened by mistake closes and changes nothing', (
    tester,
  ) async {
    await start(tester);
    await makeAdmin(tester);
    await press(tester, section(Section.settings));
    await press(tester, find.text('المستخدمين والصلاحيات'));
    await press(tester, find.text('مستخدم جديد'));
    await type(tester, 'الاسم', 'أحمد');
    await picture(tester, 'dialog_user');
    await press(tester, find.byTooltip('إغلاق'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('أحمد'), findsNothing);
    expect(find.byType(Shell), findsOneWidget);

    await press(tester, section(Section.products));
    await press(tester, find.text('صنف جديد'));
    expect(find.byType(AlertDialog), findsOneWidget);
    await picture(tester, 'dialog_product');
    await press(tester, find.byTooltip('إغلاق'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(Shell), findsOneWidget);
  });

  testWidgets('what ends after the dialog closed leaves the page open', (
    tester,
  ) async {
    late BuildContext inside;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialog) {
                inside = dialog;
                return const AlertDialog(title: DialogTitle('نافذة'));
              },
            ),
            child: const Text('الصفحة'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('الصفحة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pump();
    closeDialog<void>(inside);
    await tester.pumpAndSettle();
    expect(find.text('نافذة'), findsNothing);
    expect(find.text('الصفحة'), findsOneWidget);
  });
}
