import 'package:dio/dio.dart';

import 'package:doctor_in_hou/core/logging/app_logger.dart';

/// Logs HTTP requests, responses, and errors in non-production environments.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.d(
      '--> ${options.method} ${options.uri}\n'
      'Headers: ${_redactHeaders(options.headers)}\n'
      'Query: ${options.queryParameters}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.d(
      '<-- ${response.statusCode} ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.e(
      'xxx ${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.uri}',
      error: err.message,
    );
    handler.next(err);
  }

  Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    if (sanitized.containsKey('Authorization')) {
      sanitized['Authorization'] = 'Bearer ***';
    }
    return sanitized;
  }
}
