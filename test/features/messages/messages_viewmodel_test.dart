import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

void main() {
  test('MessagesViewModel loads, sends, marks read, and creates threads via API',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = await container.read(messagesViewModelProvider.future);
    expect(initial.conversations, isNotEmpty);
    expect(initial.totalUnreadCount, greaterThan(0));

    final notifier = container.read(messagesViewModelProvider.notifier);
    final firstId = initial.conversations.first.id;
    final initialCount = initial.conversations.first.messages.length;

    await notifier.markConversationRead(firstId);
    final sendResult = await notifier.sendMessage(
      conversationId: firstId,
      text: 'Confirmed — I will arrive at 8:15 AM for handoff.',
    );
    expect(sendResult.isSuccess, isTrue);

    final updated = container.read(messagesViewModelProvider).value!;
    final updatedConv = updated.findById(firstId)!;
    expect(updatedConv.unreadCount, 0);
    expect(updatedConv.messages.length, initialCount + 1);
    expect(
      updatedConv.lastMessage?.text,
      'Confirmed — I will arrive at 8:15 AM for handoff.',
    );

    // Opening a conversation with a doctor without an existing thread creates one
    final openResult = await notifier.openOrCreateConversation(
      peerDoctor: MockDoctorSeed.drHoang,
      appointmentId: 'apt_005',
      appointmentTitle: 'Post-Op Orthopedic Follow-Up Clinic',
    );
    expect(openResult.isSuccess, isTrue);

    final withNewThread = container.read(messagesViewModelProvider).value!;
    expect(withNewThread.findById(openResult.dataOrNull!.id), isNotNull);
  });
}
