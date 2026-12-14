import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';

/// Used when Firebase is not configured on this device.
class UnavailableActivityLogRepository implements ActivityLogRepository {
  const UnavailableActivityLogRepository();

  @override
  Future<List<ActivityEntry>> recent({required String unknownActor}) async =>
      throw const StaffFailure('firebase_unavailable');
}
