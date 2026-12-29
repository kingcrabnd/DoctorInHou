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
class AppointmentDetailScreen extends ConsumerStatefulWidget {
  const AppointmentDetailScreen({
    required this.appointmentId,
    super.key,
  });

  final String appointmentId;

  @override
  ConsumerState<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState
    extends ConsumerState<AppointmentDetailScreen> {
  bool _isSubmitting = false;

  Future<void> _openTakeoverDialog(
    BuildContext context,
    WidgetRef ref,
    SharedAppointment appointment,
  ) async {
    if (_isSubmitting) {
      return;
    }

    final l10n = context.l10n;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _TakeoverRequestDialog(appointment: appointment),
    );

    if (note == null || !mounted) {
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await ref
        .read(appointmentsViewModelProvider.notifier)
        .submitTakeoverRequest(
          appointmentId: appointment.id,
          note: note,
        );

    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    result.when(
      success: (_) => context.showSnackBar(
        l10n.requestSentMessage(appointment.ownerDoctor.fullName),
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
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.verified_user_rounded,
          color: AppColors.success,
          size: 36,
        ),
        title: Text(l10n.confirmSelectedDoctorTitle),
        content: Text(
          l10n.confirmSelectedDoctorContent(
            request.requestingDoctor.fullName,
            appointment.title,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmDoctorButton),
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
      success: (_) => context.showSnackBar(l10n.transferConfirmedMessage),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return asyncState.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.appointmentDetailsTitle)),
        body: const LoadingCardList(),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.appointmentDetailsTitle)),
        body: Center(child: Text(error.toString())),
      ),
      data: (data) {
        final appointment = data.findById(widget.appointmentId);
        if (appointment == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appointmentDetailsTitle)),
            body: EmptyStateView(
              icon: Icons.event_busy_rounded,
              title: l10n.appointmentNotFoundTitle,
              subtitle: l10n.appointmentNotFoundSubtitle,
            ),
          );
        }

        final currentDoctor = data.currentDoctor;
        final isOwner = appointment.ownerDoctor.id == currentDoctor.id;
        final isAcceptedByMe =
            appointment.acceptedDoctor?.id == currentDoctor.id;
        final hasRequested = appointment.hasRequestFrom(currentDoctor.id);
        final status = appointment.status;
        final dateText = DateFormat('EEEE, MMMM d, yyyy', localeCode)
            .format(appointment.date);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appointmentDetailsTitle),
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
                            label: appointment.specialty.localizedLabel(l10n),
                            icon: appointment.specialty.icon,
                            backgroundColor:
                                context.colorScheme.surfaceContainerHigh,
                            foregroundColor: context.colorScheme.primary,
                          ),
                          StatusBadge(
                            label: status.localizedLabel(l10n),
                            icon: status.icon,
                            backgroundColor: status.backgroundColor,
                            foregroundColor: status.foregroundColor,
                          ),
                          if (appointment.isUrgent)
                            StatusBadge(
                              label: l10n.urgentBadge,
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
                              label: l10n.compensationLabel,
                              value: appointment.localizedCompensation(l10n),
                              backgroundColor: AppColors.secondaryContainer,
                              foregroundColor: AppColors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _HighlightPill(
                              icon: Icons.groups_rounded,
                              label: l10n.patientLoadLabel,
                              value: l10n.patientsCount(appointment.patientCount),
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
                                  ? l10n.youConfirmedCoverage
                                  : l10n.coverageConfirmed,
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.onSuccessContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.coveringDoctorLabel(
                                appointment.acceptedDoctor!.fullName,
                              ),
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSuccessContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isOwner)
                        IconButton.filledTonal(
                          tooltip: l10n.messageCoveringDoctor,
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
                              l10n.incomingRequestsCount(
                                appointment.pendingRequests.length,
                              ),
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
                                    context.showSnackBar(l10n.requestDeclined),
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
                        l10n.locationAndSchedule,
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
                        l10n.originalDoctor,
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
                                      StatusBadge(
                                        label: l10n.youBadge,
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
                                  '${appointment.ownerDoctor.specialty.localizedLabel(l10n)} '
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
                                      l10n.reviewsAndExp(
                                        appointment.ownerDoctor.rating
                                            .toString(),
                                        appointment.ownerDoctor.reviewCount,
                                        appointment
                                            .ownerDoctor.yearsOfExperience,
                                      ),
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
                        l10n.requiredQualifications,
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
                        l10n.appointmentOverview,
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
                            label: Text(l10n.contactButton),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: (!_isSubmitting &&
                                    !hasRequested &&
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
                            icon: _isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    isAcceptedByMe
                                        ? Icons.check_circle_rounded
                                        : hasRequested
                                            ? Icons.hourglass_top_rounded
                                            : Icons.how_to_reg_rounded,
                                  ),
                            label: Text(
                              isAcceptedByMe
                                  ? l10n.statusConfirmed
                                  : hasRequested
                                      ? l10n.requestPending
                                      : l10n.registerToTakeOver,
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
    final l10n = context.l10n;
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
                tooltip: l10n.messageDoctorTooltip,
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
                  child: Text(l10n.declineButton),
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
                  label: Text(l10n.confirmDoctorButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TakeoverRequestDialog extends StatefulWidget {
  const _TakeoverRequestDialog({required this.appointment});

  final SharedAppointment appointment;

  @override
  State<_TakeoverRequestDialog> createState() => _TakeoverRequestDialogState();
}

class _TakeoverRequestDialogState extends State<_TakeoverRequestDialog> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      icon: const Icon(
        Icons.medical_services_rounded,
        color: AppColors.primary,
        size: 32,
      ),
      title: Text(l10n.registerToTakeOver),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.registerTakeoverContent(
                widget.appointment.ownerDoctor.fullName,
                widget.appointment.title,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.handoffNoteLabel,
                hintText: l10n.handoffNoteHint,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_noteController.text),
          child: Text(l10n.submitRequest),
        ),
      ],
    );
  }
}
