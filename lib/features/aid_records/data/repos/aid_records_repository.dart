import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/aid_records/data/models/aid_record_draft.dart';

/// Aid delivered to a case, append only (AID-7).
///
/// Failures are [CaseFailure]s: `aid_load_failed`, `aid_save_failed`,
/// `permission_denied`, `not_signed_in`, `firebase_unavailable`, and the
/// `cloudinary_*` codes of the proof upload.
abstract interface class AidRecordsRepository {
  Future<List<AidRecord>> recordsFor(HouseholdCase householdCase);

  /// Uploads the proof (when there is one) and writes a new record.
  Future<AidRecord> add(HouseholdCase householdCase, AidRecordDraft draft);
}
