/// Centralized route path and name constants for [GoRouter].
abstract final class RoutePaths {
  static const String login = '/login';
  static const String home = '/home';
  static const String itemDetail = 'items/:id';
  static const String settings = '/settings';

  static String itemDetailLocation(String id) => '/home/items/$id';
}

abstract final class RouteNames {
  static const String login = 'login';
  static const String home = 'home';
  static const String itemDetail = 'item_detail';
  static const String settings = 'settings';
}
