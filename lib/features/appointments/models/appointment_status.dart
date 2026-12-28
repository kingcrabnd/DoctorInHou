import 'package:flutter/material.dart';

import 'package:doctor_in_hou/core/theme/app_colors.dart';

/// Lifecycle status of a shared medical appointment.
enum AppointmentStatus {
  open(
    apiValue: 'open',
    label: 'Open',
    icon: Icons.radio_button_checked_rounded,
    backgroundColor: AppColors.primaryContainer,
    foregroundColor: AppColors.onPrimaryContainer,
  ),
  pendingReview(
    apiValue: 'pending_review',
    label: 'Pending Review',
    icon: Icons.hourglass_top_rounded,
    backgroundColor: AppColors.warningContainer,
    foregroundColor: AppColors.onWarningContainer,
  ),
  confirmed(
    apiValue: 'confirmed',
    label: 'Confirmed',
    icon: Icons.check_circle_rounded,
    backgroundColor: AppColors.successContainer,
    foregroundColor: AppColors.onSuccessContainer,
  ),
  completed(
    apiValue: 'completed',
    label: 'Completed',
    icon: Icons.verified_rounded,
    backgroundColor: AppColors.secondaryContainer,
    foregroundColor: AppColors.onSecondaryContainer,
  ),
  cancelled(
    apiValue: 'cancelled',
    label: 'Cancelled',
    icon: Icons.cancel_rounded,
    backgroundColor: AppColors.errorContainer,
    foregroundColor: AppColors.onErrorContainer,
  );

  const AppointmentStatus({
    required this.apiValue,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String apiValue;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  String toJson() => apiValue;

  static AppointmentStatus fromJson(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final item in AppointmentStatus.values) {
      if (item.apiValue == normalized ||
          item.name.toLowerCase() == normalized) {
        return item;
      }
    }
    return AppointmentStatus.open;
  }
}
