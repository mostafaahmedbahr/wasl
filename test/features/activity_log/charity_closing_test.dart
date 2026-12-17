import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';
import 'package:wasl/features/activity_log/presentation/views/activity_log_view.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

final _t = DateTime(2026, 12, 10, 9);

OrgMembership _member(
  String uid,
  String name, {
  DateTime? assignedAt,
  DateTime? updatedAt,
  String updatedBy = '',
  MembershipStatus status = MembershipStatus.active,
}) => OrgMembership(
  uid: uid,
  orgId: 'charity-1',
  orgName: 'جمعية الخير',
  role: OrgRole.caseReviewer,
  status: status,
  displayName: name,
  email: '$uid@khair.org',
  assignedAt: assignedAt,
  assignedByUid: 'charity-1',
  updatedAt: updatedAt,
  updatedByUid: updatedBy,
);

List<ActivityEntry> _log() => ActivityLog.build(
  orgId: 'charity-1',
  orgName: 'جمعية الخير',
  unknownActor: 'عضو سابق',
  cases: [
    householdCase(
      extra: {
        'statusHistory': [
          {
            'from': null,
            'to': 'new',
            'byUid': 'clerk',
            'byName': 'كريم',
            'at': _t.toIso8601String(),
          },
          {
            'from': 'new',
            'to': 'under_review',
            'byUid': 'clerk',
            'byName': 'كريم',
            'at': _t.add(const Duration(hours: 1)).toIso8601String(),
          },
        ],
      },
    ),
  ],
  donations: [
    Donation(
      id: 'd1',
      donorUid: 'donor',
      donorName: 'متبرع',
      caseId: 'h1',
      caseCode: 'CASE-00001',
      orgId: 'charity-1',
      amount: 500,
      status: DonationStatus.confirmed,
      reviewedByUid: 'gone',
      reviewedAt: _t.add(const Duration(hours: 3)),
    ),
    // Not reviewed yet: not activity.
    const Donation(
      id: 'd2',
      donorUid: 'donor',
      donorName: 'متبرع',
      caseId: 'h1',
      orgId: 'charity-1',
      amount: 200,
      status: DonationStatus.pendingReview,
    ),
  ],
  aidRecords: [
    AidRecord(
      caseId: 'h1',
      type: NeedType.food,
      date: _t,
      deliveredByUid: 'aid',
      deliveredByName: 'هبة',
      deliveryMethod: DeliveryMethod.inPerson,
      value: 300,
      createdAt: _t.add(const Duration(hours: 4)),
    ),
  ],
  published: [
    (caseId: 'h1', byUid: 'charity-1', at: _t.add(const Duration(hours: 2))),
  ],
  members: [
    _member(
      'reviewer',
      'منى',
      assignedAt: _t.subtract(const Duration(days: 1)),
    ),
    _member(
      'clerk',
      'كريم حسن',
      assignedAt: _t.subtract(const Duration(days: 2)),
      updatedAt: _t.add(const Duration(hours: 5)),
      updatedBy: 'charity-1',
      status: MembershipStatus.revoked,
    ),
  ],
  decisions: [
    (
      caseCode: 'CASE-00009',
      byUid: 'reviewer',
      at: _t.add(const Duration(hours: 6)),
      status: EditRequestStatus.rejected,
      note: 'الرقم غلط',
    ),
  ],
);

class _FakeActivity implements ActivityRepository {
  final incoming = StreamController<List<EditRequest>>.broadcast();
  final sent = StreamController<List<EditRequest>>.broadcast();
  int incomingListens = 0;
  int sentListens = 0;

  @override
  Stream<List<EditRequest>> incomingEditRequests() {
    incomingListens++;
    return incoming.stream;
  }

  @override
  Stream<List<EditRequest>> sentEditRequests() {
    sentListens++;
    return sent.stream;
  }

  @override
  Stream<List<InKindOffer>> myInKindOffers() => const Stream.empty();

  @override
  Stream<List<InKindOffer>> openInKindOffers() => const Stream.empty();

  @override
  Stream<List<Donation>> pendingDonations() => const Stream.empty();

  @override
  Stream<List<Donation>> myDonations() => const Stream.empty();

  @override
  Stream<Set<String>> completedCases(List<String> caseIds) =>
      const Stream.empty();

  @override
  Stream<String?> charityStatus() => const Stream.empty();
}

EditRequest _request(String id, EditRequestStatus status) => EditRequest(
  id: id,
  householdId: 'h-$id',
  caseCode: 'CASE-0000$id',
  nationalIdHash: 'a' * 64,
  ownerOrgId: 'charity-2',
  requesterOrgId: 'charity-1',
  requesterOrgName: 'جمعية النور',
  requesterUid: 'charity-1',
  note: 'رقم التليفون اتغير',
  reason: 'الأسرة بلغتنا',
  status: status,
  decisionNote: status == EditRequestStatus.newRequest ? '' : 'تم التصحيح',
  createdAt: _t,
);

