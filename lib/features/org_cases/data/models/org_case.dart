/// A case as seen by an organization in its own workspace.
class OrgCase {
  const OrgCase({
    required this.id,
    required this.title,
    required this.category,
    required this.governorate,
    required this.area,
    required this.status,
    this.needLevel,
    this.estimatedCost,
    this.coverUrl,
    this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final String governorate;
  final String area;
  final String status;
  final String? needLevel;
  final double? estimatedCost;
  final String? coverUrl;
  final DateTime? createdAt;

  String get statusLabel => switch (status) {
        'published' => 'منشورة',
        'paused' => 'متوقفة',
        'closed' => 'مغلقة',
        _ => status,
      };

  String get categoryLabel => switch (category) {
        'orphan' => 'يتيم',
        'medical' => 'طبي',
        'housing' => 'سكن',
        'education' => 'تعليم',
        'food' => 'غذاء',
        'emergency' => 'طارئ',
        'other' => 'أخرى',
        _ => category,
      };
}