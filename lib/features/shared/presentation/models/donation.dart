class Donation {
  const Donation({
    required this.id,
    required this.receiptNo,
    required this.caseTitle,
    required this.amount,
    required this.date,
    required this.status,
    required this.method,
    required this.impact,
  });

  final String id;
  final String receiptNo;
  final String caseTitle;
  final double amount;
  final String date;
  final String status;
  final String method;
  final String impact;
}
