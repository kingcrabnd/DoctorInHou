import 'package:dio/dio.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/logging/app_logger.dart';
import 'package:doctor_in_hou/core/storage/secure_storage_service.dart';

/// Attaches the `Authorization: Bearer <token>` header to outgoing requests
/// and queues concurrent 401 failures while refreshing via Keycloak OIDC token endpoint.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required AppConfig config,
    required SecureStorageService secureStorage,
    required Dio refreshDio,
    this.onSessionExpired,
  })  : _config = config,
        _secureStorage = secureStorage,
        _refreshDio = refreshDio;

  final AppConfig _config;
  final SecureStorageService _secureStorage;
  final Dio _refreshDio;
  final Future<void> Function()? onSessionExpired;

  static const String _retriedKey = '__auth_retried__';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _secureStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;
    final isAuthRoute = err.requestOptions.path == ApiEndpoints.login ||
        err.requestOptions.path == ApiEndpoints.refreshToken ||
        err.requestOptions.path == _config.keycloakTokenEndpoint;

    if (statusCode != 401 || alreadyRetried || isAuthRoute) {
      handler.next(err);
      return;
    }

    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _handleSessionExpired();
      handler.next(err);
      return;
    }

    try {
      final refreshResponse = await _refreshDio.post<Map<String, dynamic>>(
        _config.keycloakTokenEndpoint,
        data: <String, dynamic>{
          'grant_type': 'refresh_token',
          'client_id': _config.keycloakClientId,
          'refresh_token': refreshToken,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      final data = refreshResponse.data;
      final newAccessToken =
          (data?['access_token'] ?? data?['accessToken']) as String?;
      final newRefreshToken =
          (data?['refresh_token'] ?? data?['refreshToken']) as String? ??
              refreshToken;
      final newIdToken = (data?['id_token'] ?? data?['idToken']) as String?;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        await _handleSessionExpired();
        handler.next(err);
        return;
      }

      await _secureStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
        idToken: newIdToken,
      );

      final retryOptions = err.requestOptions
        ..headers['Authorization'] = 'Bearer $newAccessToken'
        ..extra[_retriedKey] = true;

      final retryResponse = await _refreshDio.fetch<dynamic>(retryOptions);
      handler.resolve(retryResponse);
    } catch (refreshError, stackTrace) {
      AppLogger.w(
        'Keycloak token refresh failed; clearing session.',
        error: refreshError,
        stackTrace: stackTrace,
      );
      await _handleSessionExpired();
      handler.next(err);
    }
  }

  Future<void> _handleSessionExpired() async {
    await _secureStorage.clearTokens();
    if (onSessionExpired != null) {
      await onSessionExpired!();
    }
  }
}
