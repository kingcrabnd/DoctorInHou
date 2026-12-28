import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/features/appointments/models/app_notification.dart';
import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

/// Contract for all shared appointment, transfer workflow, and notification APIs.
abstract interface class AppointmentRepository {
  Future<Result<List<SharedAppointment>>> fetchAppointments({
    String? query,
    MedicalSpecialty? specialty,
    String? city,
    DateTime? date,
  });

  Future<Result<SharedAppointment>> fetchAppointmentById(String id);

  Future<Result<SharedAppointment>> createAppointment(
    CreateAppointmentPayload payload,
  );

  Future<Result<SharedAppointment>> submitTakeoverRequest({
    required String appointmentId,
    required String note,
  });

  Future<Result<SharedAppointment>> confirmTakeoverRequest({
    required String appointmentId,
    required String requestId,
  });

  Future<Result<SharedAppointment>> declineTakeoverRequest({
    required String appointmentId,
    required String requestId,
  });

  Future<Result<List<AppNotification>>> fetchNotifications();

  Future<Result<void>> markAllNotificationsRead();
}

/// Production REST API implementation using [Dio].
///
/// Automatically activated when `USE_MOCK_DATA` is `false` in `env/<env>.json`.
class RemoteAppointmentRepository implements AppointmentRepository {
  const RemoteAppointmentRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<List<SharedAppointment>>> fetchAppointments({
    String? query,
    MedicalSpecialty? specialty,
    String? city,
    DateTime? date,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (specialty != null) 'specialty': specialty.toJson(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        if (date != null)
          'date':
              '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      };

      final response = await _dio.get<dynamic>(
        ApiEndpoints.appointments,
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final items = _extractList(response.data)
          .whereType<Map<String, dynamic>>()
          .map(SharedAppointment.fromJson)
          .toList();
      return Success<List<SharedAppointment>>(items);
    } catch (error) {
      return Failure<List<SharedAppointment>>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<SharedAppointment>> fetchAppointmentById(String id) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.appointmentDetail(id),
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<SharedAppointment>(
          ServerException(message: 'Appointment not found', statusCode: 404),
        );
      }
      return Success<SharedAppointment>(SharedAppointment.fromJson(map));
    } catch (error) {
      return Failure<SharedAppointment>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<SharedAppointment>> createAppointment(
    CreateAppointmentPayload payload,
  ) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.appointments,
        data: payload.toJson(),
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<SharedAppointment>(
          UnknownException(message: 'Invalid response when creating appointment'),
        );
      }
      return Success<SharedAppointment>(SharedAppointment.fromJson(map));
    } catch (error) {
      return Failure<SharedAppointment>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<SharedAppointment>> submitTakeoverRequest({
    required String appointmentId,
    required String note,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.appointmentRequests(appointmentId),
        data: <String, dynamic>{'note': note.trim()},
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<SharedAppointment>(
          UnknownException(message: 'Invalid response when submitting request'),
        );
      }
      return Success<SharedAppointment>(SharedAppointment.fromJson(map));
    } catch (error) {
      return Failure<SharedAppointment>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<SharedAppointment>> confirmTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.confirmTransferRequest(appointmentId, requestId),
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<SharedAppointment>(
          UnknownException(message: 'Invalid response when confirming transfer'),
        );
      }
      return Success<SharedAppointment>(SharedAppointment.fromJson(map));
    } catch (error) {
      return Failure<SharedAppointment>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<SharedAppointment>> declineTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.declineTransferRequest(appointmentId, requestId),
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<SharedAppointment>(
          UnknownException(message: 'Invalid response when declining request'),
        );
      }
      return Success<SharedAppointment>(SharedAppointment.fromJson(map));
    } catch (error) {
      return Failure<SharedAppointment>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<List<AppNotification>>> fetchNotifications() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.notifications);
      final items = _extractList(response.data)
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList();
      return Success<List<AppNotification>>(items);
    } catch (error) {
      return Failure<List<AppNotification>>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<void>> markAllNotificationsRead() async {
    try {
      await _dio.patch<void>(ApiEndpoints.markAllNotificationsRead);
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

/// Offline fake-data implementation that mirrors every API operation in memory
/// with realistic latency so the entire app works without a live backend.
class MockAppointmentRepository implements AppointmentRepository {
  MockAppointmentRepository() {
    _initSeedData();
  }

  late List<SharedAppointment> _appointments;
  late List<AppNotification> _notifications;

  void _initSeedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _appointments = <SharedAppointment>[
      // 1. Owned by Dr. Nguyen with incoming pending requests (Steps 4 & 5)
      SharedAppointment(
        id: 'apt_001',
        title: 'Outpatient Cardiology Follow-Up Block',
        specialty: MedicalSpecialty.cardiology,
        date: today.add(const Duration(days: 1)),
        startTime: const TimeOfDay(hour: 8, minute: 30),
        endTime: const TimeOfDay(hour: 12, minute: 0),
        locationName: 'University Medical Center — Wing B',
        locationAddress: '215 Hong Bang, District 5',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'Board Certified Cardiology',
          'ECG & Echo Review',
          '3+ Years Outpatient Experience',
        ],
        description:
            'Morning clinic covering 8 stable follow-up patients (hypertension, '
            'controlled atrial fibrillation, and routine lipid reviews). All '
            'charts and prior labs are pre-summarized in the EHR.',
        compensationAmount: 420,
        additionalNotes:
            'Dedicated cardiology nurse assists with intake vitals and 12-lead ECGs.',
        ownerDoctor: MockDoctorSeed.drNguyen,
        status: AppointmentStatus.pendingReview,
        createdAt: now.subtract(const Duration(hours: 6)),
        requests: <TransferRequest>[
          TransferRequest(
            id: 'req_001',
            appointmentId: 'apt_001',
            requestingDoctor: MockDoctorSeed.drTran,
            note:
                'I am free tomorrow morning and already have active EHR access '
                'at Wing B. Happy to cover all 8 follow-ups seamlessly.',
            requestedAt: now.subtract(const Duration(hours: 2)),
          ),
          TransferRequest(
            id: 'req_002',
            appointmentId: 'apt_001',
            requestingDoctor: MockDoctorSeed.drPham,
            note:
                'Experienced with stable cardiology & hypertension follow-ups. '
                'Can arrive 20 minutes early for chart handoff.',
            requestedAt: now.subtract(const Duration(minutes: 45)),
          ),
        ],
      ),

      // 2. Confirmed today for Dr. Nguyen (Upcoming / Accepted)
      SharedAppointment(
        id: 'apt_002',
        title: 'Hypertension & Preventive Heart Clinic',
        specialty: MedicalSpecialty.cardiology,
        date: today,
        startTime: const TimeOfDay(hour: 14, minute: 0),
        endTime: const TimeOfDay(hour: 17, minute: 30),
        locationName: 'FV Healthcare Center',
        locationAddress: '6 Nguyen Luong Bang, District 7',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'MD Cardiology',
          'ACLS Certified',
        ],
        description:
            'Afternoon preventive cardiology consultations and ambulatory blood '
            'pressure reviews. 6 scheduled appointments with 30-minute slots.',
        compensationAmount: 380,
        additionalNotes: 'Parking pass available at Reception Desk A.',
        ownerDoctor: MockDoctorSeed.drTran,
        acceptedDoctor: MockDoctorSeed.drNguyen,
        status: AppointmentStatus.confirmed,
        createdAt: now.subtract(const Duration(days: 2)),
        patientCount: 6,
      ),

      // 3. Open appointment to explore & take over (Steps 2 & 3)
      SharedAppointment(
        id: 'apt_003',
        title: 'Internal Medicine Chronic Care Session',
        specialty: MedicalSpecialty.internalMedicine,
        date: today.add(const Duration(days: 1)),
        startTime: const TimeOfDay(hour: 13, minute: 30),
        endTime: const TimeOfDay(hour: 17, minute: 0),
        locationName: 'Vinmec Central Park',
        locationAddress: '208 Nguyen Huu Canh, Binh Thanh',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'Board Certified Internist',
          'Chronic Disease Management',
        ],
        description:
            'Afternoon clinic focusing on type 2 diabetes medication titration, '
            'thyroid labs review, and annual preventive assessments.',
        compensationAmount: 350,
        additionalNotes:
            'Attending conference overseas; available via Doctor Connect chat '
            'for quick handoff questions.',
        ownerDoctor: MockDoctorSeed.drPham,
        status: AppointmentStatus.open,
        createdAt: now.subtract(const Duration(hours: 3)),
        patientCount: 7,
        isUrgent: true,
      ),

      // 4. Open Pediatrics appointment
      SharedAppointment(
        id: 'apt_004',
        title: 'Pediatric Well-Child & Respiratory Clinic',
        specialty: MedicalSpecialty.pediatrics,
        date: today.add(const Duration(days: 2)),
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 12, minute: 30),
        locationName: 'City Children Clinic',
        locationAddress: '48 Bach Dang, Hai Chau',
        city: 'Da Nang',
        requiredQualifications: const <String>[
          'MD Pediatrics',
          'PALS Certified',
        ],
        description:
            'Routine developmental screenings and mild seasonal respiratory '
            'follow-ups for ages 1–10. Bilingual pediatric nurse on duty.',
        compensationAmount: 320,
        additionalNotes: 'No procedures scheduled; consultation-only session.',
        ownerDoctor: MockDoctorSeed.drLe,
        status: AppointmentStatus.open,
        createdAt: now.subtract(const Duration(hours: 5)),
        patientCount: 9,
      ),

      // 5. Open Orthopedics appointment
      SharedAppointment(
        id: 'apt_005',
        title: 'Post-Op Orthopedic Follow-Up Clinic',
        specialty: MedicalSpecialty.orthopedics,
        date: today.add(const Duration(days: 3)),
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 11, minute: 30),
        locationName: 'Hanoi International Hospital',
        locationAddress: '128 Tran Hung Dao, Hoan Kiem',
        city: 'Hanoi',
        requiredQualifications: const <String>[
          'MD Orthopedics',
          'Post-Op Wound & Rehab Review',
        ],
        description:
            '6-week post-arthroscopy progress checks and physical therapy '
            'clearance consultations. Digital X-rays pre-loaded before arrival.',
        compensationAmount: 460,
        additionalNotes: 'Orthopedic PA supports suture checks and scheduling.',
        ownerDoctor: MockDoctorSeed.drHoang,
        status: AppointmentStatus.open,
        createdAt: now.subtract(const Duration(hours: 11)),
        patientCount: 6,
      ),

      // 6. Open Dermatology appointment
      SharedAppointment(
        id: 'apt_006',
        title: 'Clinical Dermatology & Dermoscopy Hours',
        specialty: MedicalSpecialty.dermatology,
        date: today.add(const Duration(days: 2)),
        startTime: const TimeOfDay(hour: 14, minute: 0),
        endTime: const TimeOfDay(hour: 17, minute: 0),
        locationName: 'Saigon Dermatology Studio',
        locationAddress: '92 Nguyen Dinh Chieu, District 1',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'MD Dermatology',
          'Dermoscopy Experience',
        ],
        description:
            'Outpatient eczema, psoriasis, and routine mole mapping reviews. '
            'DermLite digital dermatoscope provided in suite 3.',
        compensationAmount: 340,
        additionalNotes: 'Light afternoon schedule — 5 patients confirmed.',
        ownerDoctor: MockDoctorSeed.drVo,
        status: AppointmentStatus.open,
        createdAt: now.subtract(const Duration(hours: 14)),
        patientCount: 5,
      ),

      // 7. Completed past shift
      SharedAppointment(
        id: 'apt_007',
        title: 'Diagnostic Echocardiography & Consultation',
        specialty: MedicalSpecialty.cardiology,
        date: today.subtract(const Duration(days: 4)),
        startTime: const TimeOfDay(hour: 8, minute: 30),
        endTime: const TimeOfDay(hour: 12, minute: 0),
        locationName: 'University Medical Center — Wing B',
        locationAddress: '215 Hong Bang, District 5',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'Board Certified Cardiology',
          'Echocardiography Certified',
        ],
        description:
            'Completed morning diagnostic echo reporting and stable outpatient '
            'follow-ups with full handoff summary signed.',
        compensationAmount: 450,
        ownerDoctor: MockDoctorSeed.drTran,
        acceptedDoctor: MockDoctorSeed.drNguyen,
        status: AppointmentStatus.completed,
        createdAt: now.subtract(const Duration(days: 8)),
        patientCount: 7,
      ),

      // 8. Completed shift shared by Dr. Nguyen
      SharedAppointment(
        id: 'apt_008',
        title: 'Weekend Arrhythmia Review Clinic',
        specialty: MedicalSpecialty.cardiology,
        date: today.subtract(const Duration(days: 9)),
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 12, minute: 30),
        locationName: 'University Medical Center — Wing B',
        locationAddress: '215 Hong Bang, District 5',
        city: 'Ho Chi Minh City',
        requiredQualifications: const <String>[
          'MD Cardiology',
          'Holter Monitor Review',
        ],
        description:
            'Covered seamlessly by Dr. Linh Tran during regional cardiology '
            'symposium. Zero reschedule impact for patients.',
        compensationAmount: 400,
        ownerDoctor: MockDoctorSeed.drNguyen,
        acceptedDoctor: MockDoctorSeed.drTran,
        status: AppointmentStatus.completed,
        createdAt: now.subtract(const Duration(days: 14)),
        patientCount: 6,
      ),
    ];

    _notifications = <AppNotification>[
      AppNotification(
        id: 'notif_001',
        title: 'New takeover request received',
        body:
            'Dr. Linh Tran requested to cover "Outpatient Cardiology Follow-Up Block".',
        timestamp: now.subtract(const Duration(hours: 2)),
        type: NotificationType.requestReceived,
        appointmentId: 'apt_001',
      ),
      AppNotification(
        id: 'notif_002',
        title: 'Second candidate applied',
        body:
            'Dr. David Pham also requested to cover your clinic block tomorrow morning.',
        timestamp: now.subtract(const Duration(minutes: 45)),
        type: NotificationType.requestReceived,
        appointmentId: 'apt_001',
      ),
      AppNotification(
        id: 'notif_003',
        title: 'Shift coverage confirmed',
        body:
            'You are confirmed to cover "Hypertension & Preventive Heart Clinic" today at 2:00 PM.',
        timestamp: now.subtract(const Duration(days: 1)),
        type: NotificationType.transferConfirmed,
        appointmentId: 'apt_002',
        isRead: true,
      ),
    ];
  }

  @override
  Future<Result<List<SharedAppointment>>> fetchAppointments({
    String? query,
    MedicalSpecialty? specialty,
    String? city,
    DateTime? date,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    return Success<List<SharedAppointment>>(
      List<SharedAppointment>.from(_appointments),
    );
  }

  @override
  Future<Result<SharedAppointment>> fetchAppointmentById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    for (final item in _appointments) {
      if (item.id == id) {
        return Success<SharedAppointment>(item);
      }
    }
    return const Failure<SharedAppointment>(
      ServerException(message: 'Appointment not found', statusCode: 404),
    );
  }

  @override
  Future<Result<SharedAppointment>> createAppointment(
    CreateAppointmentPayload payload,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final now = DateTime.now();
    final created = SharedAppointment(
      id: 'apt_${now.millisecondsSinceEpoch}',
      title: payload.title.trim(),
      specialty: payload.specialty,
      date: DateTime(payload.date.year, payload.date.month, payload.date.day),
      startTime: payload.startTime,
      endTime: payload.endTime,
      locationName: payload.locationName.trim(),
      locationAddress: payload.locationAddress.trim(),
      city: payload.city.trim(),
      requiredQualifications: payload.requiredQualifications,
      description: payload.description.trim(),
      compensationAmount: payload.compensationAmount,
      compensationCurrency: payload.compensationCurrency,
      additionalNotes: payload.additionalNotes.trim(),
      ownerDoctor: MockDoctorSeed.drNguyen,
      status: AppointmentStatus.open,
      createdAt: now,
      patientCount: payload.patientCount,
      isUrgent: payload.isUrgent,
    );

    _appointments = <SharedAppointment>[created, ..._appointments];
    _notifications = <AppNotification>[
      AppNotification(
        id: 'notif_${now.millisecondsSinceEpoch}',
        title: 'Appointment published',
        body:
            '"${created.title}" is now visible to verified ${payload.specialty.label} doctors.',
        timestamp: now,
        type: NotificationType.appointmentPublished,
        appointmentId: created.id,
      ),
      ..._notifications,
    ];

    return Success<SharedAppointment>(created);
  }

  @override
  Future<Result<SharedAppointment>> submitTakeoverRequest({
    required String appointmentId,
    required String note,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _appointments.indexWhere((item) => item.id == appointmentId);
    if (index == -1) {
      return const Failure<SharedAppointment>(
        ServerException(message: 'Appointment not found', statusCode: 404),
      );
    }

    final target = _appointments[index];
    if (target.ownerDoctor.id == MockDoctorSeed.drNguyen.id) {
      return const Failure<SharedAppointment>(
        ValidationException(
          message: 'You cannot request to cover your own appointment.',
        ),
      );
    }
    if (target.hasRequestFrom(MockDoctorSeed.drNguyen.id)) {
      return const Failure<SharedAppointment>(
        ValidationException(
          message: 'You have already submitted a request for this appointment.',
        ),
      );
    }

    final now = DateTime.now();
    final newRequest = TransferRequest(
      id: 'req_${now.millisecondsSinceEpoch}',
      appointmentId: appointmentId,
      requestingDoctor: MockDoctorSeed.drNguyen,
      note: note.trim().isEmpty
          ? 'Available and qualified to cover this clinic block.'
          : note.trim(),
      requestedAt: now,
    );

    final updated = target.copyWith(
      status: AppointmentStatus.pendingReview,
      requests: <TransferRequest>[...target.requests, newRequest],
    );
    _appointments[index] = updated;

    _notifications = <AppNotification>[
      AppNotification(
        id: 'notif_${now.millisecondsSinceEpoch}',
        title: 'Takeover request submitted',
        body:
            '${target.ownerDoctor.fullName} has been notified of your request '
            'for "${target.title}".',
        timestamp: now,
        type: NotificationType.requestSubmitted,
        appointmentId: appointmentId,
      ),
      ..._notifications,
    ];

    return Success<SharedAppointment>(updated);
  }

  @override
  Future<Result<SharedAppointment>> confirmTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _appointments.indexWhere((item) => item.id == appointmentId);
    if (index == -1) {
      return const Failure<SharedAppointment>(
        ServerException(message: 'Appointment not found', statusCode: 404),
      );
    }

    final target = _appointments[index];
    TransferRequest? selected;
    for (final request in target.requests) {
      if (request.id == requestId) {
        selected = request;
        break;
      }
    }
    if (selected == null) {
      return const Failure<SharedAppointment>(
        ServerException(message: 'Transfer request not found', statusCode: 404),
      );
    }

    final updatedRequests = target.requests.map((request) {
      if (request.id == requestId) {
        return request.copyWith(status: TransferRequestStatus.approved);
      }
      return request.copyWith(status: TransferRequestStatus.declined);
    }).toList();

    final updated = target.copyWith(
      status: AppointmentStatus.confirmed,
      acceptedDoctor: selected.requestingDoctor,
      requests: updatedRequests,
    );
    _appointments[index] = updated;

    final now = DateTime.now();
    _notifications = <AppNotification>[
      AppNotification(
        id: 'notif_${now.millisecondsSinceEpoch}',
        title: 'Appointment transfer confirmed',
        body:
            '${selected.requestingDoctor.fullName} is confirmed to cover '
            '"${target.title}". Confirmation sent to both doctors.',
        timestamp: now,
        type: NotificationType.transferConfirmed,
        appointmentId: appointmentId,
      ),
      ..._notifications,
    ];

    return Success<SharedAppointment>(updated);
  }

  @override
  Future<Result<SharedAppointment>> declineTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    final index = _appointments.indexWhere((item) => item.id == appointmentId);
    if (index == -1) {
      return const Failure<SharedAppointment>(
        ServerException(message: 'Appointment not found', statusCode: 404),
      );
    }

    final target = _appointments[index];
    final updatedRequests = target.requests.map((request) {
      if (request.id == requestId) {
        return request.copyWith(status: TransferRequestStatus.declined);
      }
      return request;
    }).toList();

    final hasRemainingPending = updatedRequests.any(
      (request) => request.status == TransferRequestStatus.pending,
    );

    final updated = target.copyWith(
      status: hasRemainingPending
          ? AppointmentStatus.pendingReview
          : AppointmentStatus.open,
      requests: updatedRequests,
    );
    _appointments[index] = updated;

    return Success<SharedAppointment>(updated);
  }

  @override
  Future<Result<List<AppNotification>>> fetchNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return Success<List<AppNotification>>(
      List<AppNotification>.from(_notifications),
    );
  }

  @override
  Future<Result<void>> markAllNotificationsRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _notifications =
        _notifications.map((item) => item.copyWith(isRead: true)).toList();
    return const Success<void>(null);
  }
}

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) {
    return MockAppointmentRepository();
  }
  return RemoteAppointmentRepository(ref.watch(dioProvider));
});
