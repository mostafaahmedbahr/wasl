import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/features/profile/presentation/views/profile_view.dart';

import '../../support/auth_test_harness.dart';

void main() {
  testWidgets('shows donor profile details', (tester) async {
    const user = AppUser(
      uid: 'uid-1',
      email: 'sara@example.com',
      displayName: 'سارة أحمد',
      accountType: AccountType.donor,
      governorate: 'cairo',
      area: 'nasr_city',
      phoneMasked: '010****5678',
      donorInterests: ['food'],
    );

    await pumpAuthApp(tester, const ProfileView(user: user));

    expect(find.text('سارة أحمد'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('مدينة نصر'), findsOneWidget);
    expect(find.text('غذائية'), findsOneWidget);
  });

  testWidgets('shows charity approval status', (tester) async {
    const user = AppUser(
      uid: 'uid-2',
      email: 'charity@example.com',
      displayName: 'جمعية الخير',
      accountType: AccountType.charityOrg,
      governorate: 'cairo',
      organizationNameAr: 'جمعية الخير',
      organizationAddress: 'شارع النيل، القاهرة',
      organizationStatus: 'pending',
    );

    await pumpAuthApp(tester, const ProfileView(user: user));

    expect(find.text('شارع النيل، القاهرة'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الجمعية قيد الاعتماد'), 300);
    expect(find.text('الجمعية قيد الاعتماد'), findsOneWidget);
  });
}
