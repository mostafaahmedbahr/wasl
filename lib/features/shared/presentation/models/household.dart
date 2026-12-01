import 'document_info.dart';
import 'family_member.dart';

class Household {
  const Household({
    required this.reference,
    required this.headName,
    required this.idLast4,
    required this.city,
    required this.phone,
    required this.membersCount,
    required this.status,
    required this.notes,
    required this.members,
    required this.documents,
  });

  final String reference;
  final String headName;
  final String idLast4;
  final String city;
  final String phone;
  final int membersCount;
  final String status;
  final String notes;
  final List<FamilyMember> members;
  final List<DocumentInfo> documents;
}
