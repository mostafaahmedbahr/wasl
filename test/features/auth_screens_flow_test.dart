import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/organization/presentation/views/org_shell.dart';

void main() {
  testWidgets('forgot password and demo login flows work end to end', (
    tester,
  ) async {
    final dependencies = Dependencies();
    await dependencies.init(useFirebase: false);

    await tester.pumpWidget(WaslApp(dependencies: dependencies));
    // Let the timed splash hand off to onboarding before interacting.
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.ensureVisible(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(find.text('إعادة تعيين كلمة المرور'), findsWidgets);
    await tester.enterText(find.byType(TextFormField).first, 'donor@wasl.eg');
    await tester.ensureVisible(find.text('إرسال الرابط'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال الرابط'));
    await tester.pumpAndSettle();

    expect(
      find.text('لو البريد مسجل في wasl، هيوصلك رابط إعادة تعيين كلمة المرور.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('العودة لتسجيل الدخول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العودة لتسجيل الدخول'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'staff@wasl.eg');
    await tester.enterText(fields.at(1), 'Staff123!');
    await tester.ensureVisible(find.text('دخول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.byType(OrgShell), findsOneWidget);
    expect(find.text('لوحة التحكم'), findsWidgets);
    expect(
      tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).items.length,
      4,
    );

    await tester.tap(find.byTooltip('خروج'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
