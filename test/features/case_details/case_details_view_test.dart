import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

Future<void> _pump(WidgetTester tester, Widget view) async {
  // Tall enough for every section without scrolling.
  tester.view.physicalSize = const Size(390 * 3, 3200 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, view);
}

void main() {
  testWidgets('shows every section and only the last 4 ID digits', (
    tester,
  ) async {
    final item = householdCase();
    await _pump(
      tester,
      CaseDetailsView(
        caseId: 'h1',
        repository: FakeCaseDetailsRepository(byId: {'h1': item}),
      ),
    );

    // Header and the basics section.
    expect(find.text('محمود سعيد علي حسن'), findsNWidgets(2));
    expect(find.text('CASE-00001'), findsOneWidget);
    expect(find.text('جديدة'), findsWidgets);
    for (final title in [
      'البيانات الأساسية',
      'العنوان والسكن',
      'المساعدات السابقة',
      'سجل الحالة',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(find.text('••••••••••4321'), findsOneWidget);
    expect(find.textContaining('أشد احتياجًا'), findsOneWidget);
    // Income 3000 − expenses 4500.
    expect(find.text('-1500 ج.م'), findsOneWidget);
    expect(find.text('كرتونة رمضان'), findsOneWidget);
    expect(find.textContaining('سلمى'), findsOneWidget);
    // Two images, two "not attached" tiles.
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('غير مرفق'), findsNWidgets(2));
  });

  testWidgets('urgent needs come first', (tester) async {
    await _pump(
      tester,
      CaseDetailsView(
        caseId: 'h1',
        repository: FakeCaseDetailsRepository(byId: {'h1': householdCase()}),
      ),
    );
    final medical = tester.getTopLeft(find.text('علاج وأدوية')).dy;
    final food = tester.getTopLeft(find.text('غذائية')).dy;
    expect(medical, lessThan(food));
  });

  testWidgets('a denied read explains it and retries', (tester) async {
    final repository = FakeCaseDetailsRepository(
      byId: {'h1': householdCase()},
      error: const CaseFailure('permission_denied'),
    );
    await _pump(tester, CaseDetailsView(caseId: 'h1', repository: repository));

    expect(find.textContaining('لا تملك صلاحية عرض'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('CASE-00001'), findsOneWidget);
  });

  testWidgets('keeps the passed case when the refresh fails', (tester) async {
    await _pump(
      tester,
      CaseDetailsView(
        caseId: 'h1',
        initial: householdCase(),
        repository: FakeCaseDetailsRepository(
          error: const CaseFailure('case_load_failed'),
        ),
      ),
    );

    // Header and the basics section.
    expect(find.text('محمود سعيد علي حسن'), findsNWidgets(2));
    expect(find.textContaining('تعذّر تحميل الحالات'), findsOneWidget);
    // Let the error toast time out.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('the call button dials the number, or says it cannot', (
    tester,
  ) async {
    final dialer = FakePhoneDialer();
    await _pump(
      tester,
      CaseDetailsView(
        caseId: 'h1',
        repository: FakeCaseDetailsRepository(byId: {'h1': householdCase()}),
      ),
    );
    sl.registerSingleton<PhoneDialer>(dialer);

    await tester.tap(find.byTooltip('اتصال'));
    await tester.pumpAndSettle();
    expect(dialer.dialled, ['+201012345678']);

    dialer.opens = false;
    await tester.tap(find.byTooltip('اتصال'));
    await tester.pumpAndSettle();
    expect(find.text('تعذّر فتح الاتصال على هذا الجهاز.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
