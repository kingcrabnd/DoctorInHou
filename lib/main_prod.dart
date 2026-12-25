import 'package:doctor_in_hou/app/bootstrap.dart';
import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/config/env.dart';

/// Production flavor entrypoint.
/// Run: `flutter build appbundle -t lib/main_prod.dart --flavor prod --dart-define-from-file=env/prod.json`
Future<void> main() async {
  await bootstrap(
    config: AppConfig.fromEnvironment(environment: AppEnvironment.prod),
  );
}
