import 'package:cloud_functions/cloud_functions.dart';

import '../error/failure.dart';
import '../services/permissions.dart';
import 'backend_actions.dart';

/// Calls trusted Cloud Functions. Backend internals never leak to the UI.
class CallableBackendActions implements BackendActions {
  const CallableBackendActions(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<void> approveOrganization({required String orgId, required String approvedBy}) =>
      _call('approveOrganization', {'orgId': orgId});

  @override
  Future<void> suspendOrganization({required String orgId, required String reason}) =>
      _call('suspendOrganization', {'orgId': orgId, 'reason': reason});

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
  Future<void> revokeMembership({required String membershipId}) =>
      _call('revokeMembership', {'membershipId': membershipId});

  Future<void> _call(String name, Map<String, dynamic> data) async {
    try {
      await _functions.httpsCallable(name).call(data);
    } on FirebaseFunctionsException catch (error) {
      throw BackendFailure(error.code);
    }
  }
}
