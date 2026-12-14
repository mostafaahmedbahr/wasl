import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';

/// What a member of the charity did (docs v1.9).
enum ActivityKind {
  caseCreated,
  statusChanged,
  casePublished,
  donationConfirmed,
  donationRejected,
  aidRecorded,
  staffAdded,
  staffUpdated,
  editRequestDecided,
}

/// Groups for the filter chips.
enum ActivityGroup { all, cases, donations, aid, staff }

extension ActivityKindX on ActivityKind {
  ActivityGroup get group => switch (this) {
    ActivityKind.caseCreated ||
    ActivityKind.statusChanged ||
    ActivityKind.casePublished ||
    ActivityKind.editRequestDecided => ActivityGroup.cases,
    ActivityKind.donationConfirmed ||
    ActivityKind.donationRejected => ActivityGroup.donations,
    ActivityKind.aidRecorded => ActivityGroup.aid,
    ActivityKind.staffAdded || ActivityKind.staffUpdated => ActivityGroup.staff,
  };
}

/// One line of the activity log: who, what, on which case, when.
@immutable
class ActivityEntry {
  const ActivityEntry({
    required this.kind,
    required this.at,
    required this.actorName,
    this.caseCode = '',
    this.status,
    this.amount,
    this.aidType,
    this.subject = '',
    this.role,
    this.active,
    this.decision,
    this.reason,
  });

  final ActivityKind kind;
  final DateTime at;
  final String actorName;
  final String caseCode;

  /// statusChanged: the new status.
  final CaseStatus? status;

  /// Donations and aid.
  final num? amount;
  final NeedType? aidType;

  /// Staff entries: the member's name, role and whether they are active.
  final String subject;
  final OrgRole? role;
  final bool? active;

  /// editRequestDecided.
  final EditRequestStatus? decision;
  final String? reason;
}

/// A case published to donors (`publicCases.publishedByUid/At`).
typedef PublishEvent = ({String caseId, String byUid, DateTime at});

/// An edit request this charity decided (`decidedByUid/At`).
typedef DecisionEvent = ({
  String caseCode,
  String byUid,
  DateTime at,
  EditRequestStatus status,
  String note,
});

/// Builds the log from what the charity's documents already record; the
/// rules check each `...ByUid` field equals the writer, so nothing here is
/// self-reported. Case data edits keep no history, so they are not listed.
abstract final class ActivityLog {
  static const int limit = 150;

  static List<ActivityEntry> build({
    required String orgId,
    required String orgName,
    required List<HouseholdCase> cases,
    required List<Donation> donations,
    required List<AidRecord> aidRecords,
    required List<PublishEvent> published,
    required List<OrgMembership> members,
    required List<DecisionEvent> decisions,
    String unknownActor = '',
  }) {
    final names = <String, String>{
      orgId: orgName,
      for (final member in members) member.uid: member.displayName,
    };
    String name(String uid, [String fallback = '']) {
      final known = names[uid];
      if (known != null && known.isNotEmpty) return known;
      return fallback.isNotEmpty ? fallback : unknownActor;
    }

    final codes = {for (final item in cases) item.id: item.caseCode};
    final entries = <ActivityEntry>[];

    for (final item in cases) {
      for (final change in item.statusHistory) {
        // The first entry is the case being registered.
        entries.add(
          ActivityEntry(
            kind: change.from == null
                ? ActivityKind.caseCreated
                : ActivityKind.statusChanged,
            at: change.at,
            actorName: name(change.byUid, change.byName),
            caseCode: item.caseCode,
            status: change.to,
            reason: change.reason,
          ),
        );
      }
    }
    for (final event in published) {
      entries.add(
        ActivityEntry(
          kind: ActivityKind.casePublished,
          at: event.at,
          actorName: name(event.byUid),
          caseCode: codes[event.caseId] ?? '',
        ),
      );
    }
    for (final donation in donations) {
      final at = donation.reviewedAt;
      final by = donation.reviewedByUid;
      if (at == null || by == null) continue;
      final kind = switch (donation.status) {
        DonationStatus.confirmed => ActivityKind.donationConfirmed,
        DonationStatus.rejected => ActivityKind.donationRejected,
        _ => null,
      };
      if (kind == null) continue;
      entries.add(
        ActivityEntry(
          kind: kind,
          at: at,
          actorName: name(by),
          caseCode: donation.caseCode,
          amount: donation.amount,
          reason: donation.rejectReason,
        ),
      );
    }
    for (final record in aidRecords) {
      entries.add(
        ActivityEntry(
          kind: ActivityKind.aidRecorded,
          at: record.createdAt ?? record.date,
          actorName: name(record.deliveredByUid, record.deliveredByName),
          caseCode: codes[record.caseId] ?? '',
          amount: record.value,
          aidType: record.type,
        ),
      );
    }
    for (final member in members) {
      final assignedAt = member.assignedAt;
      if (assignedAt != null) {
        entries.add(
          ActivityEntry(
            kind: ActivityKind.staffAdded,
            at: assignedAt,
            actorName: name(member.assignedByUid),
            subject: member.displayName,
            role: member.role,
          ),
        );
      }
      final updatedAt = member.updatedAt;
      // Only the last change is stored; the create sets updatedAt too.
      if (updatedAt != null &&
          member.updatedByUid.isNotEmpty &&
          (assignedAt == null || updatedAt.isAfter(assignedAt))) {
        entries.add(
          ActivityEntry(
            kind: ActivityKind.staffUpdated,
            at: updatedAt,
            actorName: name(member.updatedByUid),
            subject: member.displayName,
            role: member.role,
            active: member.isActive,
          ),
        );
      }
    }
    for (final event in decisions) {
      entries.add(
        ActivityEntry(
          kind: ActivityKind.editRequestDecided,
          at: event.at,
          actorName: name(event.byUid),
          caseCode: event.caseCode,
          decision: event.status,
          reason: event.note.isEmpty ? null : event.note,
        ),
      );
    }

    entries.sort((a, b) => b.at.compareTo(a.at));
    return entries.length > limit ? entries.sublist(0, limit) : entries;
  }
}
