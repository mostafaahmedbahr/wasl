/// Account and profile enums shared by the auth data and presentation layers.
///
/// Backend values are the only strings persisted; labels are localized in the
/// UI, never stored.
/// Who the account is. [appAdmin] (`ADMIN_FOR_APP`) is never offered at
/// sign-up: it is set by hand on `users/{uid}` in the Firebase console, and the
/// rules reject it from the client.
///
/// [charityStaff] (`CHARITY_STAFF`, docs v1.9) is an employee account the
/// charity creates; it works for that charity through
/// `orgMemberships/{uid}` and is never offered at sign-up either.
enum AccountType { donor, charityOrg, appAdmin, charityStaff }

extension AccountTypeX on AccountType {
  static AccountType? fromBackend(String? value) => switch (value) {
    'DONOR' => AccountType.donor,
    'CHARITY_ORG' => AccountType.charityOrg,
    'ADMIN_FOR_APP' => AccountType.appAdmin,
    'CHARITY_STAFF' => AccountType.charityStaff,
    _ => null,
  };

  String get backendValue => switch (this) {
    AccountType.donor => 'DONOR',
    AccountType.charityOrg => 'CHARITY_ORG',
    AccountType.appAdmin => 'ADMIN_FOR_APP',
    AccountType.charityStaff => 'CHARITY_STAFF',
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
