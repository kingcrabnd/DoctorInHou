import 'package:flutter/foundation.dart';

enum NotificationType {
  requestReceived,
  requestSubmitted,
  transferConfirmed,
  appointmentPublished,
}

/// Notification event emitted across the 6-step appointment transfer workflow.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.type,
    this.appointmentId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final NotificationType type;
  final String? appointmentId;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timestamp: timestamp,
      type: type,
      appointmentId: appointmentId,
      isRead: isRead ?? this.isRead,
    );
  }
}
