import 'package:wasl/core/edit_requests/data/models/edit_request.dart';

/// Edit requests between charities (OWN-1..6). Every method throws an
/// [EditRequestFailure] (see its codes).
abstract interface class EditRequestsRepository {
  /// Sends [draft] from the signed-in charity.
  Future<void> submit(EditRequestDraft draft);

  /// Requests aimed at the signed-in charity's households, newest first.
  Future<List<EditRequest>> incoming();

  /// Requests the signed-in charity sent, newest first.
  Future<List<EditRequest>> sent();

  /// App admin: pending requests the owner left unanswered past
  /// [EditRequest.escalateAfter], oldest first.
  Future<List<EditRequest>> overdue();

  /// Records the owner's (or, when [asAdmin], the app admin's) decision.
  Future<EditRequest> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
    bool asAdmin = false,
  });
}
