/// Centralized REST API endpoint definitions for Doctor Connect.
///
/// To connect to your real backend:
/// 1. Update `API_BASE_URL` and set `"USE_MOCK_DATA": false` in `env/<env>.json`.
/// 2. Adjust any path below if your backend uses different routes.
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  // Legacy Dashboard Sample
  static const String dashboardItems = '/dashboard/items';
  static String dashboardItemDetail(String id) => '/dashboard/items/$id';

  // Doctor Profile & Reviews
  static const String currentDoctorProfile = '/doctors/me';
  static String doctorProfile(String id) => '/doctors/$id';
  static String doctorReviews(String id) => '/doctors/$id/reviews';

  // Shared Appointments & 6-Step Transfer Workflow
  static const String appointments = '/appointments';
  static String appointmentDetail(String id) => '/appointments/$id';
  static String appointmentRequests(String id) => '/appointments/$id/requests';
  static String confirmTransferRequest(String id, String requestId) =>
      '/appointments/$id/requests/$requestId/confirm';
  static String declineTransferRequest(String id, String requestId) =>
      '/appointments/$id/requests/$requestId/decline';

  // Notifications
  static const String notifications = '/notifications';
  static const String markAllNotificationsRead = '/notifications/read-all';

  // Messaging & Conversations
  static const String conversations = '/conversations';
  static String conversationMessages(String conversationId) =>
      '/conversations/$conversationId/messages';
  static String markConversationRead(String conversationId) =>
      '/conversations/$conversationId/read';
}
