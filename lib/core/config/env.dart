/// Supported runtime environments (flavors).
enum AppEnvironment {
  dev,
  staging,
  prod;

  bool get isDev => this == AppEnvironment.dev;
  bool get isStaging => this == AppEnvironment.staging;
  bool get isProd => this == AppEnvironment.prod;

  static AppEnvironment fromString(String value) {
    return AppEnvironment.values.firstWhere(
      (env) => env.name.toLowerCase() == value.toLowerCase(),
      orElse: () => AppEnvironment.dev,
    );
  }
}

/// Compile-time environment values passed via `--dart-define` or
/// `--dart-define-from-file=env/<flavor>.json`.
abstract final class Env {
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'DoctorInHou Dev',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const String keycloakIssuerUrl = String.fromEnvironment(
    'KEYCLOAK_ISSUER_URL',
    defaultValue: 'http://localhost:8088/realms/app-realm',
  );

  static const String keycloakClientId = String.fromEnvironment(
    'KEYCLOAK_CLIENT_ID',
    defaultValue: 'mobile-client',
  );

  static const String keycloakRedirectUri = String.fromEnvironment(
    'KEYCLOAK_REDIRECT_URI',
    defaultValue: 'com.doctorinhou.app://callback',
  );

  static const String keycloakPostLogoutRedirectUri = String.fromEnvironment(
    'KEYCLOAK_POST_LOGOUT_REDIRECT_URI',
    defaultValue: 'com.doctorinhou.app://logout',
  );

  static const bool enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );
}
