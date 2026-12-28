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
import 'package:doctor_in_hou/core/widgets/error_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/core/widgets/section_header.dart';
import 'package:doctor_in_hou/core/widgets/status_badge.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/appointments/views/widgets/appointment_card.dart';

/// Screen 1: Doctor Connect Home Dashboard.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  Future<void> _confirmRequest(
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
          color: AppColors.primary,
          size: 32,
        ),
        title: const Text('Confirm Covering Doctor?'),
        content: Text(
          'Assign ${request.requestingDoctor.fullName} to cover '
          '"${appointment.title}"?\n\n'
          'Both doctors will receive an instant confirmation notification.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm Transfer'),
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
        'Confirmed! ${request.requestingDoctor.fullName} has been notified.',
      ),
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return Scaffold(
      body: SafeArea(
        child: asyncState.when(
          loading: () => const LoadingCardList(itemCount: 4),
          error: (error, _) => ErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(appointmentsViewModelProvider),
          ),
          data: (data) {
            final doctor = data.currentDoctor;
            final pendingAppointments = data.incomingPendingAppointments;
            final upcoming = data.upcomingMyAppointments;
            final recentShared = data.openExploreAppointments.take(3).toList();

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(appointmentsViewModelProvider.notifier).refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  104,
                ),
                children: <Widget>[
                  // Top Personalized Header
                  Row(
                    children: <Widget>[
                      DoctorAvatar(
                        initials: doctor.initials,
                        backgroundColor: doctor.avatarColor,
                        isVerified: doctor.isVerified,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${_timeGreeting()}, ${doctor.shortGreetingName}',
                              style: context.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${doctor.specialty.label} • ${doctor.hospital}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Notifications',
                        onPressed: () => context.push(RoutePaths.notifications),
                        icon: Badge(
                          isLabelVisible: data.unreadNotificationCount > 0,
                          label: Text('${data.unreadNotificationCount}'),
                          child: const Icon(Icons.notifications_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Prominent "Share an Appointment" CTA Banner
                  _ShareAppointmentBanner(
                    onShareTap: () => context.push(RoutePaths.shareAppointment),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Today's Appointment Overview
                  SectionHeader(
                    title: "Today's Overview",
                    subtitle: DateFormat('EEEE, MMMM d').format(DateTime.now()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _OverviewMetricCard(
                          icon: Icons.event_available_rounded,
                          label: 'Today',
                          value: '${data.todaysAppointments.length}',
                          iconColor: AppColors.primary,
                          tintColor: AppColors.primaryContainer,
                          onTap: () => context.go(RoutePaths.schedule),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _OverviewMetricCard(
                          icon: Icons.pending_actions_rounded,
                          label: 'Requests',
                          value: '${data.totalPendingRequestCount}',
                          iconColor: AppColors.onAccentContainer,
                          tintColor: AppColors.accentContainer,
                          onTap: () => context.go(RoutePaths.schedule),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _OverviewMetricCard(
                          icon: Icons.medical_information_rounded,
                          label: 'Open Cases',
                          value: '${data.openExploreAppointments.length}',
                          iconColor: AppColors.onSecondaryContainer,
                          tintColor: AppColors.secondaryContainer,
                          onTap: () => context.go(RoutePaths.explore),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Pending Appointment Requests (Workflow Steps 4 & 5)
                  if (pendingAppointments.isNotEmpty) ...<Widget>[
                    SectionHeader(
                      title: 'Pending Appointment Requests',
                      subtitle: 'Review verified doctors ready to cover you',
                      actionLabel: 'Schedule',
                      onActionTap: () => context.go(RoutePaths.schedule),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final appointment in pendingAppointments)
                      for (final request in appointment.pendingRequests)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _PendingRequestCard(
                            appointment: appointment,
                            request: request,
                            onInspect: () => context.push(
                              RoutePaths.appointmentDetailLocation(
                                appointment.id,
                              ),
                            ),
                            onConfirm: () => _confirmRequest(
                              context,
                              ref,
                              appointment,
                              request,
                            ),
                          ),
                        ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Upcoming Appointments
                  SectionHeader(
                    title: 'Upcoming Appointments',
                    actionLabel: 'See all',
                    onActionTap: () => context.go(RoutePaths.schedule),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (upcoming.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: EmptyStateView(
                          icon: Icons.event_note_rounded,
                          title: 'No upcoming appointments',
                          subtitle:
                              'Accepted or shared shifts will appear here.',
                        ),
                      ),
                    )
                  else
                    for (final item in upcoming.take(2))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppointmentCard(
                          appointment: item,
                          showRoleTag: item.ownerDoctor.id == doctor.id
                              ? 'Shared by you'
                              : 'Covering shift',
                          onTap: () => context.push(
                            RoutePaths.appointmentDetailLocation(item.id),
                          ),
                        ),
                      ),
                  const SizedBox(height: AppSpacing.lg),

                  // Recently Shared Medical Appointments
                  SectionHeader(
                    title: 'Recently Shared Cases',
                    subtitle: 'Qualified shifts available across your network',
                    actionLabel: 'Explore',
                    onActionTap: () => context.go(RoutePaths.explore),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (recentShared.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No open cases right now',
                          subtitle: 'Pull down to refresh for newly posted shifts.',
                        ),
                      ),
                    )
                  else
                    for (final item in recentShared)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppointmentCard(
                          appointment: item,
                          onTap: () => context.push(
                            RoutePaths.appointmentDetailLocation(item.id),
                          ),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShareAppointmentBanner extends StatelessWidget {
  const _ShareAppointmentBanner({required this.onShareTap});

  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.primary, Color(0xFF2281C4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Need trusted shift coverage?',
                      style: context.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Share scheduled appointments with verified peers in minutes.',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onShareTap,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
              ),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text('Share an Appointment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewMetricCard extends StatelessWidget {
  const _OverviewMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.tintColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color tintColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tintColor,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                value,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingRequestCard extends StatelessWidget {
  const _PendingRequestCard({
    required this.appointment,
    required this.request,
    required this.onInspect,
    required this.onConfirm,
  });

  final SharedAppointment appointment;
  final TransferRequest request;
  final VoidCallback onInspect;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final candidate = request.requestingDoctor;

    return Card(
      color: AppColors.accentContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: AppColors.accent.withValues(alpha: 0.65),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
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
                        '${candidate.specialty.label} • ★ ${candidate.rating} '
                        '(${candidate.yearsOfExperience}y exp)',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusBadge(
                  label: 'Action Needed',
                  backgroundColor: AppColors.accentContainer,
                  foregroundColor: AppColors.onAccentContainer,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'For: ${appointment.title}',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '"${request.note}"',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onInspect,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      backgroundColor: context.colorScheme.surface,
                    ),
                    child: const Text('Review'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: onConfirm,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
