class AidRecord {
  const AidRecord({
    required this.id,
    required this.type,
    required this.householdRef,
    required this.value,
    required this.date,
    required this.status,
    required this.beneficiaries,
    required this.note,
  });

  final String id;
  final String type;
  final String householdRef;
  final String value;
  final String date;
  final String status;
  final int beneficiaries;
  final String note;

  AidRecord copyWith({String? status}) => AidRecord(
        id: id,
        type: type,
        householdRef: householdRef,
        value: value,
        date: date,
        status: status ?? this.status,
        beneficiaries: beneficiaries,
        note: note,
      );
}
