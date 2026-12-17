/// User-facing failures. Messages are resolved from stable codes by the
/// presentation layer, so nothing backend-specific or personal leaks into UI.
sealed class Failure implements Exception {
  const Failure(this.code);

  /// Stable, translatable error key (for example `invalid_credentials`).
  final String code;

  @override
  String toString() => code;
}

/// A failure raised by authentication or profile persistence.
final class AuthFailure extends Failure {
  const AuthFailure(super.code);
}

/// A failure raised while uploading an image.
final class ImageUploadFailure extends Failure {
  const ImageUploadFailure(super.code);
}

/// A failure raised while reading or writing a household case.
final class CaseFailure extends Failure {
  const CaseFailure(super.code);
}

/// A failure raised while reading or reviewing donations. Codes:
/// `already_reviewed`, `donation_not_found`, `invalid_reject_reason`,
/// `permission_denied`, `donations_load_failed`, `donation_review_failed`,
/// `not_signed_in`, `firebase_unavailable`, plus the organization codes of
/// `CaseOrgResolver` (`not_org_member`, `charity_inactive`, ...).
final class DonationFailure extends Failure {
  const DonationFailure(super.code);
}

/// A failure raised by the app-admin screens. Codes: `admin_load_failed`,
/// `admin_update_failed`, `permission_denied`, `firebase_unavailable`.
final class AdminFailure extends Failure {
  const AdminFailure(super.code);
}

/// A failure raised while reading the device location. Codes:
/// `location_service_disabled`, `location_permission_denied`,
/// `location_permission_denied_forever`, `location_unavailable`.
final class LocationFailure extends Failure {
  const LocationFailure(super.code);
}

/// A failure raised while reading or saving the charity's own profile.
/// Codes: `profile_load_failed`, `profile_save_failed`, `permission_denied`,
/// `not_signed_in`, `firebase_unavailable`.
final class ProfileFailure extends Failure {
  const ProfileFailure(super.code);
}

/// A failure raised while building or sharing an exported report. Codes:
/// `export_failed`.
final class ExportFailure extends Failure {
  const ExportFailure(super.code);
}

/// A failure raised while sending, reading or deciding edit requests. Codes:
/// `edit_request_load_failed`, `edit_request_send_failed`,
/// `edit_request_decide_failed`, `already_decided`, `permission_denied`,
/// `not_signed_in`, `firebase_unavailable`, plus the organization codes of
/// `CaseOrgResolver`.
final class EditRequestFailure extends Failure {
  const EditRequestFailure(super.code);
}

/// A failure raised while managing a charity's staff or a staff member
/// setting their own password (docs v1.9). Codes: `email_in_use`,
/// `invalid_email`, `weak_password`, `staff_create_failed`,
/// `staff_update_failed`, `staff_load_failed`, `password_update_failed`,
/// `requires_recent_login`, `permission_denied`, `not_signed_in`,
/// `firebase_unavailable`, plus `CaseOrgResolver`'s organization codes.
final class StaffFailure extends Failure {
  const StaffFailure(super.code);
}

/// A failure raised by in-kind donations (docs v1.10). Codes:
/// `in_kind_load_failed`, `in_kind_save_failed`, `in_kind_update_failed`,
/// `already_claimed`, `claim_limit`, `offer_closed`, `offer_not_found`,
/// `contact_unavailable`, `claimer_unavailable`, `no_contact_phone`,
/// `no_governorate`, `charity_pending`,
/// `permission_denied`,
/// `not_signed_in`, `firebase_unavailable`, the `cloudinary_*` codes of the
/// photo upload, plus `CaseOrgResolver`'s organization codes.
final class InKindFailure extends Failure {
  const InKindFailure(super.code);
}

/// A failure raised by abuse reports (docs v1.11). Codes:
/// `report_load_failed`, `report_send_failed`, `report_decide_failed`,
/// `already_reported`, `already_decided`, `case_not_found`,
/// `invalid_details`, `invalid_note`, `permission_denied`, `not_signed_in`,
/// `firebase_unavailable`.
final class AbuseReportFailure extends Failure {
  const AbuseReportFailure(super.code);
}
