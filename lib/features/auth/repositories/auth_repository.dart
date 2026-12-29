import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/constants/storage_keys.dart';
import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/logging/app_logger.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/core/storage/secure_storage_service.dart';
import 'package:doctor_in_hou/features/auth/models/user_model.dart';

/// Contract for authentication and session persistence.
abstract interface class AuthRepository {
  Future<Result<UserModel>> signIn({
    required String email,
    required String password,
  });

  Future<Result<UserModel>> signInWithKeycloak();

  Future<Result<UserModel?>> getCurrentUser();

  Future<Result<void>> signOut();
}

/// Production implementation authenticating via Keycloak OIDC + PKCE (S256)
/// and resolving the verified clinician profile from `/api/v1/auth/me`.
class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository({
    required Dio dio,
    required SecureStorageService secureStorage,
    required AppConfig config,
    FlutterAppAuth appAuth = const FlutterAppAuth(),
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _config = config,
        _appAuth = appAuth;

  final Dio _dio;
  final SecureStorageService _secureStorage;
  final AppConfig _config;
  final FlutterAppAuth _appAuth;

  static const List<String> _oidcScopes = <String>[
    'openid',
    'profile',
    'email',
  ];

  @override
  Future<Result<UserModel>> signIn({
    required String email,
    required String password,
  }) {
    // Keycloak mobile-client enforces Authorization Code + PKCE (ROPC disabled).
    return signInWithKeycloak();
  }

  @override
  Future<Result<UserModel>> signInWithKeycloak() async {
    try {
      final tokenResponse = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _config.keycloakClientId,
          _config.keycloakRedirectUri,
          discoveryUrl: _config.keycloakDiscoveryUrl,
          scopes: _oidcScopes,
          allowInsecureConnections: _config.allowInsecureKeycloakConnections,
        ),
      );

      final accessToken = tokenResponse.accessToken;
      if (accessToken == null || accessToken.isEmpty) {
        return const Failure<UserModel>(
          UnauthorizedException(
            message: 'Keycloak did not return an access token.',
          ),
        );
      }

      await _secureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: tokenResponse.refreshToken ?? '',
        idToken: tokenResponse.idToken,
      );

      final currentUserResult = await getCurrentUser();
      switch (currentUserResult) {
        case Success<UserModel?>(:final data):
          if (data == null) {
            await _secureStorage.clearTokens();
            return const Failure<UserModel>(
              UnauthorizedException(
                message: 'Unable to load authenticated user profile.',
              ),
            );
          }
          return Success<UserModel>(data);
        case Failure<UserModel?>(:final error):
          await _secureStorage.clearTokens();
          return Failure<UserModel>(error);
      }
    } on FlutterAppAuthUserCancelledException catch (error) {
      AppLogger.i('Keycloak sign-in cancelled by user.');
      return Failure<UserModel>(
        UnauthorizedException(
          message: 'Sign-in cancelled.',
          code: 'AUTH_CANCELLED',
          cause: error,
        ),
      );
    } on PlatformException catch (error, stackTrace) {
      final lowerMsg = (error.message ?? '').toLowerCase();
      if (lowerMsg.contains('cancel')) {
        return Failure<UserModel>(
          UnauthorizedException(
            message: 'Sign-in cancelled.',
            code: 'AUTH_CANCELLED',
            cause: error,
          ),
        );
      }
      AppLogger.e(
        'Keycloak OIDC sign-in failed',
        error: error,
        stackTrace: stackTrace,
      );
      return Failure<UserModel>(
        UnauthorizedException(
          message: error.message ?? 'Keycloak authentication failed.',
          code: error.code,
          cause: error,
        ),
      );
    } catch (error) {
      return Failure<UserModel>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<UserModel?>> getCurrentUser() async {
    try {
      final accessToken = await _secureStorage.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return const Success<UserModel?>(null);
      }

      final response = await _dio.get<dynamic>(
        ApiEndpoints.profile,
      );
      final dataMap = _extractObject(response.data);
      if (dataMap == null) {
        return const Success<UserModel?>(null);
      }

      final user = UserModel.fromJson(dataMap);
      await _secureStorage.write(
        key: StorageKeys.userJson,
        value: jsonEncode(user.toJson()),
      );
      return Success<UserModel?>(user);
    } catch (error) {
      return Failure<UserModel?>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    final idToken = await _secureStorage.getIdToken();

    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } catch (_) {
      // Best-effort stateless logout acknowledgment on backend.
    }

    if (idToken != null && idToken.isNotEmpty) {
      try {
        await _appAuth.endSession(
          EndSessionRequest(
            idTokenHint: idToken,
            postLogoutRedirectUrl: _config.keycloakPostLogoutRedirectUri,
            discoveryUrl: _config.keycloakDiscoveryUrl,
            allowInsecureConnections: _config.allowInsecureKeycloakConnections,
          ),
        );
      } catch (error) {
        AppLogger.w('Keycloak endSession skipped or cancelled.', error: error);
      }
    }

    await _secureStorage.clearTokens();
    return const Success<void>(null);
  }

  static Map<String, dynamic>? _extractObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['data'];
      if (inner is Map<String, dynamic>) {
        return inner;
      }
      return data;
    }
    return null;
  }
}

/// Development/demo implementation that works offline without a backend server.
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository({
    required SecureStorageService secureStorage,
  }) : _secureStorage = secureStorage;

  final SecureStorageService _secureStorage;

  @override
  Future<Result<UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final normalizedEmail = email.trim();
    final displayName = normalizedEmail.split('@').first;
    final user = UserModel(
      id: 'usr_demo_001',
      name: displayName.isEmpty ? 'Doctor' : displayName,
      email: normalizedEmail,
    );

    await _secureStorage.saveTokens(
      accessToken: 'demo_access_token',
      refreshToken: 'demo_refresh_token',
    );
    await _secureStorage.write(
      key: StorageKeys.userJson,
      value: jsonEncode(user.toJson()),
    );

    return Success<UserModel>(user);
  }

  @override
  Future<Result<UserModel>> signInWithKeycloak() {
    return signIn(
      email: 'dr.nguyen@doctorconnect.med',
      password: 'demo_password_123',
    );
  }

  @override
  Future<Result<UserModel?>> getCurrentUser() async {
    try {
      final token = await _secureStorage.getAccessToken();
      final rawUser = await _secureStorage.read(StorageKeys.userJson);
      if (token == null || rawUser == null) {
        return const Success<UserModel?>(null);
      }
      final decoded = jsonDecode(rawUser) as Map<String, dynamic>;
      return Success<UserModel?>(UserModel.fromJson(decoded));
    } catch (error) {
      return Failure<UserModel?>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    await _secureStorage.clearTokens();
    return const Success<void>(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);

  if (config.useMockData) {
    return MockAuthRepository(secureStorage: secureStorage);
  }

  final dio = ref.watch(dioProvider);
  return RemoteAuthRepository(
    dio: dio,
    secureStorage: secureStorage,
    config: config,
  );
});
