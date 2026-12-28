import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/messages/models/conversation.dart';
import 'package:doctor_in_hou/features/messages/repositories/messages_repository.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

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
      final text =
          '${conv.peerDoctor.fullName} ${conv.peerDoctor.specialty.label} '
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

/// Async ViewModel orchestrating all Messaging API calls (`GET/POST/PATCH`).
class MessagesViewModel extends AsyncNotifier<MessagesState> {
  @override
  Future<MessagesState> build() async {
    return _fetchInitialMessages();
  }

  Future<MessagesState> _fetchInitialMessages({
    String searchQuery = '',
  }) async {
    final profileRepo = ref.read(profileRepositoryProvider);
    final messagesRepo = ref.read(messagesRepositoryProvider);

    final doctorFuture = profileRepo.fetchCurrentDoctorProfile();
    final conversationsFuture = messagesRepo.fetchConversations();

    final doctorResult = await doctorFuture;
    final conversationsResult = await conversationsFuture;

    final doctor = doctorResult.when(
      success: (profile) => profile,
      failure: (error) => throw error,
    );
    final conversations = conversationsResult.when(
      success: (list) => list,
      failure: (error) => throw error,
    );

    return MessagesState(
      currentDoctorId: doctor.id,
      conversations: conversations,
      searchQuery: searchQuery,
    );
  }

  /// Refreshes all conversations from `GET /conversations`.
  Future<void> refresh() async {
    final currentQuery = state.valueOrNull?.searchQuery ?? '';
    state = await AsyncValue.guard(
      () => _fetchInitialMessages(searchQuery: currentQuery),
    );
  }

  void updateSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<MessagesState>(current.copyWith(searchQuery: query));
  }

  /// Calls `POST /conversations` to open or create a thread with [peerDoctor].
  Future<Result<Conversation>> openOrCreateConversation({
    required DoctorProfile peerDoctor,
    String? appointmentId,
    String? appointmentTitle,
  }) async {
    final current = state.valueOrNull ?? await future;

    final result = await ref
        .read(messagesRepositoryProvider)
        .openOrCreateConversation(
          peerDoctor: peerDoctor,
          appointmentId: appointmentId,
          appointmentTitle: appointmentTitle,
        );

    if (result case Success<Conversation>(data: final opened)) {
      final exists = current.conversations.any((c) => c.id == opened.id);
      final updatedList = exists
          ? current.conversations
              .map((c) => c.id == opened.id ? opened : c)
              .toList()
          : <Conversation>[opened, ...current.conversations];

      state = AsyncData<MessagesState>(
        current.copyWith(conversations: updatedList),
      );
    }

    return result;
  }

  /// Calls `PATCH /conversations/:id/read`.
  Future<void> markConversationRead(String conversationId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    final result = await ref
        .read(messagesRepositoryProvider)
        .markConversationRead(conversationId);

    if (result.isSuccess) {
      final updated = current.conversations.map((conv) {
        if (conv.id != conversationId) {
          return conv;
        }
        return conv.copyWith(
          unreadCount: 0,
          messages:
              conv.messages.map((msg) => msg.copyWith(isRead: true)).toList(),
        );
      }).toList();
      state = AsyncData<MessagesState>(
        current.copyWith(conversations: updated),
      );
    }
  }

  /// Calls `POST /conversations/:id/messages`.
  Future<Result<ChatMessage>> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Failure<ChatMessage>(
        UnknownException(message: 'Messages state is not ready yet.'),
      );
    }

    final result = await ref.read(messagesRepositoryProvider).sendMessage(
          conversationId: conversationId,
          text: text,
        );

    if (result case Success<ChatMessage>(data: final sent)) {
      final remaining = <Conversation>[];
      Conversation? movedToTop;

      for (final conv in current.conversations) {
        if (conv.id == conversationId) {
          movedToTop = conv.copyWith(
            unreadCount: 0,
            messages: <ChatMessage>[...conv.messages, sent],
          );
        } else {
          remaining.add(conv);
        }
      }

      if (movedToTop != null) {
        state = AsyncData<MessagesState>(
          current.copyWith(
            conversations: <Conversation>[movedToTop, ...remaining],
          ),
        );
      }
    }

    return result;
  }
}

final messagesViewModelProvider =
    AsyncNotifierProvider<MessagesViewModel, MessagesState>(
  MessagesViewModel.new,
);
