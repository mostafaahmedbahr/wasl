import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/donations/data/models/donation.dart';

/// The donor's giving at a glance: their donations and, live, the cases
/// they went to (HOME-1).
@immutable
class DonorHomeData {
  const DonorHomeData({
    this.donations = const <Donation>[],
    this.cases = const <String, PublicCaseItem>{},
  });

  /// Newest first.
  final List<Donation> donations;

  /// The public cases the donations went to, by case id.
  final Map<String, PublicCaseItem> cases;

  bool get isEmpty => donations.isEmpty;

  Iterable<Donation> get _confirmed =>
      donations.where((d) => d.status == DonationStatus.confirmed);

  num get confirmedTotal => _confirmed.fold<num>(0, (sum, d) => sum + d.amount);

  List<Donation> get pending =>
      donations.where((d) => d.isPending).toList(growable: false);

  /// Cases with at least one confirmed donation.
  int get casesHelped => {for (final d in _confirmed) d.caseId}.length;

  /// Supported cases that reached their amount.
  int get casesFunded =>
      supportedCaseIds.where((id) => cases[id]?.isFunded ?? false).length;

  /// Case ids the donor gave to (rejected-only ones left out), most recent
  /// donation first.
  List<String> get supportedCaseIds => [
    ...{
      for (final d in donations)
        if (d.status != DonationStatus.rejected) d.caseId,
    },
  ];

  /// What the charity confirmed from this donor for [caseId].
  num confirmedFor(String caseId) => _confirmed
      .where((d) => d.caseId == caseId)
      .fold<num>(0, (sum, d) => sum + d.amount);

  /// Donations the charity already decided, newest first.
  List<Donation> get decided =>
      donations.where((d) => !d.isPending).take(5).toList(growable: false);
}
