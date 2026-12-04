import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/service_locator.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    return setupServiceLocator(firebaseReady: false);
  });

  testWidgets('splash leads through onboarding to the login screen', (
    tester,
  ) async {
    await tester.pumpWidget(const WaslApp());
    await tester.pump();

    expect(find.text('وصل'), findsOneWidget);
    expect(find.text('منصة واحدة تجمع الخير'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
