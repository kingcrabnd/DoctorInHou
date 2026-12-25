import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doctor_in_hou/app/app.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/storage/local_storage_service.dart';
import 'package:doctor_in_hou/features/auth/models/user_model.dart';
import 'package:doctor_in_hou/features/auth/repositories/auth_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('Unauthenticated user is redirected to LoginScreen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_locale_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();

    final mockAuthRepo = _MockAuthRepository();
    when(mockAuthRepo.getCurrentUser).thenAnswer(
      (_) async => const Success<UserModel?>(null),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
        child: const DoctorInHouApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
