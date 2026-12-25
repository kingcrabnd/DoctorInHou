import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/constants/storage_keys.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/core/storage/secure_storage_service.dart';
import 'package:doctor_in_hou/features/auth/models/auth_tokens.dart';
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

/// Production implementation communicating with the remote REST API.
class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository({
    required Dio dio,
    required SecureStorageService secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final SecureStorageService _secureStorage;

  @override
  Future<Result<UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: <String, dynamic>{
          'email': email.trim(),
          'password': password,
        },
      );

      final body = response.data ?? const <String, dynamic>{};
      final tokens = AuthTokens.fromJson(
        (body['tokens'] as Map<String, dynamic>?) ?? body,
      );
      final user = UserModel.fromJson(
        (body['user'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      );

      await _secureStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      await _secureStorage.write(
        key: StorageKeys.userJson,
        value: jsonEncode(user.toJson()),
      );

      return Success<UserModel>(user);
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

      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.profile,
      );
      final body = response.data;
      if (body == null) {
        return const Success<UserModel?>(null);
      }

      final user = UserModel.fromJson(body);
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
    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } catch (_) {
      // Clear local credentials even if server logout fails.
    } finally {
      await _secureStorage.clearTokens();
    }
    return const Success<void>(null);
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
  );
});
