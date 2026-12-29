import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_staff/app.dart';
import 'package:fonkhana_staff/core/di/injection.dart';
import 'package:fonkhana_staff/core/localization/localization_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('opens on the splash screen, in Arabic and right to left', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    await getIt<LocalizationService>().init();
    await tester.pumpWidget(const App());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    expect(find.byType(FonkhanaMark), findsOneWidget);
    expect(find.text('فون خانة'), findsOneWidget);
    expect(find.text('تطبيق الموظفين'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(FonkhanaMark))),
      TextDirection.rtl,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
