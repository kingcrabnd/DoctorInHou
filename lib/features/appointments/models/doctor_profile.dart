import 'package:flutter/material.dart';

import 'package:doctor_in_hou/core/theme/app_colors.dart';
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

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    final fullName = (json['full_name'] ?? json['fullName'] ?? 'Doctor') as String;
    final rawColor = json['avatar_color'] ?? json['avatarColor'];
    final parsedColor = rawColor is int
        ? Color(rawColor)
        : rawColor is String
            ? _parseHexColor(rawColor)
            : AppColors.primary;

    final rawCredentials = json['credentials'];
    final credentials = rawCredentials is List<dynamic>
        ? rawCredentials.map((item) => item.toString()).toList()
        : const <String>[];

    return DoctorProfile(
      id: (json['id'] ?? '').toString(),
      fullName: fullName,
      initials: (json['initials'] as String?) ?? _deriveInitials(fullName),
      avatarColor: parsedColor,
      specialty: MedicalSpecialty.fromJson(json['specialty'] as String?),
      hospital: (json['hospital'] ?? '') as String,
      city: (json['city'] ?? '') as String,
      isVerified: (json['is_verified'] ?? json['isVerified'] ?? true) as bool,
      yearsOfExperience:
          ((json['years_of_experience'] ?? json['yearsOfExperience'] ?? 0) as num)
              .toInt(),
      rating: ((json['rating'] ?? 5.0) as num).toDouble(),
      reviewCount:
          ((json['review_count'] ?? json['reviewCount'] ?? 0) as num).toInt(),
      completedTransfers:
          ((json['completed_transfers'] ?? json['completedTransfers'] ?? 0)
                  as num)
              .toInt(),
      credentials: credentials,
      licenseNumber:
          (json['license_number'] ?? json['licenseNumber'] ?? '') as String,
      bio: (json['bio'] ?? '') as String,
    );
  }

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

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'full_name': fullName,
      'initials': initials,
      'avatar_color': avatarColor.toARGB32(),
      'specialty': specialty.toJson(),
      'hospital': hospital,
      'city': city,
      'is_verified': isVerified,
      'years_of_experience': yearsOfExperience,
      'rating': rating,
      'review_count': reviewCount,
      'completed_transfers': completedTransfers,
      'credentials': credentials,
      'license_number': licenseNumber,
      'bio': bio,
    };
  }

  static String _deriveInitials(String name) {
    final cleaned = name
        .replaceAll(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) {
      return 'DR';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static Color _parseHexColor(String hex) {
    final normalized = hex.replaceFirst('#', '').trim();
    final parsed = int.tryParse(
      normalized.length == 6 ? 'FF$normalized' : normalized,
      radix: 16,
    );
    return parsed != null ? Color(parsed) : AppColors.primary;
  }
}
