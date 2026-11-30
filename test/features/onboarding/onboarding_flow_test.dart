import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';

void main() {
  testWidgets('onboarding slides finish at login and are not shown again', (
    tester,
  ) async {
    final onboarding = InMemoryOnboardingRepository();
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: onboarding,
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('منصة واحدة تجمع الخير'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);

    await tester.ensureVisible(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('خصوصية تحمي الأسر'), findsOneWidget);

    await tester.ensureVisible(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('أثر واضح بثقة'), findsOneWidget);

    await tester.ensureVisible(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();

    expect(onboarding.completed, isTrue);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('skip completes onboarding', (tester) async {
    final onboarding = InMemoryOnboardingRepository();
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: onboarding,
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(onboarding.completed, isTrue);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
