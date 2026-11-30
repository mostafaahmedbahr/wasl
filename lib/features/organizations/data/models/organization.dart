enum OrganizationStatus { pending, approved, suspended }

extension OrganizationStatusX on OrganizationStatus {
  static OrganizationStatus fromBackend(String? value) => switch (value) {
        'approved' => OrganizationStatus.approved,
        'suspended' => OrganizationStatus.suspended,
        _ => OrganizationStatus.pending,
      };

  String get backendValue => switch (this) {
        OrganizationStatus.pending => 'pending',
        OrganizationStatus.approved => 'approved',
        OrganizationStatus.suspended => 'suspended',
      };
}

class Organization {
  const Organization({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.status,
    required this.governorate,
    required this.area,
    this.approvedBy,
    this.approvedAt,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final OrganizationStatus status;
  final String governorate;
  final String area;
  final String? approvedBy;
  final DateTime? approvedAt;

  Organization copyWith({
    OrganizationStatus? status,
    String? approvedBy,
    DateTime? approvedAt,
  }) {
    return Organization(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      status: status ?? this.status,
      governorate: governorate,
      area: area,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
    );
  }
}
