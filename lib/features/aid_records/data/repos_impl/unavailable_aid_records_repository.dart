import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableAidRecordsRepository implements AidRecordsRepository {
  const UnavailableAidRecordsRepository();

  @override
  Future<List<AidRecord>> recordsFor(HouseholdCase householdCase) async =>
      throw const CaseFailure('firebase_unavailable');

  @override
  Future<AidRecord> add(
    HouseholdCase householdCase,
    AidRecordDraft draft,
  ) async => throw const CaseFailure('firebase_unavailable');
}
