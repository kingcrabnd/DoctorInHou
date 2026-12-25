import 'package:dio/dio.dart';

import 'package:doctor_in_hou/core/error/error_handler.dart';

/// Attaches a normalized [AppException] to every [DioException.error].
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appException = ErrorHandler.handle(err);
    handler.next(
      err.copyWith(
        error: appException,
        message: appException.message,
      ),
    );
  }
}
