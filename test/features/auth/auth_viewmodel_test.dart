import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/features/auth/models/user_model.dart';
import 'package:doctor_in_hou/features/auth/repositories/auth_repository.dart';
import 'package:doctor_in_hou/features/auth/viewmodels/auth_viewmodel.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository mockRepository;
  late ProviderContainer container;

  const testUser = UserModel(
    id: 'usr_1',
    name: 'Dr. Nguyen',
    email: 'nguyen@doctorinhou.app',
  );

  setUp(() {
    mockRepository = _MockAuthRepository();
    when(() => mockRepository.getCurrentUser()).thenAnswer(
      (_) async => const Success<UserModel?>(null),
    );

    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('signIn updates state with authenticated user on success', () async {
    when(
      () => mockRepository.signIn(
        email: 'nguyen@doctorinhou.app',
        password: 'password123',
      ),
    ).thenAnswer((_) async => const Success<UserModel>(testUser));

    final notifier = container.read(authViewModelProvider.notifier);
    final ok = await notifier.signIn(
      email: 'nguyen@doctorinhou.app',
      password: 'password123',
    );

    final state = container.read(authViewModelProvider);
    expect(ok, isTrue);
    expect(state.isAuthenticated, isTrue);
    expect(state.user, testUser);
    expect(state.errorMessage, isNull);
  });

  test('signIn populates errorMessage on failure', () async {
    when(
      () => mockRepository.signIn(
        email: 'wrong@doctorinhou.app',
        password: 'badpassword',
      ),
    ).thenAnswer(
      (_) async => const Failure<UserModel>(
        UnauthorizedException(message: 'Invalid credentials'),
      ),
    );

    final notifier = container.read(authViewModelProvider.notifier);
    final ok = await notifier.signIn(
      email: 'wrong@doctorinhou.app',
      password: 'badpassword',
    );

    final state = container.read(authViewModelProvider);
    expect(ok, isFalse);
    expect(state.isAuthenticated, isFalse);
    expect(state.errorMessage, 'Invalid credentials');
  });

  test('signOut clears authenticated user', () async {
    when(
      () => mockRepository.signIn(
        email: 'nguyen@doctorinhou.app',
        password: 'password123',
      ),
    ).thenAnswer((_) async => const Success<UserModel>(testUser));
    when(() => mockRepository.signOut()).thenAnswer(
      (_) async => const Success<void>(null),
    );

    final notifier = container.read(authViewModelProvider.notifier);
    await notifier.signIn(
      email: 'nguyen@doctorinhou.app',
      password: 'password123',
    );
    await notifier.signOut();

    final state = container.read(authViewModelProvider);
    expect(state.isAuthenticated, isFalse);
    expect(state.user, isNull);
  });
}
