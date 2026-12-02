import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';

void main() {
  testWidgets('splash hands off to the onboarding carousel', (tester) async {
    await tester.pumpWidget(const WaslApp());
    await tester.pump();

    expect(find.text('وصل'), findsOneWidget);
    expect(find.text('منصة واحدة تجمع الخير'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);
  });
}
