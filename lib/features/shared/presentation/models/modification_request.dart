class ModificationRequest {
  const ModificationRequest({
    required this.id,
    required this.householdRef,
    required this.direction,
    required this.field,
    required this.oldValue,
    required this.newValue,
    required this.status,
    required this.requester,
    required this.date,
  });

  final String id;
  final String householdRef;
  final String direction;
  final String field;
  final String oldValue;
  final String newValue;
  final String status;
  final String requester;
  final String date;

  ModificationRequest copyWith({String? status}) => ModificationRequest(
        id: id,
        householdRef: householdRef,
        direction: direction,
        field: field,
        oldValue: oldValue,
        newValue: newValue,
        status: status ?? this.status,
        requester: requester,
        date: date,
      );
}
