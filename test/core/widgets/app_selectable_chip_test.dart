import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wasl/core/responsive/app_screen_util.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_selectable_chip.dart';

Widget _host(Widget child) => AppScreenUtil.init(
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
        as BoxDecoration;

void main() {
  testWidgets('selected chip uses the primary-button gold', (tester) async {
    await tester.pumpWidget(
      _host(
        AppSelectableChip(
          label: 'ذكر',
          icon: Icons.male_rounded,
          selected: true,
          onTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_decoration(tester).color, AppColors.accent);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final label = tester.widget<RichText>(
      find.descendant(of: find.text('ذكر'), matching: find.byType(RichText)),
    );
    expect(label.text.style?.color, AppColors.onAccent);
  });

  testWidgets('unselected chip stays neutral and reports taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        AppSelectableChip(label: 'غذاء', selected: false, onTap: () => taps++),
      ),
    );
    await tester.pumpAndSettle();

    expect(_decoration(tester).color, isNot(AppColors.accent));
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(find.text('غذاء'));
    expect(taps, 1);
  });
}
