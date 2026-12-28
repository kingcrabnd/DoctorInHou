import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/doctor_avatar.dart';
import 'package:doctor_in_hou/core/widgets/error_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/core/widgets/section_header.dart';
import 'package:doctor_in_hou/core/widgets/status_badge.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/appointments/views/widgets/appointment_card.dart';
import 'package:doctor_in_hou/features/profile/models/doctor_review.dart';
import 'package:doctor_in_hou/features/profile/viewmodels/profile_viewmodel.dart';

/// Screen 7: Verified Doctor Profile loading clinician details, credentials,
/// peer reviews, and appointment history via API repositories.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileViewModelProvider);
    final appointmentsAsync = ref.watch(appointmentsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(RoutePaths.settings),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const LoadingCardList(),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(profileViewModelProvider),
        ),
        data: (profileData) {
          final doctor = profileData.doctor;
          final reviews = profileData.reviews;
          final history = appointmentsAsync.valueOrNull?.completedByMe ??
              const <SharedAppointment>[];

          return RefreshIndicator(
            onRefresh: () async {
              await Future.wait<void>(<Future<void>>[
                ref.read(profileViewModelProvider.notifier).refresh(),
                ref.read(appointmentsViewModelProvider.notifier).refresh(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                104,
              ),
              children: <Widget>[
                // Profile Header Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: <Widget>[
                        DoctorAvatar(
                          initials: doctor.initials,
                          backgroundColor: doctor.avatarColor,
                          radius: 42,
                          isVerified: doctor.isVerified,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          doctor.fullName,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${doctor.specialty.label} • ${doctor.hospital}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            const StatusBadge(
                              label: 'Verified Clinician',
                              icon: Icons.verified_rounded,
                              backgroundColor: AppColors.primaryContainer,
                              foregroundColor: AppColors.onPrimaryContainer,
                            ),
                            StatusBadge(
                              label: doctor.licenseNumber,
                              icon: Icons.badge_rounded,
                              backgroundColor: AppColors.secondaryContainer,
                              foregroundColor: AppColors.onSecondaryContainer,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          doctor.bio,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Divider(height: AppSpacing.lg),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _ProfileStat(
                                value: '${doctor.yearsOfExperience} yrs',
                                label: 'Experience',
                              ),
                            ),
                            Expanded(
                              child: _ProfileStat(
                                value: '${doctor.rating} ★',
                                label: '${doctor.reviewCount} Reviews',
                              ),
                            ),
                            Expanded(
                              child: _ProfileStat(
                                value: '${doctor.completedTransfers}',
                                label: 'Transfers',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Professional Credentials
                const SectionHeader(
                  title: 'Professional Credentials',
                  subtitle: 'Verified medical licenses & board certifications',
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < doctor.credentials.length; i++) ...<Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: const Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 18,
                                  color: AppColors.onSecondaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  doctor.credentials[i],
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.success,
                              ),
                            ],
                          ),
                          if (i < doctor.credentials.length - 1)
                            const Divider(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Peer Reviews & Ratings
                SectionHeader(
                  title: 'Peer Reviews & Ratings',
                  subtitle:
                      'Rated ${doctor.rating}/5.0 across ${doctor.reviewCount} handoffs',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final review in reviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _ReviewCard(review: review),
                  ),
                const SizedBox(height: AppSpacing.md),

                // Appointment History
                SectionHeader(
                  title: 'Appointment History',
                  subtitle: 'Recently completed shared & covered shifts',
                  actionLabel: 'Full Schedule',
                  onActionTap: () => context.go(RoutePaths.schedule),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in history)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppointmentCard(
                      appointment: item,
                      compact: true,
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
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: context.textTheme.titleLarge?.copyWith(
            color: context.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final DoctorReview review;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        review.reviewerName,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        review.reviewerSpecialty,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: review.rating.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  backgroundColor: AppColors.accentContainer,
                  foregroundColor: AppColors.onAccentContainer,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              review.comment,
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${review.appointmentTitle} • ${review.dateLabel}',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
