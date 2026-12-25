import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Application-wide structured logger.
/// Automatically silences verbose output in release mode or when disabled.
abstract final class AppLogger {
  static bool _enabled = !kReleaseMode;

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 6,
      lineLength: 90,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void configure({required bool enabled}) {
    _enabled = enabled && !kReleaseMode;
  }

  static void d(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) return;
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  static void i(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) return;
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  static void w(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) return;
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void e(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) return;
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
