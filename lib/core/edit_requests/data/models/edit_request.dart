import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Where an edit request stands (docs 02, "حالة طلب التعديل"). There is no
/// stored `escalated`: a `new` request older than [EditRequest.escalateAfter]
/// shows as overdue to the app admin when read (OWN-4).
enum EditRequestStatus implements BackendEnum {
  newRequest('new', 'بانتظار القرار', 'Awaiting decision'),
  approved('approved', 'تمت الموافقة', 'Approved'),
  rejected('rejected', 'مرفوض', 'Rejected'),
  clarification('clarification', 'مطلوب توضيح', 'Clarification needed');

  const EditRequestStatus(this.backendValue, this.ar, this.en);

  @override
  final String backendValue;
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;

  static EditRequestStatus fromBackend(Object? value) =>
      enumFromBackend(values, value, fallback: EditRequestStatus.newRequest);
}

/// `editRequests/{id}`: another charity asks the owner of a household to
/// correct it (OWN-1/2). [note] is the free-text correction; the owner
/// applies it to the case itself after approving.
@immutable
class EditRequest {
  const EditRequest({
    required this.id,
    required this.householdId,
    required this.caseCode,
    required this.nationalIdHash,
    required this.ownerOrgId,
    required this.requesterOrgId,
    required this.requesterOrgName,
    required this.requesterUid,
    required this.note,
    required this.reason,
    required this.status,
    this.parentRequestId,
    this.decisionNote = '',
    this.decidedByAdmin = false,
    this.decidedAt,
    this.createdAt,
  });

  /// OWN-4: the owner's time to answer before the app admin may decide.
  static const Duration escalateAfter = Duration(hours: 72);

  static const int noteMin = 5;
  static const int noteMax = 1000;
  static const int reasonMin = 3;
  static const int reasonMax = 300;
  static const int decisionNoteMin = 3;
  static const int decisionNoteMax = 300;

  final String id;
  final String householdId;
  final String caseCode;
  final String nationalIdHash;
  final String ownerOrgId;
  final String requesterOrgId;
  final String requesterOrgName;
  final String requesterUid;
  final String note;
  final String reason;
  final EditRequestStatus status;
  final String? parentRequestId;
  final String decisionNote;
  final bool decidedByAdmin;
  final DateTime? decidedAt;
  final DateTime? createdAt;

  bool get isPending => status == EditRequestStatus.newRequest;

  /// Pending for longer than [escalateAfter].
  bool isOverdue(DateTime now) =>
      isPending &&
      createdAt != null &&
      !now.isBefore(createdAt!.add(escalateAfter));

  factory EditRequest.fromMap(String id, Map<String, dynamic> map) {
    String text(String key) => (map[key] as String? ?? '').trim();
    return EditRequest(
      id: id,
      householdId: text('householdId'),
      caseCode: text('caseCode'),
      nationalIdHash: text('nationalIdHash'),
      ownerOrgId: text('ownerOrgId'),
      requesterOrgId: text('requesterOrgId'),
      requesterOrgName: text('requesterOrgName'),
      requesterUid: text('requesterUid'),
      note: text('note'),
      reason: text('reason'),
      status: EditRequestStatus.fromBackend(map['status']),
      parentRequestId: map['parentRequestId'] as String?,
      decisionNote: text('decisionNote'),
      decidedByAdmin: map['decidedByAdmin'] == true,
      decidedAt: parseFlexibleDate(map['decidedAt']),
      createdAt: parseFlexibleDate(map['createdAt']),
    );
  }

  EditRequest decided(
    EditRequestStatus next, {
    required String note,
    required bool byAdmin,
    required DateTime at,
  }) => EditRequest(
    id: id,
    householdId: householdId,
    caseCode: caseCode,
    nationalIdHash: nationalIdHash,
    ownerOrgId: ownerOrgId,
    requesterOrgId: requesterOrgId,
    requesterOrgName: requesterOrgName,
    requesterUid: requesterUid,
    note: this.note,
    reason: reason,
    status: next,
    parentRequestId: parentRequestId,
    decisionNote: note,
    decidedByAdmin: byAdmin,
    decidedAt: at,
    createdAt: createdAt,
  );
}

/// What the requesting charity fills in. The requester org id and uid come
/// from the signed-in account, never from the form.
@immutable
class EditRequestDraft {
  const EditRequestDraft({
    required this.householdId,
    required this.caseCode,
    required this.nationalIdHash,
    required this.ownerOrgId,
    required this.requesterOrgName,
    required this.note,
    required this.reason,
    this.parentRequestId,
  });

  /// A new version of [parent] after the owner asked for clarification.
  factory EditRequestDraft.resubmit(
    EditRequest parent, {
    required String note,
    required String reason,
  }) => EditRequestDraft(
    householdId: parent.householdId,
    caseCode: parent.caseCode,
    nationalIdHash: parent.nationalIdHash,
    ownerOrgId: parent.ownerOrgId,
    requesterOrgName: parent.requesterOrgName,
    note: note,
    reason: reason,
    parentRequestId: parent.id,
  );

  final String householdId;
  final String caseCode;
  final String nationalIdHash;
  final String ownerOrgId;
  final String requesterOrgName;
  final String note;
  final String reason;
  final String? parentRequestId;

  EditRequestDraft withText({required String note, required String reason}) =>
      EditRequestDraft(
        householdId: householdId,
        caseCode: caseCode,
        nationalIdHash: nationalIdHash,
        ownerOrgId: ownerOrgId,
        requesterOrgName: requesterOrgName,
        note: note,
        reason: reason,
        parentRequestId: parentRequestId,
      );
}
