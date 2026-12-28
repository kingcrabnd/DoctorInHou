import 'package:flutter/material.dart';

/// Medical specialties supported across Doctor Connect.
enum MedicalSpecialty {
  cardiology(
    label: 'Cardiology',
    icon: Icons.favorite_rounded,
  ),
  internalMedicine(
    label: 'Internal Medicine',
    icon: Icons.medical_services_rounded,
  ),
  pediatrics(
    label: 'Pediatrics',
    icon: Icons.child_care_rounded,
  ),
  dermatology(
    label: 'Dermatology',
    icon: Icons.spa_rounded,
  ),
  orthopedics(
    label: 'Orthopedics',
    icon: Icons.accessibility_new_rounded,
  ),
  neurology(
    label: 'Neurology',
    icon: Icons.psychology_rounded,
  ),
  familyMedicine(
    label: 'Family Medicine',
    icon: Icons.family_restroom_rounded,
  ),
  emergencyMedicine(
    label: 'Emergency',
    icon: Icons.emergency_rounded,
  );

  const MedicalSpecialty({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
