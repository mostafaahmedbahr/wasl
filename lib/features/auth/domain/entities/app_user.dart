import '../../../access/domain/entities/permissions.dart';

enum UserAccountStatus { active, suspended }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.globalRole,
    required this.status,
    this.orgId,
    this.orgRole,
    this.scopes = const {},
  });

  final String uid;
  final String email;
  final String displayName;
  final GlobalRole globalRole;
  final UserAccountStatus status;
  final String? orgId;
  final OrgRole? orgRole;
  final Set<AppScope> scopes;

  bool get isActive => status == UserAccountStatus.active;
}
