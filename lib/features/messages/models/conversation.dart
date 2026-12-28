import 'package:flutter/foundation.dart';

import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';

/// Single message inside a doctor-to-doctor conversation.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.isRead = true,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] ?? '').toString(),
      senderId: (json['sender_id'] ?? json['senderId'] ?? '').toString(),
      text: (json['text'] ?? json['content'] ?? '') as String,
      sentAt: DateTime.tryParse(
            (json['sent_at'] ?? json['sentAt'] ?? json['created_at'] ?? '')
                as String,
          ) ??
          DateTime.now(),
      isRead: (json['is_read'] ?? json['isRead'] ?? true) as bool,
    );
  }

  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final bool isRead;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'sender_id': senderId,
      'text': text,
      'sent_at': sentAt.toIso8601String(),
      'is_read': isRead,
    };
  }

  ChatMessage copyWith({bool? isRead}) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      text: text,
      sentAt: sentAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Appointment-contextual conversation between two verified clinicians.
@immutable
class Conversation {
  const Conversation({
    required this.id,
    required this.peerDoctor,
    required this.messages,
    this.appointmentId,
    this.appointmentTitle,
    this.unreadCount = 0,
    this.isPeerOnline = false,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final messages = rawMessages is List<dynamic>
        ? rawMessages
            .whereType<Map<String, dynamic>>()
            .map(ChatMessage.fromJson)
            .toList()
        : const <ChatMessage>[];

    return Conversation(
      id: (json['id'] ?? '').toString(),
      peerDoctor: DoctorProfile.fromJson(
        (json['peer_doctor'] ??
                json['peerDoctor'] ??
                const <String, dynamic>{}) as Map<String, dynamic>,
      ),
      messages: messages,
      appointmentId:
          (json['appointment_id'] ?? json['appointmentId'])?.toString(),
      appointmentTitle:
          (json['appointment_title'] ?? json['appointmentTitle']) as String?,
      unreadCount:
          ((json['unread_count'] ?? json['unreadCount'] ?? 0) as num).toInt(),
      isPeerOnline:
          (json['is_peer_online'] ?? json['isPeerOnline'] ?? false) as bool,
    );
  }

  final String id;
  final DoctorProfile peerDoctor;
  final List<ChatMessage> messages;
  final String? appointmentId;
  final String? appointmentTitle;
  final int unreadCount;
  final bool isPeerOnline;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'peer_doctor': peerDoctor.toJson(),
      'messages': messages.map((item) => item.toJson()).toList(),
      'appointment_id': appointmentId,
      'appointment_title': appointmentTitle,
      'unread_count': unreadCount,
      'is_peer_online': isPeerOnline,
    };
  }

  Conversation copyWith({
    List<ChatMessage>? messages,
    int? unreadCount,
    String? appointmentId,
    String? appointmentTitle,
  }) {
    return Conversation(
      id: id,
      peerDoctor: peerDoctor,
      messages: messages ?? this.messages,
      appointmentId: appointmentId ?? this.appointmentId,
      appointmentTitle: appointmentTitle ?? this.appointmentTitle,
      unreadCount: unreadCount ?? this.unreadCount,
      isPeerOnline: isPeerOnline,
    );
  }
}
