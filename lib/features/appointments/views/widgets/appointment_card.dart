import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/doctor_avatar.dart';
import 'package:doctor_in_hou/core/widgets/status_badge.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';

/// Polished Material Design 3 card displaying a shared medical appointment.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    required this.appointment,
    required this.onTap,
    this.showRoleTag,
    this.compact = false,
    super.key,
  });

  final SharedAppointment appointment;
  final VoidCallback onTap;
  final String? showRoleTag;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final dateText = DateFormat('EEE, MMM d', localeCode).format(
      appointment.date,
    );
    final status = appointment.status;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? AppSpacing.sm + 2 : AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Top row: Specialty chip + Status badge
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          appointment.specialty.icon,
                          size: 14,
                          color: context.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          appointment.specialty.localizedLabel(l10n),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (appointment.isUrgent) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    StatusBadge(
                      label: l10n.urgentBadge,
                      icon: Icons.bolt_rounded,
                      backgroundColor: AppColors.errorContainer,
                      foregroundColor: AppColors.onErrorContainer,
                    ),
                  ],
                  const Spacer(),
                  StatusBadge(
                    label: status.localizedLabel(l10n),
                    icon: status.icon,
                    backgroundColor: status.backgroundColor,
                    foregroundColor: status.foregroundColor,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Title
              Text(
                appointment.title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Schedule & Location metadata
              _MetaRow(
                icon: Icons.calendar_today_rounded,
                text: '$dateText  •  ${appointment.formattedTimeRange}',
              ),
              const SizedBox(height: 6),
              _MetaRow(
                icon: Icons.location_on_rounded,
                text: '${appointment.locationName} (${appointment.city})',
              ),

              if (!compact) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),

                // Footer: Doctor info + Compensation highlight
                Row(
                  children: <Widget>[
                    DoctorAvatar(
                      initials: appointment.ownerDoctor.initials,
                      backgroundColor: appointment.ownerDoctor.avatarColor,
                      radius: 19,
                      isVerified: appointment.ownerDoctor.isVerified,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            appointment.ownerDoctor.fullName,
                            style: context.textTheme.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${appointment.ownerDoctor.rating} '
                                '• ${l10n.patientsCount(appointment.patientCount)}',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Text(
                            appointment.localizedCompensation(l10n),
                            style: context.textTheme.labelMedium?.copyWith(
                              color: AppColors.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (showRoleTag != null) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            showRoleTag!,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(
          icon,
          size: 16,
          color: context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