AppUser _staff(OrgRole role) => AppUser(
  uid: 'staff-1',
  email: 's@khair.org',
  displayName: 'منى',
  accountType: AccountType.charityStaff,
  staffOrgId: 'charity-1',
  staffOrgName: 'جمعية الخير',
  staffRole: role,
);

const _charity = AppUser(
  uid: 'charity-1',
  email: 'info@khair.org',
  displayName: 'جمعية الخير',
  accountType: AccountType.charityOrg,
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

class _FakeLog implements ActivityLogRepository {
  @override
  Future<List<ActivityEntry>> recent({required String unknownActor}) async =>
      _log();
}

class _StoppedSession extends FakeAuthRepository {
  _StoppedSession(this.code);

  final String code;

  @override
  Future<AppUser?> currentUser() async => throw AuthFailure(code);
}

void main() {
  group('activity log', () {
    test('turns recorded actions into a newest-first log', () {
      final log = _log();
      expect(log.map((e) => e.kind), [
        ActivityKind.editRequestDecided,
        ActivityKind.staffUpdated,
        ActivityKind.aidRecorded,
        ActivityKind.donationConfirmed,
        ActivityKind.casePublished,
        ActivityKind.statusChanged,
        ActivityKind.caseCreated,
        ActivityKind.staffAdded,
        ActivityKind.staffAdded,
      ]);
      // Names come from the staff list, the charity, or what was recorded.
      expect(log[0].actorName, 'منى');
      expect(log[1].actorName, 'جمعية الخير');
      expect(log[1].active, isFalse);
      expect(log[2].actorName, 'هبة');
      expect(log[2].caseCode, 'CASE-00001');
      expect(log[3].actorName, 'عضو سابق');
      expect(log[5].status, CaseStatus.underReview);
      expect(log[6].actorName, 'كريم حسن');
    });

    testWidgets('lists sentences and filters by group', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 1700 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpAuthApp(tester, ActivityLogView(repository: _FakeLog()));

      expect(
        find.text('عضو سابق اعتمد تبرع 500 ج.م لحالة CASE-00001'),
        findsOneWidget,
      );
      expect(find.text('جمعية الخير أوقف حساب كريم حسن'), findsOneWidget);
      expect(find.text('«الرقم غلط»'), findsOneWidget);

      await tester.ensureVisible(find.text('الموظفين'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الموظفين'));
      await tester.pumpAndSettle();
      expect(find.text('جمعية الخير أوقف حساب كريم حسن'), findsOneWidget);
      expect(
        find.text('عضو سابق اعتمد تبرع 500 ج.م لحالة CASE-00001'),
        findsNothing,
      );
    });
  });

  group('edit request notifications', () {
    test('the requester hears the answer once, with the note', () async {
      final activity = _FakeActivity();
      final cubit = NotificationsCubit(activity, MemoryNotificationStore());
      addTearDown(cubit.close);
      await cubit.start(_charity);

      activity.sent.add([_request('1', EditRequestStatus.newRequest)]);
      await _settle();
      expect(cubit.state.items, isEmpty);

      activity.sent.add([_request('1', EditRequestStatus.clarification)]);
      await _settle();
      final alert = cubit.state.items.single;
      expect(alert.kind, AppNotificationKind.editRequestClarification);
      expect(alert.reason, 'تم التصحيح');
      expect(alert.kind.isEditRequest, isTrue);

      activity.sent.add([_request('1', EditRequestStatus.clarification)]);
      await _settle();
      expect(cubit.state.items, hasLength(1));
    });

    test('the owner hears about a new request', () async {
      final activity = _FakeActivity();
      final cubit = NotificationsCubit(activity, MemoryNotificationStore());
      addTearDown(cubit.close);
      await cubit.start(_charity);

      activity.incoming.add(const []);
      await _settle();
      activity.incoming.add([_request('2', EditRequestStatus.newRequest)]);
      await _settle();

      final alert = cubit.state.items.single;
      expect(alert.kind, AppNotificationKind.editRequestReceived);
      expect(alert.caseTitle, 'جمعية النور');
    });

    test('each role hears only what it acts on', () async {
      final viewer = _FakeActivity();
      final viewerCubit = NotificationsCubit(viewer, MemoryNotificationStore());
      addTearDown(viewerCubit.close);
      await viewerCubit.start(_staff(OrgRole.viewer));
      expect((viewer.incomingListens, viewer.sentListens), (0, 0));

      final clerk = _FakeActivity();
      final clerkCubit = NotificationsCubit(clerk, MemoryNotificationStore());
      addTearDown(clerkCubit.close);
      await clerkCubit.start(_staff(OrgRole.registrationClerk));
      expect((clerk.incomingListens, clerk.sentListens), (0, 1));
    });
  });

  group('stopped accounts', () {
    testWidgets('a suspended charity is named on the login form', (
      tester,
    ) async {
      await pumpAuthApp(
        tester,
        LoginView(repository: _StoppedSession('charity_suspended')),
      );
      expect(
        find.textContaining('الجمعية اللي بتشتغل فيها موقوفة حالياً'),
        findsOneWidget,
      );
    });
  });
}
