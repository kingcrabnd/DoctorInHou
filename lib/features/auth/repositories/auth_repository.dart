import 'dart:convert';

import 'package:dio/dio.dart';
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

  Future<Result<UserModel?>> getCurrentUser();

  Future<Result<void>> signOut();
}

/// Production implementation authenticating directly against Keycloak's
/// OpenID Connect token endpoint (`grant_type=password`) and loading the
/// verified clinician profile from `/api/v1/auth/me`.
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    required Dio dio,
    required SecureStorageService secureStorage,
    required AppConfig config,
    Dio? keycloakDio,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _config = config,
        _keycloakDio = keycloakDio ??
            Dio(
              BaseOptions(
                connectTimeout: config.connectTimeout,
                receiveTimeout: config.receiveTimeout,
                sendTimeout: config.sendTimeout,
                headers: const <String, dynamic>{
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;
  final SecureStorageService _secureStorage;
  final AppConfig _config;
  final Dio _keycloakDio;

  @override
  Future<Result<UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final tokenResponse = await _keycloakDio.post<Map<String, dynamic>>(
        _config.keycloakTokenEndpoint,
        data: <String, dynamic>{
          'grant_type': 'password',
          'client_id': _config.keycloakClientId,
          'username': email.trim(),
          'password': password,
          'scope': 'openid profile email',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      final body = tokenResponse.data ?? const <String, dynamic>{};
      final accessToken =
          (body['access_token'] ?? body['accessToken']) as String?;
      final refreshToken =
          (body['refresh_token'] ?? body['refreshToken']) as String? ?? '';
      final idToken = (body['id_token'] ?? body['idToken']) as String?;

      if (accessToken == null || accessToken.isEmpty) {
        return const Failure<UserModel>(
          UnauthorizedException(
            message: 'Keycloak did not return an access token.',
          ),
        );
      }

      await _secureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        idToken: idToken,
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
    } on DioException catch (error) {
      final handled = ErrorHandler.handle(error);
      return Failure<UserModel>(handled);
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
    final refreshToken = await _secureStorage.getRefreshToken();

    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } catch (_) {
      // Best-effort stateless logout acknowledgment on backend.
    }

    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _keycloakDio.post<void>(
          _config.keycloakLogoutEndpoint,
          data: <String, dynamic>{
            'client_id': _config.keycloakClientId,
            'refresh_token': refreshToken,
          },
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
          ),
        );
      } catch (error) {
        AppLogger.w('Keycloak back-channel logout failed.', error: error);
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
