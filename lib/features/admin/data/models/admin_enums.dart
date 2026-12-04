/// Review state of a charity's `organizationProfile.status`.
enum CharityReviewStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const CharityReviewStatus(this.backendValue);

  final String backendValue;

  /// Unknown or missing values count as [pending]: nobody has reviewed it.
  static CharityReviewStatus fromBackend(String? value) => values.firstWhere(
    (status) => status.backendValue == value,
    orElse: () => CharityReviewStatus.pending,
  );
}

/// Account `status` the app admin can set.
enum AccountStatus {
  active('active'),
  suspended('suspended');

  const AccountStatus(this.backendValue);

  final String backendValue;

  static AccountStatus fromBackend(String? value) =>
      value == 'suspended' ? AccountStatus.suspended : AccountStatus.active;
}
