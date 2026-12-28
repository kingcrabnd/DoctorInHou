import 'package:flutter/material.dart';

import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';

/// Immutable professional profile of a verified clinician on Doctor Connect.
@immutable
class DoctorProfile {
  const DoctorProfile({
    required this.id,
    required this.fullName,
    required this.initials,
    required this.avatarColor,
    required this.specialty,
    required this.hospital,
    required this.city,
    required this.yearsOfExperience,
    required this.rating,
    required this.reviewCount,
    required this.completedTransfers,
    required this.credentials,
    required this.licenseNumber,
    required this.bio,
    this.isVerified = true,
  });

  final String id;
  final String fullName;
  final String initials;
  final Color avatarColor;
  final MedicalSpecialty specialty;
  final String hospital;
  final String city;
  final bool isVerified;
  final int yearsOfExperience;
  final double rating;
  final int reviewCount;
  final int completedTransfers;
  final List<String> credentials;
  final String licenseNumber;
  final String bio;

  String get shortGreetingName {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return 'Dr. ${parts.last}';
    }
    return fullName;
  }
}
