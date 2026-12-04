import 'package:flutter/foundation.dart';

import 'package:wasl/features/donations/data/models/donation.dart';

/// One page of a charity's donations in a single status.
@immutable
class DonationsPage {
  const DonationsPage({required this.items, this.cursor, this.hasMore = false});

  final List<Donation> items;

  /// Opaque position of the last item; pass it back to read the next page.
  final Object? cursor;
  final bool hasMore;
}
