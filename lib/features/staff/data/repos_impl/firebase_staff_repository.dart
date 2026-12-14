import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';

/// Staff accounts without a server (docs v1.9).
///
/// The account is created on a second, throwaway [FirebaseApp], so the
/// charity stays signed in. As that new account it writes its own
/// `users/{uid}` (CHARITY_STAFF, `staffOrgId`, temporary password); then the
/// charity writes `orgMemberships/{uid}`, which the rules accept only for an
/// account made for this charity.
class FirebaseStaffRepository implements StaffRepository {
  FirebaseStaffRepository(
    this._auth,
    this._firestore,
    this._orgResolver, {
    Future<FirebaseApp> Function(String name)? openApp,
  }) : _openApp = openApp ?? _secondaryApp;

  static const String _users = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;
  final Future<FirebaseApp> Function(String name) _openApp;

  static Future<FirebaseApp> _secondaryApp(String name) =>
      Firebase.initializeApp(name: name, options: Firebase.app().options);

  CollectionReference<Map<String, dynamic>> get _memberships =>
      _firestore.collection(OrgMembership.collection);

  @override
  Future<List<OrgMembership>> members() async {
    final orgId = await _orgId();
    try {
      final snapshot = await _memberships
          .where('orgId', isEqualTo: orgId)
          .get();
      final members = [
        for (final doc in snapshot.docs)
          ?OrgMembership.fromMap(doc.id, doc.data()),
      ];
      members.sort((a, b) {
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return a.displayName.compareTo(b.displayName);
      });
      return members;
    } on FirebaseException catch (error) {
      throw StaffFailure(_code(error, 'staff_load_failed'));
    }
  }

  @override
  Future<OrgMembership> add(NewStaffMember member) async {
    final manager = _auth.currentUser;
    if (manager == null) throw const StaffFailure('not_signed_in');
    final orgId = await _orgId();
    final orgName = await _orgName(orgId);

    final uid = await _openAccount(member, orgId);
    try {
      await _memberships.doc(uid).set({
        'uid': uid,
        'orgId': orgId,
        'orgName': orgName,
        'role': member.role.backendValue,
        'status': MembershipStatus.active.backendValue,
        'displayName': member.trimmedName,
        'email': member.normalizedEmail,
        'assignedByUid': manager.uid,
        'assignedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw StaffFailure(_code(error, 'staff_create_failed'));
    }
    return OrgMembership(
      uid: uid,
      orgId: orgId,
      orgName: orgName,
      role: member.role,
      status: MembershipStatus.active,
      displayName: member.trimmedName,
      email: member.normalizedEmail,
      assignedAt: DateTime.now(),
    );
  }

  /// Creates the Auth account and its profile as the new account itself.
  /// When an earlier attempt stopped half way (the account exists but is not
  /// a member yet), signing in with the same email and password picks it
  /// up again.
  Future<String> _openAccount(NewStaffMember member, String orgId) async {
    final app = await _openApp(
      'staff-${DateTime.now().microsecondsSinceEpoch}',
    );
    final auth = FirebaseAuth.instanceFor(app: app);
    try {
      UserCredential credential;
      try {
        credential = await auth.createUserWithEmailAndPassword(
          email: member.normalizedEmail,
          password: member.password,
        );
      } on FirebaseAuthException catch (error) {
        if (error.code != 'email-already-in-use') rethrow;
        try {
          credential = await auth.signInWithEmailAndPassword(
            email: member.normalizedEmail,
            password: member.password,
          );
        } on FirebaseAuthException {
          throw const StaffFailure('email_in_use');
        }
      }
      final user = credential.user;
      if (user == null) throw const StaffFailure('staff_create_failed');

      final profile = FirebaseFirestore.instanceFor(
        app: app,
      ).collection(_users).doc(user.uid);
      final existing = (await profile.get()).data();
      if (existing == null) {
        await profile.set({
          'email': member.normalizedEmail,
          'displayName': member.trimmedName,
          'accountType': 'CHARITY_STAFF',
          'status': 'active',
          'staffOrgId': orgId,
          'passwordTemporary': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else if (existing['accountType'] != 'CHARITY_STAFF' ||
          existing['staffOrgId'] != orgId) {
        // Someone else's account (a donor, another charity's staff).
        throw const StaffFailure('email_in_use');
      }
      return user.uid;
    } on FirebaseAuthException catch (error) {
      throw StaffFailure(switch (error.code) {
        'invalid-email' => 'invalid_email',
        'weak-password' => 'weak_password',
        'email-already-in-use' => 'email_in_use',
        _ => 'staff_create_failed',
      });
    } on FirebaseException catch (error) {
      throw StaffFailure(_code(error, 'staff_create_failed'));
    } finally {
      await _close(auth, app);
    }
  }

  static Future<void> _close(FirebaseAuth auth, FirebaseApp app) async {
    try {
      await auth.signOut();
      await app.delete();
    } catch (_) {
      // A leftover secondary app is harmless; the next one gets a new name.
    }
  }

  @override
  Future<OrgMembership> changeRole(OrgMembership member, OrgRole role) =>
      _update(member, {'role': role.backendValue}, member.copyWith(role: role));

  @override
  Future<OrgMembership> setActive(
    OrgMembership member, {
    required bool active,
  }) {
    final status = active ? MembershipStatus.active : MembershipStatus.revoked;
    return _update(member, {
      'status': status.backendValue,
    }, member.copyWith(status: status));
  }

  Future<OrgMembership> _update(
    OrgMembership member,
    Map<String, Object> fields,
    OrgMembership updated,
  ) async {
    final manager = _auth.currentUser;
    if (manager == null) throw const StaffFailure('not_signed_in');
    try {
      await _memberships.doc(member.uid).update({
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedByUid': manager.uid,
      });
      return updated;
    } on FirebaseException catch (error) {
      throw StaffFailure(_code(error, 'staff_update_failed'));
    }
  }

  Future<String> _orgId() async {
    final user = _auth.currentUser;
    if (user == null) throw const StaffFailure('not_signed_in');
    try {
      return await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      throw StaffFailure(failure.code);
    }
  }

  /// The charity's name, copied onto the membership so staff screens can
  /// show it without reading the charity's profile.
  Future<String> _orgName(String orgId) async {
    try {
      final data = (await _firestore.collection(_users).doc(orgId).get())
          .data();
      final org = data?['organizationProfile'];
      for (final value in [
        if (org is Map) org['nameAr'],
        if (org is Map) org['nameEn'],
        data?['displayName'],
      ]) {
        if (value is String && value.trim().isNotEmpty) {
          return value.trim().length > 120
              ? value.trim().substring(0, 120)
              : value.trim();
        }
      }
      return '';
    } on FirebaseException {
      return '';
    }
  }

  static String _code(FirebaseException error, String fallback) =>
      error.code == 'permission-denied' ? 'permission_denied' : fallback;
}
