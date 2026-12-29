import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:fonkhana_license/app.dart';
import 'package:fonkhana_license/core/di/injection.dart';
import 'package:fonkhana_license/core/localization/localization_service.dart';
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
    expect(find.text('تفعيل فون خانة'), findsOneWidget);
    expect(find.text('تفعيل البرنامج'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(FonkhanaMark))),
      TextDirection.rtl,
    );
  });
}
