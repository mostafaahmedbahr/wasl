import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';

/// Publishes a charity's case to donors as `publicCases/{caseId}` (DONOR-11).
///
/// Failures are [CaseFailure]s: `charity_not_approved`, `permission_denied`,
/// `publish_failed`, `not_signed_in`, `firebase_unavailable`, plus the codes
/// of `CaseOrgResolver`.
abstract interface class PublishCaseRepository {
  Future<PublishCaseContext> load(HouseholdCase householdCase);

  /// Creates the public copy, or updates the text, amount and payment of an
  /// existing one (keeping its status).
  Future<PublicCase> publish(
    PublishCaseContext context,
    PublishCaseDraft draft,
  );

  /// Pauses or resumes donations to a published case.
  Future<PublicCase> setStatus(PublicCase publicCase, PublicCaseStatus status);
}
