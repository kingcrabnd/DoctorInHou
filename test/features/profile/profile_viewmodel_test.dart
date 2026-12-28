import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/features/profile/viewmodels/profile_viewmodel.dart';

void main() {
  test('ProfileViewModel loads current doctor profile and peer reviews',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final profileState = await container.read(profileViewModelProvider.future);
    expect(profileState.doctor.fullName, 'Dr. Minh Nguyen');
    expect(profileState.reviews, isNotEmpty);
  });
}
