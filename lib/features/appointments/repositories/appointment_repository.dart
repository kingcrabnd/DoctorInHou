import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/features/appointments/models/app_notification.dart';
import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';

/// Repository contract for shared medical appointments and transfer requests.
abstract interface class AppointmentRepository {
  DoctorProfile get currentDoctor;
  List<DoctorProfile> get sampleDoctors;

  Future<Result<List<SharedAppointment>>> fetchAppointments();

  List<AppNotification> getInitialNotifications();
}

/// Rich offline-ready mock data source representing a realistic multi-hospital
/// Doctor Connect clinical network.
class MockAppointmentRepository implements AppointmentRepository {
  MockAppointmentRepository() {
    _initData();
  }

  late final DoctorProfile _drNguyen;
  late final DoctorProfile _drTran;
  late final DoctorProfile _drPham;
  late final DoctorProfile _drLe;
  late final DoctorProfile _drHoang;
  late final DoctorProfile _drVo;
  late final List<SharedAppointment> _seedAppointments;
  late final List<AppNotification> _seedNotifications;

  @override
  DoctorProfile get currentDoctor => _drNguyen;

  @override
  List<DoctorProfile> get sampleDoctors => <DoctorProfile>[
        _drNguyen,
        _drTran,
        _drPham,
        _drLe,
        _drHoang,
        _drVo,
      ];

