/// Account and profile enums shared by the auth data and presentation layers.
///
/// Backend values are the only strings persisted; labels are localized in the
/// UI, never stored.
enum AccountType { donor, charityOrg }

extension AccountTypeX on AccountType {
  static AccountType? fromBackend(String? value) => switch (value) {
    'DONOR' => AccountType.donor,
    'CHARITY_ORG' => AccountType.charityOrg,
    _ => null,
  };

  String get backendValue => switch (this) {
    AccountType.donor => 'DONOR',
    AccountType.charityOrg => 'CHARITY_ORG',
  };
}

enum Gender { male, female }

extension GenderX on Gender {
  static Gender? fromBackend(String? value) => switch (value) {
    'MALE' => Gender.male,
    'FEMALE' => Gender.female,
    _ => null,
  };

  String get backendValue => switch (this) {
    Gender.male => 'MALE',
    Gender.female => 'FEMALE',
  };
}
