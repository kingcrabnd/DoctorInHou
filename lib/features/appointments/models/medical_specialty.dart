import 'package:flutter/material.dart';

import 'package:doctor_in_hou/l10n/app_localizations.dart';

/// Medical specialties supported across Doctor Connect.
enum MedicalSpecialty {
  cardiology(
    apiValue: 'cardiology',
    label: 'Cardiology',
    icon: Icons.favorite_rounded,
  ),
  internalMedicine(
    apiValue: 'internal_medicine',
    label: 'Internal Medicine',
    icon: Icons.medical_services_rounded,
  ),
  pediatrics(
    apiValue: 'pediatrics',
    label: 'Pediatrics',
    icon: Icons.child_care_rounded,
  ),
  dermatology(
    apiValue: 'dermatology',
    label: 'Dermatology',
    icon: Icons.spa_rounded,
  ),
  orthopedics(
    apiValue: 'orthopedics',
    label: 'Orthopedics',
    icon: Icons.accessibility_new_rounded,
  ),
  neurology(
    apiValue: 'neurology',
    label: 'Neurology',
    icon: Icons.psychology_rounded,
  ),
  familyMedicine(
    apiValue: 'family_medicine',
    label: 'Family Medicine',
    icon: Icons.family_restroom_rounded,
  ),
  emergencyMedicine(
    apiValue: 'emergency_medicine',
    label: 'Emergency',
    icon: Icons.emergency_rounded,
  );

  const MedicalSpecialty({
    required this.apiValue,
    required this.label,
    required this.icon,
  });

  final String apiValue;
  final String label;
  final IconData icon;

  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      MedicalSpecialty.cardiology => l10n.specialtyCardiology,
      MedicalSpecialty.internalMedicine => l10n.specialtyInternalMedicine,
      MedicalSpecialty.pediatrics => l10n.specialtyPediatrics,
      MedicalSpecialty.dermatology => l10n.specialtyDermatology,
      MedicalSpecialty.orthopedics => l10n.specialtyOrthopedics,
      MedicalSpecialty.neurology => l10n.specialtyNeurology,
      MedicalSpecialty.familyMedicine => l10n.specialtyFamilyMedicine,
      MedicalSpecialty.emergencyMedicine => l10n.specialtyEmergency,
    };
  }

  String toJson() => apiValue;

  static MedicalSpecialty fromJson(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final item in MedicalSpecialty.values) {
      if (item.apiValue == normalized ||
          item.name.toLowerCase() == normalized ||
          item.label.toLowerCase() == normalized) {
        return item;
      }
    }
    return MedicalSpecialty.internalMedicine;
  }
}
