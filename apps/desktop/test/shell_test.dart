import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_desktop/src/shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('the first opening makes the admin, who opens every section', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(Shell), findsNothing);
    await picture(tester, '1-first');
    await makeAdmin(tester);
    expect(
      Directionality.of(tester.element(find.byType(Shell))),
      TextDirection.rtl,
    );
    for (final s in Section.values) {
      await press(tester, section(s));
      expect(find.text(s.label), findsNWidgets(2), reason: s.name);
    }
    // Signing out asks for a password, not for another admin.
    await press(tester, find.byTooltip('خروج'));
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    await signIn(tester, 'admin', 'wrong12');
    expect(find.text('اسم المستخدم أو كلمة السر غلط'), findsOneWidget);
    await picture(tester, '2-sign-in');
    await signIn(tester, 'admin', 'secret1');
    expect(find.byType(Shell), findsOneWidget);
  });

  testWidgets('a new user, what is taken from them, and stopping them', (
    tester,
  ) async {
    await start(tester);
    await makeAdmin(tester);
    await press(tester, section(Section.settings));
    await picture(tester, '3-settings');
    await press(tester, find.text('المستخدمين والصلاحيات'));
    await press(tester, find.text('مستخدم جديد'));
    await type(tester, 'الاسم', 'أحمد');
    await type(tester, 'اسم المستخدم', 'ahmed');
    await type(tester, 'كلمة السر', '123');
    await press(tester, find.text('إضافة'));
    expect(find.textContaining('على الأقل'), findsOneWidget);
    await type(tester, 'كلمة السر', 'secret2');
    await press(tester, find.text('إضافة'));

    bool ticked(Permission x) =>
        tester.widget<Checkbox>(find.byKey(ValueKey(x))).value!;
    for (final x in Permission.values) {
      expect(ticked(x), x != Permission.profitView, reason: x.name);
    }
    // Losing sight of the machines loses recording on them too.
    await press(tester, find.byKey(const ValueKey(Permission.machinesView)));
    expect(ticked(Permission.machinesRecord), isFalse);
    await picture(tester, '3-users');

    await press(tester, find.byTooltip('خروج'));
    await signIn(tester, 'ahmed', 'secret2');
    for (final s in Section.values) {
      final closed = {
        Section.machines,
        Section.reports,
        Section.staff,
        Section.settings,
      };
      expect(
        section(s),
        closed.contains(s) ? findsNothing : findsOneWidget,
        reason: s.name,
      );
    }
    await picture(tester, '4-staff');

    // Taken while the section is open: the screen goes home by itself.
    await press(tester, section(Section.cash));
    final rows = (await tester.runAsync(() => db.select(db.users).get()))!;
    final admin = rows.firstWhere((u) => u.isAdmin).id;
    final ahmed = rows.firstWhere((u) => !u.isAdmin).id;
    await tester.runAsync(
      () => users.setPermissions(ahmed, {Permission.salesView}, by: admin),
    );
    await settle(tester);
    expect(section(Section.cash), findsNothing);
    expect(find.text(Section.home.label), findsNWidgets(2));

    await tester.runAsync(
      () => users.setActive(ahmed, active: false, by: admin),
    );
    await settle(tester);
    expect(find.byType(Shell), findsNothing);
    await press(tester, find.text('دخول بحساب تاني'));
    await signIn(tester, 'ahmed', 'secret2');
    expect(find.text('الحساب ده موقوف. كلّم الأدمن'), findsOneWidget);
  });

  testWidgets('the first day asks for the shop, its logo and its colour', (
    tester,
  ) async {
    await start(tester);
    await type(tester, 'الاسم', 'صاحب المحل');
    await type(tester, 'اسم المستخدم', 'admin');
    await type(tester, 'كلمة السر', 'secret1');
    await press(tester, find.text('ابدأ'));
    expect(find.byType(Shell), findsNothing);
    await type(tester, 'اسم المحل', 'موبايلات النور');
    await type(tester, 'التليفون', '0223456789');
    await press(tester, find.byKey(const ValueKey(ShopColor.violet)));
    await picture(tester, '0-shop');
    await type(tester, 'اسم المحل', ' ');
    await press(tester, find.text('حفظ وابدأ'));
    expect(find.text('اكتب اسم المحل'), findsOneWidget);
    await type(tester, 'اسم المحل', 'موبايلات النور');
    await press(tester, find.text('حفظ وابدأ'));

    expect(find.byType(Shell), findsOneWidget);
    expect(find.text('موبايلات النور'), findsOneWidget);
    Color primary() =>
        Theme.of(tester.element(find.byType(Shell))).colorScheme.primary;
    expect(primary(), ShopColor.violet.action);
    await picture(tester, '0-shop-home');
    // Changed later from the settings.
    await press(tester, section(Section.settings));
    await press(tester, find.text('المحل والطابعات'));
    expect(find.text('0223456789'), findsOneWidget);
    await press(tester, find.byKey(const ValueKey(ShopColor.petrol)));
    await press(tester, find.text('حفظ'));
    expect(primary(), ShopColor.petrol.action);
  });
}
