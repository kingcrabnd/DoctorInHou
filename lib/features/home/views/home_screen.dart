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

  String _timeGreeting(BuildContext context) {
    final l10n = context.l10n;
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return l10n.greetingMorning;
    }
    if (hour < 17) {
      return l10n.greetingAfternoon;
    }
    return l10n.greetingEvening;
  }

  Future<void> _confirmRequest(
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
          color: AppColors.primary,
          size: 32,
        ),
        title: Text(l10n.confirmCoveringDoctorTitle),
        content: Text(
          l10n.confirmCoveringDoctorContent(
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
            child: Text(l10n.confirmTransfer),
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
        l10n.confirmedDoctorNotified(request.requestingDoctor.fullName),
      ),
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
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
                              '${_timeGreeting(context)}, ${doctor.shortGreetingName}',
                              style: context.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${doctor.specialty.localizedLabel(l10n)} • ${doctor.hospital}',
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
                        tooltip: l10n.notificationsTitle,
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
                    title: l10n.todaysOverview,
                    subtitle: DateFormat('EEEE, MMMM d', localeCode)
                        .format(DateTime.now()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _OverviewMetricCard(
                          icon: Icons.event_available_rounded,
                          label: l10n.metricToday,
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
                          label: l10n.metricRequests,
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
                          label: l10n.metricOpenCases,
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
                      title: l10n.pendingRequestsTitle,
                      subtitle: l10n.pendingRequestsSubtitle,
                      actionLabel: l10n.navSchedule,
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
                    title: l10n.upcomingAppointmentsTitle,
                    actionLabel: l10n.seeAll,
                    onActionTap: () => context.go(RoutePaths.schedule),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (upcoming.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: EmptyStateView(
                          icon: Icons.event_note_rounded,
                          title: l10n.noUpcomingTitle,
                          subtitle: l10n.noUpcomingSubtitle,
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
                              ? l10n.sharedByYou
                              : l10n.coveringShift,
                          onTap: () => context.push(
                            RoutePaths.appointmentDetailLocation(item.id),
                          ),
                        ),
                      ),
                  const SizedBox(height: AppSpacing.lg),

                  // Recently Shared Medical Appointments
                  SectionHeader(
                    title: l10n.recentlySharedTitle,
                    subtitle: l10n.recentlySharedSubtitle,
                    actionLabel: l10n.navExplore,
                    onActionTap: () => context.go(RoutePaths.explore),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (recentShared.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: l10n.noOpenCasesTitle,
                          subtitle: l10n.noOpenCasesSubtitle,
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
    final l10n = context.l10n;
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
                      l10n.bannerNeedCoverageTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.bannerNeedCoverageSubtitle,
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
              label: Text(l10n.shareAnAppointment),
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
    final l10n = context.l10n;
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
                        '${candidate.specialty.localizedLabel(l10n)} • ★ ${candidate.rating} '
                        '(${l10n.yearsExpShort(candidate.yearsOfExperience)})',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: l10n.actionNeeded,
                  backgroundColor: AppColors.accentContainer,
                  foregroundColor: AppColors.onAccentContainer,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.forAppointment(appointment.title),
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
                    child: Text(l10n.reviewButton),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: onConfirm,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: Text(l10n.confirmButton),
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