  void _initData() {
    _drNguyen = const DoctorProfile(
      id: 'doc_nguyen',
      fullName: 'Dr. Minh Nguyen',
      initials: 'MN',
      avatarColor: AppColors.primary,
      specialty: MedicalSpecialty.cardiology,
      hospital: 'University Medical Center',
      city: 'Ho Chi Minh City',
      yearsOfExperience: 11,
      rating: 4.9,
      reviewCount: 48,
      completedTransfers: 34,
      licenseNumber: 'VN-MED-084219',
      credentials: <String>[
        'MD, PhD Cardiology',
        'Board Certified Interventionalist',
        'ACLS & Echocardiography Certified',
        'Clinical Fellowship — Singapore',
      ],
      bio:
          'Senior attending cardiologist specializing in preventive cardiology, '
          'outpatient arrhythmia follow-ups, and echocardiographic assessment.',
    );

    _drTran = const DoctorProfile(
      id: 'doc_tran',
      fullName: 'Dr. Linh Tran',
      initials: 'LT',
      avatarColor: AppColors.secondary,
      specialty: MedicalSpecialty.cardiology,
      hospital: 'FV Healthcare Center',
      city: 'Ho Chi Minh City',
      yearsOfExperience: 9,
      rating: 4.8,
      reviewCount: 31,
      completedTransfers: 22,
      licenseNumber: 'VN-MED-091104',
      credentials: <String>[
        'MD Internal Medicine & Cardiology',
        'Board Certified',
        'ACLS Certified',
      ],
      bio:
          'Outpatient cardiologist experienced with chronic hypertension, '
          'post-PCI clinic management, and ECG interpretation.',
    );

    _drPham = const DoctorProfile(
      id: 'doc_pham',
      fullName: 'Dr. David Pham',
      initials: 'DP',
      avatarColor: Color(0xFF4A78B8),
      specialty: MedicalSpecialty.internalMedicine,
      hospital: 'Vinmec Central Park',
      city: 'Ho Chi Minh City',
      yearsOfExperience: 8,
      rating: 4.9,
      reviewCount: 27,
      completedTransfers: 19,
      licenseNumber: 'VN-MED-095312',
      credentials: <String>[
        'MD Internal Medicine',
        'Board Certified Internist',
        'Chronic Care Specialist',
      ],
      bio:
          'Internal medicine specialist focused on metabolic care, diabetes '
          'titration, and multidisciplinary outpatient clinics.',
    );

    _drLe = const DoctorProfile(
      id: 'doc_le',
      fullName: 'Dr. Sarah Le',
      initials: 'SL',
      avatarColor: Color(0xFF5A9A84),
      specialty: MedicalSpecialty.pediatrics,
      hospital: 'City Children Clinic',
      city: 'Da Nang',
      yearsOfExperience: 7,
      rating: 4.95,
      reviewCount: 42,
      completedTransfers: 29,
      licenseNumber: 'VN-MED-102881',
      credentials: <String>[
        'MD Pediatrics',
        'PALS Certified',
        'Pediatric Pulmonology Fellow',
      ],
      bio:
          'Dedicated pediatrician caring for well-child checkups, respiratory '
          'follow-ups, and immunization consultations.',
    );

    _drHoang = const DoctorProfile(
      id: 'doc_hoang',
      fullName: 'Dr. Tuan Hoang',
      initials: 'TH',
      avatarColor: Color(0xFFC48A2C),
      specialty: MedicalSpecialty.orthopedics,
      hospital: 'Hanoi International Hospital',
      city: 'Hanoi',
      yearsOfExperience: 14,
      rating: 4.85,
      reviewCount: 36,
      completedTransfers: 25,
      licenseNumber: 'VN-MED-061722',
      credentials: <String>[
        'MD Orthopedic Surgery',
        'Sports Medicine Fellowship',
        'Post-Op Rehab Lead',
      ],
      bio:
          'Orthopedic surgeon specializing in knee arthroscopy and '
          'post-operative outpatient evaluations.',
    );

    _drVo = const DoctorProfile(
      id: 'doc_vo',
      fullName: 'Dr. Mai Vo',
      initials: 'MV',
      avatarColor: Color(0xFF7B6BB5),
      specialty: MedicalSpecialty.dermatology,
      hospital: 'Saigon Dermatology Studio',
      city: 'Ho Chi Minh City',
      yearsOfExperience: 6,
      rating: 4.8,
      reviewCount: 19,
      completedTransfers: 14,
      licenseNumber: 'VN-MED-114029',
      credentials: <String>[
        'MD Dermatology',
        'Dermoscopy Certified',
        'Clinical Allergy & Immunology',
      ],
      bio:
          'Clinical dermatologist handling chronic eczema, acne protocols, '
          'and diagnostic skin screenings.',
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _seedAppointments = <SharedAppointment>[
      // 1. Owned by Dr. Nguyen with incoming pending requests (Demonstrates Steps 4 & 5!)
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
        ownerDoctor: _drNguyen,
        status: AppointmentStatus.pendingReview,
        createdAt: now.subtract(const Duration(hours: 6)),
        requests: <TransferRequest>[
          TransferRequest(
            id: 'req_001',
            appointmentId: 'apt_001',
            requestingDoctor: _drTran,
            note:
                'I am free tomorrow morning and already have active EHR access '
                'at Wing B. Happy to cover all 8 follow-ups seamlessly.',
            requestedAt: now.subtract(const Duration(hours: 2)),
          ),
          TransferRequest(
            id: 'req_002',
            appointmentId: 'apt_001',
            requestingDoctor: _drPham,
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
        ownerDoctor: _drTran,
        acceptedDoctor: _drNguyen,
        status: AppointmentStatus.confirmed,
        createdAt: now.subtract(const Duration(days: 2)),
        patientCount: 6,
      ),

      // 3. Open appointment to explore & take over (Steps 2 & 3!)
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
        ownerDoctor: _drPham,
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
        ownerDoctor: _drLe,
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
        ownerDoctor: _drHoang,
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
        ownerDoctor: _drVo,
        status: AppointmentStatus.open,
        createdAt: now.subtract(const Duration(hours: 14)),
        patientCount: 5,
      ),

      // 7. Completed past shift (shows in My Schedule -> Completed & Profile History)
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
        ownerDoctor: _drTran,
        acceptedDoctor: _drNguyen,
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
        ownerDoctor: _drNguyen,
        acceptedDoctor: _drTran,
        status: AppointmentStatus.completed,
        createdAt: now.subtract(const Duration(days: 14)),
        patientCount: 6,
      ),
    ];

    _seedNotifications = <AppNotification>[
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
  Future<Result<List<SharedAppointment>>> fetchAppointments() async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    return Success<List<SharedAppointment>>(
      List<SharedAppointment>.from(_seedAppointments),
    );
  }

  @override
  List<AppNotification> getInitialNotifications() {
    return List<AppNotification>.from(_seedNotifications);
  }
}

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => MockAppointmentRepository(),
);
