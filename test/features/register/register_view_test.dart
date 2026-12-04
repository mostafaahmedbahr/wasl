import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/features/register/presentation/views/register_view.dart';
import 'package:wasl/features/register/presentation/widgets/register_stepper.dart';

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

  await tester.enterText(find.byType(TextFormField).at(3), 'Secret1!x');
  await tester.enterText(find.byType(TextFormField).at(4), 'Secret1!x');
}

Future<void> _continue(WidgetTester tester) async {
  await tester.ensureVisible(find.text('متابعة'));
  await tester.tap(find.text('متابعة'));
  await tester.pumpAndSettle();
}

/// Step 4 (charity): website, bank account and bank.
Future<void> _fillConfirmation(WidgetTester tester) async {
  final confirmation = find.byType(TextFormField);
  await tester.enterText(confirmation.at(0), 'https://alkhair.org');
  await tester.enterText(confirmation.at(1), '1234 5678');
  await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('البنك الأهلي المصري').last);
  await tester.pumpAndSettle();
}

Finder _stepLabel(String label) => find.descendant(
  of: find.byType(RegisterStepper),
  matching: find.text(label),
);

void _expectStepper(List<String> labels, {required bool hasConfirmation}) {
  for (final label in labels) {
    expect(_stepLabel(label), findsOneWidget);
  }
  expect(
    _stepLabel('التأكيد'),
    hasConfirmation ? findsOneWidget : findsNothing,
  );
}

void main() {
  testWidgets('donor stepper shows exactly the three donor steps', (
    tester,
  ) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'متبرع');
    _expectStepper([
      'نوع الحساب',
      'الحساب',
      'التفاصيل',
    ], hasConfirmation: false);
    expect(find.text('الخطوة 2 من 3'), findsOneWidget);

    await _fillAccount(tester);
    await _continue(tester);

    // The details step is the donor's last step: it submits.
    expect(find.text('الخطوة 3 من 3'), findsOneWidget);
    expect(find.text('إنشاء الحساب'), findsOneWidget);
    _expectStepper([
      'نوع الحساب',
      'الحساب',
      'التفاصيل',
    ], hasConfirmation: false);
  });

  testWidgets('charity stepper shows four steps including confirmation', (
    tester,
  ) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'جمعية');
    _expectStepper(['نوع الحساب', 'الحساب', 'التفاصيل'], hasConfirmation: true);
    expect(find.text('الخطوة 2 من 4'), findsOneWidget);

    await _fillAccount(tester);
    await _continue(tester);
    expect(find.text('الخطوة 3 من 4'), findsOneWidget);

    final details = find.byType(TextFormField);
    await tester.enterText(details.at(0), 'جمعية الخير');
    await tester.enterText(details.at(1), 'Al Khair Charity');
    await tester.enterText(details.at(2), 'charity@example.com');
    await tester.enterText(details.at(3), 'شارع النيل، القاهرة');
    await _continue(tester);

    expect(find.text('الخطوة 4 من 4'), findsOneWidget);
    expect(find.text('إنشاء الحساب'), findsOneWidget);
  });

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

    // Step 3: organization details.
    final details = find.byType(TextFormField);
    await tester.enterText(details.at(0), 'جمعية الخير');
    await tester.enterText(details.at(1), 'Al Khair Charity');
    await tester.enterText(details.at(2), 'charity@example.com');
    await tester.enterText(details.at(3), 'شارع النيل، القاهرة');
    await _continue(tester);

    // Step 4: website and donation details.
    final confirmation = find.byType(TextFormField);
    await tester.enterText(confirmation.at(0), 'https://alkhair.org');
    await tester.enterText(confirmation.at(1), '1234 5678');

    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('البنك الأهلي المصري').last);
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
    // The details-step email is the charity's optional contact address; it
    // must not overwrite the sign-in email from the account step.
    expect(repository.lastDraft?.email, 'sara@example.com');
    expect(
      repository.lastDraft?.organizationContactEmail,
      'charity@example.com',
    );
    expect(repository.lastDraft?.organizationNameAr, 'جمعية الخير');
    expect(repository.lastDraft?.organizationWebsiteUrl, 'https://alkhair.org');
    expect(repository.lastDraft?.organizationBankId, 'national');
    expect(repository.lastDraft?.organizationBankName, 'البنك الأهلي المصري');
    expect(repository.lastDraft?.organizationBankAccountNumber, '12345678');
    expect(repository.lastDraft?.organizationIsActive, isTrue);
  });

  testWidgets('charity contact email is optional and separate', (tester) async {
    await pumpAuthApp(tester, RegisterView(repository: FakeAuthRepository()));

    await _chooseType(tester, 'جمعية');
    await _fillAccount(tester);
    await _continue(tester);

    // Only one email field on this step, and it is the optional contact one.
    expect(find.text('بريد التواصل للجمعية (اختياري)'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsNothing);

    final details = find.byType(TextFormField);
    await tester.enterText(details.at(0), 'جمعية الخير');
    await tester.enterText(details.at(3), 'شارع النيل، القاهرة');
    await _continue(tester);

    expect(find.text('الخطوة 4 من 4'), findsOneWidget);
  });

  testWidgets('current location fills the charity address and coordinates', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final location = FakeLocationRepository(
      location: const DeviceLocation(
        latitude: 31.2001,
        longitude: 29.9187,
        address: 'طريق الحرية، الإسكندرية',
        governorateId: 'alexandria',
        cityId: 'smouha',
      ),
    );
    await pumpAuthApp(
      tester,
      RegisterView(repository: repository, locationRepository: location),
      repositories: repository,
    );

    await _chooseType(tester, 'جمعية');
    await _fillAccount(tester);
    await _continue(tester);

    await tester.ensureVisible(find.text('استخدم موقعي الحالي'));
    await tester.tap(find.text('استخدم موقعي الحالي'));
    await tester.pumpAndSettle();

    expect(find.text('طريق الحرية، الإسكندرية'), findsOneWidget);
    expect(find.textContaining('تم حفظ الإحداثيات'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'جمعية الخير');
    await _continue(tester);
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    final draft = repository.lastDraft!;
    expect(draft.organizationAddress, 'طريق الحرية، الإسكندرية');
    expect(draft.organizationLatitude, 31.2001);
    expect(draft.organizationLongitude, 29.9187);
    // A full governorate + city match replaces the account-step choice.
    expect(draft.governorate, 'alexandria');
    expect(draft.area, 'smouha');
  });

  testWidgets('location permission denied forever shows the settings action', (
    tester,
  ) async {
    final location = FakeLocationRepository(
      error: const LocationFailure('location_permission_denied_forever'),
    );
    await pumpAuthApp(
      tester,
      RegisterView(
        repository: FakeAuthRepository(),
        locationRepository: location,
      ),
    );

    await _chooseType(tester, 'جمعية');
    await _fillAccount(tester);
    await _continue(tester);
    await tester.ensureVisible(find.text('استخدم موقعي الحالي'));
    await tester.tap(find.text('استخدم موقعي الحالي'));
    await tester.pumpAndSettle();

    expect(find.textContaining('مرفوض نهائياً'), findsOneWidget);
    await tester.ensureVisible(find.text('فتح إعدادات التطبيق'));
    await tester.tap(find.text('فتح إعدادات التطبيق'));
    await tester.pumpAndSettle();
    expect(location.appSettingsOpened, 1);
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
