import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/doctor_avatar.dart';
import 'package:doctor_in_hou/core/widgets/empty_state_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/core/widgets/status_badge.dart';
import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';

/// Screen 4: Appointment Details with role-aware takeover request,
/// candidate review/confirmation, and direct doctor messaging.
class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({
    required this.appointmentId,
    super.key,
  });

  final String appointmentId;

  Future<void> _openTakeoverDialog(
    BuildContext context,
    WidgetRef ref,
    SharedAppointment appointment,
  ) async {
    final noteController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.medical_services_rounded,
          color: AppColors.primary,
          size: 32,
        ),
        title: const Text('Register to Take Over'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Send a coverage request to ${appointment.ownerDoctor.fullName} '
              'for "${appointment.title}".',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Handoff Note (Optional)',
                hintText:
                    'Share relevant experience, EHR readiness, or arrival time...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );

    final note = noteController.text;
    noteController.dispose();

    if (submitted != true || !context.mounted) {
      return;
    }

    final result = await ref
        .read(appointmentsViewModelProvider.notifier)
        .submitTakeoverRequest(
          appointmentId: appointment.id,
          note: note,
        );

    if (!context.mounted) {
      return;
    }

    result.when(
      success: (_) => context.showSnackBar(
        'Request sent to ${appointment.ownerDoctor.fullName}! '
        'You will be notified upon confirmation.',
      ),
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  Future<void> _confirmCandidate(
    BuildContext context,
    WidgetRef ref,
    SharedAppointment appointment,
    TransferRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.verified_user_rounded,
          color: AppColors.success,
          size: 36,
        ),
        title: const Text('Confirm Selected Doctor?'),
        content: Text(
          'Confirm ${request.requestingDoctor.fullName} to take over '
          '"${appointment.title}"?\n\n'
          'Both doctors will immediately receive confirmation notifications.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm Doctor'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final result = await ref
        .read(appointmentsViewModelProvider.notifier)
        .confirmTakeoverRequest(
          appointmentId: appointment.id,
          requestId: request.id,
        );

    if (!context.mounted) {
      return;
    }

    result.when(
      success: (_) => context.showSnackBar(
        'Transfer confirmed! Both doctors have received confirmation.',
      ),
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  Future<void> _contactDoctor(
    BuildContext context,
    WidgetRef ref,
    DoctorProfile peerDoctor,
    SharedAppointment appointment,
  ) async {
    final result = await ref
        .read(messagesViewModelProvider.notifier)
        .openOrCreateConversation(
          peerDoctor: peerDoctor,
          appointmentId: appointment.id,
          appointmentTitle: appointment.title,
        );
    if (!context.mounted) {
      return;
    }
    result.when(
      success: (conversation) =>
          context.push(RoutePaths.chatDetailLocation(conversation.id)),
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return asyncState.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Appointment Details')),
        body: const LoadingCardList(),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Appointment Details')),
        body: Center(child: Text(error.toString())),
      ),
      data: (data) {
        final appointment = data.findById(appointmentId);
        if (appointment == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Appointment Details')),
            body: const EmptyStateView(
              icon: Icons.event_busy_rounded,
              title: 'Appointment not found',
              subtitle: 'This shift may have been removed or archived.',
            ),
          );
        }

        final currentDoctor = data.currentDoctor;
        final isOwner = appointment.ownerDoctor.id == currentDoctor.id;
        final isAcceptedByMe =
            appointment.acceptedDoctor?.id == currentDoctor.id;
        final hasRequested = appointment.hasRequestFrom(currentDoctor.id);
        final status = appointment.status;
        final dateText = DateFormat('EEEE, MMMM d, yyyy')
            .format(appointment.date);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Appointment Details'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              120,
            ),
            children: <Widget>[
              // Hero Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          StatusBadge(
                            label: appointment.specialty.label,
                            icon: appointment.specialty.icon,
                            backgroundColor:
                                context.colorScheme.surfaceContainerHigh,
                            foregroundColor: context.colorScheme.primary,
                          ),
                          StatusBadge(
                            label: status.label,
                            icon: status.icon,
                            backgroundColor: status.backgroundColor,
                            foregroundColor: status.foregroundColor,
                          ),
                          if (appointment.isUrgent)
                            const StatusBadge(
                              label: 'Urgent',
                              icon: Icons.bolt_rounded,
                              backgroundColor: AppColors.errorContainer,
                              foregroundColor: AppColors.onErrorContainer,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        appointment.title,
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _HighlightPill(
                              icon: Icons.payments_rounded,
                              label: 'Compensation',
                              value: appointment.formattedCompensation,
                              backgroundColor: AppColors.secondaryContainer,
                              foregroundColor: AppColors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _HighlightPill(
                              icon: Icons.groups_rounded,
                              label: 'Patient Load',
                              value: '${appointment.patientCount} patients',
                              backgroundColor: AppColors.primaryContainer,
                              foregroundColor: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Confirmed Coverage Banner
              if (appointment.acceptedDoctor != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.successContainer,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.onSuccessContainer,
                        size: 28,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              isAcceptedByMe
                                  ? 'You are confirmed to cover this shift'
                                  : 'Coverage Confirmed',
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.onSuccessContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Covering Doctor: '
                              '${appointment.acceptedDoctor!.fullName}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSuccessContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isOwner)
                        IconButton.filledTonal(
                          tooltip: 'Message Covering Doctor',
                          onPressed: () => _contactDoctor(
                            context,
                            ref,
                            appointment.acceptedDoctor!,
                            appointment,
                          ),
                          icon: const Icon(Icons.chat_bubble_rounded),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Incoming Requests Section (For Doctor A / Owner)
              if (isOwner &&
                  appointment.pendingRequests.isNotEmpty) ...<Widget>[
                Card(
                  color: AppColors.accentContainer.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    side: BorderSide(
                      color: AppColors.accent.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.how_to_reg_rounded,
                              color: AppColors.onAccentContainer,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Incoming Requests '
                              '(${appointment.pendingRequests.length})',
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final request
                            in appointment.pendingRequests) ...<Widget>[
                          _CandidateRequestTile(
                            request: request,
                            onMessage: () => _contactDoctor(
                              context,
                              ref,
                              request.requestingDoctor,
                              appointment,
                            ),
                            onDecline: () async {
                              final result = await ref
                                  .read(appointmentsViewModelProvider.notifier)
                                  .declineTakeoverRequest(
                                    appointmentId: appointment.id,
                                    requestId: request.id,
                                  );
                              if (!context.mounted) {
                                return;
                              }
                              result.when(
                                success: (_) =>
                                    context.showSnackBar('Request declined.'),
                                failure: (error) => context.showSnackBar(
                                  error.message,
                                  isError: true,
                                ),
                              );
                            },
                            onConfirm: () => _confirmCandidate(
                              context,
                              ref,
                              appointment,
                              request,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Schedule & Location Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Location & Schedule',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _InfoTile(
                        icon: Icons.calendar_today_rounded,
                        title: dateText,
                        subtitle: appointment.formattedTimeRange,
                      ),
                      const Divider(height: AppSpacing.lg),
                      _InfoTile(
                        icon: Icons.local_hospital_rounded,
                        title: appointment.locationName,
                        subtitle:
                            '${appointment.locationAddress}, ${appointment.city}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Original Doctor's Profile Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Original Doctor',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: <Widget>[
                          DoctorAvatar(
                            initials: appointment.ownerDoctor.initials,
                            backgroundColor:
                                appointment.ownerDoctor.avatarColor,
                            radius: 26,
                            isVerified: appointment.ownerDoctor.isVerified,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        appointment.ownerDoctor.fullName,
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (isOwner) ...<Widget>[
                                      const SizedBox(width: 6),
                                      const StatusBadge(
                                        label: 'You',
                                        backgroundColor:
                                            AppColors.primaryContainer,
                                        foregroundColor:
                                            AppColors.onPrimaryContainer,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${appointment.ownerDoctor.specialty.label} '
                                  '• ${appointment.ownerDoctor.hospital}',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: <Widget>[
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 15,
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${appointment.ownerDoctor.rating} '
                                      '(${appointment.ownerDoctor.reviewCount} reviews) • '
                                      '${appointment.ownerDoctor.yearsOfExperience} yrs exp',
                                      style:
                                          context.textTheme.bodySmall?.copyWith(
                                        color: context
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Qualifications & Description Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Required Qualifications',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          for (final qual in appointment.requiredQualifications)
                            Chip(
                              avatar: Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: context.colorScheme.primary,
                              ),
                              label: Text(qual),
                            ),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),
                      Text(
                        'Appointment Overview',
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        appointment.description,
                        style: context.textTheme.bodyMedium,
                      ),
                      if (appointment.additionalNotes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.sm + 2),
                          decoration: BoxDecoration(
                            color: context.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: context.colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  appointment.additionalNotes,
                                  style: context.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Action Bar for Covering Doctor (Doctor B)
          bottomNavigationBar: !isOwner
              ? Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: context.colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _contactDoctor(
                              context,
                              ref,
                              appointment.ownerDoctor,
                              appointment,
                            ),
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                            label: const Text('Contact'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: (!hasRequested &&
                                    !isAcceptedByMe &&
                                    (status == AppointmentStatus.open ||
                                        status ==
                                            AppointmentStatus.pendingReview))
                                ? () => _openTakeoverDialog(
                                      context,
                                      ref,
                                      appointment,
                                    )
                                : null,
                            icon: Icon(
                              isAcceptedByMe
                                  ? Icons.check_circle_rounded
                                  : hasRequested
                                      ? Icons.hourglass_top_rounded
                                      : Icons.how_to_reg_rounded,
                            ),
                            label: Text(
                              isAcceptedByMe
                                  ? 'Confirmed'
                                  : hasRequested
                                      ? 'Request Pending'
                                      : 'Register to Take Over',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _HighlightPill extends StatelessWidget {
  const _HighlightPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: foregroundColor),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: foregroundColor.withValues(alpha: 0.8),
                  ),
                ),
                Text(
                  value,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, size: 20, color: context.colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CandidateRequestTile extends StatelessWidget {
  const _CandidateRequestTile({
    required this.request,
    required this.onMessage,
    required this.onDecline,
    required this.onConfirm,
  });

  final TransferRequest request;
  final VoidCallback onMessage;
  final VoidCallback onDecline;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final candidate = request.requestingDoctor;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              DoctorAvatar(
                initials: candidate.initials,
                backgroundColor: candidate.avatarColor,
                radius: 20,
                isVerified: candidate.isVerified,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      candidate.fullName,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${candidate.hospital} • ★ ${candidate.rating}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Message Doctor',
                onPressed: onMessage,
                icon: const Icon(Icons.chat_bubble_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '"${request.note}"',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: onConfirm,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Confirm Doctor'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
