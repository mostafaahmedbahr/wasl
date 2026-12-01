class OrganizationCase {
  const OrganizationCase({
    required this.id,
    required this.title,
    required this.householdRef,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.needsCount,
    required this.owner,
  });

  final String id;
  final String title;
  final String householdRef;
  final String category;
  final String status;
  final String createdAt;
  final int needsCount;
  final String owner;

  OrganizationCase copyWith({String? status}) => OrganizationCase(
        id: id,
        title: title,
        householdRef: householdRef,
        category: category,
        status: status ?? this.status,
        createdAt: createdAt,
        needsCount: needsCount,
        owner: owner,
      );
}
