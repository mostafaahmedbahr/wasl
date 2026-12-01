class DonorCase {
  const DonorCase({
    required this.id,
    required this.title,
    required this.category,
    required this.city,
    required this.organization,
    required this.summary,
    required this.story,
    required this.needs,
    required this.raised,
    required this.target,
    required this.families,
    required this.daysLeft,
    required this.featured,
    required this.urgent,
  });

  final String id;
  final String title;
  final String category;
  final String city;
  final String organization;
  final String summary;
  final String story;
  final List<String> needs;
  final double raised;
  final double target;
  final int families;
  final int daysLeft;
  final bool featured;
  final bool urgent;

  double get progress => target == 0 ? 0 : (raised / target).clamp(0.0, 1.0);
  double get remaining => (target - raised) > 0 ? target - raised : 0;
}
