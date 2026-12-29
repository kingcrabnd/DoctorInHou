/// Keys used across SharedPreferences and FlutterSecureStorage.
abstract final class StorageKeys {
  // SharedPreferences (non-sensitive preferences)
  static const String themeMode = 'app_theme_mode';
  static const String localeCode = 'app_locale_code';
  static const String onboardingCompleted = 'app_onboarding_completed';

  // FlutterSecureStorage (sensitive credentials)
  static const String accessToken = 'auth_access_token';
  static const String refreshToken = 'auth_refresh_token';
  static const String idToken = 'auth_id_token';
  static const String userJson = 'auth_user_json';
}
