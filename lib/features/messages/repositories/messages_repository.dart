import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/messages/models/conversation.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

/// Contract for doctor-to-doctor messaging APIs.
abstract interface class MessagesRepository {
  Future<Result<List<Conversation>>> fetchConversations();

  Future<Result<Conversation>> openOrCreateConversation({
    required DoctorProfile peerDoctor,
    String? appointmentId,
    String? appointmentTitle,
  });

  Future<Result<ChatMessage>> sendMessage({
    required String conversationId,
    required String text,
  });

  Future<Result<void>> markConversationRead(String conversationId);
}

/// Production REST API implementation using [Dio].
class RemoteMessagesRepository implements MessagesRepository {
  const RemoteMessagesRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<List<Conversation>>> fetchConversations() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.conversations);
      final items = _extractList(response.data)
          .whereType<Map<String, dynamic>>()
          .map(Conversation.fromJson)
          .toList();
      return Success<List<Conversation>>(items);
    } catch (error) {
      return Failure<List<Conversation>>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<Conversation>> openOrCreateConversation({
    required DoctorProfile peerDoctor,
    String? appointmentId,
    String? appointmentTitle,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.conversations,
        data: <String, dynamic>{
          'peer_doctor_id': peerDoctor.id,
          if (appointmentId != null) 'appointment_id': appointmentId,
          if (appointmentTitle != null) 'appointment_title': appointmentTitle,
        },
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<Conversation>(
          UnknownException(message: 'Failed to open conversation'),
        );
      }
      return Success<Conversation>(Conversation.fromJson(map));
    } catch (error) {
      return Failure<Conversation>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<ChatMessage>> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.conversationMessages(conversationId),
        data: <String, dynamic>{'text': text.trim()},
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<ChatMessage>(
          UnknownException(message: 'Failed to send message'),
        );
      }
      return Success<ChatMessage>(ChatMessage.fromJson(map));
    } catch (error) {
      return Failure<ChatMessage>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<void>> markConversationRead(String conversationId) async {
    try {
      await _dio.patch<void>(ApiEndpoints.markConversationRead(conversationId));
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(ErrorHandler.handle(error));
    }
  }

  static Map<String, dynamic>? _extractObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['data'];
      if (inner is Map<String, dynamic>) {
        return inner;
      }
      return data;
    }
    return null;
  }

  static List<dynamic> _extractList(dynamic data) {
    if (data is List<dynamic>) {
      return data;
    }
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }
    return const <dynamic>[];
  }
}

/// Offline fake-data implementation mimicking messaging API calls in memory.
class MockMessagesRepository implements MessagesRepository {
  MockMessagesRepository() {
    _initSeedConversations();
  }

  late List<Conversation> _conversations;

