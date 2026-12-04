import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/donate/data/models/donation_draft.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/presentation/views/donate_view.dart';
import 'package:wasl/features/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/models/donations_page.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/views/donations_view.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/views/public_case_details_view.dart';
import 'package:wasl/features/public_cases/presentation/views/public_cases_view.dart';

import '../../support/auth_test_harness.dart';

const _donor = AppUser(
  uid: 'donor-1',
  email: 'ahmed@example.com',
  displayName: 'أحمد علي',
  accountType: AccountType.donor,
);

/// A valid 1×1 PNG so the receipt preview decodes.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

PublicCase _case(
  String id, {
  String title = 'أسرة تحتاج إيجار',
  NeedType category = NeedType.housing,
  String governorate = 'cairo',
  num required = 3000,
  PublicCaseStatus status = PublicCaseStatus.published,
}) => PublicCase(
  id: id,
  ownerOrgId: 'charity-1',
  orgName: 'جمعية الخير',
  title: title,
  story: 'أسرة من خمسة أفراد متأخرة في الإيجار منذ شهرين.',
  category: category,
  governorate: governorate,
  area: '',
  requiredAmount: required,
  status: status,
  payment: const PublicCasePayment(
    bankName: 'بنك مصر',
    bankAccountNumber: '1234567890',
    note: 'إنستاباي: khair@instapay',
  ),
);

class FakePublicCasesRepository implements PublicCasesRepository {
  FakePublicCasesRepository(this.items);

  List<PublicCaseItem> items;
  int calls = 0;

  @override
  Future<PublicCasesPage> publishedCases({
    Object? after,
    int limit = 30,
  }) async {
    calls++;
    return PublicCasesPage(
      items: items.where((i) => i.publicCase.isPublished).toList(),
    );
  }

  @override
  Future<PublicCaseItem> caseById(String id) async =>
      items.firstWhere((i) => i.id == id);
}

class FakeDonateRepository implements DonateRepository {
  final List<DonationDraft> sent = [];
  String? failNext;

  @override
  Future<String> submit(DonationDraft draft) async {
    final code = failNext;
    failNext = null;
    if (code != null) throw DonationFailure(code);
    sent.add(draft);
    return 'don-${sent.length}';
  }
}

class FakeMyDonationsRepository implements DonationsRepository {
  FakeMyDonationsRepository(this.items);

  final List<Donation> items;

  @override
  Future<DonationsPage> myDonations({Object? after, int limit = 20}) async =>
      DonationsPage(items: items);

  @override
  Future<DonationsPage> organizationDonations({
    required DonationStatus status,
    Object? after,
    int limit = 20,
  }) async => throw UnimplementedError();

  @override
  Future<int> pendingCount() async => 0;

  @override
  Future<String> confirm(Donation donation) async => throw UnimplementedError();

  @override
  Future<String> reject(Donation donation, String reason) async =>
      throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

Future<void> _settleToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

void main() {
  group('browsing', () {
    late FakePublicCasesRepository repository;

    setUp(() {
      repository = FakePublicCasesRepository([
        PublicCaseItem(
          publicCase: _case('c1'),
          funding: const CaseFunding(collectedAmount: 1200, confirmedCount: 2),
        ),
        PublicCaseItem(
          publicCase: _case(
            'c2',
            title: 'علاج طفل مريض بالسكري',
            category: NeedType.medical,
            governorate: 'giza',
            required: 2000,
          ),
          funding: const CaseFunding(collectedAmount: 2000, confirmedCount: 1),
        ),
        PublicCaseItem(
          publicCase: _case(
            'c3',
            title: 'حالة موقوفة مؤقتاً',
            status: PublicCaseStatus.paused,
          ),
        ),
      ]);
    });

    testWidgets('lists published cases with their progress', (tester) async {
      await _pump(
        tester,
        PublicCasesView(user: _donor, repository: repository),
      );

      expect(find.text('حالات تحتاج دعمك'), findsOneWidget);
      expect(find.text('أسرة تحتاج إيجار'), findsOneWidget);
      expect(find.text('علاج طفل مريض بالسكري'), findsOneWidget);
      // Paused cases are not listed.
      expect(find.text('حالة موقوفة مؤقتاً'), findsNothing);
      expect(find.text('تم جمع 1,200 ج.م من 3,000 ج.م'), findsOneWidget);
      expect(find.text('المتبقي 1,800 ج.م'), findsOneWidget);
      expect(find.text('تم توفير الاحتياج'), findsOneWidget);
    });

    testWidgets('filters by need type', (tester) async {
      await _pump(
        tester,
        PublicCasesView(user: _donor, repository: repository),
      );

      final chip = find.text('علاج وأدوية').first;
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('علاج طفل مريض بالسكري'), findsOneWidget);
      expect(find.text('أسرة تحتاج إيجار'), findsNothing);

      final all = find.text('كل الأنواع');
      await tester.ensureVisible(all);
      await tester.pumpAndSettle();
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(find.text('أسرة تحتاج إيجار'), findsOneWidget);
    });

    testWidgets('details show how to pay; funded and paused cases block it', (
      tester,
    ) async {
      await pumpAuthApp(
        tester,
        PublicCaseDetailsView(
          key: const ValueKey('c1'),
          caseId: 'c1',
          user: _donor,
          repository: repository,
        ),
      );
      expect(find.text('بنك مصر'), findsOneWidget);
      expect(find.text('1234567890'), findsOneWidget);
      expect(find.text('إنستاباي: khair@instapay'), findsOneWidget);
      expect(find.text('تبرّع'), findsOneWidget);

      await pumpAuthApp(
        tester,
        PublicCaseDetailsView(
          key: const ValueKey('c2'),
          caseId: 'c2',
          user: _donor,
          repository: repository,
        ),
      );
      expect(find.text('تبرّع'), findsNothing);
      expect(find.text('تم توفير الاحتياج'), findsWidgets);

      await pumpAuthApp(
        tester,
        PublicCaseDetailsView(
          key: const ValueKey('c3'),
          caseId: 'c3',
          user: _donor,
          repository: repository,
        ),
      );
      expect(find.text('تبرّع'), findsNothing);
      expect(find.textContaining('أوقفت التبرعات'), findsOneWidget);
    });
  });

