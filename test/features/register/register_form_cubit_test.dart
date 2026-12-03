import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/features/register/presentation/cubit/register_form_cubit.dart';

void main() {
  late RegisterFormCubit cubit;

  setUp(() => cubit = RegisterFormCubit());
  tearDown(() => cubit.close());

  test('changing the governorate clears the area', () {
    cubit
      ..selectGovernorate('cairo')
      ..selectArea('nasr_city')
      ..selectGovernorate('giza');

    expect(cubit.state.governorate, 'giza');
    expect(cubit.state.area, isNull);
  });

  test('tracks donor selections and resets them', () {
    cubit
      ..selectGender(Gender.female)
      ..toggleInterest('food', selected: true)
      ..toggleInterest('medical', selected: true)
      ..toggleInterest('food', selected: false)
      ..setTermsAccepted(true)
      ..selectBank('national')
      ..setLocation(latitude: 30, longitude: 31);

    expect(cubit.state.gender, Gender.female);
    expect(cubit.state.interests, {'medical'});
    expect(cubit.state.termsAccepted, isTrue);
    expect(cubit.state.bankId, 'national');
    expect(cubit.state.hasLocation, isTrue);

    cubit.reset();
    expect(cubit.state.gender, isNull);
    expect(cubit.state.interests, isEmpty);
    expect(cubit.state.bankId, isNull);
  });
}
