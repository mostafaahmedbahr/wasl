import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_board_view.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_form_view.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_offer_view.dart';
import 'package:wasl/features/in_kind/presentation/views/my_in_kind_offers_view.dart';

import '../../support/auth_test_harness.dart';

final _now = DateTime(2026, 12, 17, 10);
DateTime _clock() => _now;

InKindOffer _offer(
  String id, {
  InKindStatus status = InKindStatus.open,
  InKindCategory category = InKindCategory.clothes,
  String? claimedOrgId,
  String? claimedOrgName,
  DateTime? expiresAt,
  String title = 'هدوم أطفال شتوي',
}) => InKindOffer(
  id: id,
  donorUid: 'donor-1',
  category: category,
  condition: InKindCondition.good,
  title: title,
  governorate: 'cairo',
  handover: InKindHandover.pickup,
  status: status,
  claimedOrgId: claimedOrgId,
  claimedOrgName: claimedOrgName,
  createdAt: _now.subtract(const Duration(days: 1)),
  expiresAt: expiresAt ?? _now.add(const Duration(days: 29)),
);

const _donor = AppUser(
  uid: 'donor-1',
  email: 'ali@example.com',
  displayName: 'علي حسن',
  accountType: AccountType.donor,
  governorate: 'cairo',
);

const _charity = AppUser(
  uid: 'charity-1',
  email: 'khair@example.com',
  displayName: 'جمعية الخير',
  accountType: AccountType.charityOrg,
  organizationStatus: 'approved',
);

class _FakeInKind implements InKindRepository {
  _FakeInKind({
    this.mine = const [],
    this.open = const [],
    this.claims = const [],
    this.claimError,
  });

  List<InKindOffer> mine;
  List<InKindOffer> open;
  List<InKindOffer> claims;
  final InKindFailure? claimError;
  InKindOfferDraft? created;
  final List<String> calls = [];

  @override
  Future<InKindOffer> create(InKindOfferDraft draft) async {
    created = draft;
    return _offer('new-1', title: draft.title);
  }

  @override
  Future<List<InKindOffer>> myOffers() async => mine;

  @override
  Future<InKindOffer> cancel(InKindOffer offer) async {
    calls.add('cancel:${offer.id}');
    return offer.copyWith(status: InKindStatus.cancelled);
  }

  InKindContact? last;

  @override
  Future<InKindContact?> lastContact() async => last;

  @override
  Future<List<InKindOffer>> available() async => open;

  @override
  Future<List<InKindOffer>> claimed() async => claims;

  @override
  Future<String> myOrgId() async => 'charity-1';

  @override
  Future<InKindOffer> claim(InKindOffer offer) async {
    calls.add('claim:${offer.id}');
    if (claimError != null) throw claimError!;
    return offer.copyWith(
      status: InKindStatus.claimed,
      claimedOrgId: 'charity-1',
      claimedOrgName: 'جمعية الخير',
    );
  }

  @override
  Future<InKindOffer> release(InKindOffer offer) async {
    calls.add('release:${offer.id}');
    return offer.copyWith(status: InKindStatus.open, clearClaim: true);
  }

  @override
  Future<InKindOffer> markReceived(InKindOffer offer) async {
    calls.add('received:${offer.id}');
    return offer.copyWith(status: InKindStatus.received);
  }

  @override
  Future<InKindContact> contactOf(InKindOffer offer) async {
    calls.add('contact:${offer.id}');
    return const InKindContact(
      donorName: 'علي حسن',
      phone: '01012345678',
      addressDetails: 'مدينة نصر',
    );
  }
}

class _FakeDialer implements PhoneDialer {
  final List<String> dialed = [];

  @override
  Future<bool> dial(String phone) async {
    dialed.add(phone);
    return true;
  }
}

class _FakeActivity implements ActivityRepository {
  final mine = StreamController<List<InKindOffer>>.broadcast();
  final open = StreamController<List<InKindOffer>>.broadcast();

  @override
  Stream<List<InKindOffer>> myInKindOffers() => mine.stream;

