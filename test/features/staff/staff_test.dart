import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/bottom_nav/presentation/widgets/bottom_nav_bar.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/presentation/views/staff_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

OrgMembership _member(
  String uid,
  OrgRole role, {
  MembershipStatus status = MembershipStatus.active,
  String name = 'منى علي',
}) => OrgMembership(
  uid: uid,
  orgId: 'charity-1',
  orgName: 'جمعية الخير',
  role: role,
  status: status,
  displayName: name,
  email: '$uid@khair.org',
);

AppUser _staff(OrgRole? role, {bool temporary = false}) => AppUser(
  uid: 'staff-1',
  email: 'mona@khair.org',
  displayName: 'منى علي',
  accountType: AccountType.charityStaff,
  staffOrgId: 'charity-1',
  staffOrgName: 'جمعية الخير',
  staffRole: role,
  passwordTemporary: temporary,
);

class _FakeStaffRepo implements StaffRepository, StaffPasswordRepository {
  _FakeStaffRepo(this.items, {this.addError});

  List<OrgMembership> items;
  final StaffFailure? addError;
  NewStaffMember? added;
  final List<(String, OrgRole)> roleChanges = [];
  final List<(String, bool)> toggles = [];
  String? password;

  @override
  Future<List<OrgMembership>> members() async => items;

  @override
  Future<OrgMembership> add(NewStaffMember member) async {
    if (addError != null) throw addError!;
    added = member;
    return _member('new-1', member.role, name: member.trimmedName);
  }

  @override
  Future<OrgMembership> changeRole(OrgMembership member, OrgRole role) async {
    roleChanges.add((member.uid, role));
    return member.copyWith(role: role);
  }

  @override
  Future<OrgMembership> setActive(
    OrgMembership member, {
    required bool active,
  }) async {
    toggles.add((member.uid, active));
    return member.copyWith(
      status: active ? MembershipStatus.active : MembershipStatus.revoked,
    );
  }

  @override
  Future<void> setOwnPassword(String password) async =>
      this.password = password;
}

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 3, 1700 * 3);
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

