import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/network/interceptors/auth_interceptor.dart';
import 'package:doctor_in_hou/core/network/interceptors/error_interceptor.dart';
import 'package:doctor_in_hou/core/network/interceptors/logging_interceptor.dart';
import 'package:doctor_in_hou/core/storage/secure_storage_service.dart';

/// Callback hook triggered when a session expires (401 after refresh failure).
final sessionExpiredCallbackProvider =
    StateProvider<Future<void> Function()?>((ref) => null);

/// Central HTTP client built on top of [Dio] with standard interceptors.
final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  final onSessionExpired = ref.watch(sessionExpiredCallbackProvider);

  final baseOptions = BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: config.connectTimeout,
    receiveTimeout: config.receiveTimeout,
    sendTimeout: config.sendTimeout,
    headers: const <String, dynamic>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  );

  // Separate Dio instance without AuthInterceptor to avoid recursive 401 loops.
  final refreshDio = Dio(baseOptions);

  final dio = Dio(baseOptions)
    ..interceptors.addAll(<Interceptor>[
      AuthInterceptor(
        config: config,
        secureStorage: secureStorage,
        refreshDio: refreshDio,
        onSessionExpired: onSessionExpired,
      ),
      if (config.enableLogging) LoggingInterceptor(),
      ErrorInterceptor(),
    ]);

  ref.onDispose(() {
    dio.close(force: true);
    refreshDio.close(force: true);
  });

  return dio;
});
