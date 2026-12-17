import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';

void main() {
  test('the public contact phone is read and saved in full, normalized', () {
    final profile = OrgProfile.fromUserDocument({
      'displayName': 'جمعية الخير',
      'organizationProfile': {
        'nameAr': 'جمعية الخير',
        'contactPhone': '01111111111',
      },
    });
    expect(profile.contactPhone, '01111111111');

    const edited = OrgProfile(
      displayName: 'جمعية الخير',
      nameAr: 'جمعية الخير',
      contactPhone: '+20 111 111 1111',
    );
    expect(
      edited.toUserUpdate()['organizationProfile.contactPhone'],
      '01111111111',
    );
    expect(
      const OrgProfile(
        displayName: 'جمعية الخير',
        nameAr: 'جمعية الخير',
      ).toUserUpdate()['organizationProfile.contactPhone'],
      '',
    );
  });
}
