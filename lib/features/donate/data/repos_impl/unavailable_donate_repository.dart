import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/donate/data/models/donation_draft.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableDonateRepository implements DonateRepository {
  const UnavailableDonateRepository();

  @override
  Future<String> submit(DonationDraft draft) async =>
      throw const DonationFailure('firebase_unavailable');
}
