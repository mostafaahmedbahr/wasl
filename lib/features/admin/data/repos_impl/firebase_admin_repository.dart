import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/date_parsing.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// Firestore-backed app-admin operations.
///
/// Writes touch only the fields `isAllowedAdminUserUpdate` in the rules
/// accepts; the rules also refuse edits to admin accounts and to oneself.
class FirebaseAdminRepository implements AdminRepository {
  const FirebaseAdminRepository(this._auth, this._firestore);

  static const String _users = 'users';
  static const String _households = 'households';
  static const String _publicCases = 'publicCases';
  static const String _donations = 'donations';
  static const String _inKindOffers = 'inKindOffers';
  static const String _abuseReports = 'abuseReports';
  static const int _userLimit = 500;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<List<AppUser>> charities() => _guard('admin_load_failed', () async {
    // No orderBy: an equality filter plus orderBy needs a composite index.
    // The list is sorted on the device instead.
    final snapshot = await _firestore
        .collection(_users)
        .where('accountType', isEqualTo: AccountType.charityOrg.backendValue)
        .limit(_userLimit)
        .get();
    return _toUsers(snapshot);
  });

  @override
  Future<void> setCharityStatus(String uid, CharityReviewStatus status) =>
      _guard('admin_update_failed', () async {
        await _firestore.collection(_users).doc(uid).update(<String, Object?>{
          'organizationProfile.status': status.backendValue,
          'organizationProfile.reviewedAt': FieldValue.serverTimestamp(),
          'organizationProfile.reviewedByUid': _adminUid,
        });
      });

  @override
  Future<List<HouseholdCase>> allCases({int limit = 100}) =>
      _guard('admin_load_failed', () async {
        final snapshot = await _firestore
            .collection(_households)
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get();
        return snapshot.docs
            .map((doc) => HouseholdCase.fromMap(doc.id, doc.data()))
            .toList(growable: false);
      });

  @override
  Future<List<AppUser>> users() => _guard('admin_load_failed', () async {
    final snapshot = await _firestore
        .collection(_users)
        .limit(_userLimit)
        .get();
    return _toUsers(snapshot);
  });

  @override
  Future<void> setAccountStatus(String uid, AccountStatus status) =>
      _guard('admin_update_failed', () async {
        await _firestore.collection(_users).doc(uid).update(<String, Object?>{
          'status': status.backendValue,
          'statusUpdatedAt': FieldValue.serverTimestamp(),
          'statusUpdatedByUid': _adminUid,
        });
      });

  @override
  Future<PlatformStats> platformStats() => _guard(
    'admin_load_failed',
    () async {
      final users = _firestore.collection(_users);
      final charities = users.where(
        'accountType',
        isEqualTo: AccountType.charityOrg.backendValue,
      );
      final households = _firestore.collection(_households);
      final donations = _firestore.collection(_donations);
      final inKind = _firestore.collection(_inKindOffers);

      // Equality-only filters run on the automatic single-field indexes; the
      // open in-kind count (status + expiresAt range) has its own composite
      // index in firestore.indexes.json.
      final counts = <Query<Map<String, dynamic>>>[
        charities,
        charities.where('organizationProfile.status', isEqualTo: 'approved'),
        charities.where('organizationProfile.status', isEqualTo: 'rejected'),
        charities.where(
          'status',
          isEqualTo: AccountStatus.suspended.backendValue,
        ),
        users.where('accountType', isEqualTo: AccountType.donor.backendValue),
        users.where(
          'accountType',
          isEqualTo: AccountType.charityStaff.backendValue,
        ),
        households,
        households.where('status', isEqualTo: 'completed'),
        _firestore
            .collection(_publicCases)
            .where('status', isEqualTo: 'published'),
        donations.where('status', isEqualTo: 'pending_review'),
        donations.where('status', isEqualTo: 'rejected'),
        inKind
            .where('status', isEqualTo: 'open')
            .where('expiresAt', isGreaterThan: Timestamp.now()),
        inKind.where('status', isEqualTo: 'received'),
        _firestore.collection(_abuseReports).where('status', isEqualTo: 'open'),
      ];

      // Future.wait rethrows the first failure as is, so a permission error
      // still reads as one.
      final results = await Future.wait<Object?>([
        for (final query in counts) query.count().get(),
        donations
            .where('status', isEqualTo: 'confirmed')
            .aggregate(count(), sum('amount'))
            .get(),
        _reviewTime(donations),
      ]);

      final n = [
        for (final result in results.take(counts.length))
          (result! as AggregateQuerySnapshot).count ?? 0,
      ];
      final confirmed = results[counts.length]! as AggregateQuerySnapshot;
      return PlatformStats(
        charities: n[0],
        charitiesApproved: n[1],
        charitiesRejected: n[2],
        charitiesSuspended: n[3],
        donors: n[4],
        staff: n[5],
        cases: n[6],
        casesCompleted: n[7],
        casesPublished: n[8],
        donationsPending: n[9],
        donationsRejected: n[10],
        inKindOpen: n[11],
        inKindReceived: n[12],
        openReports: n[13],
        donationsConfirmed: confirmed.count ?? 0,
        donationsConfirmedAmount: confirmed.getSum('amount') ?? 0,
        reviewTime: results.last as ReviewTime?,
      );
    },
  );

  /// ADM-2: the latest reviewed donations (confirmed or rejected), newest
  /// first. Ordering on `reviewedAt` leaves out the ones without it.
  static Future<ReviewTime?> _reviewTime(
    CollectionReference<Map<String, dynamic>> donations,
  ) async {
    final snapshot = await donations
        .orderBy('reviewedAt', descending: true)
        .limit(ReviewTime.sampleLimit)
        .get();
    return ReviewTime.fromPairs([
      for (final doc in snapshot.docs)
        if ((
              parseFlexibleDate(doc.data()['createdAt']),
              parseFlexibleDate(doc.data()['reviewedAt']),
            )
            case (final DateTime created, final DateTime reviewed))
          (created, reviewed),
    ]);
  }

  String get _adminUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AdminFailure('admin_update_failed');
    return uid;
  }

  static List<AppUser> _toUsers(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final users = snapshot.docs
        .map((doc) => AppUser.fromMap(uid: doc.id, data: doc.data()))
        .toList();
    users.sort((a, b) => _sortName(a).compareTo(_sortName(b)));
    return List.unmodifiable(users);
  }

  static String _sortName(AppUser user) =>
      (user.organizationNameAr ?? user.displayName).toLowerCase();

  static Future<T> _guard<T>(String code, Future<T> Function() run) async {
    try {
      return await run();
    } on AdminFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw AdminFailure(
        error.code == 'permission-denied' ? 'permission_denied' : code,
      );
    } catch (_) {
      throw AdminFailure(code);
    }
  }
}
