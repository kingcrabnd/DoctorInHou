import 'package:doctor_in_hou/app/bootstrap.dart';
import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/config/env.dart';

/// Staging flavor entrypoint.
/// Run: `flutter run -t lib/main_staging.dart --flavor staging --dart-define-from-file=env/staging.json`
Future<void> main() async {
  await bootstrap(
    config: AppConfig.fromEnvironment(environment: AppEnvironment.staging),
  );
}
