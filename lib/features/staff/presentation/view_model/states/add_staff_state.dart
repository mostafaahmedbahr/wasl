import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';

enum AddStaffStatus { editing, saving, saved, failure }

@immutable
class AddStaffState {
  const AddStaffState({
    this.status = AddStaffStatus.editing,
    this.role = OrgRole.registrationClerk,
    this.created,
    this.errorCode,
  });

  final AddStaffStatus status;
  final OrgRole role;

  /// The membership once the account exists.
  final OrgMembership? created;
  final String? errorCode;

  bool get isSaving => status == AddStaffStatus.saving;

  AddStaffState copyWith({
    AddStaffStatus? status,
    OrgRole? role,
    OrgMembership? created,
    String? errorCode,
  }) => AddStaffState(
    status: status ?? this.status,
    role: role ?? this.role,
    created: created ?? this.created,
    errorCode: errorCode,
  );
}
