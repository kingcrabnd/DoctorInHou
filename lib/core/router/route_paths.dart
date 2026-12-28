/// Centralized route path and name constants for [GoRouter].
abstract final class RoutePaths {
  static const String login = '/login';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String schedule = '/schedule';
  static const String messages = '/messages';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String shareAppointment = '/appointments/share';
  static const String appointmentDetail = '/appointments/:id';
  static const String chatDetail = '/messages/:id';

  static String appointmentDetailLocation(String id) => '/appointments/$id';
  static String chatDetailLocation(String id) => '/messages/$id';
}

abstract final class RouteNames {
  static const String login = 'login';
  static const String home = 'home';
  static const String explore = 'explore';
  static const String schedule = 'schedule';
  static const String messages = 'messages';
  static const String profile = 'profile';
  static const String settings = 'settings';
  static const String notifications = 'notifications';
  static const String shareAppointment = 'share_appointment';
  static const String appointmentDetail = 'appointment_detail';
  static const String chatDetail = 'chat_detail';
}
