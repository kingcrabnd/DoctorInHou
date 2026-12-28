import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/features/appointments/repositories/appointment_repository.dart';
import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';

void main() {
  test('MessagesViewModel sends messages, marks read, and creates threads', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = container.read(messagesViewModelProvider);
    expect(initial.conversations, isNotEmpty);
    expect(initial.totalUnreadCount, greaterThan(0));

    final notifier = container.read(messagesViewModelProvider.notifier);
    final firstId = initial.conversations.first.id;
    final initialCount = initial.conversations.first.messages.length;

    notifier
      ..markConversationRead(firstId)
      ..sendMessage(
        conversationId: firstId,
        text: 'Confirmed — I will arrive at 8:15 AM for handoff.',
      );

    final updated = container.read(messagesViewModelProvider);
    final updatedConv = updated.findById(firstId)!;
    expect(updatedConv.unreadCount, 0);
    expect(updatedConv.messages.length, initialCount + 1);
    expect(
      updatedConv.lastMessage?.text,
      'Confirmed — I will arrive at 8:15 AM for handoff.',
    );

    // Opening a conversation with a doctor without an existing thread creates one
    final doctors = container.read(appointmentRepositoryProvider).sampleDoctors;
    final drHoang = doctors[4];
    final createdId = notifier.openOrCreateConversation(
      peerDoctor: drHoang,
      appointmentId: 'apt_005',
      appointmentTitle: 'Post-Op Orthopedic Follow-Up Clinic',
    );
    final withNewThread = container.read(messagesViewModelProvider);
    expect(withNewThread.findById(createdId), isNotNull);
  });
}
