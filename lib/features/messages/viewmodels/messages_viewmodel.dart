import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/repositories/appointment_repository.dart';
import 'package:doctor_in_hou/features/messages/models/conversation.dart';
import 'package:doctor_in_hou/features/messages/repositories/messages_repository.dart';

/// Immutable messaging state holding conversations and active search query.
@immutable
class MessagesState {
  const MessagesState({
    required this.currentDoctorId,
    required this.conversations,
    this.searchQuery = '',
  });

  final String currentDoctorId;
  final List<Conversation> conversations;
  final String searchQuery;

  int get totalUnreadCount => conversations.fold<int>(
        0,
        (total, conv) => total + conv.unreadCount,
      );

  List<Conversation> get filteredConversations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return conversations;
    }
    return conversations.where((conv) {
      final text = '${conv.peerDoctor.fullName} ${conv.peerDoctor.specialty.label} '
              '${conv.appointmentTitle ?? ''} ${conv.lastMessage?.text ?? ''}'
          .toLowerCase();
      return text.contains(query);
    }).toList();
  }

  Conversation? findById(String id) {
    for (final conv in conversations) {
      if (conv.id == id) {
        return conv;
      }
    }
    return null;
  }

  MessagesState copyWith({
    List<Conversation>? conversations,
    String? searchQuery,
  }) {
    return MessagesState(
      currentDoctorId: currentDoctorId,
      conversations: conversations ?? this.conversations,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// ViewModel managing doctor conversations, read receipts, and chat actions.
class MessagesViewModel extends Notifier<MessagesState> {
  @override
  MessagesState build() {
    final appointmentRepo = ref.watch(appointmentRepositoryProvider);
    final messagesRepo = ref.watch(messagesRepositoryProvider);
    return MessagesState(
      currentDoctorId: appointmentRepo.currentDoctor.id,
      conversations: messagesRepo.fetchInitialConversations(),
    );
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Opens an existing conversation with [peerDoctor] or creates a new one
  /// linked to an appointment, returning its conversation ID.
  String openOrCreateConversation({
    required DoctorProfile peerDoctor,
    String? appointmentId,
    String? appointmentTitle,
  }) {
    for (final conv in state.conversations) {
      if (conv.peerDoctor.id == peerDoctor.id) {
        markConversationRead(conv.id);
        return conv.id;
      }
    }

    final newId = 'conv_${peerDoctor.id}';
    final created = Conversation(
      id: newId,
      peerDoctor: peerDoctor,
      appointmentId: appointmentId,
      appointmentTitle: appointmentTitle,
      isPeerOnline: true,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'msg_intro_${DateTime.now().millisecondsSinceEpoch}',
          senderId: peerDoctor.id,
          text: appointmentTitle != null
              ? 'Hello! Feel free to reach out regarding "$appointmentTitle".'
              : 'Hello! How can we coordinate on clinic coverage?',
          sentAt: DateTime.now(),
        ),
      ],
    );

    state = state.copyWith(
      conversations: <Conversation>[created, ...state.conversations],
    );
    return newId;
  }

  void markConversationRead(String conversationId) {
    final updated = state.conversations.map((conv) {
      if (conv.id != conversationId) {
        return conv;
      }
      return conv.copyWith(
        unreadCount: 0,
        messages:
            conv.messages.map((msg) => msg.copyWith(isRead: true)).toList(),
      );
    }).toList();
    state = state.copyWith(conversations: updated);
  }

  void sendMessage({
    required String conversationId,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final now = DateTime.now();
    final message = ChatMessage(
      id: 'msg_${now.millisecondsSinceEpoch}',
      senderId: state.currentDoctorId,
      text: trimmed,
      sentAt: now,
    );

    final updated = <Conversation>[];
    Conversation? movedToTop;

    for (final conv in state.conversations) {
      if (conv.id == conversationId) {
        movedToTop = conv.copyWith(
          unreadCount: 0,
          messages: <ChatMessage>[...conv.messages, message],
        );
      } else {
        updated.add(conv);
      }
    }

    if (movedToTop != null) {
      state = state.copyWith(
        conversations: <Conversation>[movedToTop, ...updated],
      );
    }
  }
}

final messagesViewModelProvider =
    NotifierProvider<MessagesViewModel, MessagesState>(
  MessagesViewModel.new,
);
