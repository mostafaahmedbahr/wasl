import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';

void main() {
  testWidgets('splash renders the brand and settles on screen', (tester) async {
    await tester.pumpWidget(const WaslApp());
    await tester.pump();

    expect(find.text('وصل'), findsOneWidget);
    expect(find.textContaining('جارٍ تجهيز وصل'), findsOneWidget);

    // No next screen is configured yet, so the splash stays mounted after the
    // intro and the bootstrap timer completes.
    await tester.pump(const Duration(milliseconds: 2600));
    expect(find.text('وصل'), findsOneWidget);
  });
}
