import 'package:flutter_test/flutter_test.dart';

import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';

void main() {
  testWidgets('demo mode starts on the sign-in page', (WidgetTester tester) async {
    final dependencies = Dependencies();
    await dependencies.init();

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pump();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('معاً... نصل للخير'), findsOneWidget);
  });
}
