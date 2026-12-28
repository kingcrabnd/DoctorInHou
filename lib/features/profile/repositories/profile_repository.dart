import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/profile/models/doctor_review.dart';

/// Contract for loading doctor profiles and peer reviews.
abstract interface class ProfileRepository {
  Future<Result<DoctorProfile>> fetchCurrentDoctorProfile();

  Future<Result<DoctorProfile>> fetchDoctorById(String doctorId);

  Future<Result<List<DoctorReview>>> fetchDoctorReviews(String doctorId);
}

/// Production REST API implementation using [Dio].
class RemoteProfileRepository implements ProfileRepository {
  const RemoteProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<DoctorProfile>> fetchCurrentDoctorProfile() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.currentDoctorProfile,
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<DoctorProfile>(
          ServerException(message: 'Doctor profile not found', statusCode: 404),
        );
      }
      return Success<DoctorProfile>(DoctorProfile.fromJson(map));
    } catch (error) {
      return Failure<DoctorProfile>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<DoctorProfile>> fetchDoctorById(String doctorId) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.doctorProfile(doctorId),
      );
      final map = _extractObject(response.data);
      if (map == null) {
        return const Failure<DoctorProfile>(
          ServerException(message: 'Doctor profile not found', statusCode: 404),
        );
      }
      return Success<DoctorProfile>(DoctorProfile.fromJson(map));
    } catch (error) {
      return Failure<DoctorProfile>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<List<DoctorReview>>> fetchDoctorReviews(String doctorId) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.doctorReviews(doctorId),
      );
      final list = _extractList(response.data);
      final reviews = list
          .whereType<Map<String, dynamic>>()
          .map(DoctorReview.fromJson)
          .toList();
      return Success<List<DoctorReview>>(reviews);
    } catch (error) {
      return Failure<List<DoctorReview>>(ErrorHandler.handle(error));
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

/// Shared mock clinician directory used across mock repositories in dev mode.
abstract final class MockDoctorSeed {
  static const DoctorProfile drNguyen = DoctorProfile(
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
    bio: 'Senior attending cardiologist specializing in preventive cardiology, '
        'outpatient arrhythmia follow-ups, and echocardiographic assessment.',
  );

  static const DoctorProfile drTran = DoctorProfile(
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
    bio: 'Outpatient cardiologist experienced with chronic hypertension, '
        'post-PCI clinic management, and ECG interpretation.',
  );

  static const DoctorProfile drPham = DoctorProfile(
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
    bio: 'Internal medicine specialist focused on metabolic care, diabetes '
        'titration, and multidisciplinary outpatient clinics.',
  );

  static const DoctorProfile drLe = DoctorProfile(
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
    bio: 'Dedicated pediatrician caring for well-child checkups, respiratory '
        'follow-ups, and immunization consultations.',
  );

  static const DoctorProfile drHoang = DoctorProfile(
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
    bio: 'Orthopedic surgeon specializing in knee arthroscopy and '
        'post-operative outpatient evaluations.',
  );

  static const DoctorProfile drVo = DoctorProfile(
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
    bio: 'Clinical dermatologist handling chronic eczema, acne protocols, '
        'and diagnostic skin screenings.',
  );

  static const List<DoctorProfile> all = <DoctorProfile>[
    drNguyen,
    drTran,
    drPham,
    drLe,
    drHoang,
    drVo,
  ];
}

/// Offline fake-data implementation for rapid development without a backend.
class MockProfileRepository implements ProfileRepository {
  const MockProfileRepository();

  static const List<DoctorReview> _seedReviews = <DoctorReview>[
    DoctorReview(
      id: 'rev_001',
      reviewerName: 'Dr. Linh Tran',
      reviewerSpecialty: 'Cardiology • FV Healthcare',
      rating: 5.0,
      comment: 'Exceptionally thorough clinical handoff notes and seamless '
          'communication with our nursing team. Patients felt completely at ease.',
      dateLabel: '4 days ago',
      appointmentTitle: 'Diagnostic Echocardiography & Consultation',
    ),
    DoctorReview(
      id: 'rev_002',
      reviewerName: 'Dr. David Pham',
      reviewerSpecialty: 'Internal Medicine • Vinmec',
      rating: 4.9,
      comment: 'Punctual, calm, and very clear follow-up summaries in the EHR. '
          'Would gladly collaborate on shift coverage again.',
      dateLabel: '2 weeks ago',
      appointmentTitle: 'Hypertension & Preventive Heart Clinic',
    ),
    DoctorReview(
      id: 'rev_003',
      reviewerName: 'Dr. Tuan Hoang',
      reviewerSpecialty: 'Orthopedics • Hanoi Intl. Hospital',
      rating: 4.8,
      comment: 'Great pre-op cardiac clearance coverage on short notice. Saved '
          'several patients from rescheduling.',
      dateLabel: '1 month ago',
      appointmentTitle: 'Pre-Op Cardiovascular Clearance Block',
    ),
  ];

  @override
  Future<Result<DoctorProfile>> fetchCurrentDoctorProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const Success<DoctorProfile>(MockDoctorSeed.drNguyen);
  }

  @override
  Future<Result<DoctorProfile>> fetchDoctorById(String doctorId) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    for (final doctor in MockDoctorSeed.all) {
      if (doctor.id == doctorId) {
        return Success<DoctorProfile>(doctor);
      }
    }
    return const Failure<DoctorProfile>(
      ServerException(message: 'Doctor not found', statusCode: 404),
    );
  }

  @override
  Future<Result<List<DoctorReview>>> fetchDoctorReviews(String doctorId) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return const Success<List<DoctorReview>>(_seedReviews);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) {
    return const MockProfileRepository();
  }
  return RemoteProfileRepository(ref.watch(dioProvider));
});
