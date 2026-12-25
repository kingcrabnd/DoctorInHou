/// Typed application exception hierarchy for predictable error handling.
sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.statusCode,
    this.cause,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType(message: $message, code: $code, statusCode: $statusCode)';
}

final class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.statusCode,
    super.cause,
  });
}

final class TimeoutException extends AppException {
  const TimeoutException({
    required super.message,
    super.code,
    super.cause,
  });
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.code,
    super.statusCode = 401,
    super.cause,
  });
}

final class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    this.fieldErrors = const <String, String>{},
    super.code,
    super.statusCode = 422,
    super.cause,
  });

  final Map<String, String> fieldErrors;
}

final class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.code,
    super.statusCode,
    super.cause,
  });
}

final class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.cause,
  });
}

final class UnknownException extends AppException {
  const UnknownException({
    required super.message,
    super.code,
    super.cause,
  });
}
