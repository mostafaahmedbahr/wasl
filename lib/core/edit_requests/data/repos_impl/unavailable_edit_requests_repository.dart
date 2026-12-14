import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/error/failure.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableEditRequestsRepository implements EditRequestsRepository {
  const UnavailableEditRequestsRepository();

  static const _failure = EditRequestFailure('firebase_unavailable');

  @override
  Future<void> submit(EditRequestDraft draft) async => throw _failure;

  @override
  Future<List<EditRequest>> incoming() async => throw _failure;

  @override
  Future<List<EditRequest>> sent() async => throw _failure;

  @override
  Future<List<EditRequest>> overdue() async => throw _failure;

  @override
  Future<EditRequest> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
    bool asAdmin = false,
  }) async => throw _failure;
}
