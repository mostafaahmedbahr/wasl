import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';

import '../../support/auth_test_harness.dart';

void main() {
  testWidgets('validates empty login fields', (tester) async {
    await pumpAuthApp(tester, LoginView(repository: FakeAuthRepository()));

    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
  });

  testWidgets('signs in and opens the donor bottom nav shell', (tester) async {
    final repository = FakeAuthRepository();
    await pumpAuthApp(tester, LoginView(repository: repository));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sara@example.com');
    await tester.enterText(fields.at(1), 'secret1');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    // Signed-in donor accounts land on the shell with the giving-focused nav.
    expect(find.text('المزيد'), findsOneWidget);
    expect(find.text('التبرعات'), findsOneWidget);

    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تسجيل الخروج'), 300);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets('shows a localized failure for bad credentials', (tester) async {
    await pumpAuthApp(
      tester,
      LoginView(
        repository: FakeAuthRepository(errorCode: 'invalid_credentials'),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sara@example.com');
    await tester.enterText(fields.at(1), 'wrong');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.text('بيانات الدخول غير صحيحة'), findsOneWidget);
  });

  testWidgets('switches the form to English', (tester) async {
    await pumpAuthApp(tester, LoginView(repository: FakeAuthRepository()));

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('New to WASL?'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
  });

  testWidgets('sends a neutral password reset', (tester) async {
    final repository = FakeAuthRepository();
    await pumpAuthApp(
      tester,
      LoginView(repository: repository),
      repositories: repository,
    );

    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'sara@example.com');
    await tester.tap(find.text('إرسال الرابط'));
    await tester.pumpAndSettle();

    expect(find.text('تحقق من بريدك'), findsOneWidget);
    expect(repository.resetCalls, 1);
  });
}
