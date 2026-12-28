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

  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final bool isRead;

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

  final String id;
  final DoctorProfile peerDoctor;
  final List<ChatMessage> messages;
  final String? appointmentId;
  final String? appointmentTitle;
  final int unreadCount;
  final bool isPeerOnline;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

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
