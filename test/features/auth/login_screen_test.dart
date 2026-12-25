import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/features/auth/models/user_model.dart';
import 'package:doctor_in_hou/features/auth/repositories/auth_repository.dart';
import 'package:doctor_in_hou/features/auth/views/login_screen.dart';
import 'package:doctor_in_hou/l10n/app_localizations.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('LoginScreen validates empty fields on submit', (tester) async {
    final mockRepo = _MockAuthRepository();
    when(mockRepo.getCurrentUser).thenAnswer(
      (_) async => const Success<UserModel?>(null),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
