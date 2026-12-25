import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doctor_in_hou/app/app.dart';
import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/logging/app_logger.dart';
import 'package:doctor_in_hou/core/storage/local_storage_service.dart';

/// Shared application startup routine executed by every flavor entrypoint.
Future<void> bootstrap({required AppConfig config}) async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.configure(enabled: config.enableLogging);
  AppLogger.i(
    'Bootstrapping ${config.appName} '
    '[env=${config.environment.name}, mock=${config.useMockData}]',
  );

  // Capture synchronous Flutter framework errors (hook Crashlytics/Sentry here).
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    AppLogger.e(
      'FlutterError caught',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  // Capture uncaught asynchronous errors outside Flutter's widget tree.
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppLogger.e(
      'Uncaught platform error',
      error: error,
      stackTrace: stack,
    );
    return true;
  };

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const DoctorInHouApp(),
    ),
  );
}
