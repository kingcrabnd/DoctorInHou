import 'dart:io';

import 'package:dio/dio.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';

/// Converts raw exceptions (including [DioException]) into typed [AppException]s.
abstract final class ErrorHandler {
  static AppException handle(Object error) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return _fromDioException(error);
    }
    if (error is SocketException) {
      return NetworkException(
        message: 'No internet connection. Please check your network.',
        cause: error,
      );
    }
    return UnknownException(
      message: 'An unexpected error occurred.',
      cause: error,
    );
  }

  static AppException _fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(
          message: 'Request timed out. Please try again.',
          cause: error,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'Unable to reach server. Please check your connection.',
          cause: error,
        );
      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request was cancelled.',
          code: 'REQUEST_CANCELLED',
          cause: error,
        );
      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'Invalid security certificate.',
          code: 'BAD_CERTIFICATE',
          cause: error,
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response, error);
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return NetworkException(
            message: 'No internet connection. Please check your network.',
            cause: error,
          );
        }
        return UnknownException(
          message: error.message ?? 'An unexpected network error occurred.',
          cause: error,
        );
    }
  }

  static AppException _fromResponse(
    Response<dynamic>? response,
    DioException error,
  ) {
    final statusCode = response?.statusCode;
    final data = response?.data;
    final serverMessage = _extractMessage(data);

    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedException(
        message: serverMessage ?? 'Your session has expired. Please sign in.',
        statusCode: statusCode,
        cause: error,
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return ValidationException(
        message: serverMessage ?? 'Invalid input. Please check your data.',
        statusCode: statusCode,
        cause: error,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return ServerException(
        message: serverMessage ?? 'Server error. Please try again later.',
        statusCode: statusCode,
        cause: error,
      );
    }

    return ServerException(
      message: serverMessage ?? 'Request failed (HTTP ${statusCode ?? 'N/A'}).',
      statusCode: statusCode,
      cause: error,
    );
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message =
          data['error_description'] ?? data['message'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    return null;
  }
}
