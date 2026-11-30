import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';

void main() {
  testWidgets('admin signs in and approves a pending organization', (
    tester,
  ) async {
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: InMemoryOnboardingRepository(completed: true),
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@wasl.eg');
    await tester.enterText(find.byType(TextFormField).at(1), 'Admin123!');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('إدارة الجمعيات والفريق'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدارة الجمعيات والفريق'));
    await tester.pumpAndSettle();

    expect(find.text('الجمعيات'), findsWidgets);
    expect(find.text('جمعية الأمل للتنمية'), findsOneWidget);

    await tester.ensureVisible(find.text('اعتماد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعتماد'));
    await tester.pumpAndSettle();

    expect(find.text('تم اعتماد الجمعية'), findsOneWidget);
    expect(find.text('معتمدة'), findsNWidgets(2));
  });
}
