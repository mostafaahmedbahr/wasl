import 'package:wasl/features/activity_log/data/models/activity_entry.dart';

/// The charity's recent activity, newest first (docs v1.9). For the charity
/// account and its ORG_ADMIN: it reads the staff list.
abstract interface class ActivityLogRepository {
  /// [unknownActor] names someone no longer on the staff list.
  Future<List<ActivityEntry>> recent({required String unknownActor});
}
