import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/app.dart';
import 'package:wasl/core/di/dependencies.dart';
import 'package:wasl/features/donor/presentation/views/donor_shell.dart';

Finder field(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );

Future<void> openRegisterScreen(WidgetTester tester) async {
  final dependencies = Dependencies();
  await dependencies.init(useFirebase: false);

  await tester.pumpWidget(WaslApp(dependencies: dependencies));
  await tester.pump(const Duration(milliseconds: 2800));
  await tester.pumpAndSettle();
  await tester.tap(find.text('تخطي'));
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('إنشاء حساب'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('إنشاء حساب'));
  await tester.pumpAndSettle();
}

Future<void> fillSharedDetails(WidgetTester tester) async {
  await tester.enterText(field('الاسم الكامل'), 'أحمد');
  await tester.enterText(field('البريد الإلكتروني'), 'ahmed@wasl.eg');
  await tester.enterText(field('كلمة المرور'), 'Secret1!');
  await tester.enterText(field('تأكيد كلمة المرور'), 'Secret1!');
  await tester.enterText(field('رقم الهاتف'), '01012345678');

  final dropdowns = find.byType(DropdownButtonFormField<String>);
  expect(dropdowns, findsNWidgets(2));
  await tester.ensureVisible(dropdowns.at(0));
  await tester.pumpAndSettle();
  await tester.tap(dropdowns.at(0));
  await tester.pumpAndSettle();
  await tester.tap(find.text('القاهرة').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(dropdowns.at(1));
  await tester.pumpAndSettle();
  await tester.tap(dropdowns.at(1));
  await tester.pumpAndSettle();
  await tester.tap(find.text('مدينة نصر').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.byType(CheckboxListTile));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('donor registration collects date of birth and gender',
      (tester) async {
    await openRegisterScreen(tester);

    // Step 1: only the account type is visible.
    expect(find.text('نوع الحساب'), findsOneWidget);
    expect(field('الاسم الكامل'), findsNothing);

    await tester.tap(find.text('متبرع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    // Step 2: shared fields plus donor extras.
    expect(field('الاسم الكامل'), findsOneWidget);
    expect(field('تاريخ الميلاد'), findsOneWidget);
    expect(find.text('ذكر'), findsOneWidget);
    expect(find.text('أنثى'), findsOneWidget);
    expect(find.text('اهتمامات التبرّع (اختياري)'), findsOneWidget);
    expect(field('اسم الجمعية (بالعربية)'), findsNothing);

    await fillSharedDetails(tester);

    await tester.ensureVisible(field('تاريخ الميلاد'));
    await tester.pumpAndSettle();
    await tester.tap(field('تاريخ الميلاد'));
    await tester.pumpAndSettle();
    // The picker opens on a valid date; confirm with its last action button.
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextButton),
      ).last,
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('ذكر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذكر'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('إنشاء حساب').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء حساب').last);
    await tester.pumpAndSettle();

    expect(find.byType(DonorShell), findsOneWidget);
    expect(find.textContaining('أحمد'), findsWidgets);
  });

  testWidgets('charity registration moves to a dedicated details step',
      (tester) async {
    await openRegisterScreen(tester);

    await tester.tap(find.text('جمعية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    await fillSharedDetails(tester);
    // Donor extras are not shown on the charity path.
    expect(field('تاريخ الميلاد'), findsNothing);

    await tester.ensureVisible(find.text('متابعة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة').last);
    await tester.pumpAndSettle();

    // Step 3: charity identity and address only.
    expect(find.text('بيانات الجمعية'), findsOneWidget);
    expect(find.text('صورة الجمعية'), findsOneWidget);
    expect(field('العنوان بالتفصيل'), findsOneWidget);
    expect(find.text('استخدم موقعي الحالي'), findsOneWidget);
    expect(find.textContaining('رقم إشهار الجمعية'), findsNothing);
    expect(find.textContaining('رقم الحساب البنكي'), findsNothing);

    // Upload the image with a mocked picker so the mandatory image gate opens
    // the next page. Demo mode uses the placeholder uploader.
    const pickerChannel = MethodChannel('plugins.flutter.io/image_picker');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pickerChannel, (call) async {
      if (call.method == 'pickImage') return '/tmp/wasl-logo.png';
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(pickerChannel, null),
    );
    await tester.ensureVisible(find.text('صورة الجمعية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صورة الجمعية'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(field('اسم الجمعية (بالعربية)'));
    await tester.pumpAndSettle();
    await tester.enterText(field('اسم الجمعية (بالعربية)'), 'جمعية النيل');
    await tester.pumpAndSettle();

    await tester.ensureVisible(field('العنوان بالتفصيل'));
    await tester.pumpAndSettle();
    await tester.enterText(field('العنوان بالتفصيل'), 'شارع النيل، مدينة نصر');
    await tester.pumpAndSettle();

    // Step 4: publication, bank and link live on their own page.
    await tester.ensureVisible(find.text('متابعة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة').last);
    await tester.pumpAndSettle();

    expect(find.text('بيانات التبرّع'), findsOneWidget);
    expect(find.textContaining('رقم إشهار الجمعية'), findsOneWidget);
    expect(find.textContaining('رقم الحساب البنكي'), findsOneWidget);
    expect(find.textContaining('الموقع الإلكتروني أو صفحة فيسبوك'), findsOneWidget);

    // The bank name is chosen from the closed list, not typed.
    final bankDropdown = find.byType(DropdownButtonFormField<String>);
    expect(bankDropdown, findsOneWidget);
    await tester.ensureVisible(bankDropdown);
    await tester.pumpAndSettle();
    await tester.tap(bankDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('بنك مصر').last);
    await tester.pumpAndSettle();
    expect(find.text('بنك مصر'), findsWidgets);

    await tester.ensureVisible(find.text('العودة لبيانات الجمعية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العودة لبيانات الجمعية'));
    await tester.pumpAndSettle();
    expect(find.text('بيانات الجمعية'), findsOneWidget);
    expect(field('الاسم الكامل'), findsNothing);
  });
}
