import 'package:flutter/foundation.dart';

enum NotificationType {
  requestReceived('request_received'),
  requestSubmitted('request_submitted'),
  transferConfirmed('transfer_confirmed'),
  appointmentPublished('appointment_published');

  const NotificationType(this.apiValue);
  final String apiValue;

  String toJson() => apiValue;

  static NotificationType fromJson(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final item in NotificationType.values) {
      if (item.apiValue == normalized ||
          item.name.toLowerCase() == normalized) {
        return item;
      }
    }
    return NotificationType.appointmentPublished;
  }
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

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '') as String,
      body: (json['body'] ?? '') as String,
      timestamp: DateTime.tryParse(
            (json['timestamp'] ?? json['created_at'] ?? '') as String,
          ) ??
          DateTime.now(),
      type: NotificationType.fromJson(json['type'] as String?),
      appointmentId:
          (json['appointment_id'] ?? json['appointmentId'])?.toString(),
      isRead: (json['is_read'] ?? json['isRead'] ?? false) as bool,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final NotificationType type;
  final String? appointmentId;
  final bool isRead;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toJson(),
      'appointment_id': appointmentId,
      'is_read': isRead,
    };
  }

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
