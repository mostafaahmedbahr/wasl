class NeedItem {
  const NeedItem({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.required,
    required this.collected,
    required this.householdRef,
  });

  final String id;
  final String title;
  final String category;
  final String priority;
  final double required;
  final double collected;
  final String householdRef;

  double get progress => required == 0 ? 0 : (collected / required).clamp(0.0, 1.0);
  double get remaining => (required - collected) > 0 ? required - collected : 0;
  String get status => progress >= 1 ? 'fulfilled' : 'pending';
}