  group('donating', () {
    Future<FakeDonateRepository> pumpDonate(
      WidgetTester tester, {
      AppUser user = _donor,
    }) async {
      final repository = FakeDonateRepository();
      tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpAuthApp(
        tester,
        DonateView(
          publicCase: _case('c1'),
          user: user,
          repository: repository,
          picker: (_) async =>
              XFile.fromData(_png, name: 'receipt.png', mimeType: 'image/png'),
        ),
      );
      return repository;
    }

    Future<void> pickReceipt(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('donate-receipt')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المعرض'));
      await tester.pumpAndSettle();
    }

    testWidgets('needs an amount and a receipt', (tester) async {
      final repository = await pumpDonate(tester);

      await tester.tap(find.text('إرسال الإيصال'));
      await tester.pumpAndSettle();
      expect(find.text('اكتب المبلغ الذي حوّلته.'), findsOneWidget);
      expect(find.text('صورة الإيصال مطلوبة.'), findsOneWidget);
      expect(repository.sent, isEmpty);
    });

    testWidgets('sends amount, receipt, note and the donor name', (
      tester,
    ) async {
      final repository = await pumpDonate(tester);
      expect(find.text('سيظهر اسمك للجمعية: أحمد علي'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('donate-amount')),
        '500',
      );
      await tester.enterText(
        find.byKey(const ValueKey('donate-note')),
        'تحويل بنكي',
      );
      await pickReceipt(tester);
      expect(find.text('تغيير الصورة'), findsOneWidget);

      await tester.tap(find.text('إرسال الإيصال'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(repository.sent, hasLength(1));
      final draft = repository.sent.single;
      expect(draft.amount, 500);
      expect(draft.note, 'تحويل بنكي');
      expect(draft.donorName, 'أحمد علي');
      expect(draft.receiptBytes, _png);
      expect(find.textContaining('تم إرسال تبرعك'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('a hidden name is sent empty', (tester) async {
      final repository = await pumpDonate(
        tester,
        user: const AppUser(
          uid: 'donor-2',
          email: 'x@example.com',
          displayName: 'سارة',
          accountType: AccountType.donor,
          showNameInDonations: false,
        ),
      );
      expect(find.textContaining('«متبرع» بدل اسمك'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('donate-amount')), '50');
      await pickReceipt(tester);
      await tester.tap(find.text('إرسال الإيصال'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repository.sent.single.donorName, '');
      await _settleToast(tester);
    });

    testWidgets('a reused receipt says so and keeps the form', (tester) async {
      final repository = await pumpDonate(tester)
        ..failNext = 'receipt_used';

      await tester.enterText(
        find.byKey(const ValueKey('donate-amount')),
        '500',
      );
      await pickReceipt(tester);
      await tester.tap(find.text('إرسال الإيصال'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining('هذا الإيصال مرفوع من قبل'), findsOneWidget);
      expect(find.text('إرسال الإيصال'), findsOneWidget);
      expect(repository.sent, isEmpty);
      await _settleToast(tester);
    });
  });

  testWidgets('my donations show status, reason and confirmed total', (
    tester,
  ) async {
    Donation d(String id, num amount, DonationStatus status, {String? why}) =>
        Donation(
          id: id,
          donorUid: 'donor-1',
          donorName: 'أحمد علي',
          caseId: 'c1',
          caseTitle: 'أسرة تحتاج إيجار',
          orgId: 'charity-1',
          amount: amount,
          status: status,
          rejectReason: why,
          createdAt: DateTime(2026, 12, 3),
        );

    await _pump(
      tester,
      DonationsView(
        repository: FakeMyDonationsRepository([
          d('1', 500, DonationStatus.pendingReview),
          d('2', 1000, DonationStatus.confirmed),
          d('3', 200, DonationStatus.rejected, why: 'الإيصال غير واضح'),
        ]),
      ),
    );

    expect(find.text('تبرعاتي'), findsOneWidget);
    expect(find.text('قيد المراجعة'), findsOneWidget);
    expect(find.text('معتمد'), findsOneWidget);
    expect(find.text('مرفوض'), findsOneWidget);
    expect(find.text('سبب الرفض: الإيصال غير واضح'), findsOneWidget);
    expect(find.text('إجمالي المعتمد: 1,000 ج.م'), findsOneWidget);
    expect(find.text('أسرة تحتاج إيجار'), findsNWidgets(3));
  });
}
