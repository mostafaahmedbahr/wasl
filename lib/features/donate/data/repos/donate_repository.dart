import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/donate/data/models/donation_draft.dart';

/// Sends a donor's receipt for review (DONOR-2, DONOR-7, DONOR-12).
///
/// Failures are [DonationFailure]s: `receipt_used`, `case_not_accepting`,
/// `permission_denied`, `donation_submit_failed`, `not_signed_in`,
/// `firebase_unavailable`, or the upload codes (`cloudinary_*`).
abstract interface class DonateRepository {
  /// Returns the new donation's id.
  Future<String> submit(DonationDraft draft);
}
