import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/auth/models/user_model.dart';
import 'package:doctor_in_hou/features/auth/repositories/auth_repository.dart';
import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';
import 'package:doctor_in_hou/features/profile/viewmodels/profile_viewmodel.dart';

/// Immutable UI state managed by [AuthViewModel].
@immutable
class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
    this.errorMessage,
  });

  final UserModel? user;
  final bool isLoading;
  final bool isInitialized;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isInitialized,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// ViewModel handling authentication lifecycle and user session state.
class AuthViewModel extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Register automatic logout hook when Dio fails to refresh an expired token.
    Future<void>.microtask(() {
      ref.read(sessionExpiredCallbackProvider.notifier).state =
          forceLocalSignOut;
    });
    unawaited(restoreSession());
    return const AuthState();
  }

  void _invalidateUserScopedProviders() {
    ref
      ..invalidate(appointmentsViewModelProvider)
      ..invalidate(messagesViewModelProvider)
      ..invalidate(profileViewModelProvider);
  }

  Future<void> restoreSession() async {
    final result = await ref.read(authRepositoryProvider).getCurrentUser();
    result.when(
      success: (user) {
        state = state.copyWith(
          user: user,
          clearUser: user == null,
          isInitialized: true,
          clearError: true,
        );
      },
      failure: (_) {
        state = state.copyWith(
          clearUser: true,
          isInitialized: true,
          clearError: true,
        );
      },
    );
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
        );

    return result.when(
      success: (user) {
        _invalidateUserScopedProviders();
        state = state.copyWith(
          user: user,
          isLoading: false,
          isInitialized: true,
          clearError: true,
        );
        return true;
      },
      failure: (error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
        return false;
      },
    );
  }

  Future<bool> signInWithKeycloak() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref.read(authRepositoryProvider).signInWithKeycloak();

    return result.when(
      success: (user) {
        _invalidateUserScopedProviders();
        state = state.copyWith(
          user: user,
          isLoading: false,
          isInitialized: true,
          clearError: true,
        );
        return true;
      },
      failure: (error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.code == 'AUTH_CANCELLED' ? null : error.message,
        );
        return false;
      },
    );
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await ref.read(authRepositoryProvider).signOut();
    _invalidateUserScopedProviders();
    state = const AuthState(isInitialized: true);
  }

  Future<void> forceLocalSignOut() async {
    _invalidateUserScopedProviders();
    state = const AuthState(isInitialized: true);
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);
