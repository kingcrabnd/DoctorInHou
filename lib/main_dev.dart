import 'package:doctor_in_hou/app/bootstrap.dart';
import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/config/env.dart';

/// Development flavor entrypoint.
/// Run: `flutter run -t lib/main_dev.dart --flavor dev --dart-define-from-file=env/dev.json`
Future<void> main() async {
  await bootstrap(
    config: AppConfig.fromEnvironment(environment: AppEnvironment.dev),
  );
}