  void _initSeedConversations() {
    final current = MockDoctorSeed.drNguyen;
    final drTran = MockDoctorSeed.drTran;
    final drPham = MockDoctorSeed.drPham;
    final drLe = MockDoctorSeed.drLe;
    final now = DateTime.now();

    _conversations = <Conversation>[
      Conversation(
        id: 'conv_tran',
        peerDoctor: drTran,
        appointmentId: 'apt_001',
        appointmentTitle: 'Outpatient Cardiology Follow-Up Block',
        unreadCount: 1,
        isPeerOnline: true,
        messages: <ChatMessage>[
          ChatMessage(
            id: 'msg_1',
            senderId: drTran.id,
            text:
                'Hi Dr. Nguyen, I just submitted my request for your tomorrow '
                'morning cardiology block at Wing B.',
            sentAt: now.subtract(const Duration(hours: 2)),
          ),
          ChatMessage(
            id: 'msg_2',
            senderId: current.id,
            text:
                'Thank you Dr. Tran! All 8 patient charts and latest lipid '
                'panels are already flagged in EHR.',
            sentAt: now.subtract(const Duration(hours: 1, minutes: 30)),
          ),
          ChatMessage(
            id: 'msg_3',
            senderId: drTran.id,
            text:
                'Wonderful, I can come 15 minutes early to sync with Nurse Hoa. '
                'Let me know once you confirm!',
            sentAt: now.subtract(const Duration(minutes: 18)),
            isRead: false,
          ),
        ],
      ),
      Conversation(
        id: 'conv_pham',
        peerDoctor: drPham,
        appointmentId: 'apt_003',
        appointmentTitle: 'Internal Medicine Chronic Care Session',
        isPeerOnline: true,
        messages: <ChatMessage>[
          ChatMessage(
            id: 'msg_4',
            senderId: current.id,
            text:
                'Hi Dr. Pham, checking on your Vinmec afternoon session — are '
                'any insulin pump adjustments scheduled?',
            sentAt: now.subtract(const Duration(hours: 5)),
          ),
          ChatMessage(
            id: 'msg_5',
            senderId: drPham.id,
            text:
                'All 7 patients are stable oral-agent follow-ups and routine '
                'thyroid reviews. No pump adjustments needed.',
            sentAt: now.subtract(const Duration(hours: 4, minutes: 20)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_le',
        peerDoctor: drLe,
        appointmentId: 'apt_004',
        appointmentTitle: 'Pediatric Well-Child & Respiratory Clinic',
        messages: <ChatMessage>[
          ChatMessage(
            id: 'msg_6',
            senderId: drLe.id,
            text:
                'Thanks again for referring a colleague last month! Our clinic '
                'handoff notes are ready whenever needed.',
            sentAt: now.subtract(const Duration(days: 1, hours: 3)),
          ),
          ChatMessage(
            id: 'msg_7',
            senderId: current.id,
            text: 'Happy to help anytime, Dr. Le!',
            sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          ),
        ],
      ),
    ];
  }

  @override
  Future<Result<List<Conversation>>> fetchConversations() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return Success<List<Conversation>>(
      List<Conversation>.from(_conversations),
    );
  }

  @override
  Future<Result<Conversation>> openOrCreateConversation({
    required DoctorProfile peerDoctor,
    String? appointmentId,
    String? appointmentTitle,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 160));
    for (var i = 0; i < _conversations.length; i++) {
      final conv = _conversations[i];
      if (conv.peerDoctor.id == peerDoctor.id) {
        final readConv = conv.copyWith(
          unreadCount: 0,
          messages:
              conv.messages.map((msg) => msg.copyWith(isRead: true)).toList(),
        );
        _conversations[i] = readConv;
        return Success<Conversation>(readConv);
      }
    }

    final created = Conversation(
      id: 'conv_${peerDoctor.id}',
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
    _conversations = <Conversation>[created, ..._conversations];
    return Success<Conversation>(created);
  }

  @override
  Future<Result<ChatMessage>> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const Failure<ChatMessage>(
        ValidationException(message: 'Message cannot be empty'),
      );
    }

    final index =
        _conversations.indexWhere((conv) => conv.id == conversationId);
    if (index == -1) {
      return const Failure<ChatMessage>(
        ServerException(message: 'Conversation not found', statusCode: 404),
      );
    }

    final now = DateTime.now();
    final message = ChatMessage(
      id: 'msg_${now.millisecondsSinceEpoch}',
      senderId: MockDoctorSeed.drNguyen.id,
      text: trimmed,
      sentAt: now,
    );

    final target = _conversations[index].copyWith(
      unreadCount: 0,
      messages: <ChatMessage>[..._conversations[index].messages, message],
    );

    final remaining = <Conversation>[
      for (var i = 0; i < _conversations.length; i++)
        if (i != index) _conversations[i],
    ];
    _conversations = <Conversation>[target, ...remaining];

    return Success<ChatMessage>(message);
  }

  @override
  Future<Result<void>> markConversationRead(String conversationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _conversations = _conversations.map((conv) {
      if (conv.id != conversationId) {
        return conv;
      }
      return conv.copyWith(
        unreadCount: 0,
        messages:
            conv.messages.map((msg) => msg.copyWith(isRead: true)).toList(),
      );
    }).toList();
    return const Success<void>(null);
  }
}

final messagesRepositoryProvider = Provider<MessagesRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) {
    return MockMessagesRepository();
  }
  return RemoteMessagesRepository(ref.watch(dioProvider));
});