void main() {
  tearDown(OrgAccess.reset);

  group('roles', () {
    test('status steps need the same role as the rules', () {
      CasePermission need(CaseStatus from, CaseStatus to) =>
          RolePermissions.forStatusChange(from, to);
      expect(
        need(CaseStatus.newCase, CaseStatus.underReview),
        CasePermission.edit,
      );
      expect(
        need(CaseStatus.underReview, CaseStatus.accepted),
        CasePermission.review,
      );
      expect(
        need(CaseStatus.underReview, CaseStatus.rejected),
        CasePermission.review,
      );
      expect(
        need(CaseStatus.accepted, CaseStatus.rejected),
        CasePermission.approve,
      );
      expect(
        need(CaseStatus.accepted, CaseStatus.approved),
        CasePermission.approve,
      );
      expect(
        need(CaseStatus.approved, CaseStatus.completed),
        CasePermission.disburse,
      );
      expect(
        need(CaseStatus.rejected, CaseStatus.archived),
        CasePermission.archive,
      );
    });

    test('a staff account gets its role, the charity everything', () {
      final clerk = _staff(OrgRole.registrationClerk);
      expect(clerk.worksForCharity, isTrue);
      expect(clerk.orgId, 'charity-1');
      expect(clerk.can(CasePermission.create), isTrue);
      expect(clerk.can(CasePermission.approve), isFalse);
      expect(clerk.navItems, [
        BottomNavItem.dashboard,
        BottomNavItem.cases,
        BottomNavItem.more,
      ]);

      expect(_staff(OrgRole.aidOfficer).navItems, [
        BottomNavItem.dashboard,
        BottomNavItem.cases,
        BottomNavItem.donationReview,
        BottomNavItem.more,
      ]);
      expect(_staff(OrgRole.viewer).navItems, contains(BottomNavItem.reports));

      final revoked = _staff(null);
      expect(revoked.worksForCharity, isFalse);
      expect(revoked.permissions, isEmpty);

      const charity = AppUser(
        uid: 'charity-1',
        email: 'info@khair.org',
        displayName: 'جمعية الخير',
        accountType: AccountType.charityOrg,
      );
      expect(charity.permissions, {...CasePermission.values});
      expect(charity.orgId, 'charity-1');
    });

    test('a membership parses, unknown roles are dropped', () {
      final member = OrgMembership.fromMap('s1', {
        'orgId': 'charity-1',
        'orgName': ' جمعية الخير ',
        'role': 'FIELD_RESEARCHER',
        'status': 'active',
      });
      expect(member!.role, OrgRole.socialResearcher);
      expect(member.orgName, 'جمعية الخير');
      expect(member.isActive, isTrue);
      expect(
        OrgMembership.fromMap('s1', {'orgId': 'charity-1', 'role': 'BOSS'}),
        isNull,
      );
      expect(
        OrgMembership.fromMap('s1', {
          'orgId': 'charity-1',
          'role': 'VIEWER',
          'status': 'whatever',
        })!.isActive,
        isFalse,
      );
    });

    test('a new staff member needs a name, email and strong password', () {
      const valid = NewStaffMember(
        displayName: 'منى علي',
        email: ' Mona@Khair.org ',
        password: 'Temp#2026x',
        role: OrgRole.viewer,
      );
      expect(valid.isValid, isTrue);
      expect(valid.normalizedEmail, 'mona@khair.org');
      expect(
        const NewStaffMember(
          displayName: 'م',
          email: 'mona@khair.org',
          password: 'Temp#2026x',
          role: OrgRole.viewer,
        ).isValid,
        isFalse,
      );
      expect(
        const NewStaffMember(
          displayName: 'منى',
          email: 'mona@khair.org',
          password: 'weakpass',
          role: OrgRole.viewer,
        ).isValid,
        isFalse,
      );
    });
  });

  group('staff screen', () {
    testWidgets('lists staff and turns one off after confirming', (
      tester,
    ) async {
      await _tall(tester);
      final repo = _FakeStaffRepo([
        _member('s1', OrgRole.caseReviewer, name: 'منى علي'),
        _member(
          's2',
          OrgRole.viewer,
          name: 'أحمد سمير',
          status: MembershipStatus.revoked,
        ),
      ]);
      await pumpAuthApp(tester, StaffView(repository: repo));

      expect(find.text('منى علي'), findsOneWidget);
      expect(find.text('مراجع حالات'), findsOneWidget);
      expect(find.text('موقوف'), findsOneWidget);
      // A turned-off member has no role button, only "turn back on".
      expect(find.byKey(const ValueKey('staff-role-s2')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('staff-toggle-s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('staff-deactivate-confirm')));
      await tester.pumpAndSettle();

      expect(repo.toggles, [('s1', false)]);
      expect(find.text('موقوف'), findsNWidgets(2));

      await tester.tap(find.byKey(const ValueKey('staff-toggle-s2')));
      await tester.pumpAndSettle();
      expect(repo.toggles.last, ('s2', true));
    });

    testWidgets('changes a role from the sheet', (tester) async {
      await _tall(tester);
      final repo = _FakeStaffRepo([_member('s1', OrgRole.registrationClerk)]);
      await pumpAuthApp(tester, StaffView(repository: repo));

      await tester.tap(find.byKey(const ValueKey('staff-role-s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('staff-role-AID_OFFICER')));
      await tester.pumpAndSettle();

      expect(repo.roleChanges, [('s1', OrgRole.aidOfficer)]);
      expect(find.text('مسؤول المساعدات'), findsOneWidget);
    });

    testWidgets('adds a member with the picked role', (tester) async {
      await _tall(tester);
      final repo = _FakeStaffRepo([]);
      await pumpAuthApp(tester, StaffView(repository: repo));
      expect(
        find.text('لم تضف موظفين بعد. كل موظف يدخل بحسابه وصلاحياته.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('staff-add')));
      await tester.pumpAndSettle();

      // Nothing is sent until the form is valid.
      await tester.tap(find.byKey(const ValueKey('staff-submit')));
      await tester.pumpAndSettle();
      expect(find.text('اكتب الاسم (من 2 إلى 120 حرف)'), findsOneWidget);
      expect(repo.added, isNull);

      await _type(tester, 'staff-name', 'كريم حسن');
      await _type(tester, 'staff-email', 'karim@khair.org');
      await _type(tester, 'staff-password', 'Temp#2026x');
      await tester.tap(find.byKey(const ValueKey('staff-role-CASE_REVIEWER')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('staff-submit')));
      await tester.tap(find.byKey(const ValueKey('staff-submit')));
      await tester.pumpAndSettle();

      expect(repo.added!.role, OrgRole.caseReviewer);
      expect(repo.added!.normalizedEmail, 'karim@khair.org');
      // Back on the list with the new member.
      expect(find.text('كريم حسن'), findsOneWidget);
      expect(find.text('مراجع حالات'), findsOneWidget);
    });

    testWidgets('an email already in use says so', (tester) async {
      await _tall(tester);
      final repo = _FakeStaffRepo(
        [],
        addError: const StaffFailure('email_in_use'),
      );
      await pumpAuthApp(tester, StaffView(repository: repo));
      await tester.tap(find.byKey(const ValueKey('staff-add')));
      await tester.pumpAndSettle();
      await _type(tester, 'staff-name', 'كريم حسن');
      await _type(tester, 'staff-email', 'karim@khair.org');
      await _type(tester, 'staff-password', 'Temp#2026x');
      await tester.ensureVisible(find.byKey(const ValueKey('staff-submit')));
      await tester.tap(find.byKey(const ValueKey('staff-submit')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('البريد ده مستخدم في حساب تاني'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('staff-submit')), findsOneWidget);
    });
  });

  group('staff sign-in', () {
    testWidgets('a temporary password must be replaced first', (tester) async {
      await _tall(tester);
      final auth = FakeAuthRepository(
        session: _staff(OrgRole.registrationClerk, temporary: true),
      );
      final passwords = _FakeStaffRepo([]);
      final app = authTestApp(LoginView(repository: auth), repositories: auth);
      sl.registerSingleton<StaffPasswordRepository>(passwords);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('اختر كلمة مرور جديدة'), findsOneWidget);
      await _type(tester, 'set-password-new', 'Mine#2026x');
      await _type(tester, 'set-password-confirm', 'Mine#2026y');
      await tester.tap(find.byKey(const ValueKey('set-password-submit')));
      await tester.pumpAndSettle();
      expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
      expect(passwords.password, isNull);

      await _type(tester, 'set-password-confirm', 'Mine#2026x');
      await tester.tap(find.byKey(const ValueKey('set-password-submit')));
      await tester.pumpAndSettle();

      expect(passwords.password, 'Mine#2026x');
      // Into the charity's shell with the clerk's tabs: no donations or
      // reports tab.
      expect(find.text('اختر كلمة مرور جديدة'), findsNothing);
      final bar = tester.widget<BottomNavBar>(find.byType(BottomNavBar));
      expect(bar.items, [
        BottomNavItem.dashboard,
        BottomNavItem.cases,
        BottomNavItem.more,
      ]);
    });

    testWidgets('a reviewer cannot edit, publish or approve a case', (
      tester,
    ) async {
      await _tall(tester);
      OrgAccess.adopt(_staff(OrgRole.caseReviewer));
      final repository = FakeCaseDetailsRepository(
        byId: {'h1': householdCase(status: 'under_review')},
      );
      await pumpAuthApp(
        tester,
        CaseDetailsView(caseId: 'h1', repository: repository, canManage: true),
      );

      expect(find.byKey(const ValueKey('case-edit')), findsNothing);
      expect(find.byKey(const ValueKey('case-publish')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('case-status')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('status-accepted')), findsOneWidget);
      expect(find.byKey(const ValueKey('status-rejected')), findsOneWidget);
    });

    testWidgets('a viewer gets no case actions at all', (tester) async {
      await _tall(tester);
      OrgAccess.adopt(_staff(OrgRole.viewer));
      final repository = FakeCaseDetailsRepository(
        byId: {'h1': householdCase(status: 'accepted')},
      );
      await pumpAuthApp(
        tester,
        CaseDetailsView(caseId: 'h1', repository: repository, canManage: true),
      );

      expect(find.byKey(const ValueKey('case-edit')), findsNothing);
      expect(find.byKey(const ValueKey('case-status')), findsNothing);
      expect(find.byKey(const ValueKey('case-publish')), findsNothing);
    });
  });
}
