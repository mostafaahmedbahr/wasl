import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';

void main() {
  testWidgets('demo login succeeds and sign out returns to login', (
    tester,
  ) async {
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: InMemoryOnboardingRepository(completed: true),
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'researcher@wasl.eg',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Research123!');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('باحث ميداني'), findsOneWidget);
    expect(find.text('مرحباً'), findsOneWidget);

    final signOut = find.byTooltip('خروج');
    expect(signOut, findsOneWidget);
    await tester.tap(signOut);
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
