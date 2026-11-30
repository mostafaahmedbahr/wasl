import '../../../audit/domain/entities/audit_event.dart';
import '../../domain/entities/org_membership.dart';
import '../../domain/entities/organization.dart';

enum OrganizationsStatus { initial, loading, ready, error }

class OrganizationsState {
  const OrganizationsState({
    this.status = OrganizationsStatus.initial,
    this.organizations = const [],
    this.memberships = const [],
    this.audit = const [],
    this.message,
    this.error,
  });

  final OrganizationsStatus status;
  final List<Organization> organizations;
  final List<OrgMembership> memberships;
  final List<AuditEvent> audit;
  final String? message;
  final String? error;

  OrganizationsState copyWith({
    OrganizationsStatus? status,
    List<Organization>? organizations,
    List<OrgMembership>? memberships,
    List<AuditEvent>? audit,
    String? message,
    String? error,
    bool clearMessage = false,
    bool clearError = false,
  }) {
    return OrganizationsState(
      status: status ?? this.status,
      organizations: organizations ?? this.organizations,
      memberships: memberships ?? this.memberships,
      audit: audit ?? this.audit,
      message: clearMessage ? null : message ?? this.message,
      error: clearError ? null : error ?? this.error,
    );
  }
}
