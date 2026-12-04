import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';

/// What the charity typed in the publish form.
@immutable
class PublishCaseDraft {
  const PublishCaseDraft({
    required this.title,
    required this.story,
    required this.category,
    required this.requiredAmount,
    this.paymentNote = '',
  });

  final String title;
  final String story;
  final NeedType category;
  final num requiredAmount;
  final String paymentNote;
}

/// Everything the publish form needs: the charity's public details, whether
/// it may publish, and the current public copy when there is one.
@immutable
class PublishCaseContext {
  const PublishCaseContext({
    required this.householdCase,
    required this.isApproved,
    this.orgName = '',
    this.orgLogoUrl,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.existing,
  });

  final HouseholdCase householdCase;

  /// Only a charity the app admin approved may publish (DONOR-11).
  final bool isApproved;
  final String orgName;
  final String? orgLogoUrl;
  final String bankName;
  final String bankAccountNumber;
  final PublicCase? existing;

  bool get isPublishedBefore => existing != null;

  /// The case's urgent-first need type, as the default category.
  NeedType get suggestedCategory {
    final needs = householdCase.needs;
    if (needs.isEmpty) return NeedType.financial;
    final urgent = needs.where((n) => n.priority == NeedPriority.urgent);
    return (urgent.isEmpty ? needs.first : urgent.first).type;
  }

  /// Sum of the needs' estimated cost, as the default amount.
  num get suggestedAmount => householdCase.needs.fold<num>(
    0,
    (sum, need) => sum + (need.estimatedCost ?? 0),
  );

  PublishCaseContext withExisting(PublicCase value) => PublishCaseContext(
    householdCase: householdCase,
    isApproved: isApproved,
    orgName: orgName,
    orgLogoUrl: orgLogoUrl,
    bankName: bankName,
    bankAccountNumber: bankAccountNumber,
    existing: value,
  );
}
