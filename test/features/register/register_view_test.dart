import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/register/presentation/views/register_view.dart';

import '../../support/auth_test_harness.dart';

Future<void> _chooseType(WidgetTester tester, String type) async {
  await tester.tap(find.text(type));
  await tester.pumpAndSettle();
  await tester.tap(find.text('متابعة'));
  await tester.pumpAndSettle();
}

Future<void> _fillAccount(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'سارة أحمد');
  await tester.enterText(fields.at(1), 'sara@example.com');
  await tester.enterText(fields.at(2), '01012345678');

  await tester.tap(find.byType(DropdownButtonFormField<String>).at(0));
  await tester.pumpAndSettle();
  await tester.tap(find.text('القاهرة').last);
  await tester.pumpAndSettle();

  await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
  await tester.pumpAndSettle();
  await tester.tap(find.text('مدينة نصر').last);
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextFormField).at(3), 'secret1');
  await tester.enterText(find.byType(TextFormField).at(4), 'secret1');
}

Future<void> _continue(WidgetTester tester) async {
  await tester.ensureVisible(find.text('متابعة'));
  await tester.tap(find.text('متابعة'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('selects an account type then reveals the account step', (
    tester,
  ) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    expect(find.text('كيف ستستخدم وصل؟'), findsOneWidget);
    expect(find.text('نوع الحساب'), findsOneWidget);
    expect(find.text('بيانات الحساب'), findsNothing);

    await _chooseType(tester, 'متبرع');

    expect(find.text('بيانات الحساب'), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsOneWidget);
    expect(find.text('المحافظة'), findsWidgets);
  });

  testWidgets('charity branch shows charity-only fields', (tester) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'جمعية');
    await _fillAccount(tester);
    await _continue(tester);

    expect(find.text('بيانات إضافية'), findsOneWidget);
    expect(find.text('بيانات الجمعية'), findsOneWidget);
    expect(find.text('اسم الجمعية بالعربية'), findsOneWidget);
    expect(find.text('العنوان التفصيلي'), findsOneWidget);
    expect(find.text('تاريخ الميلاد'), findsNothing);
  });

  testWidgets('registers a charity through the full stepper', (tester) async {
    final repository = FakeAuthRepository();
    await pumpAuthApp(tester, RegisterView(repository: repository));

    await _chooseType(tester, 'جمعية');
    await _fillAccount(tester);
    await _continue(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'جمعية الخير');
    await tester.enterText(fields.at(1), 'Al Khair Charity');
    await tester.enterText(fields.at(2), 'charity@example.com');
    await tester.enterText(fields.at(3), 'شارع النيل، القاهرة');
    await tester.enterText(fields.at(4), 'https://alkhair.org');
    await tester.enterText(fields.at(5), '1234 5678');

    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('البنك الأهلي المصري').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    // Registered charity lands on the shell with the operations-focused nav.
    expect(find.text('التقارير'), findsOneWidget);
    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تسجيل الخروج'), 300);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(repository.lastDraft?.isCharity, isTrue);
    expect(repository.lastDraft?.organizationNameAr, 'جمعية الخير');
    expect(repository.lastDraft?.organizationWebsiteUrl, 'https://alkhair.org');
    expect(repository.lastDraft?.organizationBankId, 'national');
    expect(repository.lastDraft?.organizationBankName, 'البنك الأهلي المصري');
    expect(repository.lastDraft?.organizationBankAccountNumber, '12345678');
    expect(repository.lastDraft?.organizationIsActive, isFalse);
  });

  testWidgets('validates the account step before advancing', (tester) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'متبرع');
    await _continue(tester);

    expect(find.text('بيانات الحساب'), findsOneWidget);
    expect(find.text('الاسم مطلوب'), findsOneWidget);
    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('رقم الهاتف مطلوب'), findsOneWidget);
    expect(find.text('المحافظة مطلوبة'), findsOneWidget);
    expect(find.text('تاريخ الميلاد'), findsNothing);
  });

  testWidgets('validates the details step on final submit', (tester) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'متبرع');
    await _fillAccount(tester);
    await _continue(tester);

    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(find.text('تاريخ الميلاد مطلوب'), findsOneWidget);
    expect(find.text('اختر النوع'), findsOneWidget);
    expect(find.text('يجب الموافقة على الشروط والخصوصية'), findsOneWidget);
  });
}
