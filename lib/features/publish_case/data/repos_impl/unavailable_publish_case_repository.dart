import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailablePublishCaseRepository implements PublishCaseRepository {
  const UnavailablePublishCaseRepository();

  static const _failure = CaseFailure('firebase_unavailable');

  @override
  Future<PublishCaseContext> load(HouseholdCase householdCase) async =>
      throw _failure;

  @override
  Future<PublicCase> publish(
    PublishCaseContext context,
    PublishCaseDraft draft,
  ) async => throw _failure;

  @override
  Future<PublicCase> setStatus(
    PublicCase publicCase,
    PublicCaseStatus status,
  ) async => throw _failure;
}
