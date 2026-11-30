import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';

void main() {
  testWidgets('splash, forgot password and registration flows work', (
    tester,
  ) async {
    final dependencies = Dependencies();
    await dependencies.init(
      useFirebase: false,
      onboardingRepository: InMemoryOnboardingRepository(completed: true),
    );

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('جارٍ تجهيز وصل...'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('تسجيل الدخول'), findsWidgets);

    await tester.ensureVisible(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(find.text('إعادة تعيين كلمة المرور'), findsWidgets);
    await tester.enterText(find.byType(TextFormField).first, 'donor@wasl.eg');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال رابط إعادة التعيين إلى بريدك.'), findsOneWidget);

    await tester.tap(find.text('العودة لتسجيل الدخول'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();

    expect(find.text('حساب جديد'), findsWidgets);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'مستخدم جديد');
    await tester.enterText(fields.at(1), 'new@wasl.eg');
    await tester.enterText(fields.at(2), 'Pass123!');
    await tester.enterText(fields.at(3), 'Pass123!');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('مستخدم جديد'), findsOneWidget);
  });
}
