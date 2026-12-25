/// Centralized API endpoint definitions.
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  // Home / Dashboard
  static const String dashboardItems = '/dashboard/items';
  static String dashboardItemDetail(String id) => '/dashboard/items/$id';
}
