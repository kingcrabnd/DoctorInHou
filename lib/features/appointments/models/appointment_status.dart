import 'package:flutter/material.dart';

import 'package:doctor_in_hou/core/theme/app_colors.dart';

/// Lifecycle status of a shared medical appointment.
enum AppointmentStatus {
  open(
    label: 'Open',
    icon: Icons.radio_button_checked_rounded,
    backgroundColor: AppColors.primaryContainer,
    foregroundColor: AppColors.onPrimaryContainer,
  ),
  pendingReview(
    label: 'Pending Review',
    icon: Icons.hourglass_top_rounded,
    backgroundColor: AppColors.warningContainer,
    foregroundColor: AppColors.onWarningContainer,
  ),
  confirmed(
    label: 'Confirmed',
    icon: Icons.check_circle_rounded,
    backgroundColor: AppColors.successContainer,
    foregroundColor: AppColors.onSuccessContainer,
  ),
  completed(
    label: 'Completed',
    icon: Icons.verified_rounded,
    backgroundColor: AppColors.secondaryContainer,
    foregroundColor: AppColors.onSecondaryContainer,
  ),
  cancelled(
    label: 'Cancelled',
    icon: Icons.cancel_rounded,
    backgroundColor: AppColors.errorContainer,
    foregroundColor: AppColors.onErrorContainer,
  );

  const AppointmentStatus({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
}
