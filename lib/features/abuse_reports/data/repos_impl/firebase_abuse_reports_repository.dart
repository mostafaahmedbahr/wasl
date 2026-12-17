import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';

/// `abuseReports`, guarded by the rules of docs v1.11. Sending and deciding
/// run in transactions that read the report first, so a second report or a
/// second decision says why instead of a bare permission error.
class FirebaseAbuseReportsRepository implements AbuseReportsRepository {
  const FirebaseAbuseReportsRepository(this._auth, this._firestore);

  static const String _publicCases = 'publicCases';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection(AbuseReport.collection);

  String _uid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AbuseReportFailure('not_signed_in');
    return uid;
  }

  @override
  Future<Map<AbuseReportTarget, AbuseReport>> myReports({
    required String caseId,
    required String orgId,
  }) => _guard('report_load_failed', () async {
    final uid = _uid();
    final targets = {
      AbuseReportTarget.publicCase: caseId,
      AbuseReportTarget.charity: orgId,
    };
    final snapshots = await Future.wait([
      for (final MapEntry(key: target, value: targetId) in targets.entries)
        _reports
            .doc(
              AbuseReport.idFor(
                reporterUid: uid,
                target: target,
                targetId: targetId,
              ),
            )
            .get(),
    ]);
    return {
      for (final snapshot in snapshots)
        if (snapshot.data() case final data?)
          AbuseReportTarget.fromBackend(data['targetType']):
              AbuseReport.fromMap(snapshot.id, data),
    };
  });

  @override
  Future<AbuseReport> submit({
    required String caseId,
    required String reporterName,
    required AbuseReportDraft draft,
  }) => _guard('report_send_failed', () async {
    final uid = _uid();
    final details = draft.details.trim();
    if (AbuseReport.detailsError(draft.reason, details) case final code?) {
      throw AbuseReportFailure(code);
    }

    return _firestore.runTransaction((transaction) async {
      final caseSnapshot = await transaction.get(
        _firestore.collection(_publicCases).doc(caseId),
      );
      final publicCase = caseSnapshot.data();
      if (publicCase == null) {
        throw const AbuseReportFailure('case_not_found');
      }
      // Copied as stored, untrimmed: the rules compare them to the case.
      final orgId = publicCase['ownerOrgId'] as String? ?? '';
      final orgName = publicCase['orgName'] as String? ?? '';
      final title = publicCase['title'] as String? ?? '';
      final targetId = draft.target == AbuseReportTarget.publicCase
          ? caseId
          : orgId;
      final ref = _reports.doc(
        AbuseReport.idFor(
          reporterUid: uid,
          target: draft.target,
          targetId: targetId,
        ),
      );

      final existing = await transaction.get(ref);
      if (existing.exists) throw const AbuseReportFailure('already_reported');

      final data = <String, dynamic>{
        'reporterUid': uid,
        'reporterName': reporterName,
        'targetType': draft.target.backendValue,
        'targetId': targetId,
        'caseId': caseId,
        'caseTitle': title,
        'orgId': orgId,
        'orgName': orgName,
        'reason': draft.reason.backendValue,
        if (details.isNotEmpty) 'details': details,
        'status': AbuseReportStatus.open.backendValue,
        'createdAt': FieldValue.serverTimestamp(),
      };
      transaction.set(ref, data);
      return AbuseReport.fromMap(ref.id, {
        ...data,
        'createdAt': DateTime.now(),
      });
    });
  });

  @override
  Future<List<AbuseReport>> latest({int limit = 200}) =>
      _guard('report_load_failed', () async {
        final snapshot = await _reports
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get();
        return snapshot.docs
            .map((doc) => AbuseReport.fromMap(doc.id, doc.data()))
            .toList(growable: false);
      });

  @override
  Future<void> decide(
    String reportId,
    AbuseReportStatus decision,
    String note,
  ) => _guard('report_decide_failed', () async {
    final uid = _uid();
    if (decision.isOpen) throw const AbuseReportFailure('report_decide_failed');
    if (!AbuseReport.isValidNote(note)) {
      throw const AbuseReportFailure('invalid_note');
    }
    final ref = _reports.doc(reportId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (data == null) throw const AbuseReportFailure('report_load_failed');
      if (!AbuseReportStatus.fromBackend(data['status']).isOpen) {
        throw const AbuseReportFailure('already_decided');
      }
      transaction.update(ref, <String, Object?>{
        'status': decision.backendValue,
        'resolutionNote': note.trim(),
        'reviewedByUid': uid,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
    });
  });

  static Future<T> _guard<T>(String code, Future<T> Function() run) async {
    try {
      return await run();
    } on AbuseReportFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw AbuseReportFailure(
        error.code == 'permission-denied' ? 'permission_denied' : code,
      );
    } catch (_) {
      throw AbuseReportFailure(code);
    }
  }
}
