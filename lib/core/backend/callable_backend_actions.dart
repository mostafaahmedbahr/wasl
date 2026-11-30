import 'package:cloud_functions/cloud_functions.dart';

import '../../core/error/failure.dart';
import '../../features/access/domain/entities/permissions.dart';
import 'backend_actions.dart';

/// Calls the Phase 1 Cloud Functions. Errors are surfaced as generic backend
/// failures so backend internals never leak into the UI.
class CallableBackendActions implements BackendActions {
  const CallableBackendActions(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<void> approveOrganization({required String orgId, required String approvedBy}) {
    return _call('approveOrganization', {'orgId': orgId});
  }

  @override
  Future<void> suspendOrganization({required String orgId, required String reason}) {
    return _call('suspendOrganization', {'orgId': orgId, 'reason': reason});
  }

  @override
  Future<void> assignStaff({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) {
    return _call('assignStaff', {
      'uid': uid,
      'orgId': orgId,
      'role': role.backendValue,
      'scopes': scopes.map((scope) => scope.backendValue).toList(),
    });
  }

  @override
  Future<void> revokeMembership({required String membershipId}) {
    return _call('revokeMembership', {'membershipId': membershipId});
  }

  Future<void> _call(String name, Map<String, dynamic> data) async {
    try {
      await _functions.httpsCallable(name).call(data);
    } on FirebaseFunctionsException catch (error) {
      throw BackendFailure(error.code);
    }
  }
}
