import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/features/appointments/repositories/appointment_repository.dart';
import 'package:doctor_in_hou/features/messages/models/conversation.dart';

/// Repository supplying doctor-to-doctor appointment messaging threads.
abstract interface class MessagesRepository {
  List<Conversation> fetchInitialConversations();
}

class MockMessagesRepository implements MessagesRepository {
  const MockMessagesRepository(this._appointmentRepository);

  final AppointmentRepository _appointmentRepository;

  @override
  List<Conversation> fetchInitialConversations() {
    final doctors = _appointmentRepository.sampleDoctors;
    final current = _appointmentRepository.currentDoctor;
    final drTran = doctors[1];
    final drPham = doctors[2];
    final drLe = doctors[3];
    final now = DateTime.now();

    return <Conversation>[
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
}

final messagesRepositoryProvider = Provider<MessagesRepository>((ref) {
  final appointmentRepo = ref.watch(appointmentRepositoryProvider);
  return MockMessagesRepository(appointmentRepo);
});
