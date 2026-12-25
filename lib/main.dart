import 'package:doctor_in_hou/app/bootstrap.dart';
import 'package:doctor_in_hou/core/config/app_config.dart';

/// Default entrypoint reading flavor & config from `--dart-define-from-file`.
Future<void> main() async {
  await bootstrap(config: AppConfig.fromEnvironment());
}