  @override
  Stream<List<InKindOffer>> openInKindOffers() => open.stream;

  @override
  Stream<List<Donation>> pendingDonations() => const Stream.empty();

  @override
  Stream<List<Donation>> myDonations() => const Stream.empty();

  @override
  Stream<Set<String>> completedCases(List<String> caseIds) =>
      const Stream.empty();

  @override
  Stream<String?> charityStatus() => const Stream.empty();

  @override
  Stream<List<EditRequest>> incomingEditRequests() => const Stream.empty();

  @override
  Stream<List<EditRequest>> sentEditRequests() => const Stream.empty();
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 3, 2200 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(EditableText),
      ),
      text,
    );

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('in-kind-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  group('model', () {
    test('an open offer past expiresAt is expired and cannot be cancelled', () {
      final offer = _offer('o1', expiresAt: _now);
      expect(offer.stageAt(_now), InKindStage.expired);
      expect(offer.canCancelAt(_now), isFalse);
      expect(
        offer.stageAt(_now.subtract(const Duration(minutes: 1))),
        InKindStage.open,
      );
    });

    test('a claimed offer belongs to its charity and may be withdrawn', () {
      final offer = _offer(
        'o1',
        status: InKindStatus.claimed,
        claimedOrgId: 'charity-1',
      );
      expect(offer.isClaimedBy('charity-1'), isTrue);
      expect(offer.isClaimedBy('charity-2'), isFalse);
      expect(offer.canCancelAt(_now), isTrue);
      expect(
        _offer('o2', status: InKindStatus.received).canCancelAt(_now),
        isFalse,
      );
    });

    test('a broken document without dates reads as expired, not open', () {
      final offer = InKindOffer.fromMap('x', {
        'status': 'open',
        'title': 'شنطة',
      });
      expect(offer.stageAt(_now), InKindStage.expired);
    });

    test('phones accept Arabic digits, spaces and +20', () {
      expect(InKindOfferDraft.normalizePhone('٠١٠ ١٢٣٤ ٥٦٧٨'), '01012345678');
      expect(
        InKindOfferDraft.normalizePhone('+20 101 234 5678'),
        '01012345678',
      );
      expect(InKindOfferDraft.isValidPhone('0101234567'), isFalse);
      expect(InKindOfferDraft.isValidPhone('01012345678'), isTrue);
    });
  });

  group('notifications', () {
    test('donor hears about a claim (naming the charity) and receipt once; '
        'a new claim by another charity is news again', () async {
      final activity = _FakeActivity();
      final cubit = NotificationsCubit(
        activity,
        MemoryNotificationStore(),
        clock: _clock,
      );
      addTearDown(cubit.close);
      await cubit.start(_donor);

      // First snapshot on this device is history.
      activity.mine.add([_offer('o1')]);
      await _settle();
      expect(cubit.state.items, isEmpty);

      final claimed = _offer(
        'o1',
        status: InKindStatus.claimed,
        claimedOrgId: 'charity-1',
        claimedOrgName: 'جمعية الخير',
      );
      activity.mine.add([claimed]);
      activity.mine.add([claimed]);
      await _settle();
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.kind, AppNotificationKind.inKindClaimed);
      expect(cubit.state.items.single.orgName, 'جمعية الخير');

      activity.mine.add([
        _offer(
          'o1',
          status: InKindStatus.claimed,
          claimedOrgId: 'charity-2',
          claimedOrgName: 'جمعية النور',
        ),
      ]);
      await _settle();
      expect(cubit.state.items, hasLength(2));

      activity.mine.add([
        _offer('o1', status: InKindStatus.received, claimedOrgId: 'charity-2'),
      ]);
      await _settle();
      expect(cubit.state.items.first.kind, AppNotificationKind.inKindReceived);
    });

    test('charity hears about new open offers, not expired ones', () async {
      final activity = _FakeActivity();
      final cubit = NotificationsCubit(
        activity,
        MemoryNotificationStore(),
        clock: _clock,
      );
      addTearDown(cubit.close);
      await cubit.start(_charity);

      activity.open.add([_offer('old')]);
      await _settle();
      expect(cubit.state.items, isEmpty);

      activity.open.add([
        _offer('old'),
        _offer('new', title: 'كنبة ٣ مقاعد'),
        _offer('stale', expiresAt: _now),
      ]);
      await _settle();
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.kind, AppNotificationKind.inKindNew);
      expect(cubit.state.items.single.caseTitle, 'كنبة ٣ مقاعد');
    });
  });

  group('donor', () {
    testWidgets('the form checks the title and phone, then publishes', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeInKind();
      await pumpAuthApp(tester, InKindFormView(user: _donor, repository: repo));

      await tester.tap(find.byKey(const ValueKey('in-kind-publish')));
      await tester.pumpAndSettle();
      expect(repo.created, isNull);
      expect(find.text('مطلوب'), findsOneWidget);
      expect(find.textContaining('رقم موبايل مصري'), findsOneWidget);

      await _type(tester, 'in-kind-title', 'هدوم أطفال شتوي');
      await _type(tester, 'in-kind-phone', '010 1234 5678');
      await tester.tap(find.byKey(const ValueKey('in-kind-publish')));
      await tester.pumpAndSettle();

      final draft = repo.created!;
      expect(draft.title, 'هدوم أطفال شتوي');
      expect(draft.governorate, 'cairo');
      expect(draft.donorName, 'علي حسن');
      expect(draft.category, InKindCategory.clothes);
      expect(draft.photos, isEmpty);
    });

    testWidgets('the form starts from the profile and the last offer', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeInKind()
        ..last = const InKindContact(
          donorName: 'اسم قديم',
          phone: '01098765432',
          addressDetails: 'المعادي',
        );
      const user = AppUser(
        uid: 'donor-1',
        email: 'ali@example.com',
        displayName: 'علي حسن',
        accountType: AccountType.donor,
        governorate: 'cairo',
        phoneLast4: '5432',
      );
      await pumpAuthApp(
        tester,
        InKindFormView(user: user, repository: repo, photosEnabled: true),
      );

      // Name and governorate from the profile, phone and address from the
      // previous offer; the profile only knows the last 4 digits.
      expect(find.text('علي حسن'), findsOneWidget);
      expect(find.text('القاهرة'), findsOneWidget);
      expect(find.text('01098765432'), findsOneWidget);
      expect(find.text('المعادي'), findsOneWidget);
      expect(find.text('الرقم اللي في حسابك بينتهي بـ 5432'), findsOneWidget);
      expect(find.byKey(const ValueKey('in-kind-add-photo')), findsOneWidget);

      await _type(tester, 'in-kind-title', 'هدوم أطفال شتوي');
      await tester.tap(find.byKey(const ValueKey('in-kind-publish')));
      await tester.pumpAndSettle();
      expect(repo.created!.phone, '01098765432');
      expect(repo.created!.donorName, 'علي حسن');
    });

    testWidgets('without Cloudinary the form says photos are off', (
      tester,
    ) async {
      await _tall(tester);
      await pumpAuthApp(
        tester,
        InKindFormView(
          user: _donor,
          repository: _FakeInKind(),
          photosEnabled: false,
        ),
      );
      expect(find.byKey(const ValueKey('in-kind-photos-off')), findsOneWidget);
      expect(find.byKey(const ValueKey('in-kind-add-photo')), findsNothing);
    });

    testWidgets('my offers: withdraw an open one after confirming', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeInKind(
        mine: [
          _offer('o1'),
          _offer('o2', status: InKindStatus.received, title: 'تلاجة'),
        ],
      );
      await pumpAuthApp(
        tester,
        MyInKindOffersView(user: _donor, repository: repo, clock: _clock),
      );

      expect(find.text('هدوم أطفال شتوي'), findsOneWidget);
      expect(find.text('تلاجة'), findsOneWidget);
      // A received offer cannot be withdrawn.
      expect(find.byKey(const ValueKey('in-kind-cancel-o2')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('in-kind-cancel-o1')));
      await tester.pumpAndSettle();
      await _confirm(tester);

      expect(repo.calls, ['cancel:o1']);
      expect(find.byKey(const ValueKey('in-kind-cancel-o1')), findsNothing);
      expect(find.text('ملغي'), findsOneWidget);
    });
  });

  group('charity', () {
    testWidgets('claim from the board, then call the donor and mark received', (
      tester,
    ) async {
      await _tall(tester);
      final dialer = _FakeDialer();
      final repo = _FakeInKind(open: [_offer('o1')]);
      await pumpAuthApp(
        tester,
        InKindOfferView(
          offer: _offer('o1'),
          orgId: 'charity-1',
          repository: repo,
          dialer: dialer,
          canAct: true,
          clock: _clock,
        ),
      );

      // No contact before the claim.
      expect(find.byKey(const ValueKey('in-kind-contact')), findsNothing);
      expect(repo.calls, isEmpty);

      await tester.tap(find.byKey(const ValueKey('in-kind-claim')));
      await tester.pumpAndSettle();
      await _confirm(tester);

      expect(repo.calls, ['claim:o1', 'contact:o1']);
      expect(find.text('01012345678'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('in-kind-call')));
      await tester.pumpAndSettle();
      expect(dialer.dialed, ['01012345678']);

      await tester.tap(find.byKey(const ValueKey('in-kind-receive')));
      await tester.pumpAndSettle();
      await _confirm(tester);
      expect(repo.calls.last, 'contact:o1');
      expect(repo.calls, contains('received:o1'));
      expect(find.byKey(const ValueKey('in-kind-receive')), findsNothing);
      expect(find.text('تم الاستلام'), findsWidgets);
    });

    testWidgets('a lost claim race says another charity got it', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeInKind(
        claimError: const InKindFailure('already_claimed'),
      );
      await pumpAuthApp(
        tester,
        InKindOfferView(
          offer: _offer('o1'),
          orgId: 'charity-1',
          repository: repo,
          dialer: _FakeDialer(),
          canAct: true,
          clock: _clock,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('in-kind-claim')));
      await tester.pumpAndSettle();
      await _confirm(tester);
      expect(find.text('التبرع ده اتحجز لجمعية تانية.'), findsOneWidget);
      expect(find.byKey(const ValueKey('in-kind-contact')), findsNothing);
    });

    testWidgets('a role that may not disburse sees no claim button', (
      tester,
    ) async {
      await _tall(tester);
      await pumpAuthApp(
        tester,
        InKindOfferView(
          offer: _offer('o1'),
          orgId: 'charity-1',
          repository: _FakeInKind(),
          dialer: _FakeDialer(),
          canAct: false,
          clock: _clock,
        ),
      );
      expect(find.byKey(const ValueKey('in-kind-claim')), findsNothing);
      expect(find.textContaining('مسؤول المساعدات'), findsOneWidget);
    });

    testWidgets('the board filters by type and lists the charity claims', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeInKind(
        open: [
          _offer('o1'),
          _offer(
            'o2',
            category: InKindCategory.furniture,
            title: 'كنبة ٣ مقاعد',
          ),
        ],
        claims: [
          _offer(
            'o3',
            status: InKindStatus.claimed,
            claimedOrgId: 'charity-1',
            title: 'غسالة',
          ),
        ],
      );
      await pumpAuthApp(
        tester,
        InKindBoardView(repository: repo, clock: _clock),
      );

      expect(find.text('هدوم أطفال شتوي'), findsOneWidget);
      expect(find.text('كنبة ٣ مقاعد'), findsOneWidget);

      await tester.tap(find.text('أثاث'));
      await tester.pumpAndSettle();
      expect(find.text('هدوم أطفال شتوي'), findsNothing);
      expect(find.text('كنبة ٣ مقاعد'), findsOneWidget);

      await tester.tap(find.text('اللي حجزتها'));
      await tester.pumpAndSettle();
      expect(find.text('غسالة'), findsOneWidget);
    });
  });
}
