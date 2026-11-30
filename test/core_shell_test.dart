import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';

void main() {
  testWidgets('core shell starts at login in Arabic RTL', (tester) async {
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: InMemoryOnboardingRepository(completed: true),
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('وصل'), findsWidgets);
    expect(find.text('معاً... نصل للخير'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);

    final direction = Directionality.of(tester.element(find.byType(Scaffold)));
    expect(direction, TextDirection.rtl);
  });
}
